<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 360" width="180">
</p>

<h1 align="center">ARA 360 — Teoria das Filas em SQL</h1>

<p align="center"><em>"Esperar, com fórmula."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Folha de formulário com o demo do ARA 360" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 360" width="820">
</p>

Agente de **teoria das filas** da família ARA, de **allyxzs**,
escrito em **SQL** (SQLite): o núcleo matemático inteiro são
consultas — CTEs recursivas para as somas de Erlang, para a
distribuição estacionária e até para a simulação de eventos
discretos. O lançador é um `sh` fino que valida os números e
monta a tabela de parâmetros; o servidor web é um Python mínimo
(só stdlib) que executa as consultas e repassa o resultado.

Quem já esperou numa fila sabe a intuição errada: dobrar a
utilização não dobra a espera — ela explode quando `rho` se
aproxima de 1. É essa curva, e o dimensionamento de atendentes
que ela impõe, que o agente calcula.

## O que ele calcula

- **M/M/1**: `rho`, `p0`, `L`, `Lq`, `W`, `Wq` e a tabela
  `pi_n = (1-rho) rho^n`. Âncora: `lambda=2, mu=3` dá
  `L = 2`, `W = 1`.
- **M/M/c — Erlang B e C**: probabilidade de perda (sem fila) e
  de esperar, com a soma `a^k/k!` acumulada por CTE recursiva.
  Âncora conferida à mão: `a = 2` erlangs, `c = 3` dá
  `B = 0,210526` e `C = 4/9 = 0,444444`.
- **M/M/1/K**: capacidade finita, probabilidade de bloqueio
  `pi_K`, taxa efetiva de entrada e o caso `rho = 1`
  (distribuição uniforme).
- **M/G/1 — Pollaczek–Khinchine**: a espera depende de
  `E[S²]`; atendimento determinístico espera **metade** do
  exponencial com a mesma média.
- **Simulação de eventos discretos em SQL**: um gerador
  pseudoaleatório (LCG) dentro de uma CTE recursiva gera
  chegadas e atendimentos exponenciais de 20 mil clientes
  (semente fixa, reprodutível) e confere a **lei de Little**
  contra a teoria: `W` empírico `0,994767` contra `1`,
  `L` empírico `1,997938` contra `2`.
- **Quantos atendentes?** Varredura de `c` em SQL com a
  recorrência de Erlang B, balanceando custo de atendentes
  contra custo de espera; com `lambda=8, mu=3`, atendente a
  10/h e espera a 5/cliente-h, o ótimo é `c = 4`.

Precisão: doubles do SQLite, tolerância de `1e-6` nas fórmulas
fechadas e tolerância estatística documentada na simulação
(semente fixa, então o resultado é sempre o mesmo).

<p align="center">
  <img src="assets/grafico.svg" alt="Curva de espera explodindo com rho e barras de pi_n" width="760">
</p>

## Demonstração

```
$ ./bin/ara360 demo
ARA 360 — Teoria das Filas em SQL
"Esperar, com fórmula."

== M/M/1 (lambda=2, mu=3) ==
  rho = 0.666667 (utilização), p0 = 0.333333 (ocioso)
  L = 2.000000 clientes no sistema, Lq = 1.333333 na fila
  W = 1.000000 no sistema, Wq = 0.666667 esperando (Little: L = lambda W)
  pi_0..pi_4 = 0.333333, 0.222222, 0.148148, 0.098765, 0.065844

== Erlang (lambda=2, mu=3, c=3; carga a = 0.666667 erlangs) ==
  Erlang B (perda, sem fila) = 0.025478
  Erlang C (prob. de esperar) = 0.032520, Lq = 0.009292, Wq = 0.004646

== M/M/1/K (capacidade K=5) ==
  bloqueio pi_K = 0.048120, lambda efetivo = 1.903759
  L = 1.422556, W = 0.747235 (quem entra espera menos)

== M/G/1 Pollaczek-Khinchine (lambda=2, E[S]=1/3) ==
  atendimento determinístico: Lq = 0.666667, Wq = 0.333333
  atendimento exponencial:    Lq = 1.333333, Wq = 0.666667 (= M/M/1)
  a variância do atendimento dobra a espera média

== Simulação de eventos discretos (LCG em SQL, semente 42) ==
  20000 clientes em T = 9957.937132; lambda empírico = 2.008448
  W empírico = 0.994767 (teoria 1), Wq empírico = 0.660794 (teoria 0.666667)
  L empírico = 1.997938 (teoria 2); Little: lambda_emp x W_emp = 1.997938

== Quantos atendentes? (lambda=2, mu=3; atendente 10/h, espera 5/cliente-h) ==
  c = 1: Erlang C = 0.666667, Lq = 1.333333, custo/h = 16.666667  <- ótimo
  c = 2: Erlang C = 0.166667, Lq = 0.083333, custo/h = 20.416667
  c = 3: Erlang C = 0.032520, Lq = 0.009292, custo/h = 30.046458
  c = 4: Erlang C = 0.005070, Lq = 0.001014, custo/h = 40.005070
  c = 5: Erlang C = 0.000650, Lq = 0.000100, custo/h = 50.000500
```

