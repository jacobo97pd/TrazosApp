"""Logotipo de Trazos: Archivo muy pesada y, por O, el cerco del icono.

  python tool/logo/logotipo.py SALIDA [--ancho 62] [--trazo 0.125] [--nodo 0.82]

Escribe trazos-wordmark.svg/.png (sobre negro) y trazos-wordmark-tinta.svg/.png
(sobre claro). Los SVG llevan solo curvas: no dependen de la fuente.
"""
import argparse
import os

from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from PIL import Image, ImageDraw

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
HUESO, TINTA, ROJO = '#F4F0E8', '#0A0A0B', '#F0281E'
# Nodos del icono de la app, de 0 a 1 en su caja: el mismo cerco en los dos sitios.
CERCO = [(0.538, 0.0), (0.10, 0.184), (0.0, 0.551), (0.581, 1.0), (0.952, 0.792), (1.0, 0.333)]


def componer(ancho, trazo, nodo):
    f = instantiateVariableFont(TTFont(os.path.join(RAIZ, 'assets/fonts/Archivo-VF.ttf')),
                                {'wght': 900, 'wdth': ancho})
    gs, cmap, hmtx = f.getGlyphSet(), f.getBestCmap(), f['hmtx']
    H = f['OS/2'].sCapHeight
    aire = H * 0.055
    x, letras, cerco = 0, [], None
    # Ajuste óptico entre parejas: la T y la A dejan hueco de más.
    kern = {'TR': 0, 'RA': -0.02, 'AZ': -0.015, 'ZO': -0.03, 'OS': -0.03}
    from fontTools.pens.boundsPen import BoundsPen
    for i, ch in enumerate('TRAZOS'):
        if i:
            x += aire + H * kern['TRAZO'[i - 1] + ch]
        if ch == 'O':
            g = H * trazo
            r = g * nodo
            w = H * 0.94
            # Los nodos llegan justo a la altura de las mayúsculas.
            cerco = ([(x + r + a * (w - 2 * r), r + b * (H - 2 * r)) for a, b in CERCO], g, r)
            x += w
            continue
        gl = gs[cmap[ord(ch)]]
        b = BoundsPen(gs)
        gl.draw(b)
        letras.append((gl, x - b.bounds[0]))
        x += b.bounds[2] - b.bounds[0]
    return gs, letras, cerco, x, H


def svg(datos, color, ruta):
    gs, letras, (pts, g, r), W, H = datos
    p = SVGPathPen(gs, lambda v: f'{v:.1f}'.rstrip('0').rstrip('.'))
    for gl, dx in letras:
        gl.draw(TransformPen(p, (1, 0, 0, -1, dx, H)))
    m = H * 0.03
    linea = ' '.join(f'{a:.1f},{b:.1f}' for a, b in pts)
    nodos = ''.join(f'<circle cx="{a:.1f}" cy="{b:.1f}" r="{r:.1f}"/>' for a, b in pts)
    open(ruta, 'w', encoding='utf8', newline='\n').write(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{-m:.0f} {-m:.0f} {W + 2 * m:.0f} {H + 2 * m:.0f}" role="img" aria-label="Trazos">'
        f'<path fill="{color}" d="{p.getCommands()}"/>'
        f'<polygon points="{linea}" fill="none" stroke="{ROJO}" stroke-width="{g:.1f}" stroke-linejoin="round"/>'
        f'<g fill="{ROJO}">{nodos}</g></svg>\n')


def png(datos, color, ruta, ancho_px=1600, s=4):
    gs, letras, (pts, g, r), W, H = datos
    m = H * 0.03
    k = ancho_px * s / (W + 2 * m)
    tam = (ancho_px * s, round((H + 2 * m) * k))
    masc = Image.new('L', tam, 0)
    d = ImageDraw.Draw(masc)
    llenos, huecos = [], []
    for gl, dx in letras:
        rec = DecomposingRecordingPen(gs)
        gl.draw(rec)
        cont, act = [], []
        for op, a in rec.value:
            if op == 'moveTo':
                act = [a[0]]
            elif op == 'lineTo':
                act.append(a[0])
            elif op == 'qCurveTo':
                q = list(a)
                ini = act[-1]
                for i in range(len(q) - 1):
                    c = q[i]
                    fin = q[i + 1] if i == len(q) - 2 else ((c[0] + q[i + 1][0]) / 2, (c[1] + q[i + 1][1]) / 2)
                    for t in range(1, 25):
                        t /= 24
                        act.append(tuple((1 - t) ** 2 * ini[n] + 2 * t * (1 - t) * c[n] + t * t * fin[n] for n in (0, 1)))
                    ini = fin
            elif op == 'closePath':
                cont.append(act)
        for c in cont:
            area = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(c, c[1:] + c[:1]))
            (llenos if area < 0 else huecos).append([((x + dx + m) * k, (H - y + m) * k) for x, y in c])
    for c in llenos:
        d.polygon(c, fill=255)
    for c in huecos:
        d.polygon(c, fill=0)
    rojo = Image.new('L', tam, 0)
    d = ImageDraw.Draw(rojo)
    q = [((a + m) * k, (b + m) * k) for a, b in pts]
    d.line(q + q[:2], fill=255, width=round(g * k), joint='curve')
    for a, b in q:
        d.ellipse((a - r * k, b - r * k, a + r * k, b + r * k), fill=255)
    fin = (ancho_px, round(tam[1] / s))
    capas = []
    for mk, col in ((masc, color), (rojo, ROJO)):
        c = Image.new('RGBA', fin, col)
        c.putalpha(mk.resize(fin, Image.LANCZOS))
        capas.append(c)
    Image.alpha_composite(*capas).save(ruta, optimize=True)


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('salida')
    ap.add_argument('--ancho', type=float, default=62)
    ap.add_argument('--trazo', type=float, default=0.125)
    ap.add_argument('--nodo', type=float, default=0.82)
    a = ap.parse_args()
    os.makedirs(a.salida, exist_ok=True)
    datos = componer(a.ancho, a.trazo, a.nodo)
    for n, col in (('trazos-wordmark', HUESO), ('trazos-wordmark-tinta', TINTA)):
        svg(datos, col, os.path.join(a.salida, n + '.svg'))
        png(datos, col, os.path.join(a.salida, n + '.png'))
