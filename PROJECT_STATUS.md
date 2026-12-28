# Estado do projeto

**Baseline:** 2026-12-26 — v0.4.0-clockgate-square (branch `feature/gt-u01-old-uptown`)
**Situação:** duas etapas prontas para a revisão dos criadores, nenhuma aprovada ainda. **Comece pelo [relatório da noite](development/qa/GT-OVERNIGHT-HANDOFF.md).**
- **GT-U01, candidato:** o quarteirão fundador de Old UPtown, com praça do relógio, mercado, galeria, mirante e cinco contratos. [QA](development/qa/GT-U01-QA.md) · [como jogar](development/GT-U01-RUNBOOK.md)
- **GT-002.B:** o loop de entregas e a primeira rua. [QA](development/qa/GT-002B-QA.md) · [como jogar](development/GT-002-RUNBOOK.md)

**Build atual:** `build/GravityTown-GTU01-preview.rbxlx`, SHA-256 `621f3602…`, código do commit `89699bc`. Não publicada no Roblox.
**Checkpoint A:** `build/GravityTown-GT002.rbxlx`, SHA-256 `9cd8954a…`, tag `gt-002b-checkpoint-a`. Preservada sem alteração.
**Build histórica:** `build/GravityLab.rbxlx` (GT-001), SHA-256 `742e16f2…`, preservada sem alteração.
**Não testado:** celular físico, gamepad e experiência publicada. Nada disso está aprovado.
**Fonte de verdade para execução GT-002:** `feature/gt-002-execution-ready`, consolidada com PRs #2, #3 e #5. Main permanece sem alterações; revisão e integração definitivas exigem autorização.

