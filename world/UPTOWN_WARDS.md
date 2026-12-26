# Catálogo de bairros e rotas de Uptown

> O que **existe e funciona** na build mais nova. O planejamento dos 16 bairros continua na [topologia](UPTOWN_TOPOLOGY.md).
> `OPEN` quer dizer: tem rua, colisão, rotas de ida e volta, checkpoint e trabalho pago, e passou na suíte `WARD`. Não quer dizer aprovado pelos criadores.

**Build E: 2 de 16 bairros abertos.**

| Bairro | Distrito | Estado | Trabalho que sai dele | Pessoas com nome |
|---|---|---|---|---|
| `CLOCKGATE` | Old Uptown | OPEN (build B) | Local, Upper, Return, Clock Parts, Fresh Fruit | a central, Mara, Nico, Pip, o relojoeiro |
| `ROOFLINE` | Upper District | OPEN (build E) | Number Three, Empty Spools (e Rope for the Loft, que sai de Clockgate) | Halyard, Ottilie, Brannoch, Wren |
| os outros 14 | — | horizonte: silhueta, sem entrada falsa | — | — |

## Contratos com a licença Certified Courier
| Contrato | De → para | Paga | Regra |
|---|---|---:|---|
| `ROPE_LOFT` | Dispatch → Net Loft | 180 Cr, 2 Rep | — |
| `NUMBER_THREE` | Halyard → No. 3, Cooper's Cut | 130 Cr, 1 Rep | uma vez por fase |
| `EMPTY_SPOOLS` | Rooflight Station → Dispatch | 180 Cr, 2 Rep | — |

## Conexões
| De | Para | Caminho coberto, nas duas fases | Atalho da gravidade |
|---|---|---|---|
| Clockgate, jardim | Roofline, doca | Windlass Tower | The Drop: sobe em UP, desce em DOWN |
| Clockgate, mirante da Roof 7 | Roofline, torre | Gallery | — |
| Roofline, estação | Jardins e porto | portões fechados, com placa | — |

## Como um bairro novo entra
1. A planta: `src/gt002/art/wards/<nome>.json`. Pisos, telhados, redes, casas, portões, checkpoints e pessoas.
2. O conteúdo: `src/gt002/shared/Wards/<ID>.luau`. Balcões, contratos, missões, falas e placas.
3. `tools/check-wards.ps1` tem de dar **0 problemas**.
4. A suíte `WARD` tem de passar com o ID novo.

Mapa, guia, limites do mundo, licença, pagamento, salvamento e a versão simples saem daí. Nenhum sistema é editado para abrir um bairro.
