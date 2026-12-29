"""Renders de Trazos.

  blender -b --factory-startup -P tool/render/escenas.py -- SALIDA [escena ...]

Escenas: manzana, solar, abierta, club, podio, estrella, estrella_vacia, medallas
"""
import math
import os
import random
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from comun import *  # noqa: E402,F403

HEX = [(-1.95, -0.75), (-0.55, -1.95), (1.35, -1.85), (2.05, -0.2), (1.25, 1.85), (-1.15, 1.9)]


def cerco(k=1.0, z=0.13, cx=0, cy=0):
    return [(cx + x * k, cy + y * k, z) for x, y in HEX]


def base(k=1.0, cx=0, cy=0):
    losa([(cx + x * k * 1.2, cy + y * k * 1.2) for x, y in HEX])


def escena_manzana():
    base()
    manzana(0, 0, 2.3, random.Random(7))
    tubo(cerco(), 0.075, m_tubo())
    luces()
    camara((0, 0, 0.32), 5.4)
    return 1000, 800


def escena_solar():
    # La manzana sin conquistar: mismo encuadre que `manzana`, para que la app
    # pueda descubrir el trazo rojo encima a medida que se avanza.
    base()
    manzana(0, 0, 2.3, random.Random(7))
    m = material('hueco', HUESO, rug=0.6)
    p = cerco()
    for a, b in zip(p, p[1:] + p[:1]):
        n = max(2, round(math.dist(a, b) / 0.21))
        for i in range(n):
            t = i / n
            esfera(tuple(u + (v - u) * t for u, v in zip(a, b)), 0.1 if i == 0 else 0.042, m)
    luces()
    camara((0, 0, 0.32), 5.4)
    return 1000, 800


def escena_abierta():
    base()
    manzana(0, 0, 2.3, random.Random(7))
    p = cerco()
    # El trazo se queda a medias: el tramo que falta va punteado en hueso.
    ruta = p[3:] + p[:1]
    ruta.append(tuple(a + (b - a) * 0.45 for a, b in zip(p[0], p[1])))
    tubo(ruta, 0.075, m_tubo(), cerrado=False)
    falta = [ruta[-1], p[1], p[2], p[3]]
    m = material('hueco', HUESO, rug=0.6)
    for a, b in zip(falta, falta[1:]):
        L = math.dist(a, b)
        n = int(L / 0.2)
        for i in range(1, n):
            t = i / n
            esfera(tuple(u + (v - u) * t for u, v in zip(a, b)), 0.045, m)
    luces()
    camara((0, 0, 0.32), 5.4)
    return 1000, 800


def escena_club():
    # Tres manzanas de distinta altura unidas por un mismo trazo.
    r = random.Random(3)
    pts = [(-3.3, -0.6), (-1.5, -2.6), (1.6, -2.55), (3.35, -0.7), (2.6, 1.7), (0.1, 2.9), (-2.5, 1.9)]
    losa([(x * 1.1, y * 1.1) for x, y in pts])
    manzana(-1.45, -0.75, 1.75, r, (0.5, 1.0))
    manzana(1.45, -0.75, 1.75, r, (0.7, 1.5))
    manzana(0.1, 1.35, 1.75, r, (0.9, 1.9))
    tubo([(x, y, 0.13) for x, y in pts], 0.09, m_tubo())
    luces(1.0)
    camara((0, 0.1, 0.35), 7.7)
    return 1000, 800


