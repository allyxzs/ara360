-- verificacoes.sql — cada SELECT devolve "nome|1" (passou) ou
-- "nome|0". Cenários trocam params com UPDATE entre os blocos;
-- as views de filas.sql avaliam na hora da consulta.
-- Tolerância 1e-6 nas fórmulas; simulação usa tolerância
-- estatística (semente fixa, valores reprodutíveis).

-- cenário A: lambda=2, mu=3, c=3, k=5, es2=1/9 (params iniciais)
SELECT 'mm1 rho', abs(rho - 2.0/3) < 1e-9 FROM v_mm1;
SELECT 'mm1 p0', abs(p0 - 1.0/3) < 1e-9 FROM v_mm1;
SELECT 'mm1 L=2', abs(l - 2) < 1e-9 FROM v_mm1;
SELECT 'mm1 Lq', abs(lq - 4.0/3) < 1e-9 FROM v_mm1;
SELECT 'mm1 W=1', abs(w - 1) < 1e-9 FROM v_mm1;
SELECT 'mm1 Wq', abs(wq - 2.0/3) < 1e-9 FROM v_mm1;
SELECT 'mm1 Little L=lambda W', abs(l - lambda * w) < 1e-9 FROM v_mm1;
SELECT 'mm1 Little Lq=lambda Wq', abs(lq - lambda * wq) < 1e-9 FROM v_mm1;
SELECT 'mm1 W-Wq=1/mu', abs(w - wq - 1.0/mu) < 1e-9 FROM v_mm1;
SELECT 'mm1 L-Lq=rho', abs(l - lq - rho) < 1e-9 FROM v_mm1;
SELECT 'pi0', abs(pi - 1.0/3) < 1e-9 FROM v_pi WHERE n = 0;
SELECT 'pi1', abs(pi - 2.0/9) < 1e-9 FROM v_pi WHERE n = 1;
SELECT 'pi2', abs(pi - 4.0/27) < 1e-9 FROM v_pi WHERE n = 2;
SELECT 'pi5', abs(pi - 32.0/729) < 1e-9 FROM v_pi WHERE n = 5;
SELECT 'pi soma+cauda=1',
       abs((SELECT sum(pi) FROM v_pi) + power(2.0/3, 21) - 1) < 1e-9;
SELECT 'pi media~L', abs((SELECT sum(n * pi) FROM v_pi) - 2) < 0.01;
SELECT 'pi razao rho',
       abs((SELECT pi FROM v_pi WHERE n = 7)
           / (SELECT pi FROM v_pi WHERE n = 6) - 2.0/3) < 1e-9;
SELECT 'erlang a', abs(a - 2.0/3) < 1e-9 FROM v_erlang;
SELECT 'erlang B ancora', abs(erlang_b - 0.025478) < 1e-6 FROM v_erlang;
SELECT 'erlang C ancora', abs(erlang_c - 0.032520) < 1e-6 FROM v_erlang;
SELECT 'erlang C>B', erlang_c > erlang_b FROM v_erlang;
SELECT 'erlang Lq ancora', abs(lq - 0.009292) < 1e-6 FROM v_erlang;
SELECT 'erlang Wq ancora', abs(wq - 0.004646) < 1e-6 FROM v_erlang;
SELECT 'erlang Little', abs(l - lambda * w) < 1e-9 FROM v_erlang;
SELECT 'erlang W-Wq=1/mu', abs(w - wq - 1.0/mu) < 1e-9 FROM v_erlang;
SELECT 'mm1k p0 ancora', abs(p0 - 0.365414) < 1e-6 FROM v_mm1k;
SELECT 'mm1k bloqueio ancora', abs(bloqueio - 0.048120) < 1e-6 FROM v_mm1k;
SELECT 'mm1k lambda efetivo', abs(lambda_efetivo - 1.903759) < 1e-6 FROM v_mm1k;
SELECT 'mm1k L ancora', abs(l - 1.422556) < 1e-6 FROM v_mm1k;
SELECT 'mm1k W ancora', abs(w - 0.747235) < 1e-6 FROM v_mm1k;
SELECT 'mm1k Little', abs(l - lambda_efetivo * w) < 1e-9 FROM v_mm1k;
SELECT 'mm1k L<mm1 L', (SELECT l FROM v_mm1k) < (SELECT l FROM v_mm1);
SELECT 'mg1 det Lq', abs(lq - 2.0/3) < 1e-9 FROM v_mg1;
SELECT 'mg1 det Wq', abs(wq - 1.0/3) < 1e-9 FROM v_mg1;
SELECT 'mg1 det W', abs(w - 2.0/3) < 1e-9 FROM v_mg1;
SELECT 'mg1 det L', abs(l - 4.0/3) < 1e-9 FROM v_mg1;
SELECT 'mg1 Little', abs(l - lambda * w) < 1e-9 FROM v_mg1;
SELECT 'serv c1 C=rho', abs(erlang_c - 2.0/3) < 1e-9
FROM v_servidores WHERE c = 1;
SELECT 'serv c1 custo', abs(custo - 50.0/3) < 1e-9
FROM v_servidores WHERE c = 1;
SELECT 'serv otimo c=1',
       (SELECT c FROM v_servidores ORDER BY custo LIMIT 1) = 1;
SELECT 'serv B decresce',
       (SELECT count(*) FROM v_servidores s1 JOIN v_servidores s2
        ON s2.c = s1.c + 1 WHERE s2.erlang_b >= s1.erlang_b) = 0;
