-- Linguagem principal: SQL.
-- filas.sql — núcleo matemático do ARA 360 (teoria das filas).
-- Tudo é calculado por consultas SQLite: CTEs recursivas para as
-- somas de Erlang, a distribuição estacionária e a simulação de
-- eventos discretos; o resto são fórmulas fechadas em views.
--
-- Contrato: quem chama cria antes a tabela temporária
--   params(lambda, mu, c, k, es2, ca, ce, n_sim, semente)
-- com uma única linha. lambda = taxa de chegada, mu = taxa de
-- atendimento por servidor, c = nº de servidores, k = capacidade
-- do sistema (M/M/1/K), es2 = E[S^2] (M/G/1), ca/ce = custos por
-- atendente e por cliente-hora de espera, n_sim/semente = simulação.
-- Precisão: doubles do SQLite; testes conferem com tolerância 1e-6
-- (simulação: tolerâncias estatísticas documentadas).

-- ---------- M/M/1 ----------
-- rho = lambda/mu; L = rho/(1-rho); W = 1/(mu-lambda) (Little).
CREATE TEMP VIEW v_mm1 AS
SELECT lambda, mu, lambda / mu AS rho,
       1.0 - lambda / mu AS p0,
       (lambda / mu) / (1.0 - lambda / mu) AS l,
       (lambda / mu) * (lambda / mu) / (1.0 - lambda / mu) AS lq,
       1.0 / (mu - lambda) AS w,
       (lambda / mu) / (mu - lambda) AS wq
FROM params;

-- Distribuição estacionária do M/M/1: pi_n = (1-rho) rho^n.
CREATE TEMP VIEW v_pi AS
WITH RECURSIVE seq(n, pi) AS (
    SELECT 0, 1.0 - (SELECT lambda / mu FROM params)
    UNION ALL
    SELECT n + 1, pi * (SELECT lambda / mu FROM params)
    FROM seq WHERE n < 20
)
SELECT n, pi FROM seq;

-- ---------- Erlang B e C (M/M/c) ----------
-- a = lambda/mu (carga oferecida, em erlangs). A CTE recursiva
-- acumula os termos a^k/k! até k = c.
--   B(c) = termo_c / soma_{k<=c}        (prob. de perda, M/M/c/c)
--   C(c) = [termo_c * c/(c-a)] / [soma_{k<c} + termo_c * c/(c-a)]
--                                        (prob. de esperar, M/M/c)
CREATE TEMP VIEW v_erlang AS
WITH RECURSIVE termos(k, termo) AS (
    SELECT 0, 1.0
    UNION ALL
    SELECT k + 1, termo * (SELECT lambda / mu FROM params) / (k + 1)
    FROM termos WHERE k < (SELECT c FROM params)
),
somas AS (
    SELECT (SELECT lambda FROM params) AS lambda,
           (SELECT mu FROM params) AS mu,
           (SELECT c FROM params) AS c,
           (SELECT lambda / mu FROM params) AS a,
           SUM(CASE WHEN k < (SELECT c FROM params) THEN termo END) AS soma_menos,
           SUM(termo) AS soma_total,
           MAX(CASE WHEN k = (SELECT c FROM params) THEN termo END) AS termo_c
    FROM termos
)
SELECT lambda, mu, c, a, a / c AS rho,
       termo_c / soma_total AS erlang_b,
       (termo_c * c / (c - a)) / (soma_menos + termo_c * c / (c - a)) AS erlang_c,
       ((termo_c * c / (c - a)) / (soma_menos + termo_c * c / (c - a)))
           * (a / c) / (1.0 - a / c) AS lq,
       ((termo_c * c / (c - a)) / (soma_menos + termo_c * c / (c - a)))
           * (a / c) / (1.0 - a / c) / lambda AS wq,
       ((termo_c * c / (c - a)) / (soma_menos + termo_c * c / (c - a)))
           * (a / c) / (1.0 - a / c) / lambda + 1.0 / mu AS w,
       lambda * (((termo_c * c / (c - a)) / (soma_menos + termo_c * c / (c - a)))
           * (a / c) / (1.0 - a / c) / lambda + 1.0 / mu) AS l
FROM somas;

-- ---------- M/M/1/K (capacidade finita) ----------
-- pi_n = p0 rho^n, p0 = (1-rho)/(1-rho^(K+1)) (rho<>1);
-- bloqueio = pi_K; lambda_efetivo = lambda (1-pi_K); W = L/lambda_ef.
CREATE TEMP VIEW v_mm1k AS
WITH base AS (
    SELECT lambda, mu, k, lambda / mu AS rho FROM params
),
calc AS (
    SELECT lambda, mu, k, rho,
           CASE WHEN abs(rho - 1.0) < 1e-12 THEN 1.0 / (k + 1)
                ELSE (1.0 - rho) / (1.0 - power(rho, k + 1)) END AS p0,
           CASE WHEN abs(rho - 1.0) < 1e-12 THEN k / 2.0
                ELSE rho / (1.0 - rho)
                     - (k + 1) * power(rho, k + 1) / (1.0 - power(rho, k + 1))
           END AS l
    FROM base
)
SELECT lambda, mu, k, rho, p0, p0 * power(rho, k) AS bloqueio,
       lambda * (1.0 - p0 * power(rho, k)) AS lambda_efetivo,
       l, l / (lambda * (1.0 - p0 * power(rho, k))) AS w
