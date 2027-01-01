# Gravity Town — Berço — Creature Forge
Status: **PRODUÇÃO ASSET-ONLY**. Dossier de modelagem e descoberta; não implementar arena/mapa. Este dossier e [05](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md) prevalecem sobre texto ilustrativo das imagens. 
## Lei, escala e identidade
Ciclo vertical UP/DOWN real e campos locais; estabilizador, gancho e SkyLines. Sem mexer em Workspace.Gravity.
H = altura real do avatar em studs a medir no laboratório. Dimensões H × largura/span × profundidade/comprimento são metas iniciais, não coordenadas, não valores de combate. Testar frente/perfil/costas/3⁄4 e escala no Roblox. 
## Colosso Orbital — titã mineral arquitetônico
ID `GT_B01_ORBITAL_COLOSSUS`. Colossal, muita resistência futura sem números definidos. Dimensões **24H × 17H × 12H** (~120 × 85 × 60 studs se H=5 apenas para visualização). 
![Prancha anatômica Colosso Orbital](../boards/GT-CF-B01-ORBITAL-COLOSSUS.jpg)
- **Anatomia:** Duas pernas-pilar, dois braços principais compridos e dois braços curtos de suporte (seis membros), torso de placas de pedra marfim, juntas de latão, cabeça/coroa de arco com abertura ocular recuada e núcleo gravitacional escuro suspenso no peito; braços principais assimétricos, sem face humana. Escala colossal, jamais confundir com o Training Guardian esférico.
- **Materiais/cores:** Marfim #E7DEC7, latão acetinado #B88D44, azul-petróleo #1D5868, ciano #58D8D7, juntas de pedra escura #3A414C. Apoio/bordas boleadas, normal de pedra, magia emissiva localizada; não virar robô de neon.
- **Rig e articulações:** Root/Pelvis/Torso/HeadCrown; 2 pernas (coxa, canela, pé) + 2 braços principais (ombro, antebraço, mão) + 2 braços de suporte (2 segmentos cada); 3 placas orbitais separadas e Core. Pivôs nos eixos de juntas; não colar anéis na pele.
- **Aparência dormante e montagem:** Duas torres monumentais aparentemente históricas, independentes dos edifícios reais. AS DUAS TORRES SÃO AS DUAS PERNAS (coxas/canelas/pés); arco superior vira parte da cintura escapular e torso, módulos laterais viram os quatro braços. Fenda e núcleo; rig se monta e encara passivo. Veja 05.
- **Sockets e preparação de gameplay futuro:** CoreExpose, Palm_L/R, Foot_L/R, Crown, Grab_Arch_L/R, SfxCore, VfxSeam, SpawnDust. Área inferior e superior legíveis, escala de membro/apoio alcançável via UP/gancho em futura integração; não assumir gancho no boss sem decisão de gameplay.
- **Clipes de teste:** Idle pesado, giro de cabeça, marcha 2 pernas, sweep de braço, pisão simulado, abertura do núcleo, stagger leve, colapso sem gore, repouso REFORM. Controle relativo ao campo vertical, pose demo DOWN e variante UP se autorizado.
- **Arena futura:** Futuro recinto histórico/ruína em anexo à capital (comparar RUIN/ARENA somente quando mapa S06.1 for aprovado); não usar praça, Heart, Instituto ou hub. Reserva conceitual 1,8× maior span + anéis de pouso/saída, sem coordenadas definitivas. Recinto de ruínas suspensas separado da cidade habitada, com duas torres ornamentais exclusivas do asset; escolha coordenadas só após aprovação S06.1. Visão da capital ao fundo, plataforma de observação/recuo e passagem lateral.
- **Site de design FIXO proposto:** `GT_CF_B01_RUIN_TWIN_TOWERS`. Não escolher coordenadas no mapa.
- **Aproximação:** 72–100 studs (ajustar a escala e linha de visão real). **Duração alvo:** 10–14 s. Triggers por range + visão; jogador pode recuar. 
### Assinatura — As Duas Torres
![Storyboard de introdução](../boards/GT-CF-A01-THE-TWO-TOWERS.jpg)
1. 0–2 s — a dupla de torres parece um portal histórico; sino mineral grave e luz corre por uma junta, anéis orbitam lentamente.
2. 2–5 s — os dois pilares-torres se separam do próprio pedestal em segmentos de COXA/CANELA/PÉ. O arco superior vira cintura escapular e carcaça do tórax, placas articulam sem destruir arquitetura verdadeira.
3. 5–9 s — pés aterrissam nos sockets dedicados; braços longos e dois auxiliares destravam nas laterais; núcleo gravitacional acende no peito, pedaços cosméticos retornam a encaixes.
4. 9–14 s — o colosso se endireita, baixa a cabeça lentamente encarando o avatar. Uma pausa e o título aparece discreto; READY, sem ataque, portal de retorno livre.
Plano de marketing/teste in-engine: Plano baixo das torres- pernas virando criatura inteira em um único take de 8–12 s; núcleo visível sem obscurecer silhueta.
**Regra:** a criatura olha, respira e permanece passiva em READY; somente primeiro ataque voluntário válido de jogador elegível habilita luta (mock no laboratório). Index mock indica aptidão. Sem iniciar dano/HP/IA. O primeiro ataque não é um toque ou gancho. 
## Mini-bosses e fauna
![Prancha dos dois mini-bosses](../boards/GT-CF-M01-CAPITAL-FAUNA.jpg)
### Arraia Orbital
ID `GT_M01_ORBITAL_RAY`, 2H × 7H × 4H (H × span × comprimento).
- Anatomia: Corpo manta original fino, duas nadadeiras principais, cauda curta e cinco placas orbitais douradas, núcleo teal. Preservar direção S06.1 A01; auditar se Claude já modelou, adotar e aprimorar compatível, nunca duplicar ID.
- Paleta: Pérola, latão, turquesa. Maioria opaca, transparência só na borda das aletas.
- Rig: root, body arc, 2 fins 3 segmentos, tail 2, 5 placas individuais
- Aparência dormante: Parece mecanismo orbital suspenso junto a âncora e abre nadadeiras ao entrar na janela UP. Manter área A01 e contrato da S06.1 apenas como futura integração, não mover arena.
- **Microdescoberta própria:** O jogador vê cinco peças e um arco suspensos; no pulso UP os segmentos giram e abrem a manta, que flutua passivamente; compatível com A01 já em S06.1.
- Clipes: Hover, glide, flap, roll controlado, open core, retreat; vulnerabilidade UP será definida pelo servidor depois.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

