# GRAVITYTOWN — MISTERS Studio

> Gravity doesn't pick a side. You do.

**RPG multiplayer original de entregas gravitacionais para Roblox.** Duas civilizações na mesma estrutura vertical: UPtown, organizada e próspera, e Downtown, rebelde e clandestina. O jogador escolhe uma facção, domina a inversão gravitacional, transporta cargas, conquista reputação, desbloqueia distritos e disputa rotas. O foco é **habilidade + progressão + descoberta**, não um clicker.

## Comece aqui

| Arquivo | Uso |
|---|---|
| [PROJECT_STATUS.md](PROJECT_STATUS.md) | Estado REAL atual, próxima tarefa e bloqueios |
| [CLAUDE.md](CLAUDE.md) | Instruções permanentes para execução no Claude |
| [AGENTS.md](AGENTS.md) | Contrato de trabalho para qualquer agente/desenvolvedor |
| [GAME_DESIGN_DOCUMENT.md](GAME_DESIGN_DOCUMENT.md) | Visão, loop, experiência, escopo e prioridades |
| [WORLD_BIBLE.md](WORLD_BIBLE.md) | Universo, história, facções e cânone |
| [DECISION_LOG.md](DECISION_LOG.md) | Decisões, hipóteses e pendências |
| [PROJECT_ROADMAP.md](PROJECT_ROADMAP.md) | Fases com gates verificáveis |
| [CHANGELOG.md](CHANGELOG.md) | Histórico de mudanças |
| [development/BACKLOG.md](development/BACKLOG.md) | Tarefas ordenadas com dependências |
| [prompts/GT-001-PROTOTYPE.md](prompts/GT-001-PROTOTYPE.md) | Primeiro prompt de implementação |
| [development/GT-001-RUNBOOK.md](development/GT-001-RUNBOOK.md) | Abrir, jogar e testar o protótipo Gravity Lab |
| [development/MASTER-PROGRESSION.md](development/MASTER-PROGRESSION.md) | **Onde estamos no MASTER HANDOFF 03** e qual é a próxima etapa |
| [development/qa/GT-M03-S061-QA.md](development/qa/GT-M03-S061-QA.md) | Capital Viva, a reforma da Ilha 1: o que mudou, testes, números e o que falta (S06.1) |
| [development/qa/GT-M03-S06-QA.md](development/qa/GT-M03-S06-QA.md) | O gate anterior da Ilha 1 (S06) |
| [development/qa/GT-M03-S00-QA.md](development/qa/GT-M03-S00-QA.md) | O mesmo, da etapa anterior (S00) |
| [development/GT-RESET-03-PLAYTEST.md](development/GT-RESET-03-PLAYTEST.md) | **Jogar a build atual**, com o ZIP da S06.1, 15 a 25 min |
| [development/qa/GT-RESET-03-QA.md](development/qa/GT-RESET-03-QA.md) | O que foi pedido, o que ficou pronto, testes e desempenho |
| [world/GT-RESET03-LIVING-ISLAND.md](world/GT-RESET03-LIVING-ISLAND.md) | O que se faz em cada uma das 21 praças, Instituto, evento e índice |
| [development/GT-RESET-02-PLAYTEST.md](development/GT-RESET-02-PLAYTEST.md) | Playtest da GT-RESET-02, 10 a 15 min |
| [development/qa/GT-RESET-02-QA.md](development/qa/GT-RESET-02-QA.md) | Pranchas e jogo lado a lado, na GT-RESET-02 |
| [world/GT-RESET02-GRAVITY-TOWN-RING.md](world/GT-RESET02-GRAVITY-TOWN-RING.md) | Planta técnica da ilha em anel e do Instituto |
| [development/GT-RESET-01-PLAYTEST.md](development/GT-RESET-01-PLAYTEST.md) | Playtest das regras (GT-RESET-01), 15 a 20 min |
| [development/qa/GT-001-QA.md](development/qa/GT-001-QA.md) | Resultados de teste do protótipo |
| [development/qa/GT-B02-T2AX1-QA.md](development/qa/GT-B02-T2AX1-QA.md) | Resultados de teste da build atual, com antes e depois |
| [build/BUILD_MANIFEST.md](build/BUILD_MANIFEST.md) | Todas as builds, com hash e como refazer |
| [development/TESTING.md](development/TESTING.md) | Testes e evidências obrigatórias |
| [development/TECHNICAL_ARCHITECTURE.md](development/TECHNICAL_ARCHITECTURE.md) | Arquitetura proposta e limites técnicos |

## Sistemas de jogo
- [Gravidade e mobilidade](systems/GRAVITY.md)
- [Entregas e contratos](systems/DELIVERY.md)
- [Facções, reputação e progressão](systems/FACTIONS_PROGRESSION.md)
- [Equipamentos e upgrades](systems/EQUIPMENT.md)
- [Multiplayer, combate e eventos](systems/MULTIPLAYER_COMBAT.md)
- [Economia e monetização](systems/ECONOMY_MONETIZATION.md)
- [UI, tutorial e acessibilidade](systems/PLAYER_EXPERIENCE.md)
- [Mapa vertical e distritos](world/DISTRICTS.md)
- [Uptown jogável: mapa e conexões dos 16 bairros](world/UPTOWN_TOPOLOGY.md)
- [Downtown, projeto: mapa e conexões dos 12 bairros](world/DOWNTOWN_TOPOLOGY.md)
- [Direção artística e narrativa audiovisual](world/ART_DIRECTION.md)

## Fluxo oficial

1. Ler o status, o documento mestre e as especificações relevantes antes de alterar qualquer coisa.
2. Trabalhar em uma tarefa GT-ID, com branch dedicada e critérios de aceite.
3. Implementar em fases pequenas, testar, registrar evidências e problemas.
4. Atualizar documentação e status; abrir PR para revisão.
5. Somente após verificação e integração, marcar como concluído.

A branch main é a fonte oficial do projeto. Uma conversa isolada não é a memória permanente do jogo. A build jogável atual é a L (GT-U07): Uptown inteira, com 16 bairros, testada no Studio e à espera do U-GATE. Downtown existe só como projeto. Repositório público: não incluir segredos, credenciais, dados pessoais, vídeos-fonte privados ou material não autorizado.

## Biblioteca oficial de referências visuais

**[references/README.md](references/README.md)** — pranchas ORIGINAIS de ambientes, equipamentos, personagens, cargas, máquinas de transporte e infraestrutura. [Galeria visual](references/REFERENCE_CATALOG.md) e [briefs de produção](references/PRODUCTION_BRIEFS.md). TODO prompt de criação artística deve apontar os IDs/caminhos/painéis exatos. A qualidade desejada é RPG realistic-stylized com avatares Roblox, não realismo humano nem assets genéricos. A task GT-001 em andamento permanece funcional/graybox; [GT-002](prompts/GT-002-DELIVERY.md), [GT-003](prompts/GT-003-DUAL-FACTIONS.md) e [GT-006](prompts/GT-006-VISUAL-PASS.md) estão planejadas com referências obrigatórias, bloqueadas pelos gates.

## Histórico audiovisual do desenvolvimento
[progress-videos/](progress-videos/) — preservar capturas reais datadas e versionadas de cada milestone. [Política](development/PROGRESS_VIDEO_ARCHIVE.md) e [log](development/PROGRESS_VIDEO_LOG.md). Enviar cada gravação simples primeiro ao criador para revisão, e depois arquivar para futuros edits de antes/depois. Vídeos: GT-001 (2026-12-25) e GT-002.B (2026-12-26).
