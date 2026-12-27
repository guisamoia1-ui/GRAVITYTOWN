# Catálogo de bairros e rotas de Uptown

> O que **existe e funciona** na build mais nova. O planejamento dos 16 bairros continua na [topologia](UPTOWN_TOPOLOGY.md).
> `OPEN` quer dizer: tem rua, colisão, rotas de ida e volta, checkpoint e trabalho pago, e passou na suíte `WARD`. Não quer dizer aprovado pelos criadores.

**Build G: 7 de 16 bairros abertos.**

| Bairro | Distrito | Estado | Trabalho que sai dele | Pessoas com nome |
|---|---|---|---|---|
| `CLOCKGATE` | Old Uptown | OPEN (build B) | Local, Upper, Return, Clock Parts, Fresh Fruit | a central, Mara, Nico, Pip, o relojoeiro |
| `ROOFLINE` | Upper District | OPEN (build E) | Number Three, Empty Spools (e Rope for the Loft, que sai de Clockgate) | Halyard, Ottilie, Brannoch, Wren |
| `TANNERS_STEPS` | Old Uptown | OPEN (build F) | First Hides, Resoled (e Number Seven, que sai de Clockgate) | Gerrit, Odette, Marit |
| `CHIMNEY_ROW` | Upper District | OPEN (build F) | Morning Rolls, Hoops (e Flour, que sai do mercado) | Ignace, Petra |
| `KITE_GREEN` | Upper District | OPEN (build F) | Kite Paper, Wind Report (e Silk Line, que sai da Roofline) | Anselm, Verity |
| `TRAMSHED` | Old Uptown | OPEN (build G) | Signal Lamps, Parcels for No. 7, A New Axle (e Morning Sort, que sai do Dispatch) | Wendell, Ada, Rufus, Lottie, Mr. Fenn |
| `MILLRACE` | Old Uptown | OPEN (build G) | Broken Paddle, Flour Run (e Grain, que sai do mercado) | Osric, Thea, Hobb, Sissel |
| os outros 9 | — | horizonte: silhueta, sem entrada falsa | — | — |

## Contratos com a licença Certified Courier
| Contrato | De → para | Paga | Regra |
|---|---|---:|---|
| `ROPE_LOFT` | Dispatch → Net Loft | 180 Cr, 2 Rep | — |
| `NUMBER_THREE` | Halyard → No. 3, Cooper's Cut | 130 Cr, 1 Rep | uma vez por fase |
| `EMPTY_SPOOLS` | Rooflight Station → Dispatch | 180 Cr, 2 Rep | — |
| `NUMBER_SEVEN_POST` | Dispatch → No. 7, Tanner's Steps | 90 Cr, 1 Rep | uma vez por fase |
| `FIRST_HIDES` | Tannery → Cordwainer | 90 Cr, 1 Rep | uma vez por fase |
| `RESOLED` | Cordwainer → Dispatch | 110 Cr, 1 Rep | — |
| `FLOUR` | Pip → padaria | 190 Cr, 2 Rep | — |
| `MORNING_ROLLS` | Padaria → No. 3, Cooper's Cut | 100 Cr, 1 Rep | uma vez por fase |
| `HOOPS` | Ferreira → Halyard | 160 Cr, 2 Rep | — |
| `SILK_LINE` | Net Loft → oficina de pipas | 130 Cr, 2 Rep | — |
| `KITE_PAPER` | Oficina de pipas → Wind House | 70 Cr, 1 Rep | uma vez por fase |
| `WIND_REPORT` | Wind House → Rooflight Station | 110 Cr, 1 Rep | — |
| `MORNING_SORT` | Dispatch → Sorting Hall | 80 Cr, 1 Rep | uma vez por fase |
| `SIGNAL_LAMPS` | Ada's Workshop → The Signal Box | 80 Cr, 1 Rep | uma vez por fase |
| `SEVEN_PARCELS` | Sorting Hall → No. 7, Middle Steps | 170 Cr, 2 Rep | — |
| `AXLE` | Ada's Workshop → Thea, Wheelwright | 220 Cr, 2 Rep | — |
| `GRAIN` | Pip's Produce → Osric's Mill | 80 Cr, 1 Rep | uma vez por fase |
| `BROKEN_PADDLE` | Osric's Mill → Thea, Wheelwright | 80 Cr, 1 Rep | uma vez por fase |
| `MILL_FLOUR` | Osric's Mill → Ignace's Bakery | 260 Cr, 2 Rep | — |

## Missões
Cada uma é paga uma vez e fica salva com o progresso.

| Missão | Quem pede | Passos | Paga |
|---|---|---|---:|
| The Late Eleven | Mr. Fenn, Tramshed | Ada → entregar Signal Lamps → Rufus → Mr. Fenn | 60 Cr, 1 Rep |
| A Parcel Without an Address | Wendell, Tramshed | Osric, em Millrace → Ignace, em Chimney Row → Wendell | 180 Cr, 2 Rep |
| The Quiet Wheel | Sissel, Millrace | Osric → entregar Broken Paddle → Sissel | 60 Cr, 1 Rep |

## Conexões
| De | Para | Caminho coberto, nas duas fases | Atalho da gravidade |
|---|---|---|---|
| Clockgate, jardim | Roofline, doca | Windlass Tower | The Drop: sobe em UP, desce em DOWN |
| Clockgate, mirante da Roof 7 | Roofline, torre | Gallery | — |
| Clockgate, travessa ao lado do Dispatch | Tanner's Steps | Tanner's Lane | — |
| Tanner's Steps, baixo | Tanner's Steps, alto | escadas cobertas | Hoistway: sobe em UP, desce em DOWN |
| Tanner's Steps | Chimney Row | escada coberta | — |
| Chimney Row | Roofline | Cooper's Stair | — |
| Chimney Row, rua | Chimney Row, forno | escada coberta | The Flue |
| Roofline | Kite Green | Kite Stair | — |
| Kite Green, gramado | Wind House | escada coberta | Updraft |
| Clockgate, poço | Tramshed | Shaft Walk | — |
| Tramshed, galpões | Tramshed, sinais | escada coberta | Car Lift |
| Clockgate, mercado | Millrace, cais | Mill Stair | — |
| Millrace, cais | Millrace, canal de baixo | escada coberta | The Sluice |
| Roofline, estação | Jardins e porto | portões fechados, com placa | — |

## Como um bairro novo entra
1. A planta: `src/gt002/art/wards/<nome>.json`. Pisos, telhados, redes, casas, portões, checkpoints e pessoas.
2. O conteúdo: `src/gt002/shared/Wards/<ID>.luau`. Balcões, contratos, missões, falas e placas.
3. `tools/check-wards.ps1` tem de dar **0 problemas**.
4. A suíte `WARD` tem de passar com o ID novo.

Mapa, guia, limites do mundo, licença, pagamento, salvamento e a versão simples saem daí. Nenhum sistema é editado para abrir um bairro.
