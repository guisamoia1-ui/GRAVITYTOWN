# Uptown reconstruída (GT-B02 / T2.A-X)

Como a cidade ficou no arquivo entregue. O pedido está em [FULL UPTOWN REBUILD](GT-B02-UPTOWN-FULL-REBUILD-SCOPE.md) e [LIVING CITY](GT-B02-LIVING-CITY-ROUTES.md). Os testes estão no [relatório de QA](../development/qa/GT-B02-T2AX-QA.md).

## Antes e depois, na mesma escala
| Antes (T1.5) | Depois (GT-B02) |
|---|---|
| ![Uptown antes](../development/qa/gtb02/map-before.png) | ![Uptown depois](../development/qa/gtb02/map-after.png) |

Verde-azulado: caminho coberto, seguro com a gravidade para baixo ou para cima. Areia: praça ou rua aberta. Marrom claro: rampa ou ponte. Vermelho: casas. Os dois desenhos saem do próprio mapa do jogo, com `tools/draw-map.ps1`.

![Uptown vista de cima, no jogo](../development/qa/gtb02/city-above.jpg)

## Tamanho
Chão em que se anda nos 15 bairros refeitos: de **237.808 para cerca de 526.000 studs²**, ou **2,2 vezes**. A meta sugerida era 1,5. Clockgate não entra nessa conta: o miolo dele foi mantido.

## Os cinco distritos
- **Old Uptown** (Clockgate, Millrace, Tanner's Steps, Tramshed): estação monumental, praça com torre do relógio e chafariz, bonde, cais com canal, curtumes em degraus. Tijolo, telhado de ardósia e verde de cobre.
- **Upper District** (Roofline, Chimney Row, Kite Green): ruas em vários andares ligadas por escadarias, poços de gravidade e viadutos. A Rooflight Station fica 96 studs acima da praça.
- **Hanging Gardens** (Glasshouse Terraces, Apothecary Walk, Waterstair): estufas, terraços de ervas e uma escada d'água entre jardins.
- **Cloud Harbor** (Long Pier, Bonded Stores, Rigger's Rest): cais largos, armazéns, guindastes e dirigíveis atracados.
- **Sky Capital** (White Stairs, Archive Hill, Observatory Quay): avenida branca, pátios de honra, arquivo e observatório, no ponto mais alto da cidade.

## O caminho principal
Station Square → **Grand Ascent**, rampa de 30 studs de largura e 60 de altura → Crown Square → Ridge Ramp → Rooflight Station → viadutos para os jardins, o porto e a capital → Grand White Stair. Tudo se anda a pé. Todo viaduto tem um lado coberto e chega a um bairro com portas, moradores e trabalho.

## Bairro por bairro
| Bairro | Área antes | Área agora | Casas e salas | Entradas | Pontos com gancho¹ |
|---|---|---|---|---|---|
| Millrace | 8.664 | 34.520 | 19 | 5 | 25 de 27 |
| Tanner's Steps | 8.328 | 26.448 | 28 | 2 | 21 de 21 |
| Tramshed | 8.128 | 23.448 | 22 | 3 | 29 de 30 |
| Roofline | 18.320 | 38.812 | 34 | 7 | 17 de 18 |
| Chimney Row | 9.920 | 27.136 | 28 | 2 | 28 de 31 |
| Kite Green | 16.776 | 26.180 | 21 | 2 | 22 de 25 |
| Glasshouse Terraces | 24.640 | 37.380 | 13 | 4 | 16 de 17 |
| Apothecary Walk | 15.672 | 37.908 | 16 | 3 | 15 de 18 |
| Waterstair | 15.168 | 30.288 | 18 | 2 | 22 de 24 |
| Long Pier | 17.760 | 48.668 | 21 | 3 | 18 de 18 |
| Bonded Stores | 13.056 | 16.716 | 16 | 2 | 10 de 13 |
| Rigger's Rest | 11.544 | 31.116 | 16 | 2 | 22 de 28 |
| White Stairs | 31.832 | 82.736 | 31 | 4 | 11 de 17 |
| Archive Hill | 22.992 | 30.696 | 14 | 2 | 18 de 20 |
| Observatory Quay | 15.008 | 33.676 | 11 | 2 | 22 de 26 |
| Clockgate | mantido | mantido | mantido | todas | sim |

¹ De cada ponto ao lado de uma argola, o gancho achou pelo menos uma beirada boa. Vale igual para as duas gravidades.

**Nenhum dos 15 bairros ficou com o desenho antigo.** Em **Clockgate**, o quarteirão fundador, a planta foi mantida porque nela estão o começo do jogo, a primeira entrega e as rotas da T1.5. Ali mudaram a rocha, os arredores, as fachadas de trás e as redes, que saíram.

## Seguro sem gaiolas
- As redes douradas saíram de Uptown. Cada bairro tem ruas cobertas em volta da praça, argolas e corrimãos.
- Quem é pego numa praça aberta sobe para o céu e volta ao último ponto seguro.
- Há sempre um caminho coberto entre a chegada, os balcões e a saída de cada bairro.
- **Downtown ainda usa as redes antigas.** A reconstrução dela não fazia parte deste pedido.

## Ilhas
A rocha é terreno contínuo, com paredão, estratos e vegetação pendente, e por dentro tem um núcleo que mantém a silhueta de longe. Viadutos e pontes nascem em encontros de pedra.

## O que não mudou
Nomes internos dos bairros, salvamentos, contratos, licenças, reputação, equipamentos e os dois pontos de partida. Nenhum contrato foi retirado; um foi acrescentado (STATION_GLASS).
