# GT-W01 / Q, The Divide — resumo para a próxima fase

**Resoluções provisórias da Alpha (D-WORLD-01):** 1) rep neutra à própria facção sem eliminar pré-requisitos de rank; 2) acesso apenas neutral e retorno à própria cidade, sem circulação rival irrestrita; 3) manter escolha única, D-016 final aberta; 4) ZIP único final conforme D-FAST-02. O despacho Q–S especifica arquitetura e aceite. Não pedir decisões intermediárias locais. As perguntas abaixo são registro histórico.

> **D-FAST-02 / D-WORLD-01 — direção atual, após P (29/12/2026):** fases 1–3 implementadas localmente; próxima fila **Q–S World Alpha**, autorizada para execução local isolada após o despacho do criador, sem revisão intermediária. [Despacho](../prompts/GT-W-AUTONOMOUS-Q-S-WORLD-ALPHA.md) · [Padrão enxuto](PRODUCTION_EFFICIENCY_V2.md) · [Revisão P](GT-D-REVIEW-WORLD-ALPHA.md). Prevalece sobre esperas de gate para início local de Q–S e cadência antiga de QA/vídeos/builds. U/D/W-GATE externos pendentes; não publicar, settings/API, DataStore real, gastos, merge main ou exclusão. P0/P1 crítico local bloqueia dependência. Um ZIP final, vídeo curto se viável. Fase 5 T+ ainda não iniciada.

**Só planejamento, 29/12/2026.** Nada daqui existe no jogo. A fase 4 começa com uma ordem nova dos criadores. Escopo de direção: [fases 3 a 5](PHASES-3-5-PRODUCTION_PLAN.md).

## O que a build P já deixa pronto
- **Lados como dados.** `Regions.luau` diz quais distritos são de cada lado. Licença, contrato, equipamento, página e missão já carregam o lado.
- **Bairro novo = uma planta e um arquivo de dados.** Chão, redes, guia, recuperação, arte por aproximação e testes vêm junto.
- **O lugar da porta.** Em Dropgate há um portão fechado, a oeste, com a placa de The Divide. Uptown fica acima e a oeste. Nenhum marcador aponta para lá.
- **O perfil guarda um lado só.** Cruzar a fronteira não precisa mudar nada nele.

## O que Q precisa mudar
| Tema | Hoje | Para Q |
|---|---|---|
| Regiões | duas, e todo bairro é de uma | uma terceira, neutra. O guia passa a ligar as três |
| Teste "The Divide is closed" | exige que nenhuma rua una os lados | passa a exigir que só The Divide una |
| Contratos | o servidor recusa trabalho do outro lado | trabalho neutro, aceito pelos dois, com pagamento e reputação declarados |
| Arte de longe | só a do próprio lado, para caber em 25 MB na entrada | quem cruza precisa ver a silhueta do outro. Medir antes de desenhar |
| Voltar à segurança | leva ao último ponto do próprio lado | três pontos na ponte, e a volta para casa sempre possível |

## Decisões dos criadores antes de começar
1. **Reputação do trabalho neutro:** conta para o próprio lado ou é uma terceira barra? Proposta: conta para o próprio lado, sem barra nova.
2. **Até onde se entra no outro lado?** Proposta: só The Divide nesta etapa. Visitar a cidade rival fica para depois.
3. **Trocar de lado (D-016):** Q não precisa disso, mas é onde a pergunta vai aparecer para o jogador.
4. **Guardar as builds compactadas** (GT-D-F1). A P tem cerca de 100 MB; com mais três espaços passaria do limite do GitHub. Em zip, tem 31 MB.

## Ordem sugerida
1. Região neutra vazia, com o guia e os testes das três regiões.
2. Bridge Market, com a entrada dos dois lados e um contrato neutro.
3. Inspection Bridge e Lift Exchange, com a subida e a descida com redes.
4. Página de história dos dois lados sobre o mesmo encontro.

**Fora de Q:** combate, sabotagem, cooperação, veículos e comércio real.
