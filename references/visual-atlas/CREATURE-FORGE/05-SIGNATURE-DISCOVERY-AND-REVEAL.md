# REGRA DE OURO — Descoberta e Despertar Assinatura
Atualização 01/01/2027, decisão de direção do criador: cada chefe principal e mini-boss possui entrada original ligada ao bioma. **Este documento prevalece em caso de conflito de detalhes de despertar, incluindo o desenho anterior da formação do Colosso e do Titã.** Pranchas B/M definem anatomia; A01–A06 são storyboards de intenção, este texto define cenas.
## Descobrir é diferente de lutar
- Um boss principal está adormecido em site fixo. Range de proximidade E linha de visão/volume de aproximação, não sorteio aleatório, iniciam a assinatura; somente uma sequência por site e ciclo de encontro. O jogador pode observar sem lutar. Colosso Orbital fica na Ilha 1 como encontro **opcional** pós-tutorial; descobrir não requer nível, descobrir não bloqueia tutorial ou transporte. Combater depende da aptidão/requisitos existentes.
- **Boss aguarda passivo:** olho/head-tracking limitado, respiração, pose, partículas. Nenhum dano, ataque, perseguição, aggro, auto-ataque ou timer de combate no DORMANT/OMEN/EMERGE/READY. Só ACTIVE após um primeiro ATAQUE VÁLIDO voluntário contra boss em READY (não proximidade, entrada, emote, esbarrar, dash, hook, vento, splash de outro combate). Nunca atacar iniciantes espectadores; somente participantes engajados e elegíveis. Guardar contrajogo/HP para integração posterior. Minis do Forge também seguem essa neutralidade por padrão; não mudar fauna pré-existente.
- Index de combate: quando descobrir/READY, mostrar nome, região, dificuldade/nível recomendado e requisitos (sem números inventados), status `PREPARADO / AINDA NÃO / DESCONHECIDO`, e dica da lei gravitacional. Ler valores reais quando futuramente integrar, avisar rejeição de ataque de player inelegível sem aggro. Não criar novo sistema persistente de perfil agora. Mock explícito/fixture de índice no LAB (elegível/ineligível), sem alterar HUD real.
- Proximidade é gatilho da ANIMAÇÃO, não do combate. `DiscoverRadiusInStuds` configurável com linha de visão/fronteira real; use números dos dossiers APENAS como ponto inicial, medir tamanho avatar e mapa para raio final. `RevealCommitVolume` opcional (floresta possui segundo ponto), hysteresis e debounce; não relançar a mesma sequência por movimentação ou dez jogadores perto.
- Late join e streaming: servidor do lab mantém estado/epoch/ServerTime, clientes reconstroem o clipe a partir da mesma fase; não duplicar colosso, não depender do primeiro espectador ficar presente. READY permanece neutro enquanto observado; futura política de inatividade reset segura quando não houver ninguém. Ataque válido precisa verificação server-side no futuro; simular gate de mock no lab sem implementar combate real.
- Não tirar câmera nem controle. Plano normal em terceira pessoa deve transmitir a surpresa; opção de reduzir efeitos, camera shake zero em FAST, sem flash repetitivo. Marcadores de filmagem opcionais apenas na ferramenta local. Uma sequência pode durar mais se teste justificar. Evitar loading screen ou texto longo; som, olhar, massa, sombra e geometria conduzem experiência. 
- Snow pulse: em preview do Frostveil, arco gracioso e seguro, visualmente impulsiona o avatar para um mirante. É um efeito de transporte gravítico não hostil. Usar dummy ou jogador de laboratório que escolhe testar; trajetória validada, rota livre, sem dano, sem ragdoll, câmera livre, reentrada se interromper, fallback no chão seguro, nunca lançar espectador no vazio ou sobre outros. Integração final precisa validação do caminho e acessibilidade, não escrever em Workspace.Gravity. Enquanto não validar, usar apenas dummy + partículas, sem prometer mecanismo real no mapa.

