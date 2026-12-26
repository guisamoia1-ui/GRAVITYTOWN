# mapa.py: medidas do mundo (1 unidade = 1 stud), trajeto do elevador e blockout. x leste, y norte, z alto.
from base import *
TRILHO_X, TRILHO_Z = 4.9, 3.0           # corrimão de segurança da rua
FACHADA = 9.5; BALAUSTRADA = -9.0
REDE_Z = 8.8                              # rede do café
RELOGIO = V((1.0, 29.5, 14.6)); PLACA = V((1.0, 29.4, 10.2))
SUPORTE = V((6.4, 12.4, 0)); PACOTE0 = V((6.4, 12.4, 3.62)); TRINCO = V((5.66, 12.4, 3.22))      # mesa do pacote ROOF 7
TOLDO_Z = 8.4                             # toldo da estação, y 11.6 a 16.2
PRESO = V((5.95, 15.9, 8.02)); ESCADA = V((5.3, 13.75, 0))              # pacote preso embaixo do toldo
ELEV = V((8.6, 19.6, 0)); PLAT0 = 1.35; DOCA_Z = 60.0
ENGATE = V((-2.25, -1.7, 1.45))           # gancho do pacote, relativo à plataforma
ALAVANCA = V((4.9, 11.0, 3.05))
NIVEIS = [(42, 60), (60, 64), (79, 69), (99, 76), (121, 84)]


def inclina(z):
    k = max(0.0, (z - 14) / 46); return 26 * k ** 1.5


def ponto_trilho(z, x=0.0, y=0.0):
    return V((ELEV.x + x, ELEV.y + inclina(z) + y, z))


