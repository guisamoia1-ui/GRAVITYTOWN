# uso: python gt_sheets.py (Python com Pillow, sem Blender). Refaz as folhas de contato previews/_sheet-*.jpg.
import glob, json, os
from PIL import Image, ImageDraw, ImageFont
os.chdir(os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))); f = ImageFont.load_default(15)
L = [json.load(open(j, encoding='utf8')) for j in sorted(glob.glob('*/*/*.json')) if not j.endswith('placements.json') and not j.startswith(('materials', 'source'))]; L.sort(key=lambda J: J['id'])


def folha(nome, itens, w, h, cols):
    t = 24; F = Image.new('RGB', (w * cols, (h + t) * -(-len(itens) // cols)), '#f4f1ea'); d = ImageDraw.Draw(F)
    for i, (rot, im) in enumerate(itens): x, y = i % cols * w, i // cols * (h + t); F.paste(Image.open(im).convert('RGB').resize((w, h), Image.LANCZOS), (x, y + t)); d.text((x + 6, y + 4), rot, fill='#1d2025', font=f)
    F.save(f'previews/_sheet-{nome}.jpg', quality=84, optimize=True); print(nome, F.size, os.path.getsize(f'previews/_sheet-{nome}.jpg') // 1024, 'KB')


P = lambda K: [(f"{J['id']}  {J['name']}  [{J['status']}]", f"previews/{J['name']}.jpg") for J in K]
for c in dict.fromkeys(J['category'] for J in L): folha(c, P([J for J in L if J['category'] == c]), 600, 200, 3)
folha('gt002', P([J for J in L if J['gt002']]), 600, 200, 3)
folha('materials', [(os.path.basename(m), sorted(glob.glob(m + '/*_Color.*'))[0]) for m in sorted(glob.glob('materials/*')) if os.path.isdir(m) and glob.glob(m + '/*_Color.*')], 200, 200, 9)
