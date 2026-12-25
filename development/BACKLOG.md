# Backlog primário

| ID | Prioridade | Estado inicial | Tarefa | Depende |
|---|---|---|---|---|
| GT-001 | P0 | IN_PROGRESS | Gravity Lab: clock, selective forces, anchor, recovery, HUD/actions, 2 clients | Fundação |
| GT-002 | P0 | PROPOSED | Delivery Loop: pickup→flight→deliver, cargo, gancho básico, payout idempotente, upgrade | GT-001 gate |
| GT-003 | P0 | PROPOSED | Dual Factions: seleção, dois hubs, rotas por lado, reputação e fronteira | GT-002 gate |
| GT-004 | P0 | PROPOSED | Vertical Slice: onboarding, multiplayer, sistemas integrados, mobile/perf, QA | GT-003 gate |
| GT-005 | P0 | PROPOSED | Persistência versionada/segura, migrações e transações de progressão | Loop validado |
| GT-006 | P1 | PROPOSED | Polimento visual dos hubs e audio/VFX original/feedback | GT-004 |
| GT-007 | P1 | PROPOSED | Contratos expressos, frágeis/pesados, diversidade e balanceamento | GT-004/005 |
| GT-008 | P1 | PROPOSED | Mapa expandido Upper/Rust, streaming e rotas de retorno | GT-004/006 |
| GT-009 | P1 | PROPOSED | Coop cargo/rescue, objective permissions | GT-004/005 |
| GT-010 | P1 | PROPOSED | Zonas PvE/opt-in PvP e combate gravitacional; anti-grief | GT-004/005 |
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

## Gestão
Issue e PR referenciam GT-ID. Detalhar critérios a cada fase, não começar item PROPOSED antes da dependência. Bug fix pode ser aberto separadamente com severidade e ligação. Não mover checkboxes sem teste; não criar dezenas de tickets sem contexto. Reavaliar prioridades com feedback do usuário e build real.

Situação em 2026-12-25: 001.A a 001.E demonstradas no Studio, com evidência por critério em [qa/GT-001-QA.md](qa/GT-001-QA.md). Em 001.F falta o gate: playtest dos criadores, incluindo celular físico. GT-002 continua bloqueado até lá.

Pendências abertas pelo GT-001:
| ID | Severidade | Pendência |
|---|---|---|
| GT-001-B1 | P2 | Um toque curto pode se perder quando o servidor ou o cliente trava naquele instante (repro no relatório de QA). |
| GT-001-T1 | P1 | Playtest em celular físico: conforto, alcance do polegar e FPS. |
| GT-001-T2 | P2 | Teste com gamepad físico. |

## Pranchetas e tarefas de criação (biblioteca v1)
GT-001 em execução segundo relato do criador; manter escopo e verificar gate (REF-008 D apenas contexto visual). GT-002 e GT-003 têm prompts preparados, bloqueados pelos gates anteriores; GT-006 tem visual pass definido. Ver [biblioteca](../references/README.md), [GT-002](../prompts/GT-002-DELIVERY.md), [GT-003](../prompts/GT-003-DUAL-FACTIONS.md) e [GT-006](../prompts/GT-006-VISUAL-PASS.md). 
Os demais detalhes/novos prompts devem indicar imagens específicas do MANIFEST. REF-006 (máquinas) é para GT-008/009 e expansão; REF-009 A–C combate e defesa para GT-007/009/010; sem implementar antecipadamente.
