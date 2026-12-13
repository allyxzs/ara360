# Changelog

## 1.0.0 — 2026-12-13

- Lançamento inicial do ARA 360, agente de teoria das filas em
  SQL (SQLite, núcleo em consultas com CTEs recursivas).
- M/M/1 com distribuição estacionária pi_n tabelada, M/M/c com
  Erlang B e C, M/M/1/K com probabilidade de bloqueio e
  M/G/1 pela fórmula de Pollaczek-Khinchine.
- Simulação de eventos discretos determinística com gerador
  pseudoaleatório (LCG) implementado em SQL, conferindo a lei
  de Little contra a teoria.
- Otimização do número de atendentes por varredura em SQL
  (custo de atendentes contra custo de espera).
- CLI, demo determinístico, interface web local em folha de
  formulário pautada e API JSON; grafico.svg emitido por
  consulta SQL.
