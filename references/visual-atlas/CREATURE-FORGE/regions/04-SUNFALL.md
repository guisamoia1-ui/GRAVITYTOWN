# Sunfall — Relógio de Areia — Creature Forge
Status: **PRODUÇÃO ASSET-ONLY**. Dossier de modelagem e descoberta; não implementar arena/mapa. Este dossier e [05](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md) prevalecem sobre texto ilustrativo das imagens. 
## Lei, escala e identidade
Atração lateral alterna parede oeste/leste; estabilizar eixo local, suporte de travessia solar.
H = altura real do avatar em studs a medir no laboratório. Dimensões H × largura/span × profundidade/comprimento são metas iniciais, não coordenadas, não valores de combate. Testar frente/perfil/costas/3⁄4 e escala no Roblox. 
## Bastião das Dunas — colosso monstruoso de arenito e escudos solares
ID `GT_B04_DUNE_BASTION`. Colossal, muita resistência futura sem números definidos. Dimensões **24H × 25H × 38H** (~120 × 125 × 190 studs se H=5 apenas para visualização). 
![Prancha anatômica Bastião das Dunas](../boards/GT-CF-B04-DUNE-BASTION.jpg)
- **Anatomia:** Artrópode colossal baixo/alongado de seis pernas, par dianteiro pesado com duas aletas-escudos assimétricas articuladas, quatro membros de ancoragem, tórax em cunha de arenito estratificado, rosto recuado triangular sem boca humana, espinha em vidro solar, quilha traseira curta, sem ferrão gigante. Placas abrem e expõem núcleo âmbar conforme orientação.
- **Materiais/cores:** Ocre arenito #C79D61, areia pálida #E5CD9E, cobre #A96B42, âmbar #E5A63C, juntas obsidiana #493B37. Vidro solar opaco/translúcido limitado; poeira local.
- **Rig e articulações:** Root/Thorax/Abdomen/Head, 6 legs (3 segments each), 2 front shields pivot independent from elbow, rear keel, core doors, sand emit sockets. Align root to surface normal instead of hard-coded world Y; ease poses on opposite face.
- **Aparência dormante e montagem:** Placas escultóricas e contrafortes de arenito parecem parte de uma parede não funcional; areia corre lateral pela lei, escudos giram, pernas saem das fissuras, torso se destaca e se ancora. Não quebrar paredes da cidade ou gravidade geral.
- **Sockets e preparação de gameplay futuro:** Shield_L/R, SolarCore, Foot_1..6, CliffGrip, SandRift, CoreDoor_L/R, panel glows. Want two exposures based on local gravity later; no damage logic now.
- **Clipes de teste:** Brace on side, lateral step, shield unfold, core expose, turn, stomp local-relative, recoil, reclamp to relief. Demonstrate both mirrored legal orientations in local lab.
- **Arena futura:** F (anfiteatro em face de parede), entradas e retorno das duas paredes; folga de giro e ancoragem lateral. Área de spawn entre depósito de placas e vão; posicionar após lei e mapa aprovados. Desfiladeiro com lados gravitacionais opostos; parede falsa de arenito esculpida no asset, ao lado de caminho real inalterável. Mirante transversal, safe zone nas duas normais locais.
- **Site de design FIXO proposto:** `GT_CF_B04_UNFOLDING_CANYON`. Não escolher coordenadas no mapa.
- **Aproximação:** 70–110 studs, com linha de visão lateral. **Duração alvo:** 9–13 s. Triggers por range + visão; jogador pode recuar. 
### Assinatura — A Parede Tem Uma Sombra
![Storyboard de introdução](../boards/GT-CF-A04-THE-CANYON-MOVES.jpg)
1. 0–3 s — sombra descomunal gira contra o movimento do sol e não acompanha o relevo. Frisos âmbar aparecem onde há juntas.
2. 3–6 s — placas de arenito se articulam para formar as duas partes do escudo frontal; areia decorativa cai lateralmente.
3. 6–10 s — seis pernas se desprendem da escarpa falsa e assentam em apoios na parede oposta; corpo horizontal se destaca como fortaleza ambulante.
4. 10–13 s — ele volta a cabeça e abre a armadura do núcleo brevemente, mostrando olhos, até READY. Caminho original íntegro.
Plano de marketing/teste in-engine: A sombra móvel preanuncia que parede inteira vai caminhar, e a gravidade lateral diferencia a revelação.
**Regra:** a criatura olha, respira e permanece passiva em READY; somente primeiro ataque voluntário válido de jogador elegível habilita luta (mock no laboratório). Index mock indica aptidão. Sem iniciar dano/HP/IA. O primeiro ataque não é um toque ou gancho. 
## Mini-bosses e fauna
![Prancha dos dois mini-bosses](../boards/GT-CF-M04-SUNFALL-FAUNA.jpg)
### Escaravelho da Duna
ID `GT_M04_DUNE_SCARAB`, 1.6H × 2H × 3H (H × span × comprimento).
- Anatomia: Seis patas resistentes, corpo baixo com placas de arenito sobrepostas e linhas vidro solar âmbar; cabeça em cunha.
- Paleta: Ocre, cobre, âmbar e juntas escuras.
- Rig: root/body/head, 6 legs 3, shell plates
- Aparência dormante: Saliência coberta de areia na face lateral; areia visual escorre e seis patas se desenrolam.
- **Microdescoberta própria:** Areia sobe em círculo e cascos de escaravelho se erguem como lajes; ele se desenrola em seis patas.
- Clipes: Crawl, brace, short dash, flip orientation test, burrow.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

### Lagarto de Vidro Solar
ID `GT_M04_SOLAR_LIZARD`, 1.3H × 1H × 4H (H × span × comprimento).
- Anatomia: Réptil comprido de quatro patas com placa vidro solar e bronze, cauda equilibradora, cabeça pontuda própria, escala escura fosca.
- Paleta: Bronze fumê, âmbar, arenito.
- Rig: root, spine 3, head, 4 legs, tail 5, dorsal plates
- Aparência dormante: Parece veio mineral iluminado em parede dedicada; placa se desprende e lagarto descola da face.
- **Microdescoberta própria:** Um reflexo de cristal no chão parece veio mineral; olhos e placas quebram a silhueta, cauda se desprende, ele corre até uma pedra e para.
- Clipes: Wall-crawl, pause, tail sweep, short leap, reattach.
- Preparar 2–5s de reveal, idle/olhar passivo e reset, volumes de aproximação e 360° de inspeção, demonstrar no lab. Não criar IA/rewards.

## Pacote exigido
Para cada ID: fonte Blender reexecutável, silhouette e geo near/mid/far, UV/material, rig/pivôs, Dormant kit e mapeamento, Reveal/ReadyIdle/LookAt, Locomotion, TelegraphPreview, ActionPreview, Recovery e Reset, proxy colisor mínimo e sockets, site manifest, export offline compatível, renders + captura in-engine se disponível, medidas em H/studs/tris/draw/recursos, status READY-FOR-REVIEW ou BLOQUEADO com logs reais. 
Referências obrigatórias [MASTER](../PROMPT-MASTER-CREATURE-FORGE.md), [ART RIG](../01-ART-RIG-EXPORT-CONTRACT.md), [SPAWN](../02-SPAWN-AWAKENING-ARENA-CONTRACT.md), [QA](../04-QUALITY-GATE.md), [ENTRADAS ASSINATURA](../05-SIGNATURE-DISCOVERY-AND-REVEAL.md). 
