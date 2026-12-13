-- mm1.sql — métricas M/M/1 e tabela pi_n (params do lançador).
SELECT printf('M/M/1: lambda = %.6f, mu = %.6f', lambda, mu) FROM v_mm1;
SELECT printf('  rho = %.6f, p0 = %.6f', rho, p0) FROM v_mm1;
SELECT printf('  L = %.6f, Lq = %.6f', l, lq) FROM v_mm1;
SELECT printf('  W = %.6f, Wq = %.6f', w, wq) FROM v_mm1;
SELECT '  n | pi_n';
SELECT printf('  %d | %.6f', n, pi) FROM v_pi WHERE n <= 10 ORDER BY n;
