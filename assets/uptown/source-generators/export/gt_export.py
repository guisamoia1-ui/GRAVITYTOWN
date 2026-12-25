# uso: blender -b --factory-startup -P gt_export.py -- [--only ID,ID | --lote gt002,...] [--parte i/n] [--saida pasta] [--tmp pasta]
import os, sys, traceback
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gt_core import *
from gt_tile import exporta_tile
import importlib
a = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []; op = {a[i][2:]: a[i + 1] for i in range(0, len(a) - 1, 2)}
LOTES = ['gt002', 'infra', 'transport', 'props', 'arch', 'chars']; rs = []
for l in op.get('lote', ','.join(LOTES)).split(','):
    if os.path.exists(f'{AQUI}/gt_recipes_{l}.py'): rs += importlib.import_module('gt_recipes_' + l).R
if 'only' in op: q = op['only'].split(','); rs = [r for r in rs if r['id'] in q or r['name'] in q]
if 'parte' in op: i, n = map(int, op['parte'].split('/')); rs = rs[i::n]
saida = op.get('saida', RAIZ); tmp = op.get('tmp') or os.path.join(bpy.app.tempdir, 'gt'); erros = []
for r in rs:
    try: (exporta_tile if r.get('tile') else exporta)(r, saida, tmp)
    except Exception: erros.append(r['id']); print('@@ ERRO', r['id'], r['name']); traceback.print_exc()
print(f'@@ FIM {len(rs) - len(erros)}/{len(rs)} erros: {erros}', flush=True)
