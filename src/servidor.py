#!/usr/bin/env python3
"""Servidor mínimo do ARA 360: executa as consultas SQL e devolve
HTML/JSON. Só 127.0.0.1, só stdlib; o núcleo é src/filas.sql."""
import json, os, subprocess, sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def consulta(arquivo, lam=2.0, mu=3.0, c=3):
    sql = ("CREATE TEMP TABLE params(lambda REAL,mu REAL,c INT,k INT,"
           "es2 REAL,ca REAL,ce REAL,n_sim INT,semente INT);"
           f"INSERT INTO params VALUES({lam!r},{mu!r},{c},5,"
           f"1.0/({mu!r}*{mu!r}),10,5,20000,42);")
    for nome in ("filas.sql", arquivo):
        with open(os.path.join(RAIZ, "src", nome), encoding="utf-8") as f:
            sql += f.read()
    r = subprocess.run(["sqlite3", "-batch", "-noheader", "-list", ":memory:"],
                       input=sql, capture_output=True, text=True,
                       encoding="utf-8", timeout=30)
    if r.returncode:
        raise RuntimeError(r.stderr.strip())
    return r.stdout


PAGINA = open(os.path.join(RAIZ, "src", "pagina.html"),
              encoding="utf-8").read()


class M(BaseHTTPRequestHandler):
    def resp(self, cod, tipo, corpo):
        d = corpo.encode()
        self.send_response(cod)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", len(d))
        self.end_headers()
        self.wfile.write(d)

    def erro(self, cod, msg):
        self.resp(cod, "application/json; charset=utf-8",
                  json.dumps({"erro": msg}, ensure_ascii=False) + "\n")

    def do_GET(self):
        u = urlparse(self.path)
        if u.path == "/":
            self.resp(200, "text/html; charset=utf-8", PAGINA)
        elif u.path == "/api/grafico.svg":
            self.resp(200, "image/svg+xml; charset=utf-8", consulta("svg.sql"))
        elif u.path == "/api/fila":
            q = parse_qs(u.query)
            try:
                lam, mu, c = float(q["lambda"][0]), float(q["mu"][0]), int(q["c"][0])
            except (KeyError, ValueError, IndexError):
                return self.erro(400, "parâmetros: lambda, mu, c numéricos")
            if lam <= 0 or mu <= 0 or c < 1 or lam >= mu or c <= lam / mu:
                return self.erro(400, "exige lambda<mu, c>lambda/mu, positivos")
            self.resp(200, "application/json; charset=utf-8",
                      consulta("api.sql", lam, mu, c))
        else:
            self.erro(404, f"rota não encontrada: {u.path}")

    def _m(self):
        self.erro(405, "método não permitido")

    do_POST = do_PUT = do_DELETE = do_PATCH = _m
    log_message = lambda *a: None


if __name__ == "__main__":
    porta = int(sys.argv[1]) if len(sys.argv) > 1 else 3600
    print(f"ARA 360 ouvindo em http://127.0.0.1:{porta}/ (Ctrl+C para parar)",
          flush=True)
    HTTPServer(("127.0.0.1", porta), M).serve_forever()
