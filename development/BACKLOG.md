# Backlog primário

| ID | Prioridade | Estado inicial | Tarefa | Depende |
|---|---|---|---|---|
| GT-001 | P0 | IN_PROGRESS | Gravity Lab: clock, selective forces, anchor, recovery, HUD/actions, 2 clients | Fundação |
| GT-002 | P0 | IN_REVIEW (GT-002.B entregue em 2026-12-26; falta a revisão dos criadores) | Delivery Loop: local + UP + retorno DOWN, carga/tether, payout idempotente, primeiro upgrade | GT-001 gate |
| GT-003 | P0 | PROPOSED (adiado) | Dual Factions: seleção e Downtown, cidade inferior com identidade própria | GT-U06 (U-GATE) |
| GT-004 | P0 | IN_REVIEW (candidato entregue em 2026-12-26, [QA](qa/GT-004U-QA.md); falta a revisão dos criadores e o celular físico) | GT-004-U: vertical slice UPtown: onboarding, multiplayer, sistemas integrados, mobile/perf, QA | GT-002 gate + GT-U01 |
| GT-005 | P0 | PROPOSED | Persistência versionada/segura, migrações e transações de progressão | Loop validado |
| GT-006 | P1 | PROPOSED | Passes de produção visual por distrito (UPtown primeiro) + áudio/VFX original | GT004 para expansão; base em GT002.B/GT-U01 |
| GT-007 | P1 | PROPOSED | Contratos expressos, frágeis/pesados, diversidade e balanceamento | GT-004/005 |
| GT-008 | P1 | PROPOSED | Mapa Upper primeiro, streaming e retorno; Rust só após U-GATE | GT-004/005/006 |
| GT-009 | P1 | PROPOSED | Coop cargo/rescue, objective permissions | GT-004/005 |
| GT-010 | P1 | PROPOSED | Cross-faction/combate gravitacional e zonas opt-in; anti-grief | GT-003/004/005 |
| GT-011 | P2 | PROPOSED | Gravity Wars e ranking normalizado | GT-009/010 |
| GT-012 | P2 | PROPOSED | Campanha por capítulo e fita VHS colecionável | GT-006/008 |
| GT-013 | P1 | PROPOSED | Tuning economia, segurança, release QA, accessibility | GT-005–010 |
| GT-014 | P2 | PROPOSED | Monetização/habilitação somente após autorização e regras atuais | GT-013 |
| GT-015 | P3 | PROPOSED | Guildas/sedes, novas rotas e live ops | Release gate |

## Subtarefas GT-001
- [x] 001.A Auditar ambiente e sync; documentar método de instalação/teste.
- [x] 001.B Greybox com plataformas segura superior/inferior, âncoras, tetos/redes, dummies, recovery.
- [x] 001.C Serviço de fase server + config + snapshot, HUD e aviso.
- [x] 001.D Controlador de gravidade por avatar/dummy, limites, controles, ancoragem e cleanup.
- [x] 001.E Testes G01–G15 e dois clientes, observações e correções P0.
- [ ] 001.F Documentar execução, tuning, evidências, status e PR. Gate aprovado para GT-002.
  - 2026-12-26: os criadores liberaram o GT-002.B e adiaram o celular físico (D-035). O item segue aberto até esse teste.

## Gestão
Issue e PR referenciam GT-ID. Detalhar critérios a cada fase, não começar item PROPOSED antes da dependência. Bug fix pode ser aberto separadamente com severidade e ligação. Não mover checkboxes sem teste; não criar dezenas de tickets sem contexto. Reavaliar prioridades com feedback do usuário e build real.

Situação em 2026-12-25: 001.A–E reportadas pelo executor no [QA](qa/GT-001-QA.md); revisão visual GT-001 positiva ([análise](GT-001-VIDEO-REVIEW.md)). 001.F ainda aberto: celular físico, evidência de dois clientes e revisão/integração PR #2. GT-002 READY para preflight; implementação só após gate aprovado. Não fechar checkboxes de testes não executados.

