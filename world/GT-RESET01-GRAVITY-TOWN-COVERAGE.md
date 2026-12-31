# Gravity Town, a primeira ilha: cobertura (GT-RESET-01)

O que existe no arquivo entregue, zona por zona. Pedido: [despacho GT-RESET-01](../prompts/GT-RESET-01-GRAVITY-FIRST-FULL-ISLAND.md). Testes e números: [relatório de QA](../development/qa/GT-RESET-01-QA.md).

**"Feito" quer dizer construído e percorrido. Não quer dizer aprovado:** a beleza é julgamento dos criadores.

![A ilha inteira](../development/qa/gtreset01/island-whole.jpg)

## A planta
![Planta da ilha](../development/qa/gtreset01/map.jpg)

O desenho sai dos mesmos dados que constroem a ilha, em `src/gt002/art/isle.json`. Areia: praças e ruas. Verde-azulado: casas em fila, com passeio coberto. Amarelo: salas em que se entra. Roxo: monumentos. Azul: água. O número é a altura do chão. O norte, para onde olha a chegada, fica em cima.

**Os eixos:** x cresce para leste, z para o sul, y para cima. A ilha é uma meia-lua aberta para o norte. O núcleo luminoso flutua na baía, em (40, 165, −330).

## Tamanho
| | Medida |
|---|---|
| De ponta a ponta | cerca de 1.560 × 1.110 studs |
| Superfície vista de cima | **1,06 milhão de studs²** |
| Chão natural, com colisão | cerca de 735 mil studs² |
| Praças e ruas calçadas | cerca de 104 mil studs² |
| Altura das praças | de 98 (Long Pier) a 208 (Tanner's Steps): 110 studs de diferença |
| Ponto mais alto da montanha | cerca de 399 |

Medido com um raio a cada 6 studs, no arquivo entregue. O resto da superfície são telhados. A T2.A-X contou 526 mil studs² com outro método, somando os andares cobertos: os dois números **não se comparam** diretamente.

## Antes e depois, bairro por bairro
O antes é a T2.A-X.1, em que os bairros eram ilhotas ligadas por viadutos. O depois é uma ilha só. As posições são (x, z); a de antes é o centro dos balcões do bairro. Os nomes internos não mudaram, então salvamentos e contratos continuam a encontrar o bairro.

| Bairro (ID) | Antes | Agora: praça e altura | Área, studs² | Gancho¹ | Argolas | Balcões | Estado |
|---|---|---|---:|---:|---:|---:|---|
| Clockgate (`CLOCKGATE`), a chegada | 0, 0 | 0, 0 · 120 | 69.912 | 69 | 21 | 2 | feito |
| White Stairs (`WHITE_STAIRS`), praça da fonte orbital | −1043, −164 | 0, 290 · 150 | 48.096 | 87 | 9 | 4 | feito |
| **Gravity Institute (`GRAVITY_INSTITUTE`)** | não existia | −455, −18 · 184 | 119.736 | 216 | 23 | provas | feito |
| Archive Hill (`ARCHIVE_HILL`) | −1288, −280 | −290, 180 · 168 | 40.536 | 61 | 5 | 2 | feito |
| Glasshouse Terraces (`GLASSHOUSE_TERRACES`) | −529, −499 | −470, 272 · 198 | 58.572 | 53 | 8 | 2 | feito |
| Apothecary Walk (`APOTHECARY_WALK`), prado, ruínas e abrigo | −711, −490 | −612, 112 · 190 | 77.724 | 86 | 8 | 2 | feito |
| Millrace (`MILLRACE`) | −136, 249 | −196, 404 · 172 | 37.296 | 42 | 6 | 2 | feito |
| Tanner's Steps (`TANNERS_STEPS`), ao pé da montanha | −41, −230 | −336, 402 · 208 | 88.056 | 68 | 8 | 3 | feito |
| Waterstair (`WATERSTAIR`), lago e White Palace | −524, −776 | 16, 442 · 162 | 71.316 | 83 | 8 | 2 | feito |
| Chimney Row (`CHIMNEY_ROW`) | −225, −329 | 166, 546 · 184 | 37.368 | 64 | 5 | 2 | feito |
| Roofline (`ROOFLINE`) | −231, −126 | 262, 430 · 178 | 68.364 | 121 | 12 | 5 | feito² |
| Bonded Stores (`BONDED_STORES`) | −281, 256 | 300, 180 · 132 | 33.768 | 62 | 6 | 3 | feito |
| Tramshed (`TRAMSHED`), a estação | 174, −38 | 500, 240 · 108 | 36.036 | 57 | 4 | 3 | feito |
| Long Pier (`LONG_PIER`), porto, hangar e farol | −490, 294 | 706, 166 · 98 | 61.056 | 75 | 6 | 3 | feito² |
| Rigger's Rest (`RIGGERS_REST`) | −764, 225 | 562, 410 · 122 | 34.992 | 49 | 4 | 2 | feito |
| Kite Green (`KITE_GREEN`), moinhos | −624, −57 | 410, 566 · 156 | 63.828 | 68 | 12 | 2 | feito |
| Observatory Quay (`OBSERVATORY_QUAY`), observatório e cabo da travessia | −1332, 116 | 520, −128 · 148 | 112.176 | 98 | 17 | 2 | feito |

¹ Superfícies marcadas para o gancho: 1.359 na ilha. Argolas de segurança: 162. Pontos de volta depois de uma queda: 44. Balcões e placas: 41.
² Faltam os painéis de horários e de chegadas que existiam na versão anterior, um na Roofline e um no Long Pier. São decoração, sem função no jogo.

**Fora desta ilha, com o código preservado:** Downtown (12 bairros) e The Divide (3 espaços neutros). Os planos estão em `src/gt002/art/legacy/below`, e o arquivo da T2.A-X.1 continua jogável, com os dois.

## Monumentos
| Monumento | Onde (x, y, z) | Entra-se? |
|---|---|---|
| Gravity Institute | −458, 184, −152 | sim: átrio, três galerias, torre, cubo e terraço |
| White Palace | −14, 170, 667 | não: fachada e praça |
| Great Glasshouse | −528, 198, 318 | não |
| Observatório | 464, 150, −196 | não: a sala de trabalho fica na praça |
| Estação ferroviária | 530, 108, 150 | não |
| Hangar e Farol | 722, 98, 96 · 812, 98, 196 | não |
| Torre do sino, Rotunda, cúpula da Roofline | −262, 168, 234 · −246, 151, 82 · 330, 178, 424 | não |
| Três moinhos | 452/386/324, ~152, 640–660 | não |
| Ruínas do cabo oeste | −640, 188, 20 | sim, ao ar livre: criatura e resgate |

**Interiores:** 41 salas com balcão e pessoas, mais o Instituto. As cerca de 270 casas em fila têm porta, janelas e telhado alcançável pelo gancho, mas **não abrem**.

## Ruas
Todas começam e terminam numa praça. O comprimento é entre as bordas das praças; "subida" é o trecho mais íngreme, em altura por distância.

| Rua | Liga | Studs | Subida |
|---|---|---:|---:|
| **Grand Ascent** | chegada → praça da fonte | 178 | 0,17 |
| Bay Walk, oeste e leste | chegada → Archive Hill · Bonded Stores | 259 · 264 | 0,40 · 0,06 |
| West Avenue · East Avenue | praça da fonte → Archive Hill · Bonded Stores | 221 · 229 | 0,14 · 0,10 |
| Institute Way | Archive Hill → Instituto | 190 | 0,12 |
| Cliff Walk · West Rim | Instituto → ruínas → prado | 128 · 47 | 0,08 · 0,05 |
| Glass Road · Meadow Road | Archive Hill → estufa → prado | 152 · 178 | 0,34 · 0,12 |
| Lantern Stair · High Terrace · Tanner's Stair | Archive Hill, estufa e Millrace → Tanner's Steps | 181 · 140 · 98 | 0,31 · 0,11 · 0,43 |
| Mill Lane | praça da fonte → Millrace | 143 | 0,22 |
| Lake Walk · Lake Street | praça da fonte → lago → Chimney Row | 69 · 153 | 0,18 · 0,18 |
| Palace Walk | Chimney Row → White Palace | 151 | 0,12 |
| Roofline Street · Ridge Street · Hill Street | praça da fonte, Chimney Row e Bonded Stores → Roofline | 204 · 96 · 212 | 0,15 · 0,08 · 0,27 |
| Star Road · Crossing Walk | Bonded Stores → observatório → cabo da travessia | 327 · 153 | 0,07 · 0,08 |
| Tram Street · Harbor Road | Bonded Stores → estação → porto | 150 · 160 | 0,21 · 0,08 |
| Rigger Road · Wind Road · Kite Road | estação → Rigger's Rest → Kite Green → Chimney Row | 128 · 180 · 215 | 0,17 · 0,22 · 0,23 |

São 27 ruas, 4.606 studs. Uma varredura de 18.359 pontos no chão de todas elas não achou nenhum buraco.

**Dois caminhos até os destinos principais.** O Instituto se alcança pela Grand Ascent e West Avenue, pela Bay Walk ou pelo prado. A praça da fonte, pela rampa ou de telhado em telhado com o gancho. As ruínas, pelo Cliff Walk no chão ou pela rota no ar.

**Pontas sem saída, de propósito:** a praça do palácio, o porto e o cabo da travessia. A última é o ponto reservado para a viagem futura.

## Cada pedido do bloco A
| Pedido | O que há | Estado |
|---|---|---|
| Uma ilha de verdade, com massa e fundo orgânico | chão e penhasco contínuos, meia-lua, montanha, dois rios, lago e cachoeiras | feito |
| Sem redes, postes no vazio ou casas soltas | nenhuma rede, e tudo nasce do chão. Os lugares seguros são passeios cobertos, argolas e pérgolas | feito |
| Ruas abertas, rampas, destinos | 27 ruas e 21 praças | feito |
| Arquitetura detalhada e variada | 13 tipos de casa em marfim com telhado verde-água, em três famílias, e 17 bairros com monumento ou ofício próprio | feito. **As casas ainda se repetem mais que nas pranchas** |
| Mirantes | chegada, praça da fonte, terraço do Instituto, cabo da travessia, farol, lago | feito |
| Rotas de habilidade | telhados, Cliff Walk no ar, galerias do Instituto | feito |
| Moradores que reagem à virada | 88, com destinos e ofícios; correm para um teto ou uma argola | feito |
| Exploração, combate, resgate, convívio | ruínas, três criaturas, três pontos de resgate com abrigo, praças com assentos e trabalho | feito |
| Travessia futura e observatório | cabo e praça reservados, sem viagem | reservado |
| Espiral de ilhas no horizonte | seis silhuetas distintas, subindo no sentido anti-horário | feito, **não acessíveis** |
| Fauna visível | pombas em quatro praças e quatro bandos de gaivotas. As pombas levantam voo quando alguém chega e **7 segundos antes de cada virada**: são um aviso natural | feito com aves. Outros bichos: não há |

## O horizonte
Silhuetas leves, sem colisão. Nomes, ordem e poderes são os do [documento de identidade](GT-RESET01-ISLAND-IDENTITY.md), ainda proposta.

| Silhueta | Onde (x, y, z) |
|---|---|
| Verdant, a primeira, a leste | 682, 150, −731 |
| Azure | 634, 460, −1425 |
| Sunfall | 321, 750, −1822 |
| Tempest | −256, 940, −2084 |
| Frostveil | −915, 1070, −2055 |
| Meridian | −1568, 1110, −1682 |