## Entregáveis prototipáveis AGORA no Roblox
O Claude da modelagem deve fazer os modelos bonitos E as sequências demonstráveis na cena independente: não se limita a renders do Blender. Implementar harness **local separado** (mock, sem tocar código real de combate ou ilhas), com um site de teste por criatura, toggle para campo local, estado DORMANT→OMEN→EMERGE→READY; botão/ação mock `RequestTestAttack` server-checked apenas para avançar label ACTIVE DEMO, sem HP/IA/dano. Alternativa manual Play/Reset na ferramenta, mas também prova real de range/LOS no lab, repetição e late join; nenhum `RemoteEvent` de produção, nenhum exploitável em lugar público.
- Entregar `Dormant`, `Reveal`, `ReadyIdle`, `LookAt`, `Locomotion`, `TelegraphPreview`, `ActionPreview`, `Recovery`, `Reset`; markers `DISCOVERED, OMEN_START, EYE_REVEAL, PART_RELEASE, ASSEMBLED, AWAKE_READY` onde aplicável. Criaturas menores, 2–5s; sem cortar etapas anatômicas, duas assinaturas distintas por ilha.
- Pivôs, curvas de aceleração/desaceleração para peso, contact pose, materiais sem pop e sockets VFX. Synchronization timestamps, visual LOD0/1/2, FAST mantém pistas e pose final. Caso rig import não seja viável, animar módulos GTB; documentar limites e provar no Roblox Studio se disponível. Não alegar teste em Studio sem executar.
- Preparar VFX/SFX markers independentes; efeitos locais originais (sem asset externo/licença, sem música nesta etapa); vídeos 10–20s por boss e 5–10s por mini mostrando descoberta, olho e READY, escala com avatar, 2 versões FULL/FAST, capture raw in-engine não só cinema fake. Um vídeo hero do Colosso transformando torres + um do olhar escondido do Titã para avaliar futura divulgação. Não prometer viralização.
- `site manifest` inclui fixed proposed site ID, bounds, approach corridor, viewpoint frame, reveal trigger volumes, safe exit, passive idle facing, animation markers, landing optional e espaço de LOD. Sem coordenadas reais até as ilhas terminadas. Não integrar no mapa, nem tower estática funcional, nem floresta/terreno, nem scripting do executor S06.1.

## Encenações exclusivas por região
### As Duas Torres — 01-GRAVITY-TOWN
Site de design: `GT_CF_B01_RUIN_TWIN_TOWERS` (nome proposto, não implementado).
Storyboard: [A01-THE-TWO-TOWERS](boards/GT-CF-A01-THE-TWO-TOWERS.jpg).
**Espaço:** Recinto de ruínas suspensas separado da cidade habitada, com duas torres ornamentais exclusivas do asset; escolha coordenadas só após aprovação S06.1. Visão da capital ao fundo, plataforma de observação/recuo e passagem lateral.
**Alvo:** 10–14 s. **Range inicial do laboratório:** 72–100 studs (ajustar a escala e linha de visão real).
1. 0–2 s — a dupla de torres parece um portal histórico; sino mineral grave e luz corre por uma junta, anéis orbitam lentamente.
2. 2–5 s — os dois pilares-torres se separam do próprio pedestal em segmentos de COXA/CANELA/PÉ. O arco superior vira cintura escapular e carcaça do tórax, placas articulam sem destruir arquitetura verdadeira.
3. 5–9 s — pés aterrissam nos sockets dedicados; braços longos e dois auxiliares destravam nas laterais; núcleo gravitacional acende no peito, pedaços cosméticos retornam a encaixes.
4. 9–14 s — o colosso se endireita, baixa a cabeça lentamente encarando o avatar. Uma pausa e o título aparece discreto; READY, sem ataque, portal de retorno livre.
**Assinatura de vídeo:** Plano baixo das torres- pernas virando criatura inteira em um único take de 8–12 s; núcleo visível sem obscurecer silhueta.
**Minis (cada qual com assinatura):**
- Arraia Orbital: O jogador vê cinco peças e um arco suspensos; no pulso UP os segmentos giram e abrem a manta, que flutua passivamente; compatível com A01 já em S06.1.
- Fera de Âncora: A suposta escultura baixa em um pedestal vira a cabeça e desce primeiro com a pata dianteira. Cauda se desenrola, olho acende e espera.

