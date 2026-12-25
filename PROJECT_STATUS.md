# Estado do projeto

**Baseline documental:** 2026-12-25 — v0.1.1-visual-reference  
**Fase:** Fundação de design e biblioteca visual concluídas; GT-001 implementado e testado no Studio, aguardando playtest dos criadores e revisão do PR.  
**Build Roblox:** `build/GravityLab.rbxlx`, protótipo graybox. Não publicado.  
**Fonte de verdade:** branch main deste repositório.

| Entregável | Estado | Evidência |
|---|---|---|
| Visão UPtown/Downtown e entregas gravitacionais | READY | GDD e WORLD_BIBLE |
| Especificações e roadmap | READY | docs e backlog |
| Biblioteca visual de produção v1 | READY | references/README.md / 9 pranchas |
| GT-001: sandbox de gravidade/ancoragem | IN_PROGRESS (testado no Studio; falta o gate) | [QA](development/qa/GT-001-QA.md), [runbook](development/GT-001-RUNBOOK.md) |
| GT-002: entrega básica e evolução | PROPOSED | prompts/GT-002-DELIVERY.md; depende de gate GT-001 |
| GT-003: facções e distritos | PROPOSED | prompts/GT-003-DUAL-FACTIONS.md; depende de GT-002 |
| GT-004: integração multiplayer vertical slice | PROPOSED | Depende de GT-003 |
| Monetização comercial | PROPOSED | Fora do protótipo |
| Qualidade visual final | PROPOSED | prompts/GT-006-VISUAL-PASS.md, após prova do core loop |

## Próxima tarefa
**Fechar o gate do GT-001** ([Issue #1](https://github.com/guisamoia1-ui/GRAVITYTOWN/issues/1)): os criadores jogam o [roteiro de 3 minutos](development/GT-001-RUNBOOK.md#roteiro-de-3-minutos), testam em um celular físico, gravam um ciclo com dois clientes e revisam o PR. GT-002 só começa depois disso.

## Bloqueios e questões abertas
- Fluxo confirmado: código versionado em `src/`, place gerado por `tools/build-place.ps1`. Rojo não é usado nem foi validado.
- Física medida no Studio. Diversão, desempenho em celular e jogo pela internet ainda não: os parâmetros continuam hipóteses de tuning.
- Nomes de produto e nomes de distritos/equipamentos são working names. GRAVITYTOWN é nome do repositório/projeto; UPtown e Downtown são áreas do universo.
- Repositório público. Não subir informações privadas ou segredos.
- Evidências de novas fitas/prints serão avaliadas quando compartilhadas, não presumidas.

## Próxima atualização
Registrar commit/PR, build, método de teste, resultados, screenshots/vídeos autorizados (ou links/referências não confidenciais), erros encontrados e próxima tarefa. Cada sessão começa lendo este arquivo.

## Biblioteca visual v1
[references/README.md](references/README.md): 9 PNG originais, 36 quadrantes e textos de produção. Próximos prompts usam referências exatas; não alterar escopo de GT-001. Aguardar gravação/prints, commit e testes reais do Claude para revisar. Conceitos não são modelos/funcionalidades verificadas.
