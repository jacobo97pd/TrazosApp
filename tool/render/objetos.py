"""Objetos de Trazos: una pieza propia por sección, con la misma luz y cámara
que las maquetas de escenas.py.

  blender -b --factory-startup -t 4 -P tool/render/objetos.py -- SALIDA [escena ...]

Con TRAZOS_CPU=1 no se usa la gráfica. TRAZOS_ESCALA=40 saca una prueba pequeña.
"""
import math
import os
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from comun import *  # noqa: E402,F403

HEX = [(-1.95, -0.75), (-0.55, -1.95), (1.35, -1.85), (2.05, -0.2), (1.25, 1.85), (-1.15, 1.9)]


def suelo(k=1.0, trazo=True):
    losa([(x * k * 1.2, y * k * 1.2) for x, y in HEX])
    if trazo:
        tubo([(x * k, y * k, 0.13) for x, y in HEX], 0.075, m_tubo())


def grupo(fn, loc=(0, 0, 0), rot=(0, 0, 0), esc=1.0):
    """Ejecuta fn y mueve en bloque todo lo que haya creado."""
    antes = set(bpy.data.objects)
    fn()
    e = bpy.data.objects.new('grupo', None)
    bpy.context.collection.objects.link(e)
    for o in set(bpy.data.objects) - antes - {e}:
        if o.parent is None:
            o.parent = e
    e.location, e.rotation_euler, e.scale = loc, rot, (esc,) * 3
    return e


def cilindro(r, y0, y1, mat, x=0, z=0, bisel=0.02):
    """Cilindro con el eje en Y (mira hacia -Y)."""
    bpy.ops.mesh.primitive_cylinder_add(vertices=72, radius=r, depth=abs(y1 - y0),
                                        location=(x, (y0 + y1) / 2, z), rotation=(math.pi / 2, 0, 0))
    o = bpy.context.object
    o.data.materials.append(mat)
    return biselar(o, bisel)


