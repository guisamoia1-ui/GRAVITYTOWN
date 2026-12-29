# Roadmap por gates — UPtown First (2026-12-26)

> **D-EXPERIENCE-01 — direção pós-S, Fase 5 (29/12):** fases 1–4 candidatas locais implementadas. T1/GT-B01 é **Experience First**: sensação de movimento, entrega satisfatória, HUD/minimapa real e terminal hero slice. [Prompt T1](prompts/GT-B01-T1-PLAYABLE-EXPERIENCE.md) · [Experience Bible](systems/GT-B01-EXPERIENCE-BIBLE.md) · [Referências originais](references/PHASE5_EXPERIENCE_BOARDS.md) · [Auditoria S](development/GT-W-REVIEW-BETA-EXPERIENCE.md). Execute após despacho, em branch local isolada sem aprovações de microtarefas; faça T1 e espere breve revisão humana antes de escalar ilhas/arte (T2) e QA final (T3). U/D/W-GATE externo pendente, sem publicar/configurar/gastar/merge main. D-FAST-02 mantido; agrupar cenas desde início.

> **D-FAST-02 / D-WORLD-01 — direção atual, após P (29/12/2026):** fases 1–3 implementadas localmente; próxima fila **Q–S World Alpha**, autorizada para execução local isolada após o despacho do criador, sem revisão intermediária. [Despacho](prompts/GT-W-AUTONOMOUS-Q-S-WORLD-ALPHA.md) · [Padrão enxuto](development/PRODUCTION_EFFICIENCY_V2.md) · [Revisão P](development/GT-D-REVIEW-WORLD-ALPHA.md). Prevalece sobre esperas de gate para início local de Q–S e cadência antiga de QA/vídeos/builds. U/D/W-GATE externos pendentes; não publicar, settings/API, DataStore real, gastos, merge main ou exclusão. P0/P1 crítico local bloqueia dependência. Um ZIP final, vídeo curto se viável. Fase 5 T+ ainda não iniciada.

> **D-FAST-01 / D-NIGHT-02 — direção vigente 29/12/2026, após L:** ao receber o despacho direto do criador, executar M–P em branch local isolada, sem aprovação intermediária. [Despacho da noite](prompts/GT-D-AUTONOMOUS-M-P-OVERNIGHT.md) · [QA proporcional](development/PRODUCTION_EFFICIENCY_STANDARD.md). Substitui a exigência histórica de esperar U-GATE para *iniciar código local* de Downtown e a exigência de QA/vídeo/binário extensos por microbuild. U-GATE real continua PENDENTE; não autoriza aprovar/promover/publicar jogo, main, settings/API, DataStore real ou gastos. Não pedir permissão durante a fila; pular ações externas e registrar NOT RUN, respeitar P0/P1. Um checkpoint integrado + um vídeo final curto, preserve masters e A–L. Leia L e docs mais recentes.
A decisão de produção é UPtown antes de Downtown (D-034). Visão final de duas grandes cidades permanece. Consulte [UPtown masterplan](world/UPTOWN_MASTERPLAN.md) para definição de cada distrito, arte, sequência, U-GATE e referências. Não é calendário nem promessa de implementação.

| Ordem | Entrega | Gate |
|---|---|---|
| 0–1: Foundation / Gravity Lab | GT001 existente | regressões e decisão dos criadores sobre mobile, sem PASS fictício |
| 2: First playable | GT002.B três rotas + melhoria + hero strip | D/G/A, entrega jogável local/UP/return |
| 3: Old UPtown | GT-U01 quarteirão fundador (mercado / relógio / Dispatch / rotas) | composição, navegação, retorno, playtest |
| 4: Slice superior | GT004-U (escopo GT004) onboarding/multiplayer/mobile/UX | end-to-end superior; GT003 não é dependência |
| 5: Persistência | GT005 progressão, licenças, save seguro | P e rejoin |
| 6: Upper District | GT-U02 rotas de terraços/telhados e clientes, GT007 especiais / GT008 mapa superior conforme necessidade | rota e progressão completas |
| 7: Hanging Gardens | GT-U03 estufas e contratos frágeis | jogo e arte específicos |
| 8: Cloud Harbor | GT-U04 porto/coop conforme GT009, transporte validado quando aprovado | conectividade/perf, cargas seguras |
| 9: Sky Capital | GT-U05 capital e capítulo inicial final UPtown | jornada completa e licenças/contratos |
| 10: UPTOWN GATE | GT-U06 projeto superior integrado, aprov. criadores | 5 bairros, narrativa/economia, mobile/rede real, qualidade/segurança |
| 11: Two sides | GT003 seleção, expansão Downtown com identidade igual em ambição, interconexão | só produzir após U-GATE |
| 12+: Full world / release | GT010 conflitos, GT011 wars, GT012 capítulos expandidos, GT013 QA, GT014/015 pós-gates | aceitação e regras; publicação/monetização autorizadas separadamente |

GT006 (arte/VFX/áudio) integra passes em cada distrito, não esperar até todos prontos. GT007/008/009 e GT012 local são sistemas faseados dentro da produção superior após dependências. Não iniciar todos de uma vez. The Zenith é potencial expansão futura. GT003 original, Downtown e guerras ficam bloqueados pelo U-GATE. QA e riscos reais prevalecem, rollback se regressão. 


