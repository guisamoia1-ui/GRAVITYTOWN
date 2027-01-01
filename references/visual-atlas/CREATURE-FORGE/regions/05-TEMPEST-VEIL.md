# Tempest Veil — Vórtice — Creature Forge
Status: **PRODUÇÃO ASSET-ONLY**. Dossier de modelagem e descoberta; não implementar arena/mapa. Este dossier e [05](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md) prevalecem sobre texto ilustrativo das imagens. 
## Lei, escala e identidade
Corredores tangenciais/direcionais alternados, aceleração limitada; rios de vento e terra segura, sem voo ilimitado.
H = altura real do avatar em studs a medir no laboratório. Dimensões H × largura/span × profundidade/comprimento são metas iniciais, não coordenadas, não valores de combate. Testar frente/perfil/costas/3⁄4 e escala no Roblox. 
## Rasgador da Tempestade — leviatã alado de basalto e corrente
ID `GT_B05_STORM_RAKER`. Colossal, muita resistência futura sem números definidos. Dimensões **22H × 50H × 34H** (~110 × 250 × 170 studs se H=5 apenas para visualização). 
![Prancha anatômica Rasgador da Tempestade](../boards/GT-CF-B05-STORM-RAKER.jpg)
- **Anatomia:** Corpo segmentado comprido de basalto, cabeça robusta chanfrada e olhos cyan/violeta recuados, quatro grandes asas-velas articuláveis (anterior maior, posterior menor), quatro patas de agarrar recolhidas debaixo, cauda curta com quilha bifurcada. Silhueta serrilhada atravessa céu; não pássaro convencional, não dragão de franquia.
- **Materiais/cores:** Basalto #30333E, indigo #38557F, azul tempestade #497FA6, violeta escuro #51456B, cyan #69DCE1, costelas claras; membrana maioritariamente opaca.
- **Rig e articulações:** Root/Chest, spine 4/neck/head, four wings with 3–4 articulated spars, 4 compact anchor paws, fork keel/tail 3, 2–4 glowing vent plates; fold/unfold silhouette. Support aero orientation relative to flow, not global spin.
- **Aparência dormante e montagem:** Grupo de lâminas curvas de basalto parece rocha no olho exterior do vórtice. Correntes se intensificam, lâminas rodam e tornam-se costelas das asas, torso se desprende, abre asas e entra no corredor. Usar cenário dedicado, não toda tempestade real.
- **Sockets e preparação de gameplay futuro:** WingTip_FL/FR/BL/BR, VentCore, AnchorPaw_1..4, Head, FlowWake, SparGlow, WingFoldClearance. Maintain visible direction cues even on LOW.
- **Clipes de teste:** Folded perch, release, slow glide, bank left/right within cap, wingbeat, vent open, stagger without falling endlessly, land/refold. Separate authoring of paths vs bone animations.
- **Arena futura:** F (arena/saída dentro corredor), área ampla de voo e abrigos secos, duas rotas de recuperação, margem lateral para 50H wingspan and turns; distância de hubs civis. Não definir campo real ainda. Plataforma de observação de tempestade e pilar isolado. Quatro aletas basálticas falsas formam parte do rig, entre nuvens, enquanto a rota principal permanece livre. Amplo envelope de asas em fluxo tangencial.
- **Site de design FIXO proposto:** `GT_CF_B05_FOUR_FINS_PERCH`. Não escolher coordenadas no mapa.
- **Aproximação:** 110–160 studs, com limite de zona e visão. **Duração alvo:** 10–14 s. Triggers por range + visão; jogador pode recuar. 
### Assinatura — O Céu se Abre
![Storyboard de introdução](../boards/GT-CF-A05-THE-SKY-UNFOLDS.jpg)
1. 0–3 s — vento desacelera, poeira leve faz espiral; relâmpago distante revela contorno de cabeça que parecia rocha. Sem flashes repetitivos fortes.
2. 3–6 s — quatro aletas da formação basáltica alçam, abrindo articulações separadas; tecido de eletricidade/membrana abre em sequência, opacidade legível.
3. 6–11 s — patas se fixam no pilar dedicado, corpo gira contra fluxo tangencial, envergadura cobre parte do céu sem encobrir a rota segura.
4. 11–14 s — asas abertas, cabeça desce olhando quem observou, pausa; READY passivo, vento normal.
Plano de marketing/teste in-engine: Contorno só visto por um instante; abertura das quatro asas em sequência é o grande plano de marketing.
**Regra:** a criatura olha, respira e permanece passiva em READY; somente primeiro ataque voluntário válido de jogador elegível habilita luta (mock no laboratório). Index mock indica aptidão. Sem iniciar dano/HP/IA. O primeiro ataque não é um toque ou gancho. 
## Mini-bosses e fauna
![Prancha dos dois mini-bosses](../boards/GT-CF-M05-TEMPEST-FAUNA.jpg)
### Gavião da Fenda
ID `GT_M05_RIFT_HAWK`, 1.5H × 5H × 3H (H × span × comprimento).
- Anatomia: Pássaro de corrente com duas asas angulares, penas de pedra e membranas cyan, bico curto, cauda bifurcada original.
- Paleta: Basalto, índigo, cyan.
- Rig: root/body, 2 wings 3, neck/head, 2 feet, tail 3
- Aparência dormante: Pousado imóvel parecendo pedra recortada em espigão; abre asas na corrente.
- **Microdescoberta própria:** Pedra aparentemente com asas no topo do rochedo; uma asa abre, vento passa e a outra abre; ele plana e volta a pousar.
- Clipes: Perch, unfold, glide, bank, land, return.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

### Rastejante de Basalto
ID `GT_M05_CRAG_CRAWLER`, 1.6H × 1.7H × 3H (H × span × comprimento).
- Anatomia: Quatro patas de gancho, dorso em cunha de basalto assimétrico, veios de tempestade e crista de vento; não réptil solar.
- Paleta: Obsidiana, violeta, teal.
- Rig: root, spine, 4 legs, crest plates, head
- Aparência dormante: Confunde-se com pedaço de rocha curva, abre patas e se ancora ao arco.
- **Microdescoberta própria:** A crista de rochas lilases se move uma peça por vez; cabeça e patas surgem do vão, corpo rasteja sem causar desmoronamento.
- Clipes: Crawl, brace, leap to next rock, vent open, tuck.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

## Pacote exigido
Para cada ID: fonte Blender reexecutável, silhouette e geo near/mid/far, UV/material, rig/pivôs, Dormant kit e mapeamento, Reveal/ReadyIdle/LookAt, Locomotion, TelegraphPreview, ActionPreview, Recovery e Reset, proxy colisor mínimo e sockets, site manifest, export offline compatível, renders + captura in-engine se disponível, medidas em H/studs/tris/draw/recursos, status READY-FOR-REVIEW ou BLOQUEADO com logs reais. 
Referências obrigatórias [MASTER](../PROMPT-MASTER-CREATURE-FORGE.md), [ART RIG](../01-ART-RIG-EXPORT-CONTRACT.md), [SPAWN](../02-SPAWN-AWAKENING-ARENA-CONTRACT.md), [QA](../04-QUALITY-GATE.md), [ENTRADAS ASSINATURA](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md). 
