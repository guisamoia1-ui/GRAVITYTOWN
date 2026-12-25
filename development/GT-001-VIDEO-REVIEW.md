# GT-001 — Revisão do vídeo v01 e decisão de avanço (2026-12-25)

## Veredito
**APROVADO VISUALMENTE para a mecânica central; gate técnico pendente.** O vídeo de 1:27,5, 1354×762, 60 fps, sem áudio, demonstra a fantasia de gravidade DOWN/UP, segurar antes e durante a virada, soltar, alcançar/pousar na Upper Dock e voltar naturalmente em DOWN. O criador também relatou teste manual positivo. A revisão não é execução independente do Studio, benchmark, confirmação de código/segurança nem prova de que um novato compreendeu a mecânica.

Fonte: MP4 compartilhado pelo criador; conteúdo e metadados compatíveis com o [vídeo v01 arquivado por Claude](../progress-videos/2026-12-25_GT-001_ce93fd0_v01_gravity-test.mp4) no PR #2 (commit de build declarado ce93fd0, hash no QA). Não se fez comparação binária entre as cópias. Segundo o [log](PROGRESS_VIDEO_LOG.md), a gravação foi um playtest real com inputs e câmera conduzidos por script, um cliente, não vídeo simulado; não demonstra descoberta ou habilidade de um iniciante.

## Observações com timestamp aproximado
| Tempo | Observado | Julgamento |
|---|---|---|
| 00:00–00:07 | Abrigo Safe Zone, chão estável, Launch pad, HUD DOWN com contagem regressiva e R Back to Safety | Bom: orientação espacial, botão de emergência e previsão |
| 00:07–00:21 | E HOLD ON → LET GO, indicador de âncora muda, Holding on e aviso de inversão | Bom: estado e ação explícitos; âncora deve ter conexão/pose legível no jogo de entrega |
| 00:21–00:29 | HUD azul UP, próxima mudança em 01:00; avatar permanece ancorado, depois se solta e sobe | Núcleo do jogo confirmado visualmente |
| 00:29–00:36 | Ascensão e pouso na Upper Dock, Safe landing/Grounded mesmo durante UP | Bom: rotas verticais e zona estável; levará carga e decisão no GT-002 |
| 00:42–00:52 | Segunda âncora no nível superior, Holding on; depois solta | Bom: agência em vários níveis |
| 00:52–01:19 | Avatar loose acima da plataforma; vista de cima com grande rede/tela semitransparente cobrindo frequentemente a cena | Risco de legibilidade/câmera e falta de objetivos no topo; não foi confirmado clipping ou travamento |
| 01:11–01:21 | Aviso de retorno DOWN e conselho de escolher pouso; aviso urgente, mudança de fase | Bom: antecipação; preservar countdown e ícone |
| 01:21–01:23 | Quadros intermediários mostram descida contínua pela abertura até Launch pad; Grounded em ~01:22.7 | Retorno natural demonstrado; não é prova do botão R/auto-resgate |
| 01:23–01:27 | Movimento pelo nível térreo e retorno ao abrigo | Controle restaurado após aterrissar; shaft inferior indicado, não percorrido neste vídeo |

## Leitura de produto
- A alternância é a mecânica, não o objetivo completo. O jogador deve escolher quando aproveitar UP, fixar a carga, usar âncoras e chegar ao destinatário. Não virar jogo de esperar no teto.
- Aproximadamente 20–25 s finais de UP acontecem perto do limite superior, sem objetivo de entrega no laboratório. Isso é aceitável no GT-001, mas revela a hipótese central a testar no GT-002: oferecer entregas locais, planejamento/aceite, ancoragem e compra de upgrade enquanto a outra fase não chega. Não reduzir o 60/60 sem playtest.
- As placas, contraste do relógio, cores + setas e comandos E/R dão boa base. HUD deve ganhar só o indispensável de entrega. Câmera, silhueta do avatar e destino sempre legíveis; testar rede/tela e caixa equipada.
- A arena de madeira/tijolo e elementos simples é graybox intencional (D-011). Não é arte final e não deve ser demolida ou reavaliada como se fosse a cidade pronta. GT-002 terá poucos props de identidade retroindustrial, com referências originais exatas, não o mapa todo.

## QA: diferenciar evidência do vídeo de relatório da implementação
[QA do Claude](qa/GT-001-QA.md) reporta 33/33 unitários, 46/46 verificações multi-cliente na última rodada, G01–G15 PASS em Studio (G11 apenas Simulador para toque), até três clientes locais, cinco ciclos e teste de latência/perda simulados. O relatório registra defeitos anteriores e correções, parâmetros, medidas e limitações. O revisor não reexecutou esses testes; a gravação sozinha corrobora G03, parte de G01/G04/G08/G09/G10 e controle desktop visível, mas não demonstra G02/G05/G06/G07/G12–G15 nem a integralidade das demais. Não alterar resultados históricos para PASS com base somente no vídeo.

Pendências do PR #2:
- P1 GT-001-T1: celular físico (toque, conforto, HUD, FPS). Não confundir simulador com dispositivo.
- Capturar dois clientes na mesma virada e teste de R/fora do mapa; testes já reportados no Studio, falta evidência visual; identificar build.
- P2 GT-001-B1: toque curto perdido em travamento (descrito no QA); GT-001-T2 gamepad; internet real NOT RUN. Não é bloqueio de desenvolvimento por si só, salvo regressão/novo requisito.
- P2 GT-001-V1 (observação): câmera perto da rede no teto ~00:57–01:19; reproduzir com movimento livre/aproximação, confirmar se o avatar/destino ficam ocultos e corrigir caso prejudique travessia. Não remover limite de segurança.
- P2 GT-002-UX1 (hipótese): tempo de voo/espera sem objetivo; medir no loop de carga, ajustar tarefas e rotas antes de mexer no relógio.
- Microdessincronia cor/texto de 1 quadro a cada virada relatada no log pelo executor; cosmética, não inferida como bug crítico do vídeo.

## Decisão e próxima ação
O criador solicitou análise e GT-002. Aprovada a direção e experiência visual de GT-001, sem P0 observado. **GO condicionado**: Claude pode iniciar o preflight da próxima tarefa usando esta análise; concluir/rever o gate pendente, preservar a branch e build, comprovar celular físico (ou registrar bloqueio e obter decisão expressa dos criadores se houver proposta de adiar este gate), gravação de 2 clientes, revisar e integrar PR #2 pelo fluxo autorizado. Não marcar DONE/VERIFIED integralmente nem omitir NOT RUN. Se P0/P1 real impedir o núcleo, corrigir antes de expansão. Evitar polimento cosmético isolado; agrupar a câmera/rede e feedback com GT-002 caso não impeçam o uso.

A próxima meta é a primeira experiência econômica jogável end-to-end, não apenas mais física: pickup local, primeira rota vertical UP, retorno DOWN, carga visível, recompensa uma vez e primeiro upgrade testável. Ver [prompt GT-002](../prompts/GT-002-DELIVERY.md). GT-003 (escolha de facção) só após novo gate. Gravar a mesma rota na build nova para comparação de marketing e enviar o MP4 primeiro aos criadores.