## Regra de continuidade D-056
[A metrópole jogável](world/UPTOWN_PLAYABLE_WORLD.md) estabelece que Uptown não pode terminar como pequeno hub rodeado de cenário. Build C é o quarteirão fundador/primeiro turno. GT-005: [validação C + save + preflight de mundo](prompts/GT-005-PERSISTENCE-WORLD-PREFLIGHT.md). GT-U02 fica subdividido: [GT-U02.A primeiro ward e travessia real](prompts/GT-U02A-ROOFLINE-TRAVERSAL.md), depois demais wards/rotas de Upper (escopo definido por revisão). Preservar U-GATE e Downtown depois dele.


### D-AUTO-01 — sequência de candidatos Functional Alpha (sem alterar gates)
[Prompt completo](prompts/GT-UPTOWN-AUTONOMOUS-FUNCTIONAL-ALPHA.md): E Roofline (GT-U02.A), F Tanner+Chimney+Kite (U02.B), G terminar Old Uptown, H Hanging Gardens (U03), I Cloud Harbor (U04), J Sky Capital (U05) e preflight U06. Execução local encadeada autorizada quando criador enviar prompt; preservar testes e builds. U-GATE e revisão real de Uptown seguem obrigatórios antes de Downtown. Status iniciais de plano, não entregas.


### GT-U06 / K — Fechamento funcional
Após J, K local: licenças, equipamentos, cargas, narrativa, UX e escala. [Prompt](prompts/GT-U06-BUILD-K-FUNCTIONAL-COMPLETION.md). Após candidata funcional + validações externas/revisão explícita, avaliar U-GATE. Downtown fase 3 continua bloqueado. Não antecipar veículos, combate, facção ou comércio real.


## Handoff 28/12 — direção pós-K: Build L e fases 3–5 (planejamento)
**Build K revisada documentalmente** ([revisão](development/GT-U06-K-DIRECTION-REVIEW.md)). [Prompt de execução L](prompts/GT-U07-BUILD-L-UPTOWN-GATE.md) e [fila de produção M–T+](development/PHASES-3-5-PRODUCTION_PLAN.md) são o despacho corrente da direção após K. L é uma candidata curta de estabilidade e fechamento de Uptown; não uma expansão estética. Ao receber o prompt do criador, reconciliar docs com a branch de execução mais recente. Candidata local K não equivale a U-GATE aprovado. Validar rede, aparelho físico e storage em ambiente privado autorizado e obter aprovação explícita antes de construir Downtown. Fase 3 M–P, fase 4 Q–S e fase 5 T+ são planejamento; não declarar implementados. Preservar conteúdo/arquivos anteriores e não tocar main, publicar ou alterar permissões/dados sem autorização específica.


### GT-U07 / L — candidata ao U-GATE (28/12)
Entregue como candidata local: estabilidade, segurança, desempenho e salvamento de Uptown, sem conteúdo novo. [QA](development/qa/GT-U07-QA.md) · [playtest único](development/GT-U07-GATE-PLAYTEST.md). **O U-GATE continua fechado** e depende de quatro coisas que só acontecem fora do Studio: jogo publicado em privado, celular físico, salvamento real e a palavra dos criadores.

### GT-D01 a GT-D04 / M a P — Downtown, candidata local (29/12)
| Etapa | Entrega | Estado |
|---|---|---|
| M | Escolha de lado e Scrapmarket: Dropgate, Tin Bazaar, Rivet Yard | IN_REVIEW, local |
| N | Rust District: Furnace Row, Copper Sump, Ropeworks | IN_REVIEW, local |
| O | Black Rail: Switchyard, Iron Span, Freight Vaults | IN_REVIEW, local |
| P | The Hollows: Lantern Ward, Deep Foundry, Echo Archive, e o fim da história de Downtown | IN_REVIEW, local |

Feitas por ordem direta (D-NIGHT-02), sem esperar o U-GATE, que **continua pendente**. Nada foi publicado. [QA](development/qa/GT-D-QA.md).

| Ainda no papel | Entrega | Plano |
|---|---|---|
| T em diante | Beta e fase 5, só depois de nova direção dos criadores | [fila de produção](development/PHASES-3-5-PRODUCTION_PLAN.md) |

### GT-W01 a GT-W03 / Q a S — World Alpha, candidata local (29/12)
| Etapa | Entrega | Estado |
|---|---|---|
| Q | The Divide: três espaços neutros entre as duas cidades | IN_REVIEW, local |
| R | Resgate de carga, carga grande para dois, elevador, Salvage Yard e duas ferramentas | IN_REVIEW, local |
| S | Gravity Operations, voluntárias, e a missão The Same Manifest | IN_REVIEW, local |

Feitas por ordem direta (D-WORLD-01), sem esperar os gates externos, que **continuam pendentes**. Nada foi publicado. [QA](development/qa/GT-W-QA.md) · [sistemas](systems/GT-W-WORLD-SYSTEMS.md) · [playtest único](development/GT-W-GATE-PLAYTEST.md).
