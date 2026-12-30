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

**Corridas que falharam, e por quê.**
- `GT001` deu 40/46: a rocha nova tapava o poço da plataforma de baixo (GT-B02-F12). Com o poço aberto, deu 45/46. O ponto que resta é uma leitura de um quadro, no jogo do cliente, de 27,6 studs/s de subida, contra o limite de 27. Ela já aparece no [relatório da build L](GT-U07-QA.md), onde o servidor, que é quem decide, nunca passou de 26,0. Não mexi no limite do teste.
- `FLOW` deu entre 105/109 e 125/127 em quatro corridas. O teste punha o entregador de Downtown para correr enquanto a cena da queda ainda comandava a câmera. Isso mostrou um defeito do jogo (GT-B02-F14). Agora o teste espera a cena, e confere que ninguém anda durante ela.
- `DIVIDE` deu 108/110, 109/110 e 112/113. Uma falha era a mesma cena da queda. Outra era uma conta do próprio teste, que não previa duas cenas na mesma corrida. A última era um aviso do Studio, de painéis já apagados que o jogo tentava redesenhar: corrigido (GT-B02-K1).
- `WARD` deu 36/37: a regra antiga proibia subir ao céu, porque havia redes. Em Uptown a regra agora é voltar ao chão firme, e o teste conta quantos voltaram.
- `GT005` falhou de vez em quando, sempre em outro ponto. Em dez corridas hoje, deu 35/35 em três e 34/35 em quatro; as outras deram 28, 27 e 23. As falhas começam todas numa entrega ou retirada que não aconteceu. **Nada que tinha sido salvo se perdeu.** O teste passou a anotar cada caminhada, e a causa apareceu: a tela de um jogador congelou 5,2 s no meio de um passo, com quatro cópias do jogo e dois programas de renderização abertos neste PC. O servidor não parou, e continuou andando com ele até longe do balcão. Com um jogador só, o congelamento maior (2,5 s) acontece antes de os controles abrirem, e depois nada passou de 0,5 s. Fica como GT-B02-N2 no [backlog](../BACKLOG.md).

## Visto em jogo, com a câmera do jogador
Um roteiro conduziu o jogador com os comandos de verdade. Não é playtest manual.

| O que | Resultado |
|---|---|
| Prova inicial inteira, a pé, do balcão ao alto da Grand Ascent | PASS. 10 passos, 51 s de caminhada, sem contar a leitura |
| Escolha: seguir a recomendação, ir contra ela, ver de novo, pular a prova | PASS nos quatro casos |
| Cair fora do mundo durante a prova | PASS. Volta ao começo, com o mesmo passo |
| The Last Counterweight inteira, e com SKIP | PASS. Chega a Dropgate, com o lado certo |
| Station Glass pelo caminho coberto, com a gravidade em UP | PASS. 260 créditos, vidro a 100 %, duas vezes |
| Station Glass com um tranco forte no caminho | PASS. Descontou 15 % uma vez só: 248 créditos |
| Gancho até o telhado de vidro da Rooflight Station | PASS |
| Moradores antes, durante e depois da virada | PASS. Correm para o abrigo, seguram-se, voltam a andar |
| Convergence em cooperação, os seis postos | PASS |
| Relógio e minimapa: DOWN, aviso, virada, abrigo | PASS |
| Telas de celular emuladas, 736 × 414 | PASS no Studio. **Celular físico: NOT RUN.** No mapa grande as letras ficam pequenas |
| Versão calma da queda (movimento reduzido) | **NOT RUN.** O código existe; não há como ligar essa opção pelo roteiro |
| Station Glass pelos telhados, com o vidro na mão | **NOT RUN** por inteiro. O poço dos cabos foi atravessado com outra encomenda, em 3,5 s |

## Números
@NUMBERS@

Os tempos são de um roteiro, que sabe o caminho. **Não são os de um jogador novo.** O desenho foi medido neste PC, e não diz nada sobre um celular.

## Comparação com as pranchas
Pranchas abertas de novo: WORLD-04 e WORLD-01.

