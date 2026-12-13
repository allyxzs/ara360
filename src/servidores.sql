-- servidores.sql — varredura de c e custo total por hora.
SELECT printf('Atendentes: lambda = %.6f, mu = %.6f; custo atendente = %.6f/h, espera = %.6f/cliente-h',
              (SELECT lambda FROM params), (SELECT mu FROM params),
              (SELECT ca FROM params), (SELECT ce FROM params));
SELECT '  c | Erlang C | Lq       | custo/h';
SELECT printf('  %d | %.6f | %.6f | %.6f%s', c, erlang_c, lq, custo,
              CASE WHEN custo = (SELECT min(custo) FROM v_servidores)
                   THEN '  <- ótimo' ELSE '' END)
FROM v_servidores ORDER BY c;
