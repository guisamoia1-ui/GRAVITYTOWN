# Estado do projeto

**Baseline documental:** 2026-12-25 — v0.2.2-vhs-canon (revisão, sem alterar a build)
**Fase:** GT-001 implementado e testado no Studio segundo QA do Claude; teste manual do criador positivo; vídeo v01 analisado, núcleo gravitacional aprovado visualmente. Gate técnico final pendente.
**Build Roblox:** `build/GravityLab.rbxlx` (commit declarado `ce93fd0` no PR #2), graybox, não publicado. Revisão baseada no PR #2, não integrada à main.
**Fonte de verdade:** branch main após integração autorizada; enquanto PR #2 aberto, consultar sua branch e este PR de revisão documental.

| Entregável | Estado | Evidência |
|---|---|---|
| Visão UPtown/Downtown e entregas gravitacionais | READY | GDD e WORLD_BIBLE |
| Especificações e roadmap | READY | docs e backlog |
| Biblioteca visual de produção v1 | READY | references/README.md / 9 pranchas + 12 stills VHS |
| GT-001: sandbox de gravidade/ancoragem | IN_PROGRESS — aprovado visualmente, gate final pendente | [QA](development/qa/GT-001-QA.md), [runbook](development/GT-001-RUNBOOK.md), [revisão](development/GT-001-VIDEO-REVIEW.md), [vídeo](development/PROGRESS_VIDEO_LOG.md) |
| GT-002: entrega básica e evolução | READY para preflight; implementação condicionada ao gate GT-001 | [prompt revisado](prompts/GT-002-DELIVERY.md) |
| GT-003: facções e distritos | PROPOSED | prompts/GT-003-DUAL-FACTIONS.md; depende de GT-002 |
| GT-004: integração multiplayer vertical slice | PROPOSED | Depende de GT-003 |
| Monetização comercial | PROPOSED | Fora do protótipo |
| Qualidade visual final | PROPOSED | prompts/GT-006-VISUAL-PASS.md, após prova do core loop |

## Próxima tarefa
Fechar o gate de [GT-001, Issue #1](https://github.com/guisamoia1-ui/GRAVITYTOWN/issues/1) e [PR #2](https://github.com/guisamoia1-ui/GRAVITYTOWN/pull/2): núcleo aprovado no vídeo, QA 33/33 unitários e 46/46 suíte multi-cliente reportados pelo executor; validar celular físico, gravação de dois clientes/recuperação, revisar/autorizar integração. Não declarar teste não executado. Depois executar GT-002 conforme o prompt revisado (primeira entrega real terrestre, subida com carga, retorno, recompensa/upgrade de sessão). Se celular físico indisponível, registrar NOT RUN e solicitar decisão explícita dos criadores sobre gate; não iniciar expansão que depende da aprovação. Sem ciclo de polimento de graybox.

## Bloqueios e questões abertas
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
[Catálogo VHS primário](references/VHS_UPTOWN_CANON.md): 12 fotogramas das quatro fitas, mapeamento de design e mecânicas por gate. GT-002 revisado antes de ser enviado ao executor: Roof 7, clip LOCKED, âncora e sinalização diegética dentro do mesmo pequeno escopo. Nenhuma build/QA alterada; cidade, resgate de caixas e máquinas permanecem no roadmap. Fonte 3D das fitas não verificada; Claude deve auditar reuso autorizado.

## Arquivo de evolução
[Política](development/PROGRESS_VIDEO_ARCHIVE.md), [log](development/PROGRESS_VIDEO_LOG.md). Primeiro MP4 está arquivado na branch GT-001 do PR #2. Preserve o original; GT-002 repete abrigo → launch → upper dock → retorno para comparação e envia o vídeo real primeiro ao criador.
