# Estado do projeto

**Baseline documental:** 2026-12-26 — v0.2.5-uptown-first (decisão criativa; sem mudança de jogo)
**Situação do GT-002 (2026-12-26):** preflight do GT-001 refeito (33/33 e 46/46) e arte integrada isoladamente em `build/GravityTown-GT002.rbxlx`, sem uploads. Contratos, economia e melhoria **não começaram**: aguardam a decisão dos criadores sobre o celular físico. [Relatório](development/qa/GT-002-PREFLIGHT-QA.md).
**Fase:** GT-001 implementado e testado no Studio segundo QA do Claude; teste manual do criador positivo; vídeo v01 analisado, núcleo gravitacional aprovado visualmente. Gate técnico final pendente.
**Build Roblox:** `build/GravityLab.rbxlx` (commit declarado `ce93fd0` no PR #2), graybox, não publicado. Revisão baseada no PR #2, não integrada à main.
**Fonte de verdade para execução GT-002:** `feature/gt-002-execution-ready`, consolidada com PRs #2, #3 e #5. Main permanece sem alterações; revisão e integração definitivas exigem autorização.

| Entregável | Estado | Evidência |
|---|---|---|
| Visão UPtown/Downtown e entregas gravitacionais | READY | GDD e WORLD_BIBLE |
| Especificações e roadmap | READY | docs e backlog |
| Biblioteca visual de produção v1 | READY | references/README.md / 9 pranchas + 12 stills VHS |
| GT-001: sandbox de gravidade/ancoragem | IN_PROGRESS — aprovado visualmente, gate final pendente | [QA](development/qa/GT-001-QA.md), [runbook](development/GT-001-RUNBOOK.md), [revisão](development/GT-001-VIDEO-REVIEW.md), [vídeo](development/PROGRESS_VIDEO_LOG.md) |
| Biblioteca original UPtown (assets) | 12 modelos obrigatórios desenhados no jogo; o restante só como biblioteca | [catálogo](assets/uptown/ASSET_CATALOG.md), [extração](assets/uptown/EXTRACTION_REPORT.md) — 136 GLBs, 82 READY/54 ADAPT, 38 materiais |
| GT-002: entrega básica e evolução | IN_PROGRESS — preflight e preparação da arte feitos; entregas condicionadas ao gate GT-001 ([QA](development/qa/GT-002-PREFLIGHT-QA.md)) | [prompt](prompts/GT-002-DELIVERY.md), [handoff](development/GT-002-EXECUTION_HANDOFF.md), [integração](development/GT-002-ASSET-INTEGRATION.md) |
| UPtown grande (GT-U01–U06) | PROPOSED | [masterplan](world/UPTOWN_MASTERPLAN.md), [roadmap](PROJECT_ROADMAP.md) |
| GT-003: facções e Downtown | PROPOSED — adiado até U-GATE | prompts/GT-003-DUAL-FACTIONS.md |
| GT-004: integração multiplayer vertical slice superior | PROPOSED | Depende de GT002 e GT-U01 |
| Monetização comercial | PROPOSED | Fora do protótipo |
| Qualidade visual final | PROPOSED | prompts/GT-006-VISUAL-PASS.md, após prova do core loop |

## Decisão criativa UPtown First
Criadores determinaram em 26/12 desenvolver a cidade superior em grande escala e torná-la jogável primeiro; então descer para Downtown. Sem mudança de escopo do GT002.B: três contratos, primeira melhoria e hero strip; consulte [novo prompt](prompts/GT-002B-UPTOWN-FIRST.md) e [visão de metrópole](world/UPTOWN_MASTERPLAN.md). GT003 fica após U-GATE. Nenhuma autorização implícita para adiamento do mobile, publicação, upload ou merge; decisão específica necessária.

## Próxima tarefa
Fechar o gate de [GT-001, Issue #1](https://github.com/guisamoia1-ui/GRAVITYTOWN/issues/1) e [PR #2](https://github.com/guisamoia1-ui/GRAVITYTOWN/pull/2): núcleo aprovado no vídeo, QA 33/33 unitários e 46/46 suíte multi-cliente reportados pelo executor; validar celular físico, gravação de dois clientes/recuperação, revisar/autorizar integração. Não declarar teste não executado. Depois executar GT-002 conforme o prompt revisado (primeira entrega real terrestre, subida com carga, retorno, recompensa/upgrade de sessão). Se celular físico indisponível, registrar NOT RUN e solicitar decisão explícita dos criadores sobre gate; não iniciar expansão que depende da aprovação. Sem ciclo de polimento de graybox.

## Bloqueios e questões abertas
- **Decisão dos criadores (gate GT-001):** testar em celular físico pelo [roteiro](development/qa/GT-002-PREFLIGHT-QA.md#6-teste-em-celular-físico-gt-001-t1-para-os-criadores) ou adiar o requisito de forma explícita.
- P2 GT-001-B2: a entrada pode levar até 8 s depois de um engasgo do servidor. Correção de uma linha proposta, não aplicada por alterar o código aprovado.
- P1 GT-001-T1: celular físico (toque, alcance, leitura, conforto, FPS); vídeo v01 é de um cliente, inputs conduzidos por script segundo log. Gamepad e internet real NOT RUN. A revisão não reexecutou testes do Studio.
- P2: toque curto perdido em travamentos (QA); confirmar legibilidade da câmera na rede/tela superior em GT-002, sem remover limites de segurança. O vídeo não mostra R; retorno natural em DOWN demonstrado.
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
A entrega agora usa 12 assets-alvo obrigatórios, lote opcional condicionado e 3 terminais na topologia existente; rota local, subida e retorno, 1 upgrade. Leia [Execution Handoff](development/GT-002-EXECUTION_HANDOFF.md) e [Asset Integration](development/GT-002-ASSET-INTEGRATION.md). Situação em 2026-12-26: A01, A02, A05 e A09 PASS; A03 FAIL intermitente (GT-001-B2); A04, A06, A07, A08 e D01–D12 NOT RUN; 16 assets tiveram teste em place vazio relatado pelo produtor, não build integrada. Nada foi publicado; não fechar gate GT001 sem decisão/evidência. Não mesclar PRs #2/#3/#5 em duplicidade após integrar baseline consolidada.
