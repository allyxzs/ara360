-- erlang.sql — Erlang B/C e métricas M/M/c (params do lançador).
SELECT printf('M/M/c: lambda = %.6f, mu = %.6f, c = %d, a = %.6f erlangs, rho = %.6f',
              lambda, mu, c, a, rho) FROM v_erlang;
SELECT printf('  Erlang B (perda) = %.6f', erlang_b) FROM v_erlang;
SELECT printf('  Erlang C (esperar) = %.6f', erlang_c) FROM v_erlang;
SELECT printf('  L = %.6f, Lq = %.6f', l, lq) FROM v_erlang;
SELECT printf('  W = %.6f, Wq = %.6f', w, wq) FROM v_erlang;