FROM calc;

-- ---------- M/G/1 (Pollaczek-Khinchine) ----------
-- mu = 1/E[S]; Lq = lambda^2 E[S^2] / (2 (1-rho)).
-- A variância do atendimento entra direto: determinístico
-- (E[S^2]=E[S]^2) espera metade do exponencial (E[S^2]=2E[S]^2).
CREATE TEMP VIEW v_mg1 AS
SELECT lambda, mu, lambda / mu AS rho, es2,
       lambda * lambda * es2 / (2.0 * (1.0 - lambda / mu)) AS lq,
       lambda * es2 / (2.0 * (1.0 - lambda / mu)) AS wq,
       lambda * es2 / (2.0 * (1.0 - lambda / mu)) + 1.0 / mu AS w,
       lambda * (lambda * es2 / (2.0 * (1.0 - lambda / mu)) + 1.0 / mu) AS l
FROM params;

-- ---------- otimização do nº de servidores ----------
-- Varre c de floor(a)+1 até floor(a)+9. Erlang B pela recorrência
-- B(0)=1, B(c)=a B(c-1)/(c + a B(c-1)); Erlang C pela relação
-- C = c B / (c - a (1-B)). Custo/hora = ca*c + ce*Lq.
CREATE TEMP VIEW v_servidores AS
WITH RECURSIVE varre(c, b) AS (
    SELECT 0, 1.0
    UNION ALL
    SELECT c + 1,
           (SELECT lambda / mu FROM params) * b
           / (c + 1 + (SELECT lambda / mu FROM params) * b)
    FROM varre
    WHERE c < CAST((SELECT lambda / mu FROM params) AS INTEGER) + 9
),
linhas AS (
    SELECT c, b AS erlang_b,
           c * b / (c - (SELECT lambda / mu FROM params) * (1.0 - b)) AS erlang_c
    FROM varre
    WHERE c > (SELECT lambda / mu FROM params)
)
SELECT c, erlang_b, erlang_c,
       erlang_c * ((SELECT lambda / mu FROM params) / c)
           / (1.0 - (SELECT lambda / mu FROM params) / c) AS lq,
       (SELECT ca FROM params) * c
           + (SELECT ce FROM params) * erlang_c
             * ((SELECT lambda / mu FROM params) / c)
             / (1.0 - (SELECT lambda / mu FROM params) / c) AS custo
FROM linhas;

-- ---------- simulação de eventos discretos (M/M/1) ----------
-- LCG clássico (glibc) em CTE recursiva, semente fixa: cada cliente
-- consome dois uniformes; tempos exponenciais por inversão
-- (-ln(1-u)/taxa). Carrega chegada, partida anterior e somas, logo
-- W, Wq empíricos e L = soma(W)/T conferem Little por construção
-- (lambda_emp = N/T); a comparação honesta é contra a teoria.
CREATE TEMP VIEW v_simulacao AS
WITH RECURSIVE clientes(n, x, chegada, partida, soma_sistema, soma_espera) AS (
    SELECT 0, (SELECT semente FROM params), 0.0, 0.0, 0.0, 0.0
    UNION ALL
    SELECT n + 1,
           (1103515245 * ((1103515245 * x + 12345) % 2147483648) + 12345)
               % 2147483648,
           chegada + (-ln(1.0 - ((1103515245 * x + 12345) % 2147483648)
                                   / 2147483648.0)
                      / (SELECT lambda FROM params)),
           max(chegada + (-ln(1.0 - ((1103515245 * x + 12345) % 2147483648)
                                        / 2147483648.0)
                           / (SELECT lambda FROM params)), partida)
           + (-ln(1.0 - ((1103515245 * ((1103515245 * x + 12345) % 2147483648)
                          + 12345) % 2147483648) / 2147483648.0)
              / (SELECT mu FROM params)),
           soma_sistema
           + (max(chegada + (-ln(1.0 - ((1103515245 * x + 12345) % 2147483648)
                                        / 2147483648.0)
                             / (SELECT lambda FROM params)), partida)
              + (-ln(1.0 - ((1103515245 * ((1103515245 * x + 12345) % 2147483648)
                             + 12345) % 2147483648) / 2147483648.0)
                 / (SELECT mu FROM params))
              - (chegada + (-ln(1.0 - ((1103515245 * x + 12345) % 2147483648)
                                        / 2147483648.0)
                             / (SELECT lambda FROM params)))),
           soma_espera
           + (max(chegada + (-ln(1.0 - ((1103515245 * x + 12345) % 2147483648)
                                        / 2147483648.0)
                             / (SELECT lambda FROM params)), partida)
              - (chegada + (-ln(1.0 - ((1103515245 * x + 12345) % 2147483648)
                                        / 2147483648.0)
                             / (SELECT lambda FROM params))))
    FROM clientes
    WHERE n < (SELECT n_sim FROM params)
)
SELECT n AS clientes, partida AS tempo_total,
       soma_sistema / n AS w_empirico,
       soma_espera / n AS wq_empirico,
       soma_sistema / partida AS l_empirico,
       n * 1.0 / partida AS lambda_empirico
FROM clientes
WHERE n = (SELECT n_sim FROM params);
