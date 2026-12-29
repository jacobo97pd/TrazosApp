"""Piezas comunes de los renders de Trazos (Blender 5.x, Cycles).

Paleta: tinta, hueso y un único rojo. Todo sale con alfa para poder apoyarlo
sobre el negro de la app.
"""
import math
import os
import random

import bpy
from mathutils import Vector


def lineal(hexa):
    out = []
    for i in (0, 2, 4):
        c = int(hexa[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return (*out, 1)


ROJO = lineal('F0281E')
HUESO = lineal('E9E3D8')
TINTA = lineal('17171A')


def limpiar():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def material(nombre, color, metal=0.0, rug=0.6, emision=0.0, coat=0.0):
    m = bpy.data.materials.get(nombre)
    if m:
        return m
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    b = m.node_tree.nodes.get('Principled BSDF')
    b.inputs['Base Color'].default_value = color
    b.inputs['Metallic'].default_value = metal
    b.inputs['Roughness'].default_value = rug
    b.inputs['Coat Weight'].default_value = coat
    b.inputs['Coat Roughness'].default_value = 0.08
    if emision:
        b.inputs['Emission Color'].default_value = color
        b.inputs['Emission Strength'].default_value = emision
    return m


def m_tubo():
    return material('tubo', ROJO, rug=0.24, emision=0.42, coat=1.0)


def m_hueso():
    return material('hueso', HUESO, rug=0.75)


def m_tinta():
    return material('tinta', TINTA, rug=0.5, coat=0.3)


def biselar(o, ancho, seg=3):
    b = o.modifiers.new('bisel', 'BEVEL')
    b.width = ancho
    b.segments = seg
    b.limit_method = 'ANGLE'
    for p in o.data.polygons:
        p.use_smooth = True
    o.modifiers.new('normales', 'WEIGHTED_NORMAL')
    return o


def malla(nombre, verts, caras, mat):
    me = bpy.data.meshes.new(nombre)
    me.from_pydata(verts, [], caras)
    me.update()
    o = bpy.data.objects.new(nombre, me)
    bpy.context.collection.objects.link(o)
    o.data.materials.append(mat)
    return o


def prisma(pts, z0, z1, mat, bisel=0.03):
    """Extruye un polígono (antihorario) de z0 a z1."""
    n = len(pts)
    v = [(x, y, z0) for x, y in pts] + [(x, y, z1) for x, y in pts]
    c = [list(range(n))[::-1], list(range(n, 2 * n))]
    c += [[i, (i + 1) % n, n + (i + 1) % n, n + i] for i in range(n)]
    o = malla('prisma', v, c, mat)
    if bisel:
        biselar(o, bisel)
    return o


def caja(cx, cy, z0, w, d, h, mat, bisel=0.03, rot=0.0):
    c, s = math.cos(rot), math.sin(rot)
    pts = []
    for x, y in ((-w / 2, -d / 2), (w / 2, -d / 2), (w / 2, d / 2), (-w / 2, d / 2)):
        pts.append((cx + x * c - y * s, cy + x * s + y * c))
    return prisma(pts, z0, z0 + h, mat, bisel)


def esfera(p, r, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48, ring_count=24, radius=r, location=p)
    o = bpy.context.object
    o.data.materials.append(mat)
    for f in o.data.polygons:
        f.use_smooth = True
    return o


def tubo(pts, r, mat, cerrado=True, nodos=True, r_nodo=1.9):
    cu = bpy.data.curves.new('trazo', 'CURVE')
    cu.dimensions = '3D'
    cu.bevel_depth = r
    cu.bevel_resolution = 8
    cu.use_fill_caps = True
    sp = cu.splines.new('POLY')
    sp.points.add(len(pts) - 1)
    for i, p in enumerate(pts):
        sp.points[i].co = (*p, 1)
    sp.use_cyclic_u = cerrado
    o = bpy.data.objects.new('trazo', cu)
    bpy.context.collection.objects.link(o)
    cu.materials.append(mat)
    if nodos:
        for p in pts:
            esfera(p, r * r_nodo, mat)
    return o


def edificio(cx, cy, w, d, h, rnd, rot=0.0, z=0.0):
    """Bloque de hueso con huecos de ventana y remates de azotea."""
    caja(cx, cy, z, w, d, h, m_hueso(), 0.025, rot)
    c, s = math.cos(rot), math.sin(rot)
    hueco = m_tinta()
    luz = material('luz', lineal('FFD9A8'), emision=2.2)

    def pon(x, y, zz, ww, dd, hh, m):
        caja(cx + x * c - y * s, cy + x * s + y * c, zz, ww, dd, hh, m, 0, rot)

    plantas = max(1, int(h / 0.26))
    paso = h / plantas
    for f in range(plantas):
        zz = z + f * paso + paso * 0.3
        nx = max(1, int(w / 0.2))
        for i in range(nx):
            x = -w / 2 + (i + 0.5) * w / nx
            for y in (-d / 2, d / 2):
                pon(x, y, zz, w / nx * 0.46, 0.02, paso * 0.5, luz if rnd.random() < 0.10 else hueco)
        ny = max(1, int(d / 0.2))
        for i in range(ny):
            y = -d / 2 + (i + 0.5) * d / ny
            for x in (-w / 2, w / 2):
                pon(x, y, zz, 0.02, d / ny * 0.46, paso * 0.5, luz if rnd.random() < 0.10 else hueco)
    # azotea: casetón y peto
    if min(w, d) > 0.4:
        pon(rnd.uniform(-w / 5, w / 5), rnd.uniform(-d / 5, d / 5), z + h, w * 0.26, d * 0.3, 0.13, m_hueso())


def manzana(cx, cy, lado, rnd, alt=(0.7, 1.5), z=0.0):
    """Manzana cerrada con patio: edificios en las cuatro caras."""
    fondo = lado * 0.27
    n = 4
    for cara in range(4):
        ang = cara * math.pi / 2
        c, s = math.cos(ang), math.sin(ang)
        util = lado - fondo
        cortes = sorted(rnd.uniform(0.18, 0.32) for _ in range(n))
        tot = sum(cortes)
        x = -lado / 2
        for k in cortes:
            w = util * k / tot
            mx = x + w / 2
            my = -lado / 2 + fondo / 2
            x += w
            edificio(cx + mx * c - my * s, cy + mx * s + my * c, w - 0.02, fondo,
                     rnd.uniform(*alt), rnd, ang, z)
    # patio con árboles
    verde = material('copa', lineal('6E6A60'), rug=0.9)
    for _ in range(5):
        x, y = (rnd.uniform(-1, 1) * lado * 0.15 for _ in range(2))
        esfera((cx + x, cy + y, z + 0.2), rnd.uniform(0.09, 0.16), verde)


def losa(pts, grosor=0.22, mat=None):
    return prisma(pts, -grosor, 0, mat or m_tinta(), 0.06)


def luces(k=1.0):
    def area(nombre, loc, dest, pot, tam, color=(1, 1, 1)):
        l = bpy.data.lights.new(nombre, 'AREA')
        l.energy = pot * k
        l.size = tam
        l.color = color
        o = bpy.data.objects.new(nombre, l)
        o.location = loc
        o.rotation_euler = (Vector(dest) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
        bpy.context.collection.objects.link(o)

    area('clave', (-6, -4, 8), (0, 0, 0.5), 720, 2.4, (1, 0.965, 0.92))
    area('contra', (5, 6, 4.5), (0, 0, 0.6), 620, 2.2, (0.86, 0.92, 1))
    area('relleno', (6, -7, 3), (0, 0, 0.4), 90, 6)
    w = bpy.data.worlds.new('mundo')
    w.use_nodes = True
    w.node_tree.nodes['Background'].inputs[0].default_value = (0.5, 0.5, 0.55, 1)
    w.node_tree.nodes['Background'].inputs[1].default_value = 0.18
    bpy.context.scene.world = w


def camara(dest, escala, az=-45, el=34, dist=30):
    a, e = math.radians(az), math.radians(el)
    d = Vector(dest)
    loc = d + Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))) * dist
    cam = bpy.data.cameras.new('cam')
    cam.type = 'ORTHO'
    cam.ortho_scale = escala
    o = bpy.data.objects.new('cam', cam)
    o.location = loc
    o.rotation_euler = (d - loc).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.collection.objects.link(o)
    bpy.context.scene.camera = o


def renderizar(ruta, w, h, muestras=160):
    s = bpy.context.scene
    s.render.engine = 'CYCLES'
    pr = bpy.context.preferences.addons['cycles'].preferences
    cpu = os.environ.get('TRAZOS_CPU') == '1'
    if cpu:
        s.cycles.device = 'CPU'
        s.cycles.denoising_use_gpu = False
    for tipo in () if cpu else ('OPTIX', 'CUDA'):
        try:
            pr.compute_device_type = tipo
            pr.get_devices()
            for d in pr.devices:
                d.use = d.type == tipo
            s.cycles.device = 'GPU'
            break
        except TypeError:
            continue
    s.cycles.samples = muestras
    s.cycles.use_denoising = True
    s.cycles.denoiser = 'OPENIMAGEDENOISE'
    s.cycles.sample_clamp_indirect = 4
    s.render.film_transparent = True
    s.render.resolution_x = w
    s.render.resolution_y = h
    s.render.resolution_percentage = 100
    s.view_settings.view_transform = 'Standard'
    s.view_settings.look = 'None'
    s.render.image_settings.file_format = 'PNG'
    s.render.image_settings.color_mode = 'RGBA'
    s.render.filepath = ruta
    bpy.ops.render.render(write_still=True)
