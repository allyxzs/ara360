#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png do ARA 360.

O texto é a saída REAL de `./bin/ara360 demo`, capturada na hora;
a folha pautada de formulário é desenhada com PIL (820px, padrão
da família ARA). Requer sqlite3 no PATH.
"""

import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LARGURA, ALTURA = 820, 460
CABECALHO = 38
MARGEM = 64
FONTE = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTE_NEGRITO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"

PAPEL = (242, 232, 213)
PAUTA = (220, 201, 163)
MARGEM_LINHA = (181, 82, 74)
TINTA = (67, 51, 31)
AMBAR = (180, 106, 0)
VERDE = (74, 107, 47)
CINZA = (107, 86, 54)


def capturar_demo():
    resultado = subprocess.run(
        [os.path.join(RAIZ, "bin", "ara360"), "demo"],
        cwd=RAIZ,
        env=os.environ.copy(),
        capture_output=True,
        text=True,
        encoding="utf-8",
    )
    if resultado.returncode != 0:
        sys.stderr.write(resultado.stderr)
        raise SystemExit("Erro ao executar ./bin/ara360 demo")
    return resultado.stdout.rstrip("\n").split("\n")


def desenhar(linhas, fonte, fonte_negrito, altura_linha, visiveis):
    imagem = Image.new("RGB", (LARGURA, ALTURA), PAPEL)
    desenho = ImageDraw.Draw(imagem)
    for y in range(CABECALHO + 8, ALTURA, altura_linha):
        desenho.line([(0, y), (LARGURA, y)], fill=PAUTA)
    desenho.line([(46, 0), (46, ALTURA)], fill=MARGEM_LINHA, width=2)
    desenho.rectangle([0, 0, LARGURA, CABECALHO], fill=(227, 211, 174))
    desenho.text(
        (MARGEM, CABECALHO // 2),
        "FORMULÁRIO DE FILA — ara360 · teoria das filas em SQL",
        font=fonte_negrito,
        fill=TINTA,
        anchor="lm",
    )
    y = CABECALHO + 14
    for linha in linhas[:visiveis]:
        if linha.startswith("$"):
            cor, usada = VERDE, fonte_negrito
        elif linha.startswith("=="):
            cor, usada = AMBAR, fonte_negrito
        elif linha.startswith("ARA 360"):
            cor, usada = MARGEM_LINHA, fonte_negrito
        else:
            cor, usada = TINTA, fonte
        desenho.text((MARGEM, y), linha, font=usada, fill=cor)
        y += altura_linha
    return imagem


def main():
    linhas_demo = capturar_demo()
    todas = ["$ ./bin/ara360 demo"] + linhas_demo

    tamanho = 14
    fonte = ImageFont.truetype(FONTE, tamanho)
    while tamanho > 10 and max(
        fonte.getlength(linha) for linha in todas
    ) > LARGURA - MARGEM - 20:
        tamanho -= 1
        fonte = ImageFont.truetype(FONTE, tamanho)
    fonte_negrito = ImageFont.truetype(FONTE_NEGRITO, tamanho)
    altura_linha = tamanho + 5
    visiveis = (ALTURA - CABECALHO - 20) // altura_linha

    print_png = desenhar(todas, fonte, fonte_negrito, altura_linha, visiveis)
    caminho_print = os.path.join(RAIZ, "assets", "print.png")
    print_png.save(caminho_print)

    quadros = []
    total = len(todas)
    passo = 5
    for fim in range(min(visiveis, 10), total + passo, passo):
        fim = min(fim, total)
        inicio = max(0, fim - visiveis)
        quadros.append(
            desenhar(
                todas[inicio:fim], fonte, fonte_negrito, altura_linha, visiveis
            )
        )
        if fim == total:
            break
    caminho_gif = os.path.join(RAIZ, "assets", "demo.gif")
    duracoes = [160] * len(quadros)
    duracoes[-1] = 2400
    quadros = [
        quadro.quantize(colors=16, method=Image.MEDIANCUT, dither=Image.NONE)
        for quadro in quadros
    ]
    quadros[0].save(
        caminho_gif,
        save_all=True,
        append_images=quadros[1:],
        duration=duracoes,
        loop=0,
        optimize=True,
    )
    print(f"assets/print.png e assets/demo.gif gerados ({len(quadros)} quadros).")


if __name__ == "__main__":
    main()
