# GT-B02 / T2.A-X — QA da Night of Convergence

**Estado:** implementado e testado no Studio, por roteiro. Nada foi publicado, e nenhum gate externo está aprovado. **Se a cidade ficou bonita e se é gostoso explorar, só os criadores podem dizer:** [playtest de 20 a 25 minutos](../GT-B02-T2AX-PLAYTEST.md).
**Arquivo final:** `build/GravityTown-GTB02-T2AX-preview.zip`, com um único `.rbxlx` dentro. SHA-256 do lugar: `ebdc7383e6e9e4671f9b26b6ddcab8684397ac7c7ae240e1ed3f2b0bb1cc55ed`; do ZIP: `733ccfc8402060a977159e3ecfadcfa025544dd3a54cdd8e23ce210de7bdecaf`. Código do commit `9111a63`.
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
| Textos (`check-strings`) | PASS. 2.573 textos, nenhum errado |
| Planos dos 30 bairros e redes de caminhos | PASS nos 30 planos e nas 31 redes de caminhos |
| Unitários | **344 de 345.** 317/317 nas dez pastas rápidas, no arquivo final, e 27/28 na pasta do mapa. **FAIL:** em 7 de 1.000.474 pontos, a seta do guia corta a quina de uma casa (GT-B02-W5) |
| `WORLD` CONVERGENCE, um jogador de cada lado | PASS, 60/60. Cada jogador recebeu uma vez só |
| `LINKS`, cada portão entre bairros, ida e volta, com quatro tipos de carga | PASS no fim. Na varredura inteira, 120/128: as 8 falhas eram os dois arcos da Station Square, fechados por uma mureta (GT-B02-F1). Com eles abertos, 16/16. Os portões mexidos por último também: 16/16 |
| `TOUR`, os 15 bairros de Uptown a pé, seguindo o guia, com a gravidade virando | PASS, 47/47, em 551 s |
| `ENTRY`, os primeiros segundos | PASS, 5/5, três vezes |
| `TAPS`, toques curtos | PASS, 8/8 |
| `GT002ART`, a arte chega inteira | PASS, 29/29. Antes deu 27/29, com um terceiro jogador que ainda recebia a arte |
| `WORLD` HOOK, o gancho com dois jogadores | PASS, 81/81 |
| `WORLD` FLOW e LIFT, corrida e elevador | PASS, 130/130, depois das correções abaixo |
| `SIDES`, os dois lados | PASS, 66/66 |
| `GT004U`, primeiro turno | PASS, 37/37 |
| `GTU01`, o quarteirão do começo | PASS, 25/25 |
| `WORLD` OPERATION, a operação que já existia | PASS, 68/68 |
| `WORLD` DIVIDE, CREW e RESCUE | PASS, 113/113, depois das correções abaixo |
| `GTU06`, licenças, equipamento e cargas | PASS, 106/106 |
| `GT001`, física e relógio | **45/46.** O ponto que falta está explicado abaixo |
| `GT002LOOP`, contrato, carga e pagamento | PASS, 52/52 |
| `GT005`, salvar e voltar (memória do Studio) | **Intermitente:** 35/35 em três de dez corridas. Explicado abaixo |
| `WARD`, um bairro inteiro (Roofline), as quatro encomendas dele | PASS, 37/37 |
| `TRIAL`, sair no meio da prova inicial, voltar, escolher, sair e voltar | PASS, 29/29. O passo, a caixa e a resposta estavam lá; a prova não se repete; quem já tinha um lado não a vê |

**Em que versão cada um rodou.** A cidade e os sistemas ficaram prontos no commit `62cda9d`. Depois dele só entraram correções, e cada uma repetiu os testes do que tocava.
- **No arquivo final, `9111a63`:** textos e as dez pastas rápidas de unitários. O arquivo do ZIP é idêntico, byte por byte, ao que abriu e rodou.
- **Um commit antes, `20236ea`:** planos, pasta do mapa, `TRIAL` e os portões mexidos por último. O que mudou depois foi só a transparência de um morador colado na câmera.
- **`d6b57e3`:** `CONVERGENCE`, `DIVIDE`, `ENTRY` e `GT005`. **`45e8693`:** `FLOW`, `LIFT`, `HOOK`, `GTU06` e `WARD`. **`171363e`:** `GT001`.
- **`62cda9d` ou pouco antes:** `GT002ART`, `GT004U`, `GTU01`, `OPERATION`, `GT002LOOP`, `SIDES`, `TOUR`, `TAPS` e a varredura dos portões.

