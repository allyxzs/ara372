#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png (820x460) a partir da
saída REAL de `./bin/ara372 demo`, desenhada como página de álbum
de selos: papel creme, moldura picotada, carimbo postal circular.
Só PIL + fontes DejaVu do sistema.
"""
import math
import os
import subprocess

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LARGURA, ALTURA = 820, 460
PAGINA = (233, 223, 201)      # fundo da mesa / capa do álbum
PAPEL = (243, 234, 216)       # folha do álbum
SELO = (253, 248, 236)        # papel do selo
PICOTE = (201, 184, 150)
TINTA = (51, 48, 42)
VERMELHO = (140, 47, 57)      # tinta do selo raro / carimbo
AZUL = (39, 65, 86)
CINZA = (107, 98, 80)

FONTE_MONO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTE_SERIF = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"
FONTE_SERIF_IT = "/usr/share/fonts/truetype/dejavu/DejaVuSerif-Italic.ttf"


def folha():
    """Página do álbum com a moldura picotada de um selo grande."""
    img = Image.new("RGB", (LARGURA, ALTURA), PAGINA)
    d = ImageDraw.Draw(img)
    d.rectangle([18, 18, LARGURA - 19, ALTURA - 19], fill=PAPEL,
                outline=PICOTE, width=1)
    # furos do picote ao redor da folha
    for x in range(30, LARGURA - 20, 16):
        d.ellipse([x - 4, 14, x + 4, 22], fill=PAGINA)
        d.ellipse([x - 4, ALTURA - 23, x + 4, ALTURA - 15], fill=PAGINA)
    for y in range(30, ALTURA - 20, 16):
        d.ellipse([14, y - 4, 22, y + 4], fill=PAGINA)
        d.ellipse([LARGURA - 23, y - 4, LARGURA - 15, y + 4],
                  fill=PAGINA)
    # filete interno, como o quadro impresso da página do álbum
    d.rectangle([34, 34, LARGURA - 35, ALTURA - 35], outline=PICOTE,
                width=1)
    return img


def cabecalho(d):
    fonte = ImageFont.truetype(FONTE_SERIF, 20)
    d.text((52, 44), "ÁLBUM DE SELOS — grupos", font=fonte, fill=AZUL)
    fonte2 = ImageFont.truetype(FONTE_MONO, 12)
    d.text((52, 70), "$ ./bin/ara372 demo", font=fonte2, fill=CINZA)
    fonte3 = ImageFont.truetype(FONTE_SERIF_IT, 13)
    texto = "cat. 372.01–372.11"
    caixa = d.textbbox((0, 0), texto, font=fonte3)
    d.text((LARGURA - 52 - (caixa[2] - caixa[0]), 48), texto,
           font=fonte3, fill=CINZA)


def carimbo_postal():
    """Carimbo postal circular, inclinado, com transparência."""
    img = Image.new("RGBA", (190, 190), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cor = VERMELHO + (215,)
    d.ellipse([8, 8, 182, 182], outline=cor, width=4)
    d.ellipse([24, 24, 166, 166], outline=cor, width=2)
    fonte = ImageFont.truetype(FONTE_MONO, 30)
    for texto, y in (("ARA", 52), ("372", 88)):
        caixa = d.textbbox((0, 0), texto, font=fonte)
        d.text(((190 - (caixa[2] - caixa[0])) / 2 - caixa[0], y),
               texto, font=fonte, fill=cor)
    fonte2 = ImageFont.truetype(FONTE_MONO, 13)
    texto = "COLECIONADO"
    caixa = d.textbbox((0, 0), texto, font=fonte2)
    d.text(((190 - (caixa[2] - caixa[0])) / 2 - caixa[0], 128),
           texto, font=fonte2, fill=cor)
    # ondinhas do carimbo ao lado do círculo
    for i in range(3):
        y0 = 62 + i * 26
        pontos = [(196 + j * 4, y0 + 6 * math.sin(j / 3.0))
                  for j in range(16)]
        d.line(pontos, fill=cor, width=3)
    return img.rotate(10, expand=True, resample=Image.BICUBIC)


CARIMBO = carimbo_postal()


def desenha_linhas(img, linhas, y0=96, passo=15, tamanho=13):
    d = ImageDraw.Draw(img)
    fonte = ImageFont.truetype(FONTE_MONO, tamanho)
    for i, linha in enumerate(linhas):
        cor = VERMELHO if linha.startswith("[") else TINTA
        d.text((52, y0 + i * passo), linha, font=fonte, fill=cor)


def main():
    demo = subprocess.run([os.path.join(RAIZ, "bin", "ara372"), "demo"],
                          capture_output=True, text=True,
                          encoding="utf-8", check=True).stdout
    linhas = demo.rstrip("\n").split("\n")

    # print.png: a demo inteira na página do álbum, com carimbo
    img = folha()
    cabecalho(ImageDraw.Draw(img))
    desenha_linhas(img, linhas, y0=86, passo=10.6, tamanho=11)
    img.paste(CARIMBO, (LARGURA - 300, ALTURA - 210), CARIMBO)
    img.save(os.path.join(RAIZ, "assets", "print.png"))

    # demo.gif: as linhas vão sendo coladas na página (janela
    # rolante de 21 linhas) e o carimbo entra no fim; ~15 s.
    visiveis = 21
    quadros = []
    duracoes = []
    for fim in range(1, len(linhas) + 1):
        img = folha()
        cabecalho(ImageDraw.Draw(img))
        janela = linhas[max(0, fim - visiveis):fim]
        desenha_linhas(img, janela, y0=98, passo=15, tamanho=13)
        quadros.append(img)
        duracoes.append(420)
    # quadro final com carimbo, segurado por mais tempo
    img = folha()
    cabecalho(ImageDraw.Draw(img))
    desenha_linhas(img, linhas[-visiveis:], y0=98, passo=15, tamanho=13)
    img.paste(CARIMBO, (LARGURA - 300, ALTURA - 210), CARIMBO)
    quadros.append(img)
    duracoes.append(1600)
    quadros[0].save(os.path.join(RAIZ, "assets", "demo.gif"),
                    save_all=True, append_images=quadros[1:],
                    duration=duracoes, loop=0)
    print("demo.gif: %d quadros, %.1f s" %
          (len(quadros), sum(duracoes) / 1000.0))
    print("print.png: %dx%d" % (LARGURA, ALTURA))


if __name__ == "__main__":
    main()
