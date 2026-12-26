# Catálogo de bairros e rotas de Uptown

> O que **existe e funciona** na build mais nova. O planejamento dos 16 bairros continua na [topologia](UPTOWN_TOPOLOGY.md).
> `OPEN` quer dizer: tem rua, colisão, rotas de ida e volta, checkpoint e trabalho pago, e passou na suíte `WARD`. Não quer dizer aprovado pelos criadores.

**Build F: 5 de 16 bairros abertos.**

| Bairro | Distrito | Estado | Trabalho que sai dele | Pessoas com nome |
|---|---|---|---|---|
| `CLOCKGATE` | Old Uptown | OPEN (build B) | Local, Upper, Return, Clock Parts, Fresh Fruit | a central, Mara, Nico, Pip, o relojoeiro |
| `ROOFLINE` | Upper District | OPEN (build E) | Number Three, Empty Spools (e Rope for the Loft, que sai de Clockgate) | Halyard, Ottilie, Brannoch, Wren |
| `TANNERS_STEPS` | Old Uptown | OPEN (build F) | First Hides, Resoled (e Number Seven, que sai de Clockgate) | Gerrit, Odette, Marit |
| `CHIMNEY_ROW` | Upper District | OPEN (build F) | Morning Rolls, Hoops (e Flour, que sai do mercado) | Ignace, Petra |
| `KITE_GREEN` | Upper District | OPEN (build F) | Kite Paper, Wind Report (e Silk Line, que sai da Roofline) | Anselm, Verity |
| os outros 11 | — | horizonte: silhueta, sem entrada falsa | — | — |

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
| Roofline, estação | Jardins e porto | portões fechados, com placa | — |

## Como um bairro novo entra
1. A planta: `src/gt002/art/wards/<nome>.json`. Pisos, telhados, redes, casas, portões, checkpoints e pessoas.
2. O conteúdo: `src/gt002/shared/Wards/<ID>.luau`. Balcões, contratos, missões, falas e placas.
3. `tools/check-wards.ps1` tem de dar **0 problemas**.
4. A suíte `WARD` tem de passar com o ID novo.

Mapa, guia, limites do mundo, licença, pagamento, salvamento e a versão simples saem daí. Nenhum sistema é editado para abrir um bairro.