Pendências abertas pelo GT-001:
| ID | Severidade | Pendência |
|---|---|---|
| GT-001-B1 | P2 | Um toque curto pode se perder quando o servidor ou o cliente trava naquele instante (repro no relatório de QA). |
| GT-001-B2 | P2 | **Corrigido** no commit `7168662`. Regressão 46/46 em cinco rodadas; entrada tardia em 3,3 s. |
| GT-001-T1 | P1 | Celular físico: conforto, alcance do polegar e FPS. **NOT RUN**, adiado pelos criadores para o primeiro playtest privado completo (D-035). [Roteiro](qa/GT-002-PREFLIGHT-QA.md) pronto. |
| GT-001-T2 | P2 | Teste com gamepad físico. |
| GT-001-V1 | P2 | Verificar legibilidade da câmera perto da rede/tela no topo (00:57–01:19); hipótese, não clipping confirmado. |
| GT-001-Q1 | P3 | Duas verificações da suíte `GT001` oscilam entre rodadas: `G02` LATE lê o relógio do cliente antes da sincronização, `G04` mede às vezes um salto de 4,38 (limite 4). Fazer a primeira esperar e provar a causa da segunda. [Detalhe](qa/GT-004U-QA.md#1-testes-automáticos-na-build-entregue). |
| GT-002-UX1 | P2 | Espera de até 45 s em Roof 7 para quem sobe logo na virada. Validar com jogadores antes de mudar o 60/60. |
| GT-002-T1 | P1 | Experiência publicada em modo privado, com internet real: NOT RUN. O place privado está no ar desde 26/12; falta entrar por ele. |
| GT-002-V1 | P3 | O relógio do HUD cobre parte do letreiro LAUNCH; o marcador de destino às vezes passa sobre a placa física. |
| GT-002-V2 | P3 | Materiais sem relevo (exigem upload). Os moradores chegaram no GT-U01. |
| GT-U01-T1 | P1 | Celular físico com o quarteirão completo: NOT RUN. O place privado está pronto; faltam o aparelho e a permissão de GT-004U-P1. [Roteiro](GT-004U-RUNBOOK.md#teste-no-celular). |
| GT-U01-B1 | P2 | Mk II cedo demais no melhor caso. Preço mantido em 300 a pedido; decisão de economia dos criadores depois de sessões reais. |
| GT-U01-V1 | P3 | **Corrigido** no GT-004-U: os vidros da galeria e da caixa ao lado dela não duplicam mais a imagem. |
| GT-U01-V2 | P3 | **Corrigido** no GT-004-U: um relógio de rua aparece desde o ponto de chegada. |
| GT-U01-V3 | P3 | O relógio do HUD cobre parte dos letreiros altos. |
| GT-U01-V4 | P3 | **Corrigido** no GT-004-U: tábuas, cintas e cantoneiras nos caixotes. |
| GT-U01-S1 | P3 | A cidade não tem som. [Lista pronta](GT-004U-RUNBOOK.md#som); produzir e enviar exige autorização. |
| GT-004U-P1 | P1 | Em uma experiência publicada, o Roblox bloqueia malhas geradas até o dono ativar "Enable Mesh / Image APIs". Sem isso aparece a versão simples, o que foi **confirmado** no place privado em 26/12. Decisão dos criadores; a alternativa definitiva é enviar os modelos como assets. |
| GT-004U-T1 | P1 | Jogador novo de verdade, sem instrução: NOT RUN. O turno só foi percorrido por script. |
| GT-004U-V1 | P3 | No celular deitado, o quadro de contratos aberto cobre metade do botão `HOLD ON`. Todo balcão é zona segura. |
| GT-004U-V2 | P3 | No celular deitado, a etiqueta do destino pode passar por cima de `BACK TO SAFETY`. |

## Subtarefas GT-002
- [x] 002.A Preflight G, gate e integração autorizada da baseline GT-001; branch dedicada.
- [x] 002.B Dispatch e terminais, rota local, UP e retorno DOWN; waypoint legível.
- [x] 002.C Máquina de estados/posse de uma carga e representação visual, falha/reset/rejoin.
- [x] 002.D Payout/reputação de sessão e upgrade de controle, validação e idempotência.
- [x] 002.E Integrar batch original de assets exatos (ver GT-002-ASSET-INTEGRATION e bindings), layer decorativa, relógios sincronizados, caixa/clip sem massa, HUD/câmera; evitar expansão.
  - Completo em 2026-12-26, com o primeiro trecho de rua de Old UPtown. Falta a aprovação visual dos criadores.
- [ ] 002.F QA D01–D12 + A01–A09, G regressão, 2 clientes, mobile, gravação de comparação e relatório/PR.
  - Feito no desktop: G, D, A, dois clientes, gravação e [relatório](qa/GT-002B-QA.md). **Aberto:** celular físico e revisão dos criadores.

## Pranchetas e tarefas de criação (biblioteca v1)
GT-001 aprovado visualmente, gate final pendente. GT-002 tem prompt revisado com preflight e referências; GT-003 permanece bloqueado pelo U-GATE (GT-U06); GT-006 tem visual pass definido. Ver [biblioteca](../references/README.md), [GT-002](../prompts/GT-002-DELIVERY.md), [GT-003](../prompts/GT-003-DUAL-FACTIONS.md) e [GT-006](../prompts/GT-006-VISUAL-PASS.md). 
Os demais detalhes/novos prompts devem indicar imagens específicas do MANIFEST. REF-006 (máquinas) é para GT-008/009 e expansão; REF-009 A–C combate e defesa para GT-007/009/010; sem implementar antecipadamente.


## Aplicação futura do canon VHS (não antecipar gates)
- GT-002: visual de caixa Roof 7 e LOCKED, balcão, placa física sincronizada e cabo/anel dentro dos props já previstos. Audit de fontes originais e qualidade de captura.
- GT-002.B/GT-U01/006: rua hero compacta, café/mercado, relógio/landmark, redes e cultura de moradores; referências VHS-01B, VHS-03C, VHS-04A/B.
- GT-007/009: contrato opcional de recuperar caixa capturada pela rede (VHS-02B); posse/recuperação/co-op, sem drop livre até gate.
- GT-008: lifts, guinchos e rotas verticais (VHS-04B); GT-012: NPC de visitante/chapters e colecionáveis VHS. Escopo e tuning a detalhar pelos gates.

GT-002 v0.2.3: biblioteca PR #5 consolidada com PR #2/#3 em `feature/gt-002-execution-ready`. Escolher lote finito na [matriz](GT-002-ASSET-INTEGRATION.md), seguir [handoff](GT-002-EXECUTION_HANDOFF.md); design READY, todos checkboxes GT002 continuam abertos. Não confundir READY do catálogo com integração e QA.

## Sequência de produção UPtown First (D-034)
Não iniciar Downtown antes da validação da cidade superior conforme [masterplan](../world/UPTOWN_MASTERPLAN.md) e [roadmap](../PROJECT_ROADMAP.md). GT002.B e o candidato GT-U01 foram entregues para revisão em 2026-12-26; GT-U02 a GT-U06 seguem PROPOSED.

| ID | Escopo | Depende |
|---|---|---|
| GT-U01 | Old UPtown quarteirão fundador interligado e first shift. **IN_REVIEW:** candidato entregue em 2026-12-26 ([QA](qa/GT-U01-QA.md)); o primeiro turno guiado chegou no [GT-004-U](qa/GT-004U-QA.md) | GT002 gate |
| GT-U02 | Upper District: ruas/terraços/rotas/novos clientes | GT-U01 + GT004-U + GT005 + sistemas necessários |
| GT-U03 | Hanging Gardens: bairro verde, contratos especializados | GT-U02 + GT007 quando necessário |
| GT-U04 | Cloud Harbor: cais, peso, infraestrutura/coop quando aprovado | GT-U03 + GT008/009 quando necessários |
| GT-U05 | Sky Capital: capital, licenças e capítulo | GT-U04 |
| GT-U06 | Gate UPtown: 5 distritos, loop, save, mobile, rede e aprovação MISTERS | GT-U05 + QA dos sistemas usados |

GT012 narrativa local superior pode ser faseada sem produzir Downtown; restante futuro. Arte, design e performance avaliados por distrito, não só no fim. A visão final de duas facções permanece. O próximo prompt é [GT-002.B UPtown First](../prompts/GT-002B-UPTOWN-FIRST.md).


## Revisão de produção — 26/12/2026
O criador encaminhou [o prompt do GT-004-U](../prompts/GT-004U-FIRST-SHIFT-MOBILE.md) em 26/12 e o candidato foi entregue para revisão no mesmo dia ([QA](qa/GT-004U-QA.md)). A [auditoria de publicação](qa/GT-ROBLOX-PUBLISH-AUDIT.md) não achou nenhuma publicação. Prioridades do ciclo: risco mobile, primeiro turno, vida e direção visual. Ver [revisão matinal](GT-U01-MORNING-REVIEW.md). Nenhuma aprovação de gates/publicação/merge inferida. Mk II a 300 temporariamente; medir sessão real antes de tuning. Não antecipar GT-U02 ou Downtown.


## Continuação após build C — D-056 (26/12/2026)
GT-005 PROPOSED/READY para execução local quando criador enviar prompt: [playtest C, persistência e preflight](../prompts/GT-005-PERSISTENCE-WORLD-PREFLIGHT.md). P1 mobile/rede/publicação real e novo jogador ainda NOT RUN no QA C; GT001-Q1 G02/G04 instáveis, GT004U-V1/V2 conflitos HUD a corrigir e retestar. Tela posterior do criador mostra executor preparando publicação privada C, não comprova conclusão; reconciliar auditoria e manter atividade isolada. GT-U02.A PROPOSED, dependente de gate C/GT005: [travessia real + primeiro ward Roofline](../prompts/GT-U02A-ROOFLINE-TRAVERSAL.md), depois Upper completo. Mapear silhueta/IDs e escoamento por setores no preflight; não expandir skyline falso como produto final. [Diretriz permanente](../world/UPTOWN_PLAYABLE_WORLD.md). Nenhum gate aprovado automaticamente.


## Produção escalável — D-SCALE-01 (26/12/2026)
Aplicar [padrão de produção](SCALABLE_PRODUCTION_STANDARD.md) em GT005 e seguintes sem invalidar o trabalho em andamento. Completar cada loop funcional e a prova de extensão antes de depender dele; manter IDs, interfaces, migrações e configs comuns às facções. Registrar polimento P2/P3 não impeditivo em lote por etapa, não interromper a expansão para microajustes; P0/P1 pertinentes, qualidade essencial, QA e segurança continuam gates. Monitorar [peso do Git](REPOSITORY_ASSET_POLICY.md) nos marcos; preservar mídia/builds, sem migração ou reescrita sem autorização. Nenhuma alteração do estado real da build publicada; sincronizar os registros mais recentes da branch C antes de começar próxima execução.


## Feedback do criador — Build C (26/12/2026)
[Relato e encaminhamento](GT-004U-CREATOR-PLAYTEST-FEEDBACK.md): direção visual de Studio positiva, tutorial confuso (GT-004U-UX-ONB: observar primeiro jogador, correção proporcional no próximo lote de QA; P1 se bloquear primeira rota), qualidade privada inferior relatada (hipótese PlainTown/GT-004U-P1, confirmar configuração e erro real). Não interromper GT005 nem fazer rework cosmético; manter gates de segurança/gameplay/mobile e seguir produção escalável. Nenhuma aprovação de teste completo/publicação nova inferida.
