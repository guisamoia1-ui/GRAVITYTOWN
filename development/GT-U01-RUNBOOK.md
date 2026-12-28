# GT-U01 — Runbook do quarteirão de Old UPtown

Como abrir, jogar, testar e ajustar o candidato. Resultados: [QA](qa/GT-U01-QA.md). O marco anterior continua no [runbook do GT-002](GT-002-RUNBOOK.md).

## Abrir e jogar
Requisito: Windows com Roblox Studio (testado na `0.751`). Nenhum plugin, conta ou upload.

1. Baixe [`GravityTown-GTU01-preview.rbxlx`](https://github.com/guisamoia1-ui/GRAVITYTOWN/raw/feature/gt-u01-old-uptown/build/GravityTown-GTU01-preview.rbxlx) (21,7 MB).
2. Abra no Studio e pressione **F5**. A cidade aparece por completo em cerca de 7 s.

| Ação | Teclado | Toque |
|---|---|---|
| Andar / manobrar no ar | WASD | Joystick |
| Balcão: ver contratos, pegar, entregar | **F** | Botão da ação |
| Escolher no quadro | 1, 2, 3, 4 | Tocar na linha |
| Prender-se / soltar-se | E | `HOLD ON` / `LET GO` |
| Voltar ao checkpoint (perde a carga) | R | `BACK TO SAFETY` |

## O lugar
```
                 norte
   terraço ── Tinker Row (galeria de vidro, oficinas)
      │                         │
   TORRE ═ praça ─── rua ─── Dispatch / Mara ── portão
      │      │                  │
   jardim ─ mercado ──── pátio de carga
                  sul
```
**Regra do bairro: coberto é seguro.** Embaixo de qualquer telhado a gravidade não muda. A céu aberto ela vale, e uma rede segura quem subir. Dá para ir da Dispatch à torre e ao mercado pela rua, em DOWN, ou só por baixo dos telhados, em qualquer fase.

No alto, uma ponte coberta liga Roof 7 ao mirante da torre. O ponteiro da torre dá uma volta por fase: no topo, a gravidade vira.

## Contratos
| Contrato | Rota | Paga | Regra |
|---|---|---|---|
| Local Dispatch | Dispatch → Mara | 100 Credits, 1 Rep | Uma vez por fase |
| **Clock Parts** (novo) | Dispatch → guardião da torre | 120 Credits, 1 Rep | Uma vez por fase, em qualquer gravidade |
| **Fresh Fruit** (novo) | Pip, no mercado → Mara | 120 Credits, 1 Rep | Uma vez por fase, em qualquer gravidade |
| Upper Courier | Dispatch → Roof 7 | 140 Credits, 2 Rep | Suba por Launch em UP |
| Return Courier | Roof 7 → Dispatch | 140 Credits, 2 Rep | Desça pela abertura em DOWN |

O Mk II continua a 300 Credits, na Dispatch.

## Playtest de 5 minutos
| # | Faça | Certo se |
|---|---|---|
| 1 | Entregue o Local e pegue **Clock Parts** | A placa indica a torre, no fim da rua |
| 2 | Entregue ao guardião e siga até o mercado | O próximo objetivo já aponta para Pip |
| 3 | Pegue **Fresh Fruit** e espere a virada para UP | A placa troca para o caminho coberto; você chega à Mara sem sair do chão |
| 4 | Suba a Roof 7 e atravesse a ponte até o mirante | A espera por DOWN tem o que ver e fazer |
| 5 | Na praça, solte-se de um anel durante UP | A rede segura você e, em DOWN, você volta à praça |

**Queremos ouvir de vocês:** dá para se orientar sem mapa? A praça parece viva ou vazia? O caminho coberto ficou claro? O Mk II chega cedo demais? Alguma vista merece ser a capa do jogo?

## Reconstruir
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-town.ps1
```
O script se recusa a escrever sobre as builds congeladas. Para reconstruir o GT-002.B, use a tag `gt-002b-checkpoint-a` e o script `tools/build-gt002.ps1` que está nela.

## Onde mudar cada coisa
| O quê | Arquivo |
|---|---|
| Contratos, pagamentos e quem oferece o quê | `src/gt002/shared/DeliveryConfig.luau` |
| Textos e letreiros | `src/gt002/shared/UptownStrings.luau` |
| Praça, torre, mercado, galeria: colisores, zonas seguras, âncoras, pessoas | `src/gt002/art/districts/clockgate-square.json` |
| Desenho dos prédios do quarteirão | `tools/art/ClockgateWard.cs` |
| Moradores, torre e sino, vapor e dirigível | `src/gt002/client/Townsfolk.luau`, `TowerClock.luau`, `UptownLife.luau` |
| Ordem em que a cidade é montada | `src/gt002/client/UptownArt.luau` |

## Testes
**Unitários.** Dê Play, troque para a visão **Server** e rode na Command Bar:
```lua
print(game:GetService("HttpService"):JSONEncode({ require(game.ServerStorage.UnitTest.RunUnitTest)(), require(game.ServerStorage.UnitTestGT002.Run)(), require(game.ServerStorage.UnitTestGTU01.Run)() }))
```
**Multicliente.** Com o Play parado, uma suíte por vez, com alguns segundos entre elas:
```lua
task.spawn(function() print(game:GetService("HttpService"):JSONEncode(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "GTU01" }))) end)
```
| Suíte | Esperado |
|---|---|
| `GTU01` | 26/26 |
| `GT002LOOP` | 52/52 |
| `GT002ART` | 29/29 |
| `GT001` | 46/46 |

Reserve cerca de 6 GB de RAM.