def escena_podio():
    r = random.Random(5)
    # (x, altura): segundo, primero, tercero. La app apoya avatares encima.
    for x, h, w in ((-1.72, 1.5, 1.55), (0, 2.25, 1.75), (1.72, 0.98, 1.55)):
        caja(x, 0, 0, w, 0.9, h, m_hueso(), 0.05)
        caja(x, 0, h, w + 0.08, 0.98, 0.09, m_tinta(), 0.03)
        n = int(w / 0.24)
        pl = int(h / 0.32)
        for f in range(pl):
            for i in range(n):
                px = x - w / 2 + (i + 0.5) * w / n
                m = material('luz', lineal('FFD9A8'), emision=2.2) if r.random() < 0.12 else m_tinta()
                caja(px, -0.45, 0.14 + f * (h - 0.1) / pl, w / n * 0.46, 0.03, (h - 0.1) / pl * 0.52, m, 0)
    losa([(-2.75, -0.88), (2.75, -0.88), (2.75, 0.7), (-2.75, 0.7)], 0.16)
    tubo([(-2.62, -0.74, 0.09), (2.62, -0.74, 0.09)], 0.055, m_tubo(), cerrado=False)
    # El trazo sube y rodea la torre del primero.
    tubo([(-0.94, -0.54, 1.95), (0.94, -0.54, 1.95), (0.94, 0.54, 1.95), (-0.94, 0.54, 1.95)],
         0.06, m_tubo())
    luces(1.15)
    camara((0, 0, 1.1), 5.75, az=-90, el=11)
    return 1100, 530


def estrella_pts(R, r, n=5):
    return [((R if i % 2 == 0 else r) * math.cos(math.pi / 2 + i * math.pi / n),
             (R if i % 2 == 0 else r) * math.sin(math.pi / 2 + i * math.pi / n)) for i in range(2 * n)]


def pieza_estrella(mat, R=1.0, canto=None):
    pts = estrella_pts(R, R * 0.47)
    v = [(x, 0.17, z) for x, z in pts] + [(x, 0.0, z) for x, z in pts] + [(0, -0.36 * R, 0), (0, 0.2, 0)]
    n = len(pts)
    c = [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)]
    c += [[n + i, n + (i + 1) % n, 2 * n] for i in range(n)]
    c += [[(i + 1) % n, i, 2 * n + 1] for i in range(n)]
    o = malla('estrella', v, c, mat)
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    b = o.modifiers.new('b', 'BEVEL')
    b.width = 0.035
    b.segments = 3
    return o


