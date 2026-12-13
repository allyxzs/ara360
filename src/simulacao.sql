-- simulacao.sql — eventos discretos M/M/1 (LCG, semente fixa).
SELECT printf('Simulação M/M/1: lambda = %.6f, mu = %.6f, %d clientes, semente %d',
              (SELECT lambda FROM params), (SELECT mu FROM params),
              clientes, (SELECT semente FROM params)) FROM v_simulacao;
SELECT printf('  T = %.6f, lambda empírico = %.6f', tempo_total, lambda_empirico)
FROM v_simulacao;
SELECT printf('  W empírico = %.6f, Wq empírico = %.6f', w_empirico, wq_empirico)
FROM v_simulacao;
SELECT printf('  L empírico = %.6f; Little: lambda_emp x W_emp = %.6f',
              l_empirico, lambda_empirico * w_empirico) FROM v_simulacao;
SELECT printf('  teoria: L = %.6f, W = %.6f', l, w) FROM v_mm1;
