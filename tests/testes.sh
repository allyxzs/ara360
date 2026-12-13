#!/bin/sh
# testes.sh — harness do ARA 360 (sh + SQL, sem framework).
# Roda tests/verificacoes.sql e confere demo/grafico/versão.
# Sai com 0 se tudo passar, 1 se algo falhar.
set -u
DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$DIR"
SQLITE=$(command -v sqlite3 || echo /usr/bin/sqlite3)

SAIDA=$({
    echo "CREATE TEMP TABLE params(lambda REAL, mu REAL, c INT, k INT,"
    echo "  es2 REAL, ca REAL, ce REAL, n_sim INT, semente INT);"
    echo "INSERT INTO params VALUES(2, 3, 3, 5, 1.0/9, 10, 5, 20000, 42);"
    cat src/filas.sql
    cat tests/verificacoes.sql
} | "$SQLITE" -batch -noheader -list :memory:)

TOTAL=$(printf '%s\n' "$SAIDA" | grep -c '|')
FALHAS=$(printf '%s\n' "$SAIDA" | grep -c '|0$' || true)
printf '%s\n' "$SAIDA" | grep '|0$' | sed 's/|0$//' | while read -r nome; do
    echo "FALHOU: $nome"
done

# verificações de casca: versão, demo e grafico determinísticos
extra() {
    TOTAL=$((TOTAL + 1))
    if ! eval "$2"; then
        echo "FALHOU: $1"
        FALHAS=$((FALHAS + 1))
    fi
}
extra "versão" '[ "$(./bin/ara360 --version)" = "ARA 360 1.0.0" ]'
extra "demo determinístico" \
    '[ "$(./bin/ara360 demo)" = "$(./bin/ara360 demo)" ]'
extra "demo menciona Erlang C" \
    './bin/ara360 demo | grep -q "Erlang C"'
extra "grafico é o gerador SQL" \
    '[ "$(./bin/ara360 grafico)" = "$(cat assets/grafico.svg)" ]'
extra "grafico começa com svg" \
    './bin/ara360 grafico | head -1 | grep -q "^<svg"'
extra "mm1 comando" './bin/ara360 mm1 2 3 | grep -q "L = 2.000000"'
extra "erlang comando" './bin/ara360 erlang 2 1 3 | grep -q "0.444444"'
extra "instável recusado" '! ./bin/ara360 mm1 3 2 >/dev/null 2>&1'

echo "$((TOTAL - FALHAS))/$TOTAL testes passaram"
[ "$FALHAS" -eq 0 ]
