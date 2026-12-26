# GT-004-U — Runbook do primeiro turno

Como abrir, jogar, testar e ajustar a build C. Resultados: [QA](qa/GT-004U-QA.md). A praça, os contratos e o mapa continuam no [runbook do GT-U01](GT-U01-RUNBOOK.md).

## Abrir e jogar
Requisito: Windows com Roblox Studio (testado na `0.751`). Nenhum plugin, conta ou upload.

1. Baixe [`GravityTown-GT004U-preview.rbxlx`](https://github.com/guisamoia1-ui/GRAVITYTOWN/raw/feature/gt004u-first-shift/build/GravityTown-GT004U-preview.rbxlx).
2. Abra no Studio e pressione **F5**.

| Ação | Teclado | Controle | Toque |
|---|---|---|---|
| Andar / manobrar no ar | WASD | Analógico | Joystick |
| Balcão: contratos, pegar, entregar, conversar, olhar | **F** | Y | Botão da ação |
| Escolher no quadro | 1, 2, 3, 4 | Direcional | Tocar na linha |
| Prender-se / soltar-se | **E** | X | `HOLD ON` / `LET GO` |
| Voltar ao checkpoint (perde a carga) | R | Direcional para baixo | `BACK TO SAFETY` |
| Menu: pular o turno, qualidade gráfica | M | Direcional para cima | Botão ao lado do cartão |

## O primeiro turno
| # | Passo | O que ensina | Conclui quando |
|---|---|---|---|
| 0 | Chegada: o bonde, a placa de boas-vindas, a rua com o relógio ao fundo | Onde estou e quem eu sou | Qualquer passo devolve a câmera |
| 1 | **Local Dispatch**: do balcão à Mara | Pegar, travar (`LOCKED`) e entregar | O servidor paga |
| 2 | **Clock Parts**: até o guardião da torre | A rua principal | O servidor paga |
| 3 | **O relógio** | Uma volta do ponteiro é um minuto; no topo, a gravidade vira | O jogador olha com o guardião |
| 4 | **Prender-se** em um anel da praça | Segurar, soltar, a rede e a volta | Segurou na virada, ou segurou com mais de 22 s de DOWN pela frente |
| 5 | **Fresh Fruit**: do mercado à Mara | Coberto é seguro | O servidor paga |
| 6 | **Upper Courier**: de Launch a Roof 7 | Usar a inversão de propósito | O servidor paga |
| 7 | **Return Courier**: a vista, a conversa com Nico e a queda | Planejar a volta | O servidor paga |

Regras do turno:
- O relógio da cidade nunca para, acelera ou recomeça por causa dele.
- Só conta o que o servidor confirmou. Ele não paga nada a mais e não teleporta ninguém.
- Entregas feitas fora de ordem contam. Quem pula pode retomar de onde está.
- Cada jogador tem o seu. Nada é salvo ao sair.

## Playtest de 8 minutos
Jogue sem ler a tabela acima, e só depois confira.

| # | Faça | Certo se |
|---|---|---|
| 1 | Entre e siga só o que o jogo diz | Você entrega o primeiro pacote sem ajuda |
| 2 | Ao ouvir o guardião, olhe o relógio | Você sabe dizer quando a gravidade vai virar |
| 3 | Prenda-se a um anel e espere a virada | Você fica pendurado, solta-se e a rede segura |
| 4 | Leve a fruta com a gravidade em UP | Você entende que o telhado protege |
| 5 | Suba a Roof 7 e volte | Aparece `First shift complete` |

**Queremos ouvir de vocês:** em que momento ficaram perdidos? Alguma fala atrapalhou? A espera antes da subida cansou? Dá vontade de fazer um segundo turno?

## Teste no celular
**Ainda não foi feito.** A janela de emulação do Studio não substitui um aparelho. A build C já está em um place privado, e o link fica com os criadores.

**Preparar**
1. O dono ativa **Creator Dashboard → Configure → Settings → Enable Mesh / Image APIs**. No Studio, a mesma opção é **Experience Settings → Security → Allow Mesh / Image APIs**. Leia os termos que o Roblox mostra. Sem isso, a cidade aparece na versão simples (abaixo).
2. No celular, entre no Roblox com a conta dona do place. Outra conta só entra se for convidada.
3. Ligue **Settings → Performance Stats** no menu do Roblox para ver o FPS.

**Executar, cerca de 8 minutos**

| # | Faça | Certo se |
|---|---|---|
| 1 | Entre com o celular deitado e conte o tempo | A cidade completa aparece e você já consegue andar |
| 2 | Faça a primeira entrega | Joystick, pulo e balcão respondem sem um cobrir o outro |
| 3 | Leia o relógio e toque em `HOLD ON` em um anel | O polegar alcança e prende na primeira tentativa |
| 4 | Espere a virada e toque em `LET GO` | A rede segura e a câmera não gira sozinha |
| 5 | Leve a fruta e suba a Roof 7 | O FPS fica perto de 30 ou mais na praça e lá em cima |
| 6 | Gire o celular no meio do caminho | O relógio e o cartão continuam inteiros |
| 7 | Volte e termine o turno | Aparece `First shift complete`, sem travar nem esquentar demais |

**Anotar:** modelo, sistema, Wi-Fi ou 4G, menor FPS visto e onde. Uma gravação da tela ajuda muito.

## Qualidade gráfica e versão simples
| Nível | Mercadorias e miudezas | Sombras dos prédios | Lampiões que iluminam | Vapor |
|---|---|---|---|---|
| `LOW` | até 38 studs | não | 8 | não |
| `BALANCED` (inicial do `AUTO`) | até 72 | sim | 20 | sim |
| `HIGH` | até 130 | sim | 43 | sim |

No Studio, o atributo `Quality` de `ReplicatedStorage.GravityTown` fixa um nível para comparar.

`AUTO` mede os quadros a cada 4 s: desce após duas janelas lentas e sobe após quatro folgadas. Ele não olha se a tela é de toque. Colisores, anéis, balcões, placas e redes são iguais em todos os níveis.

**Versão simples:** quando o aparelho não consegue criar as malhas, os colisores aparecem com cores lisas e todos os contratos continuam jogáveis. Se só uma peça falhar, só ela fica simples. Para ver no Studio, marque o atributo `PlainTown` em `ReplicatedStorage.GravityTown` antes do Play.

## Som
O jogo continua mudo: todo som no Roblox precisa de upload, e isso não está autorizado. Cada aviso tem um sinal visual que não depende só de cor: contagem no HUD e nas placas, bandeira que sobe, martelo que bate, ponteiro da torre e sino que balança. Lista pronta para produzir quando houver autorização:

| Som | Quando | Caráter |
|---|---|---|
| Sino da torre | Uma batida aos 10 s; três nos últimos 3 s | Bronze grave, ouvido de toda a praça |
| Martelo do sinaleiro | Junto com cada batida, a partir de 5 s | Metal curto, só de perto |
| Virada | No instante da inversão | Ar que se desloca, sem explosão |
| Trava da carga | Ao pegar | Dois cliques de latão |
| Pagamento | Ao entregar | Carimbo e campainha de balcão |
| Rede | Ao tocar | Corda que estica |
| Ambiente | Rua, mercado e Roof 7 | Três camadas baixas |

Tudo original, com registro de origem, volume próprio para avisos e ambiente.

## Reconstruir
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-town.ps1
```
O script se recusa a escrever sobre as três builds anteriores.

## Onde mudar cada coisa
| O quê | Arquivo |
|---|---|
| Ordem, condições e tolerâncias do turno | `src/gt002/shared/FirstShift.luau` |
| Falas, objetivos e letreiros | `src/gt002/shared/UptownStrings.luau` |
| Quem fala, quando, e as cenas de câmera | `src/gt002/client/ShiftGuide.luau` |
| Níveis gráficos e o ajuste automático | `src/gt002/client/Quality.luau`, `LookControl.luau` |
| Versão simples da cidade | `src/gt002/client/PlainTown.luau` |
| Lugar de cada display em telas pequenas | `src/client/ScreenFit.luau` |
| Bonde, relógio de rua, caixotes | `tools/art/ArrivalWard.cs` |
| Horizonte | `tools/art/Horizon.cs` |
| União de materiais | `tools/art/MeshPacker.cs` e `families` em `src/gt002/art/catalog.json` |

## Testes
**Unitários.** Dê Play, troque para a visão **Server** e rode na Command Bar:
```lua
for _, m in { game.ServerStorage.UnitTest.RunUnitTest, game.ServerStorage.UnitTestGT002.Run, game.ServerStorage.UnitTestGTU01.Run, game.ServerStorage.UnitTestGT004U.Run } do local r = require(m)() print(m.Parent.Name, r.passed, r.run) end
```
**Multicliente.** Com o Play parado, uma suíte por vez, com alguns segundos entre elas:
```lua
task.spawn(function() print(game:GetService("HttpService"):JSONEncode(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "GT004U" }))) end)
```
As suítes são `GT004U`, `GTU01`, `GT002LOOP`, `GT002ART` e `GT001`. As quatro antigas não mudaram. Elas leem os objetivos comuns do HUD, então rodam com o turno pulado, como um jogador pode fazer no menu.