## Comandos

```
./bin/ara360 --version          # ARA 360 1.0.0
./bin/ara360 demo               # demonstração completa
./bin/ara360 mm1 2 3            # M/M/1 e tabela pi_n
./bin/ara360 erlang 2 1 3       # Erlang B/C (lambda mu c)
./bin/ara360 capacidade 2 3 5   # M/M/1/K
./bin/ara360 mg1 2 3            # Pollaczek-Khinchine
./bin/ara360 simula 2 3 20000   # eventos discretos (LCG em SQL)
./bin/ara360 servidores 8 3     # custo x nº de atendentes
./bin/ara360 grafico            # emite o grafico.svg (consulta SQL)
./bin/ara360 serve              # web local em http://127.0.0.1:3600/
```

## Interface web

`./bin/ara360 serve [--port 3600]` sobe o servidor mínimo
ouvindo **só em 127.0.0.1**: uma folha de formulário pautada
com campos para `lambda`, `mu` e `c` — o botão CALCULAR busca
as métricas na API e as imprime em tabela monoespaçada.

- `/` — o formulário, com o gráfico;
- `/api/fila?lambda=2&mu=3&c=3` — JSON com M/M/1 e Erlang
  (gerado pela consulta `src/api.sql`);
- `/api/grafico.svg` — o gráfico acima, emitido por
  `src/svg.sql`.

Parâmetros inválidos (inclusive fila instável) respondem
**400**, rotas desconhecidas **404** e métodos diferentes de
GET **405**.

## Como rodar

Requer o **sqlite3** (com funções matemáticas, padrão nas
distribuições atuais) e o **python3** só para a interface web:

```
sudo apt-get install -y sqlite3
./bin/ara360 demo
make test      # roda os testes (sh + SQL)
make grafico   # regenera assets/grafico.svg pela consulta
```

## Estrutura

```
bin/ara360              lançador fino (valida e chama o sqlite3)
src/filas.sql           núcleo: views M/M/1, Erlang, M/M/1/K,
                        M/G/1, varredura e simulação (CTEs)
src/demo.sql            demonstração determinística
src/mm1.sql             comando mm1 (+ tabela pi_n)
src/erlang.sql          comando erlang
src/capacidade.sql      comando capacidade (M/M/1/K)
src/mg1.sql             comando mg1 (Pollaczek-Khinchine)
src/simulacao.sql       comando simula
src/servidores.sql      comando servidores
src/svg.sql             grafico.svg emitido por consulta
src/api.sql             JSON da API
src/servidor.py         servidor web mínimo (stdlib)
src/pagina.html         folha de formulário da interface
tests/testes.sh         harness de testes
tests/verificacoes.sql  verificações numéricas em SQL
tools/make_gifs.py      gera assets/demo.gif e assets/print.png
assets/                 logo.svg, grafico.svg, demo.gif, print.png
```

## Licença

MIT — veja [LICENSE](LICENSE). Projeto de **allyxzs**, família ARA.
