"""Recorta y pasa a WebP con alfa los PNG de Blender.

  python tool/render/empaquetar.py ENTRADA assets/renders
"""
import os
import sys

from PIL import Image

ent, sal = sys.argv[1:3]
os.makedirs(sal, exist_ok=True)
total = 0
for f in sorted(os.listdir(ent)):
    if not f.endswith('.png'):
        continue
    im = Image.open(os.path.join(ent, f)).convert('RGBA')
    # Las piezas pequeñas conservan el lienzo para que todas midan igual.
    if not f.startswith(('medalla', 'estrella')):
        im = im.crop(im.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox())
    d = os.path.join(sal, f[:-4] + '.webp')
    im.save(d, quality=84, alpha_quality=90, method=6)
    total += os.path.getsize(d)
    print(f'{f[:-4]:34} {im.width}x{im.height}  {os.path.getsize(d) / 1024:6.1f} KB')
print(f'total {total / 1024:.0f} KB')
