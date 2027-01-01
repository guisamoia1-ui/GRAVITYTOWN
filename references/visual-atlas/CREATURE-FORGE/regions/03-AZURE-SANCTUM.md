# Azure Sanctum — Mar Suspenso — Creature Forge
Status: **PRODUÇÃO ASSET-ONLY**. Dossier de modelagem e descoberta; não implementar arena/mapa. Este dossier e [05](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md) prevalecem sobre texto ilustrativo das imagens. 
## Lei, escala e identidade
Convergência para esfera/empuxo em campos delimitados, transição água/ar e doca seca; corrente local.
H = altura real do avatar em studs a medir no laboratório. Dimensões H × largura/span × profundidade/comprimento são metas iniciais, não coordenadas, não valores de combate. Testar frente/perfil/costas/3⁄4 e escala no Roblox. 
## Leviatã do Recife — monstro marinho coralino semi-anfíbio
ID `GT_B03_REEF_LEVIATHAN`. Colossal, muita resistência futura sem números definidos. Dimensões **23H × 25H × 46H** (~115 × 125 × 230 studs se H=5 apenas para visualização). 
![Prancha anatômica Leviatã do Recife](../boards/GT-CF-B03-REEF-LEVIATHAN.jpg)
- **Anatomia:** Corpo longo, abdômen e peito maciços armados em coral, quatro membros em patas/pás crustáceas articuladas e duas nadadeiras anteriores largas (seis apêndices), cauda grossa em nadadeira, placas de coral e concha mineral em ombros/dorso. Cabeça recuada pequena de dois olhos, não manta delicada. Forma horizontal realmente gigantesca.
- **Materiais/cores:** Ciano profundo #146D82, turquesa #46B8B2, coral ivory #E6D5B8, azul lápis #234D76, rosa coral moderado #D18C89, luz seafoam #9CE8D9. Opaco no corpo; fins borda translúcida limitada.
- **Rig e articulações:** Root/body spine 5, neck/head, four legs/paddles 3 segments, two fins 3, tail 5/fan, armor plates, coral crown modules, vent/core. Ensure fine rig silhouette can swim OR support on suitable ledge, not legs dangling through surfaces.
- **Aparência dormante e montagem:** Estrutura de recife mineral natural com placas coralinas e buracos; bolhas e pequenas partículas, placas se abrem, patas se desencaixam e criatura completa se arrasta/nada para fora. Não destruir recife público nem depender de Terrain esférico real. Dormant module looks like rock island shelf.
- **Sockets e preparação de gameplay futuro:** GillVent_L/R, ChestCore, Claw/Paddle_L/R, TailEnd, CoralCrown, Bubble sockets, recovery marker; preview vents open at water/air transition.
- **Clipes de teste:** Swim stroke, slow tail sweep, brace on ledge, emerge, vent opening, roar-like pose without audio, stagger, retreat; transitions from horizontal swim to local ground.
- **Arena futura:** F (limite água-ar) com área de água/coerência da lei e doca seca de recuperação; reserva longa nos eixos de corpo, desobstruir cauda, sem criar aquário gigante agora. Manta antiga de direção regional reatribuída à fauna menor; material/tema preservados. Mirante seguro no fluxo convergente de água e ar, uma massa coralina dedicada parece ilha/recife sob uma cachoeira suspensa; apoio e rota de saída no mapa não pertencem à criatura. Coluna de ar para cauda e nadadeiras.
- **Site de design FIXO proposto:** `GT_CF_B03_BREATHING_REEF`. Não escolher coordenadas no mapa.
- **Aproximação:** 90–130 studs, com visão do recife. **Duração alvo:** 9–13 s. Triggers por range + visão; jogador pode recuar. 
### Assinatura — O Recife Está Respirando
![Storyboard de introdução](../boards/GT-CF-A03-THE-LIVING-REEF.jpg)
1. 0–2 s — água de uma pequena cachoeira curva-se para dentro e sobe; gotas param e gravitam ao redor da massa.
2. 2–5 s — olho abre atrás da cortina de água, parte do recife pulsa como brânquias; placas de coral se soltam somente do rig.
3. 5–10 s — o recife rola para revelar o dorso, quatro membros de nado se alongam, duas nadadeiras se abrem, cauda desenrola; gotas constituem uma coroa de água.
4. 10–13 s — monstro colossal suspenso próximo à coluna de ar, olha o mirante, parado e sem puxar players; READY.
Plano de marketing/teste in-engine: Cachoeira começa a fluir ao contrário; o que parecia paisagem respira, vira leviatã.
**Regra:** a criatura olha, respira e permanece passiva em READY; somente primeiro ataque voluntário válido de jogador elegível habilita luta (mock no laboratório). Index mock indica aptidão. Sem iniciar dano/HP/IA. O primeiro ataque não é um toque ou gancho. 
## Mini-bosses e fauna
![Prancha dos dois mini-bosses](../boards/GT-CF-M03-AZURE-FAUNA.jpg)
### Raia do Recife
ID `GT_M03_REEF_MANTA`, 1.4H × 5H × 3.5H (H × span × comprimento).
- Anatomia: Raia com nadadeiras de coral e padrões orgânicos, cauda flexível; sem aros tecnológicos dourados da Arraia Orbital.
- Paleta: Turquesa, coral marfim, rosa moderado.
- Rig: root, 2 fins 3 bones, spine, tail 3, vent
- Aparência dormante: Mistura-se a arco de coral dedicado; corpo separa e nada lentamente para área de encontro.
- **Microdescoberta própria:** Uma folha de coral submersa parece decoração; dobra as pontas, desprende da concha e plana na convergência.
- Clipes: Glide, swim, break surface, evade, return.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

### Caranguejo-Concha
ID `GT_M03_SHELL_CRAB`, 1.6H × 2.8H × 2.4H (H × span × comprimento).
- Anatomia: Quatro patas grossas e duas pinças rombas assimétricas, carapaça coralina irregular, cabeça sob proteção, pequenos olhos.
- Paleta: Coral rosa/ivory, turquesa, azul-marinho.
- Rig: root/body, 4 legs 3, 2 clamps 3, shell plates, eyes
- Aparência dormante: Carapaça parece uma rocha de recife no fundo; patas e pinças se abrem ao desprender-se.
- **Microdescoberta própria:** Uma concha com coral gira sozinha, aparecem pequenas patas em sequência e duas garras se abrem, sem empurrar o jogador.
- Clipes: Scuttle, brace, claw reveal, step back, shell close.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

## Pacote exigido
Para cada ID: fonte Blender reexecutável, silhouette e geo near/mid/far, UV/material, rig/pivôs, Dormant kit e mapeamento, Reveal/ReadyIdle/LookAt, Locomotion, TelegraphPreview, ActionPreview, Recovery e Reset, proxy colisor mínimo e sockets, site manifest, export offline compatível, renders + captura in-engine se disponível, medidas em H/studs/tris/draw/recursos, status READY-FOR-REVIEW ou BLOQUEADO com logs reais. 
Referências obrigatórias [MASTER](../PROMPT-MASTER-CREATURE-FORGE.md), [ART RIG](../01-ART-RIG-EXPORT-CONTRACT.md), [SPAWN](../02-SPAWN-AWAKENING-ARENA-CONTRACT.md), [QA](../04-QUALITY-GATE.md), [ENTRADAS ASSINATURA](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md). 