SELECT 'serv C decresce',
       (SELECT count(*) FROM v_servidores s1 JOIN v_servidores s2
        ON s2.c = s1.c + 1 WHERE s2.erlang_c >= s1.erlang_c) = 0;
SELECT 'serv Lq decresce',
       (SELECT count(*) FROM v_servidores s1 JOIN v_servidores s2
        ON s2.c = s1.c + 1 WHERE s2.lq >= s1.lq) = 0;
SELECT 'sim clientes', clientes = 20000 FROM v_simulacao;
SELECT 'sim W~teoria', abs(w_empirico - 1) < 0.02 FROM v_simulacao;
SELECT 'sim Wq~teoria', abs(wq_empirico - 2.0/3) < 0.02 FROM v_simulacao;
SELECT 'sim L~teoria', abs(l_empirico - 2) < 0.05 FROM v_simulacao;
SELECT 'sim lambda~2', abs(lambda_empirico - 2) < 0.05 FROM v_simulacao;
SELECT 'sim Little exato',
       abs(l_empirico - lambda_empirico * w_empirico) < 1e-9 FROM v_simulacao;
SELECT 'sim W>Wq', w_empirico > wq_empirico FROM v_simulacao;

-- cenário B: lambda=2, mu=1, c=3 (a=2 erlangs, âncoras à mão)
UPDATE params SET mu = 1, es2 = 1.0;
SELECT 'B erlang B=0.210526', abs(erlang_b - 0.210526) < 1e-6 FROM v_erlang;
SELECT 'B erlang C=4/9', abs(erlang_c - 4.0/9) < 1e-9 FROM v_erlang;
SELECT 'B Lq=8/9', abs(lq - 8.0/9) < 1e-9 FROM v_erlang;
SELECT 'B Wq=4/9', abs(wq - 4.0/9) < 1e-9 FROM v_erlang;
SELECT 'B W=13/9', abs(w - 13.0/9) < 1e-9 FROM v_erlang;
SELECT 'B L=26/9', abs(l - 26.0/9) < 1e-9 FROM v_erlang;
SELECT 'B rho=2/3', abs(rho - 2.0/3) < 1e-9 FROM v_erlang;
SELECT 'B serv c3 confere C',
       abs((SELECT erlang_c FROM v_servidores WHERE c = 3)
           - (SELECT erlang_c FROM v_erlang)) < 1e-9;
SELECT 'B serv c3 confere B',
       abs((SELECT erlang_b FROM v_servidores WHERE c = 3)
           - (SELECT erlang_b FROM v_erlang)) < 1e-9;

-- cenário C: lambda=1, mu=2, c=1
UPDATE params SET lambda = 1, mu = 2, c = 1, es2 = 0.25;
SELECT 'C mm1 L=1', abs(l - 1) < 1e-9 FROM v_mm1;
SELECT 'C mm1 W=1', abs(w - 1) < 1e-9 FROM v_mm1;
SELECT 'C erlang C=rho', abs(erlang_c - 0.5) < 1e-9 FROM v_erlang;
SELECT 'C erlang B=1/3', abs(erlang_b - 1.0/3) < 1e-9 FROM v_erlang;
SELECT 'C mmc=mm1 Lq',
       abs((SELECT lq FROM v_erlang) - (SELECT lq FROM v_mm1)) < 1e-9;

-- cenário D: lambda=mu=3, K=4 (rho=1, distribuição uniforme)
UPDATE params SET lambda = 3, mu = 3, k = 4;
SELECT 'D mm1k p0=1/5', abs(p0 - 0.2) < 1e-9 FROM v_mm1k;
SELECT 'D mm1k bloqueio=1/5', abs(bloqueio - 0.2) < 1e-9 FROM v_mm1k;
SELECT 'D mm1k L=K/2', abs(l - 2) < 1e-9 FROM v_mm1k;
SELECT 'D mm1k lambda efetivo', abs(lambda_efetivo - 2.4) < 1e-9 FROM v_mm1k;
SELECT 'D mm1k W', abs(w - 5.0/6) < 1e-9 FROM v_mm1k;

-- cenário E: lambda=8, mu=3 (otimização com ótimo interior)
UPDATE params SET lambda = 8, mu = 3, k = 5, es2 = 1.0/9;
SELECT 'E serv comeca c=3', (SELECT min(c) FROM v_servidores) = 3;
SELECT 'E serv otimo c=4',
       (SELECT c FROM v_servidores ORDER BY custo LIMIT 1) = 4;
SELECT 'E custo c4 ancora', abs(custo - 43.78) < 0.05
FROM v_servidores WHERE c = 4;
SELECT 'E custo c3>c4',
       (SELECT custo FROM v_servidores WHERE c = 3)
       > (SELECT custo FROM v_servidores WHERE c = 4);
SELECT 'E custo c5>c4',
       (SELECT custo FROM v_servidores WHERE c = 5)
       > (SELECT custo FROM v_servidores WHERE c = 4);

-- cenário F: M/G/1 exponencial (es2=2/mu^2) volta ao M/M/1
UPDATE params SET lambda = 2, mu = 3, es2 = 2.0/9;
SELECT 'F mg1 exp Lq=mm1', abs(lq - 4.0/3) < 1e-9 FROM v_mg1;
SELECT 'F mg1 exp W=mm1', abs(w - 1) < 1e-9 FROM v_mg1;
SELECT 'F variancia dobra Lq',
       abs((SELECT lq FROM v_mg1) - 2 * (2.0/3)) < 1e-9;
