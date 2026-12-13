-- api.sql — JSON das métricas (o servidor só repassa a saída).
SELECT json_object(
    'lambda', lambda, 'mu', mu, 'c', c,
    'mm1', json_object('rho', (SELECT rho FROM v_mm1),
                       'p0', (SELECT p0 FROM v_mm1),
                       'l', (SELECT l FROM v_mm1),
                       'lq', (SELECT lq FROM v_mm1),
                       'w', (SELECT w FROM v_mm1),
                       'wq', (SELECT wq FROM v_mm1)),
    'erlang', json_object('a', (SELECT a FROM v_erlang),
                          'rho', (SELECT rho FROM v_erlang),
                          'erlang_b', (SELECT erlang_b FROM v_erlang),
                          'erlang_c', (SELECT erlang_c FROM v_erlang),
                          'lq', (SELECT lq FROM v_erlang),
                          'wq', (SELECT wq FROM v_erlang),
                          'w', (SELECT w FROM v_erlang),
                          'l', (SELECT l FROM v_erlang))
) FROM params;
