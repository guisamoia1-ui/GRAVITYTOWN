# gt_recipes_chars.py: elenco original. O corpo é um manequim neutro de medida R15; o avatar do protagonista dos filmes não faz parte da biblioteca.
from gt_lote import *
from personagens import *
from elenco3 import nico
from elenco4 import june
R, rec = lote()
OSSO = dict(quadril='LowerTorso', tronco='UpperTorso', cabeca='Head', bracoE='LeftUpperArm', antE='LeftLowerArm', maoE='LeftHand', bracoD='RightUpperArm', antD='RightLowerArm', maoD='RightHand', coxaE='LeftUpperLeg', pernaE='LeftLowerLeg', peE='LeftFoot', coxaD='RightUpperLeg', pernaD='RightLowerLeg', peD='RightFoot')
JUNTA = dict(LowerTorso='Root', UpperTorso='Waist', Head='Neck', LeftUpperArm='LeftShoulder', LeftLowerArm='LeftElbow', LeftHand='LeftWrist', RightUpperArm='RightShoulder', RightLowerArm='RightElbow', RightHand='RightWrist', LeftUpperLeg='LeftHip', LeftLowerLeg='LeftKnee', LeftFoot='LeftAnkle', RightUpperLeg='RightHip', RightLowerLeg='RightKnee', RightFoot='RightAnkle')


def ator(faz, bolsa=False):
    def b(col):
        p = faz(col); aplica(p, p.pose(pose_neutra(p))); bpy.context.view_layer.update(); P, piv = {}, {}; fora = set()
        for k, o in p.ob.items():
            c = OSSO.get(k) or (('Left' if k[4] == 'E' else 'Right') + 'Hand' if k.startswith('dedo') else None)
            if not c: continue
            P.setdefault(c, []).append(o)
            if k in OSSO: piv[c] = tuple(o.matrix_world.translation)
        # peças soltas do rosto, cabelo e acessórios: entram no componente do pai; sem pai, no mais próximo
        tds = {o for L in P.values() for o in L}
        def dono(o):
            while o.parent:
                o = o.parent
                if o in tds: return True
            return False
        for o in [o for o in col.all_objects if o.type == 'MESH' and o not in tds]:
            if not dono(o): P['Head'].append(o)
        if bolsa: q = elenco4.bolsa(col); q.parent = None; q.matrix_world = p.ob['tronco'].matrix_world @ Tr(*elenco4.ALCA_J); P['Bag'] = [q]; piv['Bag'] = tuple(q.matrix_world.translation)
        S = dict(parts={c: P[c] for c in [*JUNTA, 'Bag'] if c in P}, origin=(0, 0, 0), pivots=piv, attach={JUNTA[c]: v for c, v in piv.items() if c in JUNTA}, coll=[((0, 0, 2.6 * p.esc), (3.0 * p.esc, 1.2 * p.esc, 5.2 * p.esc))], prevf=True, peso=dict(Head=1.9))
        return S
    return b


NOTA = ['Quinze componentes com os nomes do R15 e pivô na junta: ligar com Motor6D pelos attachments, ou refazer o esqueleto (skinning) antes de importar como personagem.', 'O rosto está em pose neutra numa malha só; piscar, falar e olhar eram deformações do Blender e precisam de FaceControls ou troca de textura.', 'O corpo é um manequim neutro próprio, não o avatar usado nos filmes. Se o jogo usar o avatar do jogador, aproveite só cabeça, roupa e acessórios.']


def chr_(n, name, title, faz, objs, fitas, refs, use, src='personagens', fn='figurante', **k): rec(f'UPT-CHR-{n:03d}', name, title, 'characters', ator(faz, k.pop('bolsa', False)), F(src, fn, objs, fitas), tex=1024, front='+y', orig='chão, entre os pés', status='ADAPT', collmode='boxes', refs=refs, tags=['NPC', 'R15Parts'], use=use, notes=NOTA + k.pop('mais', []), **k)


