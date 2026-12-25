# Estado do projeto

**Baseline documental:** 2026-12-25 — v0.2.0-gravity-lab  
**Fase:** Fundação de design e biblioteca visual concluídas; GT-001 implementado, testado no Studio e jogado pelo criador, que relatou inversão e ancoragem funcionando. Aguardando análise do vídeo e revisão do PR.  
**Build Roblox:** `build/GravityLab.rbxlx`, protótipo graybox (commit `ce93fd0`). Não publicado.  
**Fonte de verdade:** branch main deste repositório.

| Entregável | Estado | Evidência |
|---|---|---|
| Visão UPtown/Downtown e entregas gravitacionais | READY | GDD e WORLD_BIBLE |
| Especificações e roadmap | READY | docs e backlog |
| Biblioteca visual de produção v1 | READY | references/README.md / 9 pranchas |
| GT-001: sandbox de gravidade/ancoragem | IN_PROGRESS (testado no Studio e pelo criador; falta o gate) | [QA](development/qa/GT-001-QA.md), [runbook](development/GT-001-RUNBOOK.md), [vídeo](development/PROGRESS_VIDEO_LOG.md) |
| GT-002: entrega básica e evolução | PROPOSED | prompts/GT-002-DELIVERY.md; depende de gate GT-001 |
| GT-003: facções e distritos | PROPOSED | prompts/GT-003-DUAL-FACTIONS.md; depende de GT-002 |
| GT-004: integração multiplayer vertical slice | PROPOSED | Depende de GT-003 |
| Monetização comercial | PROPOSED | Fora do protótipo |
| Qualidade visual final | PROPOSED | prompts/GT-006-VISUAL-PASS.md, após prova do core loop |

## Próxima tarefa
**Fechar o gate do GT-001** ([Issue #1](https://github.com/guisamoia1-ui/GRAVITYTOWN/issues/1)): analisar o [vídeo](development/PROGRESS_VIDEO_LOG.md), testar em um celular físico e revisar o PR. O criador já relatou sucesso na inversão gravitacional e na ancoragem. GT-002 só começa depois da aprovação.

## Bloqueios e questões abertas
- Fluxo confirmado: código versionado em `src/`, place gerado por `tools/build-place.ps1`. Rojo não é usado nem foi validado.
- Física medida no Studio, com G01–G15 no relatório de QA. Diversão, desempenho em celular e jogo pela internet ainda não: os parâmetros continuam hipóteses de tuning.
- Nomes de produto e nomes de distritos/equipamentos são working names. GRAVITYTOWN é nome do repositório/projeto; UPtown e Downtown são áreas do universo.
- Repositório público. Não subir informações privadas ou segredos.
- Evidências de novas fitas/prints serão avaliadas quando compartilhadas, não presumidas.

## Próxima atualização
Registrar commit/PR, build, método de teste, resultados, screenshots/vídeos autorizados (ou links/referências não confidenciais), erros encontrados e próxima tarefa. Cada sessão começa lendo este arquivo.

## Biblioteca visual v1
[references/README.md](references/README.md): 9 PNG originais, 36 quadrantes e textos de produção. Próximos prompts usam referências exatas; não alterar escopo de GT-001. Aguardar gravação/prints, commit e testes reais do Claude para revisar. Conceitos não são modelos/funcionalidades verificadas.

## Arquivo de evolução
[Política de gravação](development/PROGRESS_VIDEO_ARCHIVE.md), [log](development/PROGRESS_VIDEO_LOG.md) e diretório progress-videos/. Preservar clipes anteriores para revisão e futuros edits de antes/depois. Primeiro MP4: GT-001, 2026-12-25.
