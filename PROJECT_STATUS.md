# Estado do projeto

**Baseline:** 2026-12-26 — v0.3.0-old-uptown
**Situação:** o GT-002.B está implementado e testado no Studio, e **aguarda a revisão da experiência pelos criadores**. O jogo tem três contratos, carga com trava, Credits e Reputação de sessão, a primeira melhoria e o primeiro trecho de Old UPtown. [QA](development/qa/GT-002B-QA.md) · [como jogar](development/GT-002-RUNBOOK.md) · [vídeos](development/PROGRESS_VIDEO_LOG.md)
**Build atual:** `build/GravityTown-GT002.rbxlx`, SHA-256 `9cd8954a…`, código do commit `80eed8f`. Não publicada no Roblox.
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
| UPtown grande (GT-U01–U06) | PROPOSED | [masterplan](world/UPTOWN_MASTERPLAN.md), [roadmap](PROJECT_ROADMAP.md) |
| GT-003: facções e Downtown | PROPOSED — adiado até U-GATE | prompts/GT-003-DUAL-FACTIONS.md |
| GT-004: integração multiplayer vertical slice superior | PROPOSED | Depende de GT002 e GT-U01 |
| Monetização comercial | PROPOSED | Fora do protótipo |
| Qualidade visual final | PROPOSED | prompts/GT-006-VISUAL-PASS.md, após prova do core loop |

## Decisão criativa UPtown First
Criadores determinaram em 26/12 desenvolver a cidade superior em grande escala e torná-la jogável primeiro; então descer para Downtown. Sem mudança de escopo do GT002.B: três contratos, primeira melhoria e hero strip; consulte [novo prompt](prompts/GT-002B-UPTOWN-FIRST.md) e [visão de metrópole](world/UPTOWN_MASTERPLAN.md). GT003 fica após U-GATE. O adiamento do celular físico foi autorizado depois (D-035). Publicação, upload e merge continuam exigindo decisão específica.

## Próxima tarefa
**Dos criadores:** jogar a build pelo [playtest de 6 minutos](development/GT-002-RUNBOOK.md#playtest-de-6-minutos), ver os vídeos e aprovar ou pedir mudanças. O GT-U01 não começa antes disso.

## Bloqueios e questões abertas
- **Decisões para a revisão:** manter o Local limitado a um por virada (D-037)? O Mk II em cerca de 2 min no melhor caso está cedo demais?
- P1 GT-001-T1: celular físico **NOT RUN**, adiado para o primeiro playtest privado completo (D-035). A cidade tem cerca de 4 vezes mais triângulos que a cena anterior, então o celular é o maior risco técnico.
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
