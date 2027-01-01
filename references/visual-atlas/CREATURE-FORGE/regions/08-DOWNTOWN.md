# Downtown — Horizonte de Baixo — Creature Forge
Status: **CONCEITO OPCIONAL — NÃO PRODUZIR NESTA ETAPA**. Dossier de modelagem e descoberta; não implementar arena/mapa. Este dossier e [05](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md) prevalecem sobre texto ilustrativo das imagens. 
## Lei, escala e identidade
Cavidade de duas faces com campos estratificados/opostos; portos neutros e autorização separada. Não é sétima ilha principal.
H = altura real do avatar em studs a medir no laboratório. Dimensões H × largura/span × profundidade/comprimento são metas iniciais, não coordenadas, não valores de combate. Testar frente/perfil/costas/3⁄4 e escala no Roblox. 
## Concha Abissal — colosso mineral de concha subterrânea
ID `GT_B08_ABYSSAL_SHELL`. Colossal, muita resistência futura sem números definidos. Dimensões **26H × 24H × 28H** (~130 × 120 × 140 studs se H=5 apenas para visualização). 
![Prancha anatômica Concha Abissal](../boards/GT-CF-B08-ABYSSAL-SHELL.jpg)
- **Anatomia:** Carapaça de crescentes minerais assimétricos, 6 membros (dois pares de ancoragem e um par de pinças rombas), olhos no interior, membrana bioluminescente interna, placas obsidiana/nácar, depósitos cobre. Corpo largo, não recife marinho; sem codificar bem/mal pela aparência.
- **Materiais/cores:** Obsidiana #252531, nácar escuro #4A5663, cobre #A76B46, violeta #8D66C2, teal #4FC6B7, verde luminal discreto. Preservar leitura em low-light.
- **Rig e articulações:** Root, shell segments, spine, 4 anchor legs, 2 clamps, internal core/vent, crescent plates; pivôs espelháveis com orientação local.
- **Aparência dormante e montagem:** Arco mineral aparente na caverna dedicada, fissuras brilham, placas se abrem e garras se soltam; não mexer em paredes de civis, uma formação independente.
- **Sockets e preparação de gameplay futuro:** ShellCore, Clamp_L/R, Anchor_1..4, Biolume, FractureSeam, local facing normals.
- **Clipes de teste:** Brace, uncoil shell, anchor to 2 orientations, shield opening, stagger, refold. Modelagem opcional após os seis se o criador validar conceito.
- **Arena futura:** F / frontier, duas faces e porto seguro, conceitual apenas; não criar acesso nem boss ativo sem autorização Downtown. Fenda isolada abaixo do arquipélago, duas orientações de campo; não escolher local ou produzir sem decisão futura.
- **Site de design FIXO proposto:** `GT_CF_B08_ABYSSAL_FISSURE`. Não escolher coordenadas no mapa.
- **Aproximação:** A definir. **Duração alvo:** A definir. Triggers por range + visão; jogador pode recuar. 
### Assinatura — A Fenda Respira (conceito opcional)
Conceito futuro, não produzir.
1. Concha confundida com penhasco de obsidiana.
2. Luzes afundam para a fenda e respiram.
3. Placas de concha se desdobram e membros se fixam nos lados opostos.
4. A criatura vigia em READY passivo.
Plano de marketing/teste in-engine: Escuridão e escala, sem horror explícito.
**Regra:** a criatura olha, respira e permanece passiva em READY; somente primeiro ataque voluntário válido de jogador elegível habilita luta (mock no laboratório). Index mock indica aptidão. Sem iniciar dano/HP/IA. O primeiro ataque não é um toque ou gancho. 
## Mini-bosses e fauna
![Prancha dos dois mini-bosses](../boards/GT-CF-M08-DOWNTOWN-FAUNA.jpg)
### Casco da Fratura
ID `GT_M08_RIFT_SHELL`, 1.7H × 1.8H × 2.9H (H × span × comprimento).
- Anatomia: Quadrúpede compactável com placas nácar/obsidiana, cabeça recolhida, veios cobre e violeta, silhueta original mineral.
- Paleta: Escuro mineral, teal e violeta.
- Rig: root/body, 4 legs, head, 4 shell plates
- Aparência dormante: Rocha mineral arredondada, placas se abrem em quatro patas.
- **Microdescoberta própria:** Placas na fissura soltam-se formando o pequeno casco.
- Clipes: Crawl, tuck, brace, unwind.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

### Lacraia Luminal
ID `GT_M08_LUMEN_CENTIPEDE`, 1H × 1.2H × 4H (H × span × comprimento).
- Anatomia: Artrópode de seis pernas, corpo segmentado não realista, veios luminosos verde/violeta, cabeça estreita e antenas discretas.
- Paleta: Obsidiana, verde luminal e violeta.
- Rig: root, spine 5, 6 legs, head, antennae 2
- Aparência dormante: Veio mineral alongado em parede dedicada, se desprende e ancora na face local.
- **Microdescoberta própria:** Pontos de luz se movem em cadeia; criatura emerge de rachadura decorativa.
- Clipes: Segmented crawl, brace, curl, return.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

## Pacote exigido
Para cada ID: fonte Blender reexecutável, silhouette e geo near/mid/far, UV/material, rig/pivôs, Dormant kit e mapeamento, Reveal/ReadyIdle/LookAt, Locomotion, TelegraphPreview, ActionPreview, Recovery e Reset, proxy colisor mínimo e sockets, site manifest, export offline compatível, renders + captura in-engine se disponível, medidas em H/studs/tris/draw/recursos, status READY-FOR-REVIEW ou BLOQUEADO com logs reais. 
Referências obrigatórias [MASTER](../PROMPT-MASTER-CREATURE-FORGE.md), [ART RIG](../01-ART-RIG-EXPORT-CONTRACT.md), [SPAWN](../02-SPAWN-AWAKENING-ARENA-CONTRACT.md), [QA](../04-QUALITY-GATE.md), [ENTRADAS ASSINATURA](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md). 