### Alguém Está Observando — 02-VERDANT-CROWN
Site de design: `GT_CF_B02_WATCHING_GROVE` (nome proposto, não implementado).
Storyboard: [A02-THROUGH-THE-TREES](boards/GT-CF-A02-THROUGH-THE-TREES.jpg).
**Espaço:** Corredor estreito de troncos gigantes, entrada única para a descoberta (do lado de fora haverá saída/retorno claro, não armadilha). Duas árvores naturais enquadram e a árvore central é prop independente, sem bloquear o único caminho. Ao fim, clareira radial e raízes para pouso.
**Alvo:** 12–16 s. **Range inicial do laboratório:** 45–70 studs até o primeiro ponto de observação; segundo trigger na passagem segura.
1. 0–3 s — silêncio de folhas e pequenos galhos, olho âmbar aparece no escuro por trás do tronco central; jogador só vê a mão de raiz agarrada ao tronco e metade da cabeça.
2. 3–6 s — a cabeça se inclina e acompanha o jogador sem jump scare. Entrada segura permanece aberta; ele precisa avançar por junto da árvore para descobrir a clareira e completar a revelação. Pode recuar.
3. 6–11 s — três troncos/raízes dormantes animados juntam-se ao corpo parcialmente formado, ombros e pernas se erguerem, mãos soltam a árvore e copa se abre. Não puxar árvore do caminho real nem bloquear saída.
4. 11–16 s — o golem se levanta totalmente no centro da clareira e encara de cima. Semente ilumina, hitbox de combate habilitável só em READY; ele espera o primeiro ataque.
**Assinatura de vídeo:** O olhar escondido e mão agarrada na árvore — take em terceira pessoa a partir do caminho, depois escala do gigante na clareira. Não é uma animação genérica de nascer do chão.
**Minis (cada qual com assinatura):**
- Javali de Raiz: O montículo de raízes treme como um animal respirando; focinho de madeira aparece, placas cosméticas cedem e ele sai para farejar o chão.
- Lince do Tronco: Dois olhos no oco de uma árvore, cauda de cipó pendendo; o felino se desprende do recorte de casca e pousa na raiz, observando.

### O Recife Está Respirando — 03-AZURE-SANCTUM
Site de design: `GT_CF_B03_BREATHING_REEF` (nome proposto, não implementado).
Storyboard: [A03-THE-LIVING-REEF](boards/GT-CF-A03-THE-LIVING-REEF.jpg).
**Espaço:** Mirante seguro no fluxo convergente de água e ar, uma massa coralina dedicada parece ilha/recife sob uma cachoeira suspensa; apoio e rota de saída no mapa não pertencem à criatura. Coluna de ar para cauda e nadadeiras.
**Alvo:** 9–13 s. **Range inicial do laboratório:** 90–130 studs, com visão do recife.
1. 0–2 s — água de uma pequena cachoeira curva-se para dentro e sobe; gotas param e gravitam ao redor da massa.
2. 2–5 s — olho abre atrás da cortina de água, parte do recife pulsa como brânquias; placas de coral se soltam somente do rig.
3. 5–10 s — o recife rola para revelar o dorso, quatro membros de nado se alongam, duas nadadeiras se abrem, cauda desenrola; gotas constituem uma coroa de água.
4. 10–13 s — monstro colossal suspenso próximo à coluna de ar, olha o mirante, parado e sem puxar players; READY.
**Assinatura de vídeo:** Cachoeira começa a fluir ao contrário; o que parecia paisagem respira, vira leviatã.
**Minis (cada qual com assinatura):**
- Raia do Recife: Uma folha de coral submersa parece decoração; dobra as pontas, desprende da concha e plana na convergência.
- Caranguejo-Concha: Uma concha com coral gira sozinha, aparecem pequenas patas em sequência e duas garras se abrem, sem empurrar o jogador.

