-- capacidade.sql — M/M/1/K (params do lançador).
SELECT printf('M/M/1/K: lambda = %.6f, mu = %.6f, K = %d, rho = %.6f',
              lambda, mu, k, rho) FROM v_mm1k;
SELECT printf('  p0 = %.6f, bloqueio pi_K = %.6f', p0, bloqueio) FROM v_mm1k;
SELECT printf('  lambda efetivo = %.6f, L = %.6f, W = %.6f',
              lambda_efetivo, l, w) FROM v_mm1k;
