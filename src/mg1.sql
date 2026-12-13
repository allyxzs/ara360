-- mg1.sql — M/G/1 Pollaczek-Khinchine: determinístico x exponencial.
-- params.es2 deve ser E[S]^2 = 1/mu^2 (determinístico); o
-- exponencial tem E[S^2] = 2/mu^2, logo Lq e Wq dobram.
SELECT printf('M/G/1: lambda = %.6f, E[S] = %.6f, rho = %.6f', lambda, 1.0 / mu, rho)
FROM v_mg1;
SELECT printf('  determinístico: Lq = %.6f, Wq = %.6f, W = %.6f, L = %.6f',
              lq, wq, w, l) FROM v_mg1;
SELECT printf('  exponencial:    Lq = %.6f, Wq = %.6f, W = %.6f, L = %.6f',
              2.0 * lq, 2.0 * wq, 2.0 * wq + 1.0 / mu,
              lambda * (2.0 * wq + 1.0 / mu)) FROM v_mg1;