### A Parede Tem Uma Sombra — 04-SUNFALL
Site de design: `GT_CF_B04_UNFOLDING_CANYON` (nome proposto, não implementado).
Storyboard: [A04-THE-CANYON-MOVES](boards/GT-CF-A04-THE-CANYON-MOVES.jpg).
**Espaço:** Desfiladeiro com lados gravitacionais opostos; parede falsa de arenito esculpida no asset, ao lado de caminho real inalterável. Mirante transversal, safe zone nas duas normais locais.
**Alvo:** 9–13 s. **Range inicial do laboratório:** 70–110 studs, com linha de visão lateral.
1. 0–3 s — sombra descomunal gira contra o movimento do sol e não acompanha o relevo. Frisos âmbar aparecem onde há juntas.
2. 3–6 s — placas de arenito se articulam para formar as duas partes do escudo frontal; areia decorativa cai lateralmente.
3. 6–10 s — seis pernas se desprendem da escarpa falsa e assentam em apoios na parede oposta; corpo horizontal se destaca como fortaleza ambulante.
4. 10–13 s — ele volta a cabeça e abre a armadura do núcleo brevemente, mostrando olhos, até READY. Caminho original íntegro.
**Assinatura de vídeo:** A sombra móvel preanuncia que parede inteira vai caminhar, e a gravidade lateral diferencia a revelação.
**Minis (cada qual com assinatura):**
- Escaravelho da Duna: Areia sobe em círculo e cascos de escaravelho se erguem como lajes; ele se desenrola em seis patas.
- Lagarto de Vidro Solar: Um reflexo de cristal no chão parece veio mineral; olhos e placas quebram a silhueta, cauda se desprende, ele corre até uma pedra e para.

### O Céu se Abre — 05-TEMPEST-VEIL
Site de design: `GT_CF_B05_FOUR_FINS_PERCH` (nome proposto, não implementado).
Storyboard: [A05-THE-SKY-UNFOLDS](boards/GT-CF-A05-THE-SKY-UNFOLDS.jpg).
**Espaço:** Plataforma de observação de tempestade e pilar isolado. Quatro aletas basálticas falsas formam parte do rig, entre nuvens, enquanto a rota principal permanece livre. Amplo envelope de asas em fluxo tangencial.
**Alvo:** 10–14 s. **Range inicial do laboratório:** 110–160 studs, com limite de zona e visão.
1. 0–3 s — vento desacelera, poeira leve faz espiral; relâmpago distante revela contorno de cabeça que parecia rocha. Sem flashes repetitivos fortes.
2. 3–6 s — quatro aletas da formação basáltica alçam, abrindo articulações separadas; tecido de eletricidade/membrana abre em sequência, opacidade legível.
3. 6–11 s — patas se fixam no pilar dedicado, corpo gira contra fluxo tangencial, envergadura cobre parte do céu sem encobrir a rota segura.
4. 11–14 s — asas abertas, cabeça desce olhando quem observou, pausa; READY passivo, vento normal.
**Assinatura de vídeo:** Contorno só visto por um instante; abertura das quatro asas em sequência é o grande plano de marketing.
**Minis (cada qual com assinatura):**
- Gavião da Fenda: Pedra aparentemente com asas no topo do rochedo; uma asa abre, vento passa e a outra abre; ele plana e volta a pousar.
- Rastejante de Basalto: A crista de rochas lilases se move uma peça por vez; cabeça e patas surgem do vão, corpo rasteja sem causar desmoronamento.

