# GT-B02 / T2.A-X — QA da Night of Convergence

**Estado:** implementado e testado no Studio, por roteiro. Nada foi publicado, e nenhum gate externo está aprovado. **Se a cidade ficou bonita e se é gostoso explorar, só os criadores podem dizer:** [playtest de 20 a 25 minutos](../GT-B02-T2AX-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTB02-T2AX-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `@PLACE@`; do ZIP: `@ZIP@`. Código do commit `@CODE@`.
**Pedido:** [prompt T2.A-X](../../prompts/GT-B02-T2AX-NIGHT-WORLD-EXPERIENCE.md) · [reconstrução integral](../../world/GT-B02-UPTOWN-FULL-REBUILD-SCOPE.md) · [cidade viva](../../world/GT-B02-LIVING-CITY-ROUTES.md)
**Base:** a T1.5, commit `32b4d20`. O arquivo da T1.5 não mudou.
**Ambiente:** 30/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois jogadores, neste mesmo computador, com outros programas pesados abertos.

**Como ler.** PASS: rodou nesta branch e passou. FAIL: rodou e falhou. NOT RUN: não rodou. BASELINE: passou na T1.5 e não foi repetido, porque nada daquilo mudou. BASELINE não é PASS.

## O que foi pedido e o que existe
| Pedido | O que há agora | Estado |
|---|---|---|
| Reconstruir os cinco distritos de Uptown | 15 bairros redesenhados do zero. Clockgate, o quarteirão do começo, mudou só na rocha, nos arredores e nas fachadas de trás | **feito em 15 de 16 bairros**; [tabela por bairro](../../world/GT-B02-UPTOWN-REBUILT.md) |
| Mapa pelo menos 50 % maior | de 237.808 para 526.000 studs² de chão, 2,2 vezes | feito |
| Segurança sem gaiolas | nenhuma rede sobre as praças de Uptown; ruas cobertas, argolas e volta ao último ponto seguro | feito em Uptown. **Downtown ainda tem redes** |
| Rampas e avenidas que levam a lugares | Grand Ascent, Ridge Ramp, viadutos dos jardins, do porto e das pipas, Capital Ramp e Grand White Stair | feito |
| Moradores que andam e reagem à gravidade | andam pelas ruas, correm para um abrigo, seguram-se nas argolas e retomam o caminho | feito em Uptown e nos bairros neutros. **Downtown não tem** |
| Carga frágil com escolha de rota | Station Glass: rampa coberta ou telhados; um tranco forte desconta uma vez só | feito |
| Gancho universal | 31 bairros, nas duas gravidades, com carga | feito. Não prende em rampa inclinada |
| Relógio e minimapa novos | gravidade de agora, a próxima e quanto falta; planta colorida, andares e caminho coberto | feito |
| Prólogo de três provas e escolha de lado | três entregas, recomendação, comparação e confirmação | feito |
| The Last Counterweight | a queda até Dropgate, com pulo e versão calma | feito |
| Troca de facção por Robux | só o cálculo, desligado, sem preço nem compra | protótipo, como pedido |
| Gravity Convergence | disputa por seis postos no Salvage Yard, ou cooperação | feito |

## Testes
| Teste | Resultado |
|---|---|
| Textos (`check-strings`) | @STRINGS@ |
| Planos dos 30 bairros e redes de caminhos | @PLANS@ |
| Unitários | @UNITS@ |
| `WORLD` CONVERGENCE, um jogador de cada lado | @CONVERGENCE@ |
| `LINKS`, cada portão entre bairros, ida e volta, com quatro tipos de carga | @LINKS@ |
| `TOUR`, os 15 bairros de Uptown a pé, seguindo o guia, com a gravidade virando | @TOUR@ |
| `ENTRY`, os primeiros segundos | @ENTRY@ |
| `TAPS`, toques curtos | @TAPS@ |
| `GT002ART`, a arte chega inteira | @ART@ |
| `WORLD` HOOK, o gancho com dois jogadores | @HOOK@ |
| `WORLD` FLOW e LIFT, corrida e elevador | @FLOWLIFT@ |
| `SIDES`, os dois lados | @SIDES@ |
| `GT004U`, primeiro turno | @GT004U@ |
| `GTU01`, o quarteirão do começo | @GTU01@ |
| `WORLD` OPERATION, a operação que já existia | @OPERATION@ |
| `WORLD` DIVIDE, CREW e RESCUE | @DIVIDE@ |
| `GTU06`, licenças, equipamento e cargas | @GTU06@ |
| `GT001`, física e relógio | @GT001@ |
| `GT002LOOP`, contrato, carga e pagamento | @LOOP@ |
| `GT005`, salvar e voltar (memória do Studio) | @GT005@ |

## Visto em jogo, com a câmera do jogador
@SEEN@

## Números
@NUMBERS@

Os tempos são de um roteiro, que sabe o caminho. **Não são os de um jogador novo.** O desenho foi medido neste PC, e não diz nada sobre um celular.

## Comparação com as pranchas
@BOARDS@

## Defeitos achados e corrigidos
| ID | Gravidade | O que acontecia | Conserto |
|---|---|---|---|
| GT-B02-F1 | **P1** | Uma mureta da Station Square fechava os dois arcos que saem de Clockgate. Quem fizesse a prova inicial a pé ficaria preso no segundo passo | passagem aberta. Um teste novo varre os 45 portões e acusa qualquer coisa no caminho |
| GT-B02-F2 | P2 | Um carregador do terminal parava bem no caminho dos arcos | mudou de lugar |
| GT-B02-F3 | P2 | No fim da galeria de Clockgate, o guia mandava contra o corrimão da escada de incêndio | o caminho passa ao lado |
| GT-B02-F4 | P3 | Na praça de Clockgate, o minimapa mostrava o nome do bairro vizinho | o quarteirão tem limites próprios |
| GT-B02-F5 | P3 | Em Archive Hill, o guia passava por dentro de um poste | o portão foi deslocado 4 studs |
| GT-B02-F6 | P3 | A câmara da queda ficava clara demais | luzes mais baixas |
@FIXES@

## O que não foi testado
| Item | Estado |
|---|---|
| Beleza, diversão, clareza e conforto com gente jogando | **NOT RUN**, é o playtest |
| Celular físico, toque, controle | **NOT RUN**; só o simulador de telas do Studio |
| Salvamento real, internet real, jogo publicado | **NOT RUN** |
| Mais de dois jogadores | **NOT RUN** |
| Sons ouvidos por alguém | **NOT RUN** |

## Voltar atrás
A T1.5 está intacta: `build/GravityTown-GTB01-T15-preview.zip`, ou o commit `32b4d20`. Dentro da candidata: `TrialRules.ENABLED = false` tira a prova inicial, e `Enabled = false` em `GravityConfig.Hook` tira o gancho.

## Riscos abertos
Os do [backlog](../BACKLOG.md), seção GT-B02 / T2.A-X.