### Fera de Âncora
ID `GT_M01_ANCHOR_GARGOYLE`, 1.8H × 1.6H × 3H (H × span × comprimento).
- Anatomia: Quadrúpede mineral felino-lagarto, ombros angulares, duas rodelas teal recuadas, mandíbula sem dentes humanos, cauda curva de gancho; ornamento de pedra vivo, não estátua de humano.
- Paleta: Marfim, juntas escuras e dourado discreto.
- Rig: root, spine 2, neck/head, 4 legs 3, tail 3, shoulder rings
- Aparência dormante: Escultura abstrata de quatro patas numa ruína/inativo plinto; seam discreta, ergue cabeça e se desprende da base. Não usar decoração que tenha colisor público essencial.
- **Microdescoberta própria:** A suposta escultura baixa em um pedestal vira a cabeça e desce primeiro com a pata dianteira. Cauda se desenrola, olho acende e espera.
- Clipes: Idle, step, pounce curto, hook-tail feint, retreat e recompactação.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

## Pacote exigido
Para cada ID: fonte Blender reexecutável, silhouette e geo near/mid/far, UV/material, rig/pivôs, Dormant kit e mapeamento, Reveal/ReadyIdle/LookAt, Locomotion, TelegraphPreview, ActionPreview, Recovery e Reset, proxy colisor mínimo e sockets, site manifest, export offline compatível, renders + captura in-engine se disponível, medidas em H/studs/tris/draw/recursos, status READY-FOR-REVIEW ou BLOQUEADO com logs reais. 
Referências obrigatórias [MASTER](../PROMPT-MASTER-CREATURE-FORGE.md), [ART RIG](../01-ART-RIG-EXPORT-CONTRACT.md), [SPAWN](../02-SPAWN-AWAKENING-ARENA-CONTRACT.md), [QA](../04-QUALITY-GATE.md), [ENTRADAS ASSINATURA](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md). 