### O Glaciar Desperta — 06-FROSTVEIL
Site de design: `GT_CF_B06_SLEEPING_GLACIER` (nome proposto, não implementado).
Storyboard: [A06-BENEATH-THE-SNOW](boards/GT-CF-A06-BENEATH-THE-SNOW.jpg).
**Espaço:** Planície nevada com massa glacial do próprio asset deitada sob neve falsa, área de observação com plataforma receptora que não pertence ao boss, safe zone superior/inferior. Adaptar lançamento à UP/DOWN local; mapa futuro valida ambos.
**Alvo:** 10–14 s. **Range inicial do laboratório:** 70–100 studs e volume de revelação seguro.
1. 0–3 s — sob a neve, som abafado e rachadura cosmética mostram dois olhos. Neve sobe lentamente; são avisos antes do efeito.
2. 3–6 s — gelo se levanta, antebraços e cabeça rompem a camada decorativa de neve. Pulso gravitacional visível; no protótipo, dummy/jogador de teste com opt-in é levantado em arco CONTROLADO, sem dano, para plataforma segura. Quem não opta vê o mesmo espetáculo por fora.
3. 6–10 s — quadrúpede glacial emerge completo, neve desliza pelas placas, cauda/ombros se abrem; nenhum chão navegável muda.
4. 10–14 s — player de teste aterrissa de pé, beemote olha e respira; READY. Sem ataque enquanto ninguém engajar.
**Assinatura de vídeo:** O plano que revela a verdadeira escala ao elevar o avatar é a assinatura. A ascensão que usuário pediu não é ataque nem ragdoll, e só em zona explicitamente validada.
**Minis (cada qual com assinatura):**
- Lobo Prismático: Rastro aparente de cristais de gelo; camada se sacode, focinho aparece e lobo se levanta da neve com orelhas e cauda.
- Escavador da Geada: Bolha glacial move-se debaixo da neve; garra abre a crosta falsa, corpo blindado emerge, bate a neve do casco e espera.

### A Fenda Respira (conceito opcional) — 08-DOWNTOWN
Site de design: `GT_CF_B08_ABYSSAL_FISSURE` (nome proposto, não implementado).
Sem novo storyboard; conceito opcional.
**Espaço:** Fenda isolada abaixo do arquipélago, duas orientações de campo; não escolher local ou produzir sem decisão futura.
**Alvo:** A definir. **Range inicial do laboratório:** A definir.
1. Concha confundida com penhasco de obsidiana.
2. Luzes afundam para a fenda e respiram.
3. Placas de concha se desdobram e membros se fixam nos lados opostos.
4. A criatura vigia em READY passivo.
**Assinatura de vídeo:** Escuridão e escala, sem horror explícito.
**Minis (cada qual com assinatura):**
- Casco da Fratura: Placas na fissura soltam-se formando o pequeno casco.
- Lacraia Luminal: Pontos de luz se movem em cadeia; criatura emerge de rachadura decorativa.

## Gate de aceitação
- Câmera normal de jogador mostra cada mudança, observar sem engajar, recuar, entrar outra vez sem reiniciar a cena, dois jogadores na zona, jogador atrasado, mini e colossal, modo FAST, índice mock elegível/ineligível, primeira ação válida/ inválida. Terminar todo clipe até READY, sem dano ou ataque automático. 
- Uma entrada única na floresta é direção de descoberta, não prisão: saída acessível e caminho originalmente livre, nenhuma colisão de rig altera rota. Dois pilares viram as duas pernas do Colosso, não braços. Frost pulse do lab só em trajetória segura e opt-in.
- O modelo final é a referência para planejar a arena. Os 6 encontros não devem compartilhar a mesma animação recortada; screenshots e clipes verificados com avatar.
