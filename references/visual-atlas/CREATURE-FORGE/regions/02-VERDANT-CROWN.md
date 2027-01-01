# Verdant Crown — Coroa Viva — Creature Forge
Status: **PRODUÇÃO ASSET-ONLY**. Dossier de modelagem e descoberta; não implementar arena/mapa. Este dossier e [05](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md) prevalecem sobre texto ilustrativo das imagens. 
## Lei, escala e identidade
Atração radicular em setores rumo à raiz/tronco; foco varia com pulso. Cipós vivos, não assumir gravidade global vertical.
H = altura real do avatar em studs a medir no laboratório. Dimensões H × largura/span × profundidade/comprimento são metas iniciais, não coordenadas, não valores de combate. Testar frente/perfil/costas/3⁄4 e escala no Roblox. 
## Titã das Raízes — golem arbóreo colossal
ID `GT_B02_ROOT_TITAN`. Colossal, muita resistência futura sem números definidos. Dimensões **34H × 22H × 18H** (~170 × 110 × 90 studs se H=5 apenas para visualização). 
![Prancha anatômica Titã das Raízes](../boards/GT-CF-B02-ROOT-TITAN.jpg)
- **Anatomia:** Torso de troncos entrelaçados com espaços de ar, dois braços gigantes gorila-like de raízes e duas pernas grossas flexionadas; dedos em raízes grossas com três ramificações principais, copa ramificada assimétrica, cabeça/nicho oco com semente luminosa. Galhos estruturais, musgo, fetos e pequenas folhas. Processo de transformação físico visual; não monstro humano com textura de madeira.
- **Materiais/cores:** Casca marrom #4A3526, musgo #526B39, folha #639854, sombra #1F3727, âmbar semente #E0B55A, fungos discretos. Casca com normal e microfissuras, folhas por clusters, sem cada folha animada como objeto.
- **Rig e articulações:** Root com suporte em campo radial, trunk/pelvis, spine 3, neck/head, braços 3 por lado + 2 root-claw articuladas, pernas 3, shoulder boughs, crown 4 clusters sway, core. DormantTree_A/B/C e root mound com mapeamento para componentes do corpo (transform trajetórias registradas).
- **Aparência dormante e montagem:** Primeiro, o ser parcialmente formado esconde-se atrás de tronco central, segura a árvore com uma mão e observa quem chega com olho âmbar. A passagem única segura permite caminhar para a clareira, e os três módulos de árvores/raízes se juntam a tronco/ombros/pernas. A árvore observada, parede natural e rota real não são destruídas. READY passivo.
- **Sockets e preparação de gameplay futuro:** SeedCore, RootHand_L/R, RootFoot_L/R, CrownAnchor_1/2, shoulder and vine sockets, SeedGlow, DirtBurst, LeavesFall. Prepare pontos em galhos para possível gancho later (não ativá-los).
- **Clipes de teste:** Idle respiração/copa, passo pesado com raízes, braços se apoiam e puxam, sweep, seed expose, stagger, deitar/retomar formação, rig test relativo a 2 normais radiais.
- **Arena futura:** Clareira F de raízes/copa, setor radial com superfície de recuperação em raiz; posição e sentido a definir quando ilha real. Prever três sockets de árvores dormantes perto do pivot e coluna de ar livre para corpo completo; não usar árvore central civilizada. Corredor estreito de troncos gigantes, entrada única para a descoberta (do lado de fora haverá saída/retorno claro, não armadilha). Duas árvores naturais enquadram e a árvore central é prop independente, sem bloquear o único caminho. Ao fim, clareira radial e raízes para pouso.
- **Site de design FIXO proposto:** `GT_CF_B02_WATCHING_GROVE`. Não escolher coordenadas no mapa.
- **Aproximação:** 45–70 studs até o primeiro ponto de observação; segundo trigger na passagem segura. **Duração alvo:** 12–16 s. Triggers por range + visão; jogador pode recuar. 
### Assinatura — Alguém Está Observando
![Storyboard de introdução](../boards/GT-CF-A02-THROUGH-THE-TREES.jpg)
1. 0–3 s — silêncio de folhas e pequenos galhos, olho âmbar aparece no escuro por trás do tronco central; jogador só vê a mão de raiz agarrada ao tronco e metade da cabeça.
2. 3–6 s — a cabeça se inclina e acompanha o jogador sem jump scare. Entrada segura permanece aberta; ele precisa avançar por junto da árvore para descobrir a clareira e completar a revelação. Pode recuar.
3. 6–11 s — três troncos/raízes dormantes animados juntam-se ao corpo parcialmente formado, ombros e pernas se erguerem, mãos soltam a árvore e copa se abre. Não puxar árvore do caminho real nem bloquear saída.
4. 11–16 s — o golem se levanta totalmente no centro da clareira e encara de cima. Semente ilumina, hitbox de combate habilitável só em READY; ele espera o primeiro ataque.
Plano de marketing/teste in-engine: O olhar escondido e mão agarrada na árvore — take em terceira pessoa a partir do caminho, depois escala do gigante na clareira. Não é uma animação genérica de nascer do chão.
**Regra:** a criatura olha, respira e permanece passiva em READY; somente primeiro ataque voluntário válido de jogador elegível habilita luta (mock no laboratório). Index mock indica aptidão. Sem iniciar dano/HP/IA. O primeiro ataque não é um toque ou gancho. 
## Mini-bosses e fauna
![Prancha dos dois mini-bosses](../boards/GT-CF-M02-VERDANT-FAUNA.jpg)
### Javali de Raiz
ID `GT_M02_ROOT_BOAR`, 2.2H × 1.7H × 3.5H (H × span × comprimento).
- Anatomia: Quadrúpede robusto baixo, placas de casca, presas curtas laterais de raiz, juba de samambaia e olhos semente; focinho toco.
- Paleta: Casca escura, musgo, folhas e âmbar.
- Rig: root/spine/head, 4 legs, jaw optional, mane 2 clusters
- Aparência dormante: Montículo com raízes na clareira; solo dedicado abre por 2–3 placas cosméticas, sai por cima; volta e recomprime.
- **Microdescoberta própria:** O montículo de raízes treme como um animal respirando; focinho de madeira aparece, placas cosméticas cedem e ele sai para farejar o chão.
- Clipes: Walk, trot, root charge telegraph, stomp, stagger, burrow.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

