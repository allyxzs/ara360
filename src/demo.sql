-- demo.sql — demonstração determinística do ARA 360.
-- params de entrada: lambda=2, mu=3, c=3, k=5, es2=1/9,
-- ca=10, ce=5, n_sim=20000, semente=42 (o lançador insere).

SELECT 'ARA 360 — Teoria das Filas em SQL';
SELECT '"Esperar, com fórmula."';
SELECT '';
SELECT '== M/M/1 (lambda=2, mu=3) ==';
SELECT printf('  rho = %.6f (utilização), p0 = %.6f (ocioso)', rho, p0) FROM v_mm1;
SELECT printf('  L = %.6f clientes no sistema, Lq = %.6f na fila', l, lq) FROM v_mm1;
SELECT printf('  W = %.6f no sistema, Wq = %.6f esperando (Little: L = lambda W)', w, wq) FROM v_mm1;
SELECT printf('  pi_0..pi_4 = %s', (SELECT group_concat(printf('%.6f', pi), ', ')
                                    FROM v_pi WHERE n <= 4));
SELECT '';
SELECT '== Erlang (lambda=2, mu=3, c=3; carga a = 0.666667 erlangs) ==';
SELECT printf('  Erlang B (perda, sem fila) = %.6f', erlang_b) FROM v_erlang;
SELECT printf('  Erlang C (prob. de esperar) = %.6f, Lq = %.6f, Wq = %.6f',
              erlang_c, lq, wq) FROM v_erlang;
SELECT '';
SELECT '== M/M/1/K (capacidade K=5) ==';
SELECT printf('  bloqueio pi_K = %.6f, lambda efetivo = %.6f', bloqueio, lambda_efetivo) FROM v_mm1k;
SELECT printf('  L = %.6f, W = %.6f (quem entra espera menos)', l, w) FROM v_mm1k;
SELECT '';
SELECT '== M/G/1 Pollaczek-Khinchine (lambda=2, E[S]=1/3) ==';
SELECT printf('  atendimento determinístico: Lq = %.6f, Wq = %.6f', lq, wq) FROM v_mg1;
SELECT printf('  atendimento exponencial:    Lq = %.6f, Wq = %.6f (= M/M/1)',
              2.0 * lq, 2.0 * wq) FROM v_mg1;
SELECT '  a variância do atendimento dobra a espera média';
SELECT '';
SELECT '== Simulação de eventos discretos (LCG em SQL, semente 42) ==';
SELECT printf('  %d clientes em T = %.6f; lambda empírico = %.6f',
              clientes, tempo_total, lambda_empirico) FROM v_simulacao;
SELECT printf('  W empírico = %.6f (teoria 1), Wq empírico = %.6f (teoria 0.666667)',
              w_empirico, wq_empirico) FROM v_simulacao;
SELECT printf('  L empírico = %.6f (teoria 2); Little: lambda_emp x W_emp = %.6f',
              l_empirico, lambda_empirico * w_empirico) FROM v_simulacao;
SELECT '';
SELECT '== Quantos atendentes? (lambda=2, mu=3; atendente 10/h, espera 5/cliente-h) ==';
SELECT printf('  c = %d: Erlang C = %.6f, Lq = %.6f, custo/h = %.6f%s',
              c, erlang_c, lq, custo,
              CASE WHEN custo = (SELECT min(custo) FROM v_servidores)
                   THEN '  <- ótimo' ELSE '' END)
FROM v_servidores WHERE c <= 5 ORDER BY c;