def blockout():
    c = colecao('BLOCKOUT'); L = Lote()
    m = lambda n, h: material('bk_' + n, h, .9, var=.08, sujeira=.1, bump=0)
    ch, pa, cr, vd, ti, co, ro, gr = m('chao', '#8f8373'), m('aco', '#6f767c'), m('creme', PALETA['creme']), m('verde', PALETA['petroleo']), m('tijolo', PALETA['tijolo']), m('cobre', PALETA['cobre']), m('rocha', '#6f6258'), m('graf', PALETA['grafite'])
    am = emissor('bk_luz', PALETA['ambar'], 3)
    L.caixa((0, 5, -.5), (19, 60, 1), ch); L.caixa((3.3, 5, .02), (2.6, 60, .06), pa); L.caixa((5.9, 5, .02), (1.5, 60, .06), pa)
    L.caixa((-9.2, 5, 1.6), (.5, 60, 3.2), cr)
    for y in range(-12, 29, 4): L.caixa((TRILHO_X, y, 1.5), (.16, .16, 3), co)
    L.caixa((TRILHO_X, 8, TRILHO_Z), (.2, 40, .2), co)
    L.caixa((14.5, 2, 4.4), (10, 16, 8.8), vd); L.caixa((14.5, 2, 16), (10, 16, 14.4), ti); L.caixa((14.5, -18, 13), (10, 24, 26), cr)
    L.caixa((7.4, 2, REDE_Z - .2), (4.4, 12.5, .2), cr, rot=(0, 8, 0))
    for i in range(9): L.caixa((0.3 + i * .6, 1.2, REDE_Z), (.04, 12.5, .04), gr)
    for i in range(16): L.caixa((2.7, -5 + i * .8, REDE_Z), (5, .04, .04), gr)
    L.caixa((17, 20, 20), (8, 18, 40), ti); L.caixa((7.2, 13.8, TOLDO_Z), (4.6, 5.8, .2), co, rot=(3, 0, 0))
    L.caixa((ESCADA.x, ESCADA.y - .55, 4), (.12, .12, 8), co); L.caixa((ESCADA.x, ESCADA.y + .55, 4), (.12, .12, 8), co)
    for i in range(9): L.caixa((ESCADA.x, ESCADA.y, .9 + i * .85), (.1, 1.1, .1), co)
    L.caixa((1, 33.5, 15), (26, 7, 14), ti); L.caixa((1, 33.5, 23), (9, 7, 4), cr); L.caixa((-8.5, 33.5, 5), (5, 7, 10), ti); L.caixa((10.5, 33.5, 5), (5, 7, 10), ti)
    
    # elevador
    zs = list(np.linspace(0, DOCA_Z + 4, 30))
    for x in (-2.9, 2.9): L.tubo([ponto_trilho(z, x, 2.4) for z in zs], .22, co, 6)
    # penhasco e bairro
    L.caixa((8, 82, 70), (150, 30, 170), ro)
    random.seed(3)
    for z, y in NIVEIS:
        L.caixa((6, y - 1, z - .5), (92, 11, 1.2), gr)
        x = -38
        while x < 48:
            w = random.uniform(5, 9); h = random.uniform(8, 14)
            if random.random() < .85:
                L.caixa((x + w / 2, y + 2.5, z + h / 2), (w - .4, 7, h), random.choice([cr, vd, ti, co]))
                for k in range(int(w // 2)):
                    for q in range(int(h // 4)): L.caixa((x + 1.2 + k * 2, y - 1.05, z + 2.4 + q * 4), (1, .1, 1.7), am if random.random() < .7 else gr)
                if random.random() < .6: L.caixa((x + w / 2, y + 1, z - 3.2), (w - 1.5, 6, 5), random.choice([cr, vd, co])); L.caixa((x + w / 2, y - 2.05, z - 3), (1.4, .1, 1.8), am)
            x += w + random.uniform(.2, 2)
    L.caixa((ELEV.x, ELEV.y + inclina(DOCA_Z) + 7.5, DOCA_Z - .4), (10, 9, .5), pa)
    L.objeto('blockout', c)
    return c


def ceu_e_sol(forca_sol=6.5):
    S = bpy.context.scene; w = bpy.data.worlds.new('Ceu'); S.world = w; w.use_nodes = True; t = w.node_tree; t.nodes.clear(); n = Nos(t)
    tc = n.no('ShaderNodeTexCoord'); s = n.no('ShaderNodeSeparateXYZ', ins={0: tc.outputs['Generated']})
    o = n.rampa(n.mat('ADD', n.mat('MULTIPLY', s.outputs[0], -.85), n.mat('MULTIPLY', s.outputs[1], -.5)), -.5, 1.0)
    hz = n.mix(o, cor('#d99a6c'), cor('#ffcf85')); z = s.outputs[2]
    c = n.mix(n.rampa(z, -.02, .28), hz, n.mix(o, cor('#d3a592'), cor('#f4c08c'))); c = n.mix(n.rampa(z, .2, .95), c, cor('#8f8d9b'))
    mp = n.no('ShaderNodeMapping', ins={'Scale': (1.2, 1.2, 5.0)}); t.links.new(tc.outputs['Generated'], mp.inputs['Vector'])
    nv = n.ruido(mp.outputs[0], 2.2, 6, .6, .5); c = n.mix(n.mat('MULTIPLY', n.rampa(nv, .44, .70), .8), c, n.mix(o, cor('#e8a58a'), cor('#ffe0ae')))
    pv = n.no('ShaderNodeValue'); pv.name = 'Poente'; pv.outputs[0].default_value = 0.0; su = V((-.80, -.47, .20)).normalized(); vm = n.no('ShaderNodeVectorMath'); vm.operation = 'DOT_PRODUCT'; t.links.new(tc.outputs['Generated'], vm.inputs[0]); vm.inputs[1].default_value = su; ds = n.mat('MAXIMUM', vm.outputs['Value'], 0.0)
    p = n.mix(n.rampa(z, -.02, .20), n.mix(o, cor('#e08a58'), cor('#ffab4e')), n.mix(o, cor('#c98a86'), cor('#f0a06c'))); p = n.mix(n.rampa(z, .12, .62), p, cor('#74769a')); p = n.mix(n.mat('MULTIPLY', n.rampa(nv, .46, .72), .75), p, n.mix(o, cor('#e98f78'), cor('#ffd08a')))
    p = n.mix(n.mat('MULTIPLY', n.mat('POWER', ds, 22.0), .55), p, cor('#ffc46a')); p = n.mix(n.mat('MULTIPLY', n.mat('POWER', ds, 420.0), 1.0, clamp=True), p, (6.0, 4.2, 2.2, 1)); c = n.mix(pv.outputs[0], c, p)
    lp = n.no('ShaderNodeLightPath'); f = n.mat('ADD', 1.05, n.mat('MULTIPLY', lp.outputs['Is Camera Ray'], .0))
    b = n.no('ShaderNodeBackground', ins={'Color': c, 'Strength': f}); ou = n.no('ShaderNodeOutputWorld'); t.links.new(b.outputs[0], ou.inputs[0])
    l = bpy.data.lights.new('Sol', 'SUN'); l.energy = forca_sol; l.angle = rad(1.2); l.color = cor('#ffd6a6')[:3]
    q = bpy.data.objects.new('Sol', l); colecao('LUZES').objects.link(q); q.rotation_euler = V((.80, .47, -.36)).to_track_quat('-Z', 'Y').to_euler()
    return q


def camera():
    S = bpy.context.scene; c = bpy.data.cameras.new('Filmadora'); o = bpy.data.objects.new('Filmadora', c); colecao('CAMERA').objects.link(o); S.camera = o
    c.sensor_fit = 'VERTICAL'; c.sensor_height = 36; c.lens = 24; c.clip_end = 900; c.clip_start = .05; o.rotation_mode = 'QUATERNION'
    return o


def motor(res=(1080, 1920), pct=50, am=24, eevee=False):
    S = bpy.context.scene; S.render.resolution_x, S.render.resolution_y = res; S.render.resolution_percentage = pct; S.render.fps = 30
    S.view_settings.view_transform = 'AgX'; S.view_settings.look = 'AgX - Medium High Contrast'; S.view_settings.exposure = .55
    if eevee:
        S.render.engine = 'BLENDER_EEVEE'; S.eevee.taa_render_samples = am; return
    S.render.engine = 'CYCLES'; S.cycles.device = 'GPU'; pr = bpy.context.preferences.addons['cycles'].preferences; pr.compute_device_type = 'OPTIX'; pr.get_devices()
    for d in pr.devices: d.use = d.type == 'OPTIX'
    S.cycles.samples = am; S.cycles.use_denoising = True; S.cycles.denoiser = 'OPTIX'; S.cycles.denoising_input_passes = 'RGB_ALBEDO_NORMAL'; S.cycles.use_adaptive_sampling = True; S.cycles.adaptive_threshold = .03
    S.cycles.max_bounces = 5; S.cycles.diffuse_bounces = 2; S.cycles.glossy_bounces = 2; S.cycles.transmission_bounces = 3; S.cycles.transparent_max_bounces = 8; S.cycles.caustics_reflective = False; S.cycles.caustics_refractive = False
    S.cycles.sample_clamp_indirect = 4; S.render.use_persistent_data = True


# ---------------------------------------------------------------- Fita 01: rua de chegada e balcão da Mara
PORTAL_Y = -26.0                                  # portal UPTOWN, por onde ele chega
MESA = V((6.9, -14.5, 0)); TAMPO = 2.62           # mesa em pé; ANEL é a argola onde a caneca é presa
ANEL = V((6.95, -14.95, TAMPO))
PILHA = V((-1.2, -6.8, 0))                        # caixas que o trabalhador cobre com a rede
BALCAO = (5.25, 8.7, -1.75, -.85, 2.74)           # x0, x1, y0, y1, altura do tampo
REL_RUA = V((-3.0, -2.6, 6.7))                    # relógio de poste
BANCA = V((8.35, -9.75, 0))                       # bancada da quitanda, encostada na fachada leste
LONA_SUL = -1.4                                   # borda da lona que o vento levanta no fim
MONOTRILHO = (-6.3, 7.6)                          # x, z do trilho de cestos


# ---------------------------------------------------------------- Fita 02: estação de entregas verticais, colada ao café (x 4.9 a 13.6, y 9.9 a 26)
PLAT0 = .30                                       # altura da plataforma parada; o piso dela fica .17 acima
PISO2 = .06                                       # chapa de aço da estação
NET = (5.2, 12.8, 10.6, 16.8); NET_Z = 7.0        # rede de segurança: x0, x1, y0, y1, altura
CAMF = V((2.30, 14.0, 4.35))                      # onde a filmadora fica presa no poste dos horários
BANC = V((10.8, 11.75, 2.10))                     # bancada de preparo com roletes (centro, altura do tampo)
BAND = V((7.6, 15.9, 2.05)); GAVETA = 2.0         # bandeja de carga estendida; quanto ela recolhe para dentro da plataforma
CX_MESA = V((10.02, 11.75, 2.63)); CX_BAND = V((7.6, 15.9, 2.565))      # centro da caixa na bancada e na bandeja
TRAVA = V((0, 1.02, .80)); OLHAL = V((0, .32, .80))      # caixa da trava e eixo do mosquetão, a partir do centro da caixa na bandeja
RACK = V((10.35, 12.95, 0)); PAINEL = V((13.05, 14.3, 0))
ANCORA = V((-2.12, 1.62, 2.35))                   # argola de passageiro, a partir da plataforma
TRILHO_PISO = [((8.5, 11.2), (8.5, 16.4)), ((8.5, 14.0), (4.4, 14.0)), ((4.4, 14.0), (4.4, 22.4))]
AVISO = V((13.05, 15.95, 5.45))                   # campainha mecânica da estação
REL_EST = V((13.28, 12.35, 6.75))                 # relógio da estação
CASCO = V((9.0, 36.0, 44.0)); ESCOTILHA = (9.4, 11.0)      # estrutura alta com a abertura por onde o trilho entra
Z_FIM = 30.0


# ---------------------------------------------------------------- Fita 03: bairro de cima. Quatro regiões: torre de chegada, passarela de observação, área de travamento, ROOF 7
_y44 = 26 * (30 / 46) ** 1.5; _s44 = 39 / 46 * math.sqrt(30 / 46)      # até a escotilha (z 44) o trilho é o da Fita 02; dali fica vertical dentro da torre


def inclina(z):
    if z <= 44: return 26 * max(0.0, (z - 14) / 46) ** 1.5
    d = min(8.0, z - 44); return _y44 + _s44 * (d - d * d / 16)


Z3 = 60.0                                         # piso do nível da doca
DOCA = V((8.6, 19.6 + inclina(60), Z3)); PLAT_D = Z3 - .14      # plataforma encostada: o piso dela fica .03 acima do piso da doca
Z_INI = 28.926                                    # altura da plataforma no instante em que a Fita 02 acaba
FOCO0 = V((8.673, 23.287, 31.826))                # lente no último quadro da Fita 02: a coroa da torre foi ampliada em volta deste ponto
DECK = (-7.0, 5.75, 31.0, 42.0)                   # doca: x0, x1, y0, y1
VAR = (-6.4, -1.2, 24.6, 31.0)                    # varanda
LOJA = (-6.5, 2.5, 42.0, 46.4)                    # ROOF 7
BALC = (-5.4, 1.6, 40.9, 42.1, Z3 + 2.85)         # balcão: x0, x1, y0, y1, altura do tampo
ESTRADO = .44                                     # estrado de madeira atrás do balcão: o Nico enxerga por cima da caixa
CAMB = V((-5.72, 41.15, Z3 + 5.0)); BASEB = V((-6.05, 41.15, Z3 + 3.42))      # filmadora no poste oeste do balcão e a abraçadeira dela
CAMC = V((.62, -2.40, 3.95))                      # filmadora no guarda-corpo sul da plataforma (relativo a ela)
BASEC = V((.62, -2.42, 2.27))                     # onde o bastão prende: corrimão sul
CABECA = V((-2.42, -.98, 3.10))                   # cabeça da trava da doca, relativa à plataforma encostada
PLACA3 = V((.55, 36.3, Z3 + 7.2))                 # placa de contagem, de frente para a plataforma
SINO3 = V((6.5, 40.9, Z3 + 7.9))
PASS_N = (-13.0, 30.0, 52.0, 54.6)                # passarela norte
GIRO_TR = 154.0                                   # para onde olha o mostrador da trava da doca: sudeste, para quem está na plataforma


# ---------------------------------------------------------------- Fita 04: a rua do café e a praça de baixo, a oeste, aberta por degraus na balaustrada
ZP = -1.2; PRACA4 = (-21.0, -9.4, -6.0, 18.0)     # piso da praça: x0, x1, y0, y1
ABERT = (-.5, 13.0)                               # vão da balaustrada por onde se desce
QUI = (-.45, .45, -.8, 1.4, 2.62)                 # quiosque da Mara: x0, x1, y0, y1, altura do tampo
ARG_J = V((.20, .02, 2.62))                       # argola da caneca que a June puxa
BASE4 = V((-.25, -1.0, 2.80)); CAM4 = V((-.28, -1.22, 3.45))      # braçadeira do quiosque e a filmadora presa nela
REL4 = V((5.06, -.55, 6.45))                       # relógio do café, de frente para oeste
ARG_F = V((5.72, -1.42, 2.74))                    # argola na ponta oeste do balcão: a caneca dele
GANCHO4 = V((4.78, -3.65, 2.60))                   # onde a trava de visitante fica pendurada
MONTA_L1 = (V((-16.2, 11.2, ZP)), V((-15.0, 40.0, 46.0)))      # elevadores guiados: base e topo
MONTA_L2 = (V((-11.7, 16.2, ZP)), V((-10.6, 27.5, 44.6)))
MONTA_L3 = (V((-5.4, 27.6, 0)), V((-5.0, 24.6, 43.0)))
