# gt_lote.py: ajudas comuns às listas de receitas.
from gt_core import *
from praca4 import *
import adereco, elenco3, elenco4, estacao2, chegada, alto3, praca4, cenario
from adereco import _mats as mm


def lote():
    R = []
    def rec(id, name, title, cat, build, src, **k): R.append(dict(id=id, name=name, title=title, cat=cat, build=build, src=src, **k))
    return R, rec


def F(arq, fn, objs, fitas): return dict(generator=f'source-generators/film/{arq}.py', function=fn, filmObjects=objs, tapes=fitas)


def usa(col, *nomes): return [o for n in nomes for o in col.objects if o.name.split('.')[0] == n]


def raizes(col): return [o for o in col.objects if o.type == 'MESH' and not o.parent]


def fila(P, passo):
    """vários itens pequenos num ativo só: cada um vira componente com pivô próprio, em fila no eixo x"""
    piv = {}; bpy.context.view_layer.update()
    for i, (k, obs) in enumerate(P.items()):
        x = round(i * passo - (len(P) - 1) * passo / 2, 4); piv[k] = (x, 0, 0)
        for o in obs: o.matrix_world = Tr(x, 0, 0) @ o.matrix_world
    return dict(parts=P, origin=(0, 0, 0), pivots=piv, notes=['Peças independentes em fila só para o arquivo: cada componente tem o próprio pivô e pode ser separado depois de importar.'])


def malha(col, me, nome='x', M=Matrix()): return inst(me, col, M, nome)


def previo(completo=True):
    """roda os cenários que criam malhas usadas por outros (janelas, bancos, casas) e apaga os objetos, deixando só as malhas"""
    t = bpy.data.collections.new('PRE'); bpy.context.scene.collection.children.link(t); cenario.rua(t); cenario.cafe(t)
    if completo: estacao2.estacao2(t); chegada.base_enorme(t); estacao2.casco(t)
    [bpy.data.objects.remove(o) for o in list(t.objects)]; bpy.data.collections.remove(t); cenario.LUZ.clear(); alto3.VIRA.clear()