def panel(w, h, r, y0, y1, mat, x=0, z=0, bisel=0.05, cola=None):
    """Rectángulo redondeado en el plano XZ; cola añade el pico de un bocadillo."""
    pts = []
    for cx, cz, a0 in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90),
                       (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for i in range(9):
            a = math.radians(a0 + i * 90 / 8)
            pts.append((x + cx + r * math.cos(a), z + cz + r * math.sin(a)))
        if cola and a0 == 180:
            s = cola
            pts += [(x + s * w * 0.30 - 0.17, z - h / 2), (x + s * w * 0.36, z - h / 2 - 0.34),
                    (x + s * w * 0.30 + 0.17, z - h / 2)]
    n = len(pts)
    v = [(a, y0, b) for a, b in pts] + [(a, y1, b) for a, b in pts]
    c = [list(range(n)), list(range(n, 2 * n))[::-1]]
    c += [[i, n + i, n + (i + 1) % n, (i + 1) % n] for i in range(n)]
    o = malla('panel', v, c, mat)
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    return biselar(o, bisel, 4)


def fin(escala=5.4, dest=(0, 0, 0.32), w=1000, h=800, k=1.0):
    luces(k)
    camara(dest, escala)
    return w, h


# ── Zapatilla ────────────────────────────────────────────────────────────────
def interp(tabla, x):
    for (a, va), (b, vb) in zip(tabla, tabla[1:]):
        if x <= b:
            t = max(0, min(1, (x - a) / (b - a)))
            t = t * t * (3 - 2 * t)
            return va + (vb - va) * t
    return tabla[-1][1]


ANCHO = [(-1.5, 0.30), (-1.2, 0.43), (-0.5, 0.40), (0.1, 0.44), (0.8, 0.55), (1.25, 0.46), (1.5, 0.24)]
ALTO = [(-1.5, 0.98), (-1.1, 1.05), (-0.45, 0.98), (0.1, 0.80), (0.7, 0.52), (1.2, 0.40), (1.5, 0.30)]
CENTRO = [(-1.5, 0.0), (0.0, 0.0), (0.9, 0.05), (1.5, 0.12)]


def suela_z(x):
    return 0.10 * max(0, (x - 0.7) / 0.8) ** 2 + 0.03 * max(0, (-x - 1.0) / 0.5) ** 2


def contorno(k=1.0, n=40):
    xs = [1.5 * math.sin(math.pi / 2 * (-1 + 2 * i / n)) for i in range(n + 1)]
    punta = lambda x: math.sqrt(max(0, 1 - (abs(x) / 1.56) ** 10))
    lado = [(x * (1 + (k - 1) * 0.35), interp(CENTRO, x) - interp(ANCHO, x) * k * punta(x)) for x in xs]
    otro = [(x * (1 + (k - 1) * 0.35), interp(CENTRO, x) + interp(ANCHO, x) * k * punta(x)) for x in xs[::-1]]
    return lado + otro


def capa_suela(k0, k1, z0, z1, mat, bisel):
    a, b = contorno(k0), contorno(k1)
    n = len(a)
    v = [(x, y, z0 + suela_z(x)) for x, y in a] + [(x, y, z1 + suela_z(x) * 0.8) for x, y in b]
    # Tapas por tiras: el contorno está curvado y un único polígono se rompería.
    c = [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)]
    for i in range(n // 2 - 1):
        j = n - 1 - i
        c += [[i, j, j - 1, i + 1], [n + i, n + i + 1, n + j - 1, n + j]]
    o = malla('suela', v, c, mat)
    return biselar(o, bisel, 4)


def pala(x, th, inf=0.0, z0=0.34):
    """Punto de la superficie del corte: th 0..pi de un lado al otro."""
    redondeo = math.sqrt(max(0, 1 - (max(0, x) / 1.535) ** 14))
    w, h = interp(ANCHO, x) * 0.98 * redondeo + inf, interp(ALTO, x) * redondeo + inf
    c, s = math.cos(th), math.sin(th)
    y = interp(CENTRO, x) + w * math.copysign(abs(c) ** 0.72, c) * (1 - 0.30 * max(0, h - 0.5) * s)
    return x, y, z0 + suela_z(x) * 0.8 + h * abs(s) ** 0.78


def zapatilla():
    hueso, tinta, rojo = m_hueso(), m_tinta(), m_tubo()
    tela = material('tela', lineal('D9D2C5'), rug=0.9)
    goma = material('goma', lineal('F4F0E8'), rug=0.5)
    capa_suela(0.98, 1.04, 0.0, 0.11, tinta, 0.03)
    capa_suela(1.08, 1.13, 0.09, 0.37, goma, 0.07)
    xs = [-1.47 + 3.0 * math.sin(i / 60 * math.pi / 2) for i in range(61)]
    m = 40
    v, c = [], []
    for x in xs:
        v += [pala(x, math.pi * j / m, z0=0.33) for j in range(m + 1)]
    f = m + 1
    for i in range(60):
        c += [[i * f + j, (i + 1) * f + j, (i + 1) * f + j + 1, i * f + j + 1] for j in range(m)]
        c.append([i * f + m, (i + 1) * f + m, (i + 1) * f, i * f])
    c += [list(range(f)), [60 * f + j for j in range(f)][::-1]]
    corte = malla('corte', v, c, tela)
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(corte.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(corte.data)
    for p in corte.data.polygons:
        p.use_smooth = len(p.vertices) == 4
    # Boca: se vacía con un elipsoide de tinta que deja el interior oscuro.
    boca = esfera((-0.78, 0, 1.42), 1, tinta)
    boca.scale = (0.60, 0.30, 0.62)
    boca.rotation_euler = (0, math.radians(14), 0)
    b = corte.modifiers.new('boca', 'BOOLEAN')
    b.object, b.solver, b.operation = boca, 'EXACT', 'DIFFERENCE'
    b.material_mode = 'TRANSFER'
    boca.hide_render = True
    # Lengüeta
    leng = panel(0.40, 0.62, 0.14, -0.04, 0.04, hueso, bisel=0.035)
    leng.rotation_euler = (math.radians(-38), 0, math.radians(90))
    leng.location = (-0.20, 0, 1.33)
    # Cordones rojos sobre el empeine
    for x in (0.02, 0.20, 0.38, 0.56):
        tubo([pala(x + 0.05 * math.sin(t * math.pi / 14), math.radians(52 + 76 * t / 14), 0.025) for t in range(15)],
             0.034, rojo, False, False)
    # Puntera y talón: refuerzos que siguen la superficie
    def refuerzo(x0, x1, mat, t0=0, t1=math.pi, inf=0.018):
        vv, cc = [], []
        for i in range(17):
            x = x0 + (x1 - x0) * i / 16
            vv += [pala(x, t0 + (t1 - t0) * j / 24, inf, 0.33) for j in range(25)]
        for i in range(16):
            cc += [[i * 25 + j, (i + 1) * 25 + j, (i + 1) * 25 + j + 1, i * 25 + j + 1] for j in range(24)]
        o = malla('refuerzo', vv, cc, mat)
        for p in o.data.polygons:
            p.use_smooth = True
        s = o.modifiers.new('g', 'SOLIDIFY')
        s.thickness = 0.03
        s.offset = 0
    refuerzo(1.02, 1.525, hueso)
    refuerzo(-1.47, -1.36, rojo, math.radians(25), math.radians(155), 0.03)
    # El trazo de Trazos en los dos costados
    for lado in (0, 1):
        pts = []
        for x, g in ((-1.12, 14), (-0.55, 46), (-0.12, 20), (0.42, 38), (0.86, 12)):
            pts.append(pala(x, math.radians(180 - g if lado else g), 0.03))
        ruta = []
        for a, z in zip(((-1.12, 14), (-0.55, 46), (-0.12, 20), (0.42, 38)), ((-0.55, 46), (-0.12, 20), (0.42, 38), (0.86, 12))):
            for i in range(8):
                t = i / 8
                g = a[1] + (z[1] - a[1]) * t
                ruta.append(pala(a[0] + (z[0] - a[0]) * t, math.radians(180 - g if lado else g), 0.03))
        ruta.append(pts[-1])
        tubo(ruta, 0.034, rojo, False, False)
        for p in pts:
            esfera(p, 0.062, rojo)


def escena_zapatilla():
    suelo(0.96)
    grupo(zapatilla, (0, 0.05, 0.02), (0, 0, math.radians(8)), 1.12)
    return fin(5.3, (0, 0, 0.42))


# ── Resto de objetos ─────────────────────────────────────────────────────────
def escena_salida():
    suelo(1.0, False)
    hueso, tinta, rojo = m_hueso(), m_tinta(), m_tubo()
    r = random.Random(4)

    def arco():
        for x in (-1.15, 1.15):
            edificio(x, 0, 0.5, 0.5, 1.7, r)
            caja(x, 0, 1.7, 0.6, 0.6, 0.1, tinta)
        caja(0, 0, 1.8, 2.9, 0.36, 0.46, rojo, 0.05)
        # Damero de meta
        for i in range(10):
            for j in range(3):
                caja(-0.81 + i * 0.18, -0.18 + j * 0.18, 0, 0.17, 0.17, 0.025, hueso if (i + j) % 2 else tinta, 0)
        for i in range(12):
            for j in range(2):
                if (i + j) % 2:
                    caja(-1.265 + i * 0.23, -0.19, 1.86 + j * 0.17, 0.22, 0.03, 0.17, hueso, 0)
        # El recorrido sale por debajo del arco hacia el frente
        tubo([(0.1, 1.45, 0.1), (0, 0, 0.1), (0, -1.05, 0.1), (-0.95, -1.45, 0.1)], 0.075, rojo, False)
    grupo(arco, (-0.1, 0.15, 0), (0, 0, math.radians(20)))
    return fin(5.4, (0, 0, 0.72))


def corredor(mat):
    # Ficha torneada: base, cuerpo y cabeza
    perfil = [(0, 0), (0.30, 0), (0.33, 0.04), (0.30, 0.10), (0.25, 0.14), (0.20, 0.34), (0.17, 0.58),
              (0.20, 0.72), (0.18, 0.79), (0, 0.80)]
    n = 48
    v = [(ra * math.cos(2 * math.pi * i / n), ra * math.sin(2 * math.pi * i / n), z) for ra, z in perfil for i in range(n)]
    c = [[k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i]
         for k in range(len(perfil) - 1) for i in range(n)]
    o = malla('ficha', v, c, mat)
    for p in o.data.polygons:
        p.use_smooth = True
    s = o.modifiers.new('s', 'SUBSURF')
    s.levels = s.render_levels = 2
    esfera((0, 0, 1.0), 0.235, mat)


def escena_gente():
    suelo(1.0, False)
    hueso, rojo = m_hueso(), m_tubo()
    pts = [(-1.45, -0.45), (-0.25, -1.35), (1.4, -0.85), (1.15, 0.95), (-0.75, 1.15)]
    tubo([(x, y, 0.07) for x, y in pts], 0.06, rojo, True, False)
    for i, (x, y) in enumerate(pts):
        grupo(lambda: corredor(hueso), (x, y, 0), esc=1.12)
    grupo(lambda: corredor(rojo), (0.05, -0.02, 0), esc=1.5)
    return fin(5.4, (0, 0, 0.42))


def escena_chat():
    suelo()
    hueso, tinta, rojo = m_hueso(), m_tinta(), m_tubo()

    def uno():
        panel(2.0, 1.15, 0.3, -0.16, 0.16, hueso, cola=-1, bisel=0.07)
        for x in (-0.48, 0, 0.48):
            esfera((x, -0.17, 0), 0.13, rojo if x == 0.48 else tinta)

    def dos():
        panel(1.35, 0.82, 0.24, -0.14, 0.14, rojo, cola=1, bisel=0.06)
        for z, w in ((0.13, 0.85), (-0.13, 0.55)):
            panel(w, 0.1, 0.045, -0.17, -0.12, hueso, x=(w - 0.85) / 2, z=z, bisel=0.01)
    g = math.radians(18)
    grupo(uno, (-0.3, 0.55, 1.25), (0, 0, g))
    grupo(dos, (0.55, -0.6, 0.72), (0, 0, g))
    return fin(5.4, (0, 0, 0.55))


def escena_camara():
    suelo()
    hueso, tinta, rojo = m_hueso(), m_tinta(), m_tubo()
    vidrio = material('vidrio', lineal('0B0B10'), metal=0.4, rug=0.06, coat=1)

    def cam():
        panel(2.3, 1.45, 0.24, -0.38, 0.38, hueso, z=0.86, bisel=0.08)
        panel(2.32, 0.30, 0.1, -0.40, 0.40, tinta, z=0.40, bisel=0.03)
        cilindro(0.58, -0.62, -0.34, tinta, 0.05, 0.93, 0.04)
        cilindro(0.45, -0.72, -0.55, material('aro', lineal('3A3A40'), metal=0.8, rug=0.3), 0.05, 0.93, 0.04)
        tubo([(0.05 + 0.5 * math.cos(i * math.pi / 32), -0.64, 0.93 + 0.5 * math.sin(i * math.pi / 32)) for i in range(64)],
             0.055, rojo, True, False)
        o = esfera((0.05, -0.66, 0.93), 0.34, vidrio)
        o.scale = (1, 0.42, 1)
        panel(0.42, 0.26, 0.06, -0.43, -0.36, material('flash', lineal('FFD9A8'), emision=1.3), x=-0.82, z=1.33, bisel=0.015)
        panel(0.26, 0.2, 0.05, -0.43, -0.36, vidrio, x=0.86, z=1.36, bisel=0.015)
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=0.15, depth=0.16, location=(-0.78, 0, 1.63))
        b = bpy.context.object
        b.data.materials.append(rojo)
        biselar(b, 0.03)
        # Foto recién salida, con el cerco impreso
        caja(0.0, -0.82, 0.29, 1.35, 1.0, 0.03, material('papel', lineal('F4F0E8'), rug=0.6), 0.008)
        caja(0.0, -0.80, 0.32, 1.12, 0.72, 0.006, tinta, 0)
        tubo([(x * 0.2, -0.80 + y * 0.13, 0.345) for x, y in HEX], 0.022, rojo)
    grupo(cam, (-0.12, 0.42, 0), (0, 0, math.radians(26)), 1.0)
    return fin(5.4, (0, 0, 0.5))


def escena_candado():
    suelo()
    hueso, tinta, rojo = m_hueso(), m_tinta(), m_tubo()

    def can():
        panel(1.55, 1.25, 0.26, -0.36, 0.36, hueso, z=0.68, bisel=0.09)
        pts = [(-0.48, 0, 1.15), (-0.48, 0, 1.55)]
        pts += [(-0.48 * math.cos(i * math.pi / 20), 0, 1.55 + 0.48 * math.sin(i * math.pi / 20)) for i in range(1, 20)]
        pts += [(0.48, 0, 1.55), (0.48, 0, 1.15)]
        tubo(pts, 0.125, rojo, False, False)
        cilindro(0.17, -0.40, -0.34, tinta, 0, 0.78, 0.01)
        panel(0.15, 0.42, 0.05, -0.40, -0.34, tinta, z=0.58, bisel=0.01)
    grupo(can, (0, 0.05, 0), (0, 0, math.radians(24)), 1.12)
    return fin(5.4, (0, 0, 0.62))


def escena_defensa():
    losa([(x * 1.2, y * 1.2) for x, y in HEX])
    manzana(0, 0, 2.2, random.Random(7), (0.9, 1.8))
    rojo, tinta = m_tubo(), m_tinta()
    # Tres vueltas del trazo montan una muralla con torres en los nodos
    for z in (0.16, 0.42, 0.68):
        tubo([(x, y, z) for x, y in HEX], 0.065, rojo, True, False)
    for x, y in HEX:
        caja(x, y, 0, 0.3, 0.3, 0.86, m_hueso(), 0.03, math.radians(20))
        caja(x, y, 0.86, 0.38, 0.38, 0.08, tinta, 0.02, math.radians(20))
        esfera((x, y, 1.05), 0.14, rojo)
    return fin(5.4, (0, 0, 0.42))


def escena_corte():
    hueso, rojo = m_hueso(), m_tubo()
    p = [(x * 1.2, y * 1.2) for x, y in HEX]
    z = [(-0.02, -2.28), (0.3, -1.1), (-0.25, -0.2), (0.25, 0.8), (-0.05, 2.25)]
    r = random.Random(9)

    def izq():
        losa([p[0], p[1]] + z + [p[5]])
        for cx, cy, w, d, h in ((-1.25, -0.55, .7, .7, 1.0), (-1.15, 0.6, .8, .75, 1.45), (-0.45, 1.25, .55, .5, .7)):
            edificio(cx, cy, w, d, h, r)
        tubo([(*HEX[1], .13), (*HEX[0], .13), (*HEX[5], .13), (-0.45, 1.88, .13)], 0.075, rojo, False)

    def der():
        losa([p[2], p[3], p[4]] + z[::-1])
        for cx, cy, w, d, h in ((1.15, -0.75, .8, .7, .8), (1.15, 0.45, .75, .8, 1.2)):
            edificio(cx, cy, w, d, h, r)
        tubo([(0.45, -1.9, 0.13)] + [(*HEX[2], .13), (*HEX[3], .13), (*HEX[4], .13), (0.35, 1.87, .13)], 0.075, rojo, False)
    grupo(izq, (-0.22, 0.08, 0.06), (0, math.radians(-3), math.radians(3)))
    grupo(der, (0.24, -0.08, -0.12), (0, math.radians(5), math.radians(-4)))
    return fin(5.8, (0, 0, 0.25))


# ── Conquistas sin foto: la maqueta crece con los kilómetros ─────────────────
def zona(pts, casas, escala, semilla):
    losa([(x * 1.2, y * 1.2) for x, y in pts], 0.18)
    r = random.Random(semilla)
    for cx, cy, w, d, h in casas:
        edificio(cx, cy, w, d, h, r)
    tubo([(x, y, 0.12) for x, y in pts], 0.095, m_tubo())
    return fin(escala, (0, 0, 0.35), 480, 400)


def escena_zona_1():
    return zona([(-1.1, -0.9), (0.9, -1.15), (1.25, 0.6), (-0.2, 1.3)],
                [(0.1, 0, 0.95, 0.85, 0.85)], 3.7, 1)


def escena_zona_2():
    return zona([(-1.45, -0.7), (0.1, -1.45), (1.55, -0.4), (1.0, 1.35), (-0.9, 1.3)],
                [(-0.45, -0.1, 0.8, 1.1, 0.8), (0.55, 0.15, 0.8, 0.8, 1.45)], 4.3, 2)


def escena_zona_3():
    losa([(x * 1.2, y * 1.2) for x, y in HEX], 0.18)
    manzana(0, 0, 2.2, random.Random(12), (0.9, 2.0))
    tubo([(x, y, 0.12) for x, y in HEX], 0.095, m_tubo())
    return fin(5.4, (0, 0, 0.45), 480, 400)


def escena_zona_4():
    pts = [(-2.5, -0.9), (-1.1, -2.3), (1.3, -2.35), (2.6, -0.7), (2.1, 1.7), (0.1, 2.5), (-2.0, 1.7)]
    r = random.Random(6)
    losa([(x * 1.15, y * 1.15) for x, y in pts], 0.18)
    manzana(-0.95, -0.7, 1.6, r, (0.8, 1.5))
    manzana(0.95, -0.7, 1.6, r, (0.6, 1.2))
    edificio(-0.85, 1.05, 1.0, 0.9, 2.1, r)
    edificio(0.5, 1.15, 0.95, 0.95, 3.0, r)
    tubo([(x, y, 0.12) for x, y in pts], 0.11, m_tubo())
    return fin(6.6, (0, 0, 0.75), 480, 400)


TODAS = ['zapatilla', 'salida', 'gente', 'chat', 'camara', 'candado', 'defensa', 'corte',
         'zona_1', 'zona_2', 'zona_3', 'zona_4']


def main():
    args = sys.argv[sys.argv.index('--') + 1:]
    k = int(os.environ.get('TRAZOS_ESCALA', '100')) / 100
    for n in args[1:] or TODAS:
        limpiar()
        w, h = globals()['escena_' + n]()
        renderizar(os.path.join(args[0], n + '.png'), int(w * k), int(h * k), 24 if k < 1 else 96)


main()
