# GT-002 — Runbook de Old UPtown

> **Nesta branch o código já é o do GT-U01.** Para jogar o quarteirão novo, use o [runbook do GT-U01](GT-U01-RUNBOOK.md). Esta página descreve a build do GT-002.B, congelada na tag `gt-002b-checkpoint-a`; reconstrua-a a partir dessa tag.

Como abrir, jogar, testar e ajustar a primeira entrega jogável. Resultados: [relatório de QA](qa/GT-002B-QA.md). O protótipo anterior continua no [runbook do GT-001](GT-001-RUNBOOK.md).

## Abrir e jogar
Requisito: Windows com Roblox Studio (testado na `0.751`). Nenhum plugin, conta, asset externo ou upload.

1. Baixe [`GravityTown-GT002.rbxlx`](https://github.com/guisamoia1-ui/GRAVITYTOWN/raw/feature/gt-002-execution-ready/build/GravityTown-GT002.rbxlx) (12,8 MB) ou use `build/GravityTown-GT002.rbxlx` do repositório.
2. Abra no Studio e pressione **F5**. A cidade aparece por completo em cerca de 8 s.

| Ação | Teclado | Toque |
|---|---|---|
| Andar / manobrar no ar | WASD | Joystick |
| Pular | Espaço | Botão de pulo |
| Balcão: ver contratos, pegar, entregar | **F** | Botão da ação (`CONTRACTS`, `PICK UP`, `DELIVER`) |
| Escolher no quadro | 1, 2, 3 | Tocar na linha |
| Prender-se / soltar-se | E | `HOLD ON` / `LET GO` |
| Voltar ao checkpoint (**perde a carga, sem pagamento**) | R | `BACK TO SAFETY` |

Gamepad está mapeado, mas não foi testado.

## Contratos e melhoria
| Contrato | Rota | Paga | Regra |
|---|---|---|---|
| Local Dispatch | Dispatch → Mara, do outro lado da rua | 100 Credits, 1 Rep | Em qualquer gravidade. Volta ao quadro na virada seguinte |
| Upper Courier | Dispatch → Roof 7 | 140 Credits, 2 Rep | Suba por Launch quando a gravidade for UP |
| Return Courier | Roof 7 → Dispatch | 140 Credits, 2 Rep | Desça pela mesma abertura quando voltar a DOWN |

**Gravity Controller Mk II**, 300 Credits no quadro da Dispatch: 15% mais força para manobrar no ar. A velocidade máxima não muda.

Uma carga por vez. Credits, Rep e Mk II valem só enquanto o jogador está conectado.

## Playtest de 6 minutos
| # | Faça | Certo se |
|---|---|---|
| 1 | Aperte F na Dispatch, escolha 1 e aperte F para pegar | A caixa aparece nas costas e o HUD mostra `LOCKED` |
| 2 | Atravesse a rua e aperte F na Mara | `+100 Credits +1 Rep`, uma única vez |
| 3 | Pegue o Upper Courier e aperte R no caminho | Você volta ao abrigo, sem carga e sem pagamento |
| 4 | Pegue de novo, vá até Launch e aperte E na âncora | Continua preso quando a gravidade vira |
| 5 | Aperte E para soltar e manobre até o deck do Roof 7 | Pousa em pé, com a caixa. Entregue com F |
| 6 | Pegue o Return Courier e espere no deck ou na âncora | O HUD conta o tempo até DOWN |
| 7 | Desça pela abertura e entregue na Dispatch | `+140 Credits +2 Rep` |
| 8 | Compre o Mk II com 3 no quadro | O dial aparece no pulso |
| 9 | Repita a subida | A manobra responde melhor |

**Queremos ouvir de vocês:** ficou claro para onde ir? A espera pela virada cansou? O Mk II fez diferença? A rua parece habitada? Algo atrapalhou a câmera?

## Reconstruir
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-gt002.ps1
```
O mesmo código gera sempre o mesmo arquivo, com o mesmo SHA-256. Edições feitas no `.rbxlx` pelo Studio se perdem na próxima construção.

## Onde mudar cada coisa
| O quê | Arquivo |
|---|---|
| Contratos, pagamentos, preço e efeito do Mk II, alcance dos balcões | `src/gt002/shared/DeliveryConfig.luau` |
| Textos | `src/gt002/shared/UptownStrings.luau` |
| Prédios, balcões, placas, luzes e limites da câmera | `src/gt002/art/districts/old-uptown.json` |
| Modelos usados e seus materiais | `src/gt002/art/catalog.json` |
| Fachadas, piso, mercadorias e skyline criados por código | `tools/art/OldUptown.cs`, com as peças de `tools/art/CityKit.cs` |
| Céu, sol e atmosfera | `gt002.project.json` |
| Aparência das peças herdadas do laboratório | `src/gt002/art/lab-look.json` (só cor e material; a geometria não muda) |
| Gravidade, âncoras e ciclo de 60 s | `src/shared/GravityConfig.luau` (também muda o GT-001) |

**Novo distrito:** um JSON em `districts/`, com seus balcões, e as entradas em `DeliveryConfig`. Nenhum serviço conhece contrato, balcão ou bairro pelo nome.

## Testes
**Unitários.** Dê Play, troque para a visão **Server** e rode na Command Bar:
```lua
print(game:GetService("HttpService"):JSONEncode({ require(game.ServerStorage.UnitTest.RunUnitTest)(), require(game.ServerStorage.UnitTestGT002.Run)() }))
```

**Multicliente.** Com o Play parado, uma suíte por vez, com alguns segundos entre elas. Cada uma abre dois clientes:
```lua
task.spawn(function() print(game:GetService("HttpService"):JSONEncode(game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, { suite = "GT002LOOP" }))) end)
```
| Suíte | Cobre | Esperado |
|---|---|---|
| `GT002LOOP` | Contratos, pagamento, fraude, recuperação, saída e Mk II | 52/52 |
| `GT002ART` | Cidade montada, placas, nada sólido fora do previsto | 29/29 |
| `GT001` | Regressão da gravidade e das âncoras | 46/46 |

Reserve cerca de 6 GB de RAM. Se a chamada voltar sem resultado, a sessão anterior ainda estava fechando: repita. Isso não conta como aprovação.

**Acelerar as fases:** `ServerStorage.GravityLabDev`, atributo `Enabled`, como no GT-001. Só funciona no Studio.