| Entregável | Estado | Evidência |
|---|---|---|
| Visão UPtown/Downtown e entregas gravitacionais | READY | GDD e WORLD_BIBLE |
| Especificações e roadmap | READY | docs e backlog |
| Biblioteca visual de produção v1 | READY | references/README.md / 9 pranchas + 12 stills VHS |
| GT-001: sandbox de gravidade/ancoragem | Aprovado visualmente; regressão 46/46. Celular físico adiado (D-035), ainda NOT RUN | [QA](development/qa/GT-001-QA.md), [runbook](development/GT-001-RUNBOOK.md), [revisão](development/GT-001-VIDEO-REVIEW.md), [vídeo](development/PROGRESS_VIDEO_LOG.md) |
| Biblioteca original UPtown (assets) | 12 modelos obrigatórios e recortes opcionais em jogo; o restante só como biblioteca | [catálogo](assets/uptown/ASSET_CATALOG.md), [extração](assets/uptown/EXTRACTION_REPORT.md) — 136 GLBs, 82 READY/54 ADAPT, 38 materiais |
| GT-002: entrega básica e evolução | IN_REVIEW — implementado e testado no Studio; falta a revisão dos criadores | [QA](development/qa/GT-002B-QA.md), [runbook](development/GT-002-RUNBOOK.md), [prompt](prompts/GT-002B-UPTOWN-FIRST.md) |
| GT-U01: quarteirão fundador de Old UPtown | IN_REVIEW, candidato — implementado e testado no Studio; falta a revisão dos criadores | [QA](development/qa/GT-U01-QA.md), [runbook](development/GT-U01-RUNBOOK.md), [vídeo](development/PROGRESS_VIDEO_LOG.md), [PR 7](https://github.com/guisamoia1-ui/GRAVITYTOWN/pull/7) |
| UPtown grande (GT-U02–U06) | PROPOSED | [masterplan](world/UPTOWN_MASTERPLAN.md), [roadmap](PROJECT_ROADMAP.md) |
| GT-003: facções e Downtown | PROPOSED — adiado até U-GATE | prompts/GT-003-DUAL-FACTIONS.md |
| GT-004: integração multiplayer vertical slice superior | PROPOSED | Depende de GT002 e GT-U01 |
| Monetização comercial | PROPOSED | Fora do protótipo |
| Qualidade visual final | PROPOSED | prompts/GT-006-VISUAL-PASS.md, após prova do core loop |

## Decisão criativa UPtown First
Criadores determinaram em 26/12 desenvolver a cidade superior em grande escala e torná-la jogável primeiro; então descer para Downtown. Sem mudança de escopo do GT002.B: três contratos, primeira melhoria e hero strip; consulte [novo prompt](prompts/GT-002B-UPTOWN-FIRST.md) e [visão de metrópole](world/UPTOWN_MASTERPLAN.md). GT003 fica após U-GATE. O adiamento do celular físico foi autorizado depois (D-035). Publicação, upload e merge continuam exigindo decisão específica.

## Próxima tarefa
**Dos criadores:** jogar a build do GT-U01 pelo [playtest de 5 minutos](development/GT-U01-RUNBOOK.md#playtest-de-5-minutos), ver o vídeo e aprovar ou pedir mudanças. Nenhum bairro ou sistema novo começa antes disso.
**Depois:** há uma [proposta para a etapa seguinte](development/GT-NEXT-UPTOWN-BRIEF.md), ainda não iniciada.

## Bloqueios e questões abertas
- **Decisões para a revisão:** autorizar um place privado para testar no celular? Manter o Mk II a 300 Credits, que hoje saem em 51 s no melhor caso?
- P1 GT-001-T1: celular físico **NOT RUN**, adiado para o primeiro playtest privado completo (D-035). O GT-U01 tem cerca do dobro da geometria do GT-002.B, então o celular é o maior risco técnico.
- P1 GT-002-T1: experiência publicada e internet real NOT RUN. Exige autorização para publicar em modo privado.
- P2 GT-001-T2: gamepad físico NOT RUN. P2 GT-001-B1: toque curto pode se perder em travamentos.
- P2 GT-002-UX1: espera de até 45 s em Roof 7 para quem sobe logo na virada.
- Credits, Reputação e Mk II acabam quando o jogador sai: salvar é do GT-005.
- Ritmo 60/60 e diversão/ganhos/min ainda hipóteses. Evitar espera passiva: rota local acessível em ambas fases, planejamento e objetivos de retorno. Medir no GT-002.
- Fluxo confirmado no PR #2: código versionado em src/, place gerado com tools/build-place.ps1; Rojo não validado. Não alterar apenas o gerado.
- Nomes provisórios, repositório público, proteger dados e segredos. Não publicar experiência ou monetização sem autorização.

## Próxima atualização
Registrar commit/PR, build, método, resultados, evidências autorizadas, erros, tuning e próxima ação. Cada sessão começa lendo este arquivo.

## Biblioteca visual v1
[references/README.md](references/README.md): 9 PNG originais, 36 quadrantes. GT-002 utiliza referências 001/004/005/008/009 por quadrante; graybox permanece para testar rotas, poucos props de produção preparados desde conceitos. Não confundir conceito com asset já validado.

## Canon visual UPtown (novo)
[Catálogo VHS primário](references/VHS_UPTOWN_CANON.md): 12 fotogramas das quatro fitas, mapeamento de design e mecânicas por gate. GT-002 revisado antes de ser enviado ao executor: Roof 7, clip LOCKED, âncora e sinalização diegética dentro do mesmo pequeno escopo. Nenhuma build/QA alterada; cidade, resgate de caixas e máquinas permanecem no roadmap. Fonte original extraída pelo produtor (PR #5); GLBs, manifestos e geradores agora versionados, .blend não está no GitHub. Ver matriz de integração e distinguir READY de teste runtime. Nada de importar biblioteca inteira.

## Arquivo de evolução
[Política](development/PROGRESS_VIDEO_ARCHIVE.md), [log](development/PROGRESS_VIDEO_LOG.md). Primeiro MP4 está arquivado na branch GT-001 do PR #2. Preserve o original; GT-002 repete abrigo → launch → upper dock → retorno para comparação e envia o vídeo real primeiro ao criador.

## Handoff GT-002
A entrega agora usa 12 assets-alvo obrigatórios, lote opcional condicionado e 3 terminais na topologia existente; rota local, subida e retorno, 1 upgrade. Leia [Execution Handoff](development/GT-002-EXECUTION_HANDOFF.md) e [Asset Integration](development/GT-002-ASSET-INTEGRATION.md). Situação em 2026-12-26: G, D e A executados na build integrada, com PASS no desktop e NOT RUN no celular físico ([QA](development/qa/GT-002B-QA.md)). Nada foi publicado. Não mesclar PRs #2/#3/#5 em duplicidade após integrar baseline consolidada.


## Revisão matinal — 26/12/2026
Consultar [revisão](development/GT-U01-MORNING-REVIEW.md) e [prompt GT-004-U First Shift + Mobile Readiness](prompts/GT-004U-FIRST-SHIFT-MOBILE.md). O criador relatou possível autorização de publicação por terceiro após a sessão noturna: **estado Roblox atual UNKNOWN**; “não publicada” acima refere-se ao último relatório do executor, não à confirmação ao vivo. Auditar em modo somente leitura, sem republicação ou troca de permissões/visibilidade. Gate anterior continua IN_REVIEW. Ao enviar o prompt, desenvolver candidato isolado, sem aprovação implícita/publicação; mobile físico/rede real continuam NOT RUN até prova.