A suíte antiga `CROWD`, de avatares amontoados, não foi repetida: BASELINE.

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
| O que | Medida |
|---|---|
| Da entrada no jogo à cidade desenhada | 15,0 s, com o chão e o primeiro passo em 5,6 s; 46,1 MB recebidos |
| Do Dispatch até Rooflight, a pé, sem gancho | cerca de 55 s |
| Poço dos cabos, da rua ao telhado | 3,5 s |
| Prédio em prédio com o gancho, de Clockgate a Roof 7 | 5,1 s |
| Subida pelo gancho | 1,3 s em DOWN e 0,9 s em UP; 48 studs/s com carga pesada, 58 sem |
| Station Square, com 24 moradores à vista | 60 quadros por segundo; quadro típico 16,7 ms, 99 % abaixo de 19,6 ms; 651 mil triângulos |
| A mesma câmera, sem moradores | 60 quadros por segundo; 99 % abaixo de 19,0 ms; 647 mil triângulos |
| Andando pelos bairros | quadro típico 16,9 ms, 99 % abaixo de 18 a 30 ms, com picos raros de 86 a 124 ms quando um bairro é montado |
| A cidade inteira na tela | 60 quadros por segundo; 1,12 milhão de triângulos |
| Memória | 2,3 a 3,9 GB no Studio, com o editor junto |

O jogo está travado em 60 quadros por segundo, então "sem diferença" quer dizer abaixo desse teto. Não medi a T1.5 na mesma câmera: a praça de Millrace não existia nela.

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

## Imagens e vídeo
Tiradas no Studio, com o jogo rodando. Onde há painéis na tela, é a tela do jogador. As vistas de cima, de baixo e da Sky Capital usam uma câmera livre, com os painéis escondidos.

| | |
|---|---|
| ![Uptown vista de cima](gtb02/city-above.jpg) | ![A rocha vista de baixo](gtb02/city-below.jpg) |
| Os cinco distritos, vistos de cima | A rocha de Clockgate, Millrace e do porto, vista de baixo |
| ![Sky Capital](gtb02/sky-capital.jpg) | ![Grand Ascent](gtb02/grand-ascent.jpg) |
| White Stairs, na Sky Capital | A Grand Ascent |
| ![Telhados](gtb02/roofs-over-uptown.jpg) | ![North Dial](gtb02/before-north-dial.jpg) |
| Agora: do telhado da Rooflight Station, chegando com o gancho | Antes, na T1.5: North Dial, com as redes. É outro ponto da cidade, só para comparar o estilo |
| ![Antes da virada](gtb02/neighbours-hurry.jpg) | ![Na virada](gtb02/neighbours-in-the-turn.jpg) |
| Moradores correm para um abrigo | Uma moradora se segura na argola, com a gravidade para cima |
| ![Relógio](gtb02/clock-up.jpg) | ![Convergence](gtb02/convergence.jpg) |
| O relógio e o minimapa | Gravity Convergence |
| ![The Last Counterweight](gtb02/last-counterweight.jpg) | ![Downtown](gtb02/downtown-revealed.jpg) |
| The Last Counterweight | Downtown aparece no fim da queda |
| ![Prova no celular](gtb02/trial-phone.jpg) | ![Escolha no celular](gtb02/choice-phone.jpg) |
| A prova, numa tela de celular emulada | A escolha, na mesma tela |

**Vídeo:** [1 min 22 s](../../progress-videos/2026-12-30_GT-B02-T2AX_9111a63_v01_square-turn-grand-ascent-glass-rooftop.mp4). A praça antes, durante e depois da virada, a Grand Ascent inteira com vidro na mão, a entrega e o gancho até o telhado. Tem um corte, declarado no [registro](../PROGRESS_VIDEO_LOG.md).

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