chr_(1, 'Mara', 'Mara, dona do café', mara, ['mara_*'], [1, 2, 3, 4], ['VHS-01A', 'VHS-04A'], 'Primeira pessoa que orienta o jogador; atende no balcão e no quiosque.', fn='mara, cabelo_mara')
chr_(2, 'Nico', 'Nico, da ROOF 7', nico, ['nico_*', 'Nico_oculos', 'Nico_marcas'], [3], ['VHS-03B'], 'Recebe a caixa ROOF 7 no alto da cidade.', src='elenco3', fn='nico, cabelo_nico')
chr_(3, 'June', 'June, visitante', june, ['june_*', 'June_alca', 'June_bolsa', 'June_marcas'], [4], ['VHS-04B', 'VHS-04C'], 'Turista recém-chegada: modelo para a personagem de tutorial.', src='elenco4', fn='june, cabelo_june, cachecol, bolsa', bolsa=True, mais=['Cachecol e franja no filme têm movimento de tecido; aqui estão parados.'])
FIG = [('TownspersonScarf', 'Moradora de lenço (amiga)', ('#8d5a3c', '#b4522e', '#3f4a4d', 'lenco'), dict(esc=.97), 'Amiga', [1, 2, 4]), ('Greengrocer', 'Feirante de boina, colete e barba', ('#e0ae88', '#d9ceb4', '#4d4238', 'boina'), dict(esc=1.03, larg=1.1, colete='#2f6f73', barba='#3a2115'), 'Feirante', [1, 4]), ('CafeRegular', 'Freguês de boina e barba branca', ('#c98f6c', '#4f6f63', '#5b4a3a', 'boina'), dict(larg=1.06, barba='#cfc8bb'), 'Freguês', [1]), ('DockWorker', 'Trabalhador de capacete e colete', ('#6d4530', '#a85a32', '#34383f', 'capacete'), dict(esc=1.05, larg=1.08, colete='#d98a2b'), 'Trabalhador', [1, 2, 4]), ('Neighbor', 'Vizinho de boina', ('#b98058', '#7b8a5c', '#4d4238', 'boina'), dict(larg=1.05, barba='#d6d2c8'), 'Vizinho', [1, 4]), ('Porter', 'Carregador de lenço', ('#8a5a3e', '#8f8a55', '#3d4348', 'lenco'), dict(esc=1.04, larg=1.10), 'Carregador', [3]), ('Child', 'Criança', ('#a06a48', '#d29a2c', '#3f5a6a', 'lenco'), dict(esc=.64), 'Crianca', [3]), ('RoofResident', 'Moradora do alto', ('#a8734f', '#a63f3a', '#40505a', 'lenco'), dict(esc=.98), 'Moradora', [3]), ('RoofMerchant', 'Feirante do alto, de capacete', ('#6d4530', '#b98a3a', '#34383f', 'capacete'), dict(esc=1.0, larg=1.06, colete='#4d6b52'), 'Feirante', [3]), ('DockWatch', 'Vigia da doca', ('#7a4f36', '#2f6f6a', '#3a3632', 'capacete'), dict(esc=1.04, larg=1.06, colete='#c85a2a', barba='#b9b4ad'), 'Vigia', [3]), ('RoofNeighbor', 'Vizinha do alto', ('#8d5a3c', '#3f7a86', '#5a4a3f', 'lenco'), dict(esc=.97), 'Vizinha', [3])]
for i, (n, t, a, kw, film, fitas) in enumerate(FIG): chr_(4 + i, n, t, lambda col, a=a, kw=kw, n=n: figurante(col, n, *a, **kw), [film + '_*'], fitas, ['VHS-01B'] if 1 in fitas else ['VHS-03A'], 'Morador de rua: loja, conversa, tarefa ou só movimento.')


def b_gente(col): return dict(fila({f'Person{i}': [malha(col, me, 'Gente')] for i, me in enumerate(cenario.gente())}, 3.4), prevf=True, coll=None)


rec('UPT-CHR-015', 'TownsfolkSimple', 'Moradores simples de longe (5)', 'characters', lambda col: {k: v for k, v in b_gente(col).items() if v is not None}, F('cenario', 'gente', ['Gente0..4', 'gente', 'gente_v', 'Gente_pass0', 'Gente_pass1'], [1, 2, 3, 4]), tex=1024, front='+y', orig='chão, meio da fila', status='READY', refs=['REF-007'], tags=['Background', 'Kit'], use='Gente parada ao longe; os bairros os posicionam por lista de encaixes.')


def b_cao(col):
    Rr = adereco.cachorro(col); q = raizes(col); corpo = [o for o in col.objects if not o.parent][0]; P = dict(Body=[corpo]); piv = {}; bpy.context.view_layer.update()
    for i, n in enumerate(('FrontLeftLeg', 'FrontRightLeg', 'BackLeftLeg', 'BackRightLeg')): o = col.objects[f'Cao_pata{i}']; P[n] = [o]; piv[n] = tuple(o.matrix_world.translation)
    o = col.objects['Cao_rabo']; P['Tail'] = [o]; piv['Tail'] = tuple(o.matrix_world.translation); mo = {k: ('rotate', (1, 0, 0), -35, 35) for k in P if k.endswith('Leg')}; mo['Tail'] = ('rotate', (0, 1, 0), -30, 30)
    return dict(parts=P, origin='auto', pivots=piv, motion=mo, show=[dict(), dict(pose=dict(FrontLeftLeg=35, BackRightLeg=35, FrontRightLeg=-35, BackLeftLeg=-35))], attach=dict(HarnessRing=(0, .02, .44)))


rec('UPT-CHR-016', 'CorgiCourier', 'Cachorro corgi com colete de segurança', 'characters', b_cao, F('adereco', 'cachorro', ['Cao', 'Cao_pata0..3', 'Cao_rabo'], [1]), tex=512, front='+y', status='READY', refs=['VHS-01C'], tags=['NPC', 'Animatable'], use='Mascote de rua que nada no ar preso pela alça.')
