-- svg.sql — grafico.svg emitido por consulta SQL (determinístico).
-- Esquerda: W*mu = 1/(1-rho) explodindo quando rho -> 1.
-- Direita: pi_n do M/M/1 com rho = 2/3 (lambda=2, mu=3).
-- Identidade: folha de formulário pautada, tinta marrom e âmbar.

WITH RECURSIVE curva(i, x, y) AS (
    SELECT 0, 70.0, 360.0 - (1.0 / 20.0) * 270.0
    UNION ALL
    SELECT i + 1,
           70.0 + (i + 1) * 3.1,
           360.0 - (1.0 / (1.0 - (i + 1) / 100.0) / 20.0) * 270.0
    FROM curva WHERE i < 95
),
barras(n, pi) AS (
    SELECT 0, 1.0 / 3.0
    UNION ALL
    SELECT n + 1, pi * 2.0 / 3.0 FROM barras WHERE n < 10
),
pautas(y) AS (
    SELECT 60 UNION ALL SELECT y + 30 FROM pautas WHERE y < 390
)
SELECT '<svg xmlns="http://www.w3.org/2000/svg" width="760" height="420" viewBox="0 0 760 420">'
UNION ALL SELECT '  <rect width="760" height="420" fill="#f2e8d5"/>'
UNION ALL SELECT group_concat(
    printf('  <line x1="0" y1="%d" x2="760" y2="%d" stroke="#dcc9a3" stroke-width="1"/>', y, y),
    char(10)) FROM pautas
UNION ALL SELECT '  <line x1="46" y1="0" x2="46" y2="420" stroke="#b5524a" stroke-width="1.5"/>'
UNION ALL SELECT '  <text x="400" y="38" fill="#43331f" font-family="monospace" font-size="20" font-weight="bold" text-anchor="middle">Esperar, com fórmula</text>'
UNION ALL SELECT '  <text x="232" y="66" fill="#6b5636" font-family="monospace" font-size="14" text-anchor="middle">W·mu = 1/(1-rho): a espera explode</text>'
UNION ALL SELECT '  <line x1="70" y1="360" x2="390" y2="360" stroke="#43331f" stroke-width="2"/>'
UNION ALL SELECT '  <line x1="70" y1="360" x2="70" y2="84" stroke="#43331f" stroke-width="2"/>'
UNION ALL SELECT '  <line x1="380" y1="360" x2="380" y2="84" stroke="#b5524a" stroke-width="1.5" stroke-dasharray="6 5"/>'
UNION ALL SELECT '  <text x="380" y="380" fill="#b5524a" font-family="monospace" font-size="13" text-anchor="middle">rho=1</text>'
UNION ALL SELECT '  <text x="70" y="380" fill="#6b5636" font-family="monospace" font-size="13" text-anchor="middle">0</text>'
UNION ALL SELECT printf('  <polyline points="%s" fill="none" stroke="#b46a00" stroke-width="3"/>',
    (SELECT group_concat(printf('%.2f,%.2f', x, y), ' ')
     FROM (SELECT x, y FROM curva ORDER BY i)))
UNION ALL SELECT '  <circle cx="276.67" cy="319.50" r="6" fill="#b5524a"/>'
UNION ALL SELECT '  <text x="288" y="312" fill="#43331f" font-family="monospace" font-size="13">rho=2/3: W·mu=3</text>'
UNION ALL SELECT '  <text x="585" y="66" fill="#6b5636" font-family="monospace" font-size="14" text-anchor="middle">pi_n, M/M/1 rho=2/3</text>'
UNION ALL SELECT '  <line x1="460" y1="360" x2="725" y2="360" stroke="#43331f" stroke-width="2"/>'
UNION ALL SELECT group_concat(
    printf('  <rect x="%.2f" y="%.2f" width="18" height="%.2f" fill="#4a6b2f"/>',
           466.0 + n * 24, 360.0 - pi * 720.0, pi * 720.0), char(10))
    FROM (SELECT n, pi FROM barras ORDER BY n)
UNION ALL SELECT group_concat(
    printf('  <text x="%.2f" y="378" fill="#6b5636" font-family="monospace" font-size="12" text-anchor="middle">%d</text>',
           475.0 + n * 24, n), char(10))
    FROM (SELECT n FROM barras ORDER BY n)
UNION ALL SELECT '  <text x="400" y="408" fill="#6b5636" font-family="monospace" font-size="13" text-anchor="middle">ARA 360 — Teoria das Filas em SQL</text>'
UNION ALL SELECT '</svg>';
