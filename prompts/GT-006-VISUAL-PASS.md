# GT-006 — Visual Production Pass (slice)

**Atualização D-034 (26/12/2026):** UPtown First, [masterplan](../world/UPTOWN_MASTERPLAN.md) e REF-U01. Arte joga junto com os milestones GT002.B e GT-U01–U06. GT006 detalha passes superiores e qualidade, não aguarda construção simultânea de Downtown; lado inferior somente pós-U-GATE. Não executar todo este prompt no GT002.B.

**PROPOSED — após GT-004 e gate funcional;** este prompt orienta arte de produção em alta qualidade sem virar refino aleatório. Escopo exato depende da build aprovada. Não reescrever gameplay para copiar uma imagem.

## Referências mandatórias por pacote
- UPtown kit e landmarks: [REF-001](../references/boards/REF-001-uptown-city.png) A/B/C/D, [REF-008](../references/boards/REF-008-gravity-infrastructure.png) A/B/D.
- Downtown kit e landmarks: [REF-002](../references/boards/REF-002-downtown-city.png) A/B/D, [REF-008](../references/boards/REF-008-gravity-infrastructure.png) C.
- Fronteira/escala: [REF-003](../references/boards/REF-003-vertical-world.png) A/D.
- Personagens/uniformes: [REF-007](../references/boards/REF-007-factions-characters.png) A–D.
- Cargas/upgrades e equipamentos: [REF-005](../references/boards/REF-005-delivery-cargo.png) A–D, [REF-004](../references/boards/REF-004-gear-traversal.png) A–D, [REF-009](../references/boards/REF-009-gravity-tools-combat.png) D.
- Máquinas futuras: [REF-006](../references/boards/REF-006-transport-machines.png) A–D é referência para expansão, não requisito inicial. Pulse/tether/shield REF-009 A–C ficam bloqueados até tarefas autorizadas.

Leia referências visualmente; aplicar template ART_ASSET_CREATION_TEMPLATE por pacote, PRODUCTION_BRIEFS e VISUAL_QUALITY_GATE. Se não conseguir ver PNG, pedir anexo. Preservar avatar Roblox, proporções, estética retrô industrial dos filmes, visual RPG premium realista nos materiais e luz. 
## Canon visual UPtown (obrigatório)
Abra os 12 stills de [VHS_UPTOWN_CANON.md](../references/VHS_UPTOWN_CANON.md) além das pranchas. Compare a rua/landmark do slice aos frames VHS-01B/VHS-04B, caixa e despacho a VHS-02A/C e balcão VHS-03B, atmosfera a VHS-03C/VHS-04A. Produza módulos próprios com materiais/luz plausíveis, infraestrutura adaptada, layout facilmente atravessável e boa leitura da câmera; sem VHS overlay permanente. Use fonte original das fitas somente se disponível/autorizada e otimizada para jogo. Na revisão, screenshots in-game com mesma escala de avatar e ângulo comparável, justificar diferenças e testar dispositivo. Não prometer fidelidade pixel a pixel a render offline.

## Objetivo
Converter o slice funcional em ambiente de produção coerente: modular kit, materiais, NPCs, props, iluminação, feedback visual/sonoro original, otimização e legibilidade. A primeira versão artística já deve ter intenção, acabamento e detalhes adequados a este universo, sem entrega de "caixa cinza final". Greybox funcional é preservado em branch/versão para regressão.

1. Auditar build, IDs de âncora, colisão e rotas. Plano de asset list por pacote, referência/painel, função, vistas, escala, material, anisotropia/desgaste, rig quando aplicável, LOD/colisores. Priorizar landmarks e gameplay legível.
2. Produzir em batches coerentes, usar acabamento seletivo (PBR, texturas, geometria silhouette), luz contrastante mas legível, elementos originais. Não produzir mapa infinito. Mantenha consistência da escala com avatar e cargo.
3. Substituir visual por módulos sem alterar serviços, triggers, IDs de interação, payouts, parâmetros de gravidade. Verificar que a nova colisão não bloqueia rota e que sinais continuam claros. Animação/áudio original, aviso de fase também visual; sem interface genérica.
4. Revisão comparativa: screenshot/render 3/4, vistas e gameplay para cada pacote; compare com painel, marque diferenças justificadas (performance/escala, lore). Testar 2 clientes, mobile, G/D/F, FPS/memória reais.
5. Commit/PR, tabela de assets/proveniência, gates PASS/FAIL/NOT RUN, status e issues. Não avançar expansão ou publicar experiência sem aprovação.