def luces_joya():
    def area(loc, pot, tx, ty):
        l = bpy.data.lights.new('l', 'AREA')
        l.energy, l.shape, l.size, l.size_y = pot, 'RECTANGLE', tx, ty
        o = bpy.data.objects.new('l', l)
        o.location = loc
        o.rotation_euler = (-Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
        bpy.context.collection.objects.link(o)
    area((-3, -4, 4), 330, 1.6, 3)
    area((4, -3, 1), 120, 0.7, 4)
    area((0, 3, 4), 260, 4, 1)
    area((0, -6, -3), 40, 5, 1)
    w = bpy.data.worlds.new('mundo')
    w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (0.6, 0.6, 0.62, 1)
    w.node_tree.nodes['Background'].inputs[1].default_value = 0.6
    bpy.context.scene.world = w


from mathutils import Vector  # noqa: E402


def escena_estrella():
    pieza_estrella(material('roja', ROJO, metal=0.25, rug=0.28, emision=0.18, coat=1.0))
    luces_joya()
    camara((0, 0, -0.02), 2.25, az=-90, el=0)
    return 192, 192


def escena_estrella_vacia():
    pieza_estrella(material('vacia', lineal('3A3A40'), metal=0.6, rug=0.45))
    luces_joya()
    camara((0, 0, -0.02), 2.25, az=-90, el=0)
    return 192, 192


# ── Medallas: forma y emblema por categoría, material por rareza ─────────────
RAREZA = {
    'common': ('A39E94', 0.0, 0.7),      # hormigón
    'uncommon': ('D9804F', 1.0, 0.3),   # cobre
    'rare': ('E6E9EE', 1.0, 0.2),        # acero
    'epic': ('FFC65C', 1.0, 0.22),        # latón
    'legendary': ('1B1B1F', 0.9, 0.16),  # ónice con trazo encendido
}


def poligono(n, R, giro=0.0):
    return [(R * math.cos(giro + 2 * math.pi * i / n), R * math.sin(giro + 2 * math.pi * i / n)) for i in range(n)]


def placa(pts, y0, y1, mat, bisel=0.05):
    """Prisma en el plano XZ, de y0 (cara) a y1 (dorso)."""
    n = len(pts)
    v = [(x, y0, z) for x, z in pts] + [(x, y1, z) for x, z in pts]
    c = [list(range(n)), list(range(n, 2 * n))[::-1]]
    c += [[i, n + i, n + (i + 1) % n, (i + 1) % n] for i in range(n)]
    o = malla('placa', v, c, mat)
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    if bisel:
        biselar(o, bisel, 4)
    return o


def medalla(cat, rareza):
    col, met, rug = RAREZA[rareza]
    cuerpo = material('cuerpo', lineal(col), metal=met, rug=rug, coat=0.4 if met else 0)
    fondo = material('fondo', TINTA, metal=0.2, rug=0.5)
    rojo = m_tubo()
    formas = {
        'distance': poligono(6, 1.0, math.pi / 6),
        'consistency': poligono(40, 0.97),
        'exploration': poligono(4, 1.12, 0),
        'challenges': poligono(5, 1.05, math.pi / 2),
        'strava': poligono(8, 1.0, math.pi / 8),
    }
    f = formas[cat]
    placa(f, -0.12, 0.16, cuerpo, 0.07)
    placa([(x * 0.8, z * 0.8) for x, z in f], -0.135, -0.05, fondo, 0.02)
    y = -0.2

    def linea(pts, cerrado=False, r=0.055, m=cuerpo, nodos=False):
        tubo([(x, y, z) for x, z in pts], r, m, cerrado, nodos, 1.7)

    if cat == 'distance':        # camino que sube con nodos
        linea([(-0.46, -0.34), (-0.14, -0.02), (0.08, -0.2), (0.46, 0.34)], m=rojo, nodos=True, r=0.06)
    elif cat == 'consistency':   # anillo de días, uno encendido
        for i in range(7):
            a = math.pi / 2 - i * 2 * math.pi / 7
            esfera((0.46 * math.cos(a), y, 0.46 * math.sin(a)), 0.12, rojo if i == 0 else cuerpo)
    elif cat == 'exploration':   # manzanas y una propia
        for i, (x, z) in enumerate(((-0.21, 0.21), (0.21, 0.21), (-0.21, -0.21), (0.21, -0.21))):
            placa([(x - .15, z - .15), (x + .15, z - .15), (x + .15, z + .15), (x - .15, z + .15)],
                  -0.27, -0.12, rojo if i == 1 else cuerpo, 0.03)
    elif cat == 'challenges':    # estrella
        o = pieza_estrella(rojo, 0.5)
        o.location.y = -0.1
        o.location.z = -0.02
    else:                        # enlace: dos eslabones
        for x, m in ((-0.2, cuerpo), (0.2, rojo)):
            linea([(x + 0.29 * math.cos(t * math.pi / 16), 0.29 * math.sin(t * math.pi / 16)) for t in range(32)],
                  True, 0.065, m)
    if rareza == 'legendary':
        tubo([(x * 0.9, -0.14, z * 0.9) for x, z in f], 0.03, rojo, True, False)
    luces_joya()
    camara((0, 0, 0), 2.32, az=-82, el=9)
    return 224, 224


def main():
    args = sys.argv[sys.argv.index('--') + 1:]
    salida, elegidas = args[0], args[1:]
    todas = ['manzana', 'solar', 'abierta', 'club', 'podio', 'estrella', 'estrella_vacia', 'medallas']
    for n in elegidas or todas:
        if n == 'medallas':
            for cat in ('distance', 'consistency', 'exploration', 'challenges', 'strava'):
                for rar in RAREZA:
                    limpiar()
                    w, h = medalla(cat, rar)
                    renderizar(os.path.join(salida, f'medalla_{cat}_{rar}.png'), w, h, 128)
            continue
        limpiar()
        w, h = globals()['escena_' + n]()
        renderizar(os.path.join(salida, n + '.png'), w, h)


main()
