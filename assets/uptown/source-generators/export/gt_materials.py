# uso: blender -b --factory-startup -P gt_materials.py -- --saida <assets/uptown> [--parte i/n]
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gt_tile import *
import cenario
a = sys.argv[sys.argv.index('--') + 1:]; op = {a[i][2:]: a[i + 1] for i in range(0, len(a) - 1, 2)}; saida = op.get('saida', RAIZ); g = list(MAT); i, n = map(int, op.get('parte', '0/1').split('/'))


def faz():
    cenario.mats(); base.material('reboco_ocre', '#c98f4a', .9, var=.16, escala=.35, cor3='#8f6a3e', sujeira=.55, bump=.03); return bpy.data.materials


for k in g[i::n]:
    if 'only' in op and MAT[k][0] not in op['only'].split(','): continue
    try: azulejo(k, saida, faz)
    except Exception: import traceback; print('@@ ERRO', k); traceback.print_exc()
if i == 0 and 'only' not in op: rede_textura(saida); janela_textura(saida); print('@@ rede e janelas')
print('@@ FIM')