### Lince do Tronco
ID `GT_M02_HOLLOW_LYNX`, 1.5H × 1H × 3.2H (H × span × comprimento).
- Anatomia: Felino ágil de quatro patas feito de casca viva, orelhas de raminhos, cauda de cipó longa, membros orgânicos, abertura no peito amber.
- Paleta: Marrom âmbar, verde folha, ocre.
- Rig: root, spine 3, head, 4 jointed legs, tail 4, ear tufts
- Aparência dormante: Confunde-se com parte de tronco oco / casca. Recorte se desprende de árvore dedicada, salto para raiz, folhas se agitam; não cortar árvore real.
- **Microdescoberta própria:** Dois olhos no oco de uma árvore, cauda de cipó pendendo; o felino se desprende do recorte de casca e pousa na raiz, observando.
- Clipes: Crouch, jump, bound, tail sway, claw feint, retreat to tree.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

## Pacote exigido
Para cada ID: fonte Blender reexecutável, silhouette e geo near/mid/far, UV/material, rig/pivôs, Dormant kit e mapeamento, Reveal/ReadyIdle/LookAt, Locomotion, TelegraphPreview, ActionPreview, Recovery e Reset, proxy colisor mínimo e sockets, site manifest, export offline compatível, renders + captura in-engine se disponível, medidas em H/studs/tris/draw/recursos, status READY-FOR-REVIEW ou BLOQUEADO com logs reais. 
Referências obrigatórias [MASTER](../PROMPT-MASTER-CREATURE-FORGE.md), [ART RIG](../01-ART-RIG-EXPORT-CONTRACT.md), [SPAWN](../02-SPAWN-AWAKENING-ARENA-CONTRACT.md), [QA](../04-QUALITY-GATE.md), [ENTRADAS ASSINATURA](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md). 