| Na prancha | No jogo | Distância que resta |
|---|---|---|
| WORLD-04 A: cidade em ladeira sobre uma rocha só, estação de vidro sobre arcos, torre do relógio, praça com fonte | rocha contínua de Clockgate a Rooflight; Station Square com fonte e torre; Rooflight Station sobre arcos; mansardas azuis | a rocha tem menos recorte e menos plantas que a pintura |
| WORLD-04 B: estratos, plantas e docas por baixo da ilha | camadas de rocha, plantas penduradas, escadas e docas em Millrace e no porto | menos objetos pequenos por metro |
| WORLD-04 C: rua de pedra e tijolo, toldos listrados, cobertura de ferro e vidro com argolas | as ruas cobertas são assim em todos os distritos | poucas lojas abrem por dentro |
| WORLD-01 A: interior do Grand Clockgate | é o terminal da T1, mantido | não mudou nesta entrega |
| WORLD-01 B: arquipélago vertical | cinco distritos, da cota −18 à 352 | as ilhas ficam mais próximas umas das outras que na prancha |
| WORLD-01 C e D: Downtown e The Divide | **não foram refeitos** | é a próxima revisão |

## Defeitos achados e corrigidos
| ID | Gravidade | O que acontecia | Conserto |
|---|---|---|---|
| GT-B02-F1 | **P1** | Uma mureta da Station Square fechava os dois arcos que saem de Clockgate. Quem fizesse a prova inicial a pé ficaria preso no segundo passo | passagem aberta. Um teste novo varre os 45 portões e acusa qualquer coisa no caminho |
| GT-B02-F2 | P2 | Um carregador do terminal parava bem no caminho dos arcos | mudou de lugar |
| GT-B02-F3 | P2 | No fim da galeria de Clockgate, o guia mandava contra o corrimão da escada de incêndio | o caminho passa ao lado |
| GT-B02-F4 | P3 | Na praça de Clockgate, o minimapa mostrava o nome do bairro vizinho | o quarteirão tem limites próprios |
| GT-B02-F5 | P3 | Em Archive Hill, o guia passava por dentro de um poste | o portão foi deslocado 4 studs |
| GT-B02-F6 | P3 | A câmara da queda ficava clara demais | luzes mais baixas e pedra mais escura |
| GT-B02-F7 | P2 | A caixa de vidro mostrava plantas dentro | caixa própria, com as placas de vidro à vista |
| GT-B02-F8 | P3 | O ponto de partida era uma laje solta, um palmo acima da rua | ficou no nível do chão |
| GT-B02-F9 | P3 | Quase todos os moradores ficavam debaixo das coberturas | dois terços aparecem ao ar livre enquanto há tempo |
| GT-B02-F10 | P3 | No fim da queda, a câmera atravessava um telhado, e correntes passavam na frente dela | a câmera fica dentro da rua; as correntes só se movem depois do salto |
| GT-B02-F11 | P2 | No celular emulado, o botão de pular a prova cobria a fala, o cartão de perguntas encostava na borda, a escolha cortava as linhas e a fala da queda ficava atrás do botão | os quatro lugares foram refeitos |
| GT-B02-F12 | **P1** | A rocha nova tapava o poço de Clockgate que desce à plataforma de baixo. Quem pulasse nele ficava preso no buraco | o poço e a caverna em volta da plataforma foram abertos na rocha. Um teste novo confere que nada fecha a passagem |
| GT-B02-F13 | P2 | Com as ruas mais longas, os prazos de dois contratos expressos ficaram impossíveis | `SKY_LETTER` passou de 50 para 95 s, e `TRUE_HOUR` de 150 para 250 s, no mesmo ritmo dos expressos de Downtown |
| GT-B02-F14 | P2 | Durante a cena da queda, quem apertasse as teclas de andar movia o corpo lá embaixo sem ver | andar, pular e o gancho ficam parados até a cena acabar |
| GT-B02-F15 | P2 | Entre Clockgate e Millrace havia uma fresta de 2 studs sem chão, num caminho do guia. No cais, outra de 1 stud | as duas foram fechadas; varri o chão de todas as ruas da cidade, quase um milhão de pontos, e não há outra |
| GT-B02-F16 | P3 | Argolas ao lado de dois poços ficavam perto demais do caminho | foram para mais perto da parede |
| GT-B02-F17 | P2 | Um morador que parasse colado na câmera tapava um terço da tela. Apareceu no primeiro vídeo | ele fica transparente a menos de 7,5 studs da câmera e some a menos de 4,5 |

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
