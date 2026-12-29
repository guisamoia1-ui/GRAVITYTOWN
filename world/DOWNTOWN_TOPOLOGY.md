# DOWNTOWN — topologia, plantas e direção visual

> **Atualização 29/12 D-NIGHT-02:** posição, profundidade, nomes e IDs do plano adotados provisoriamente na Alpha local; não pedir as quatro respostas durante a noite. M–P execução local isolada conforme [despacho](../prompts/GT-D-AUTONOMOUS-M-P-OVERNIGHT.md), U-GATE externo não aprovado. D-016: escolha única persistente sem troca nesta Alpha; decisão final futura. [QA proporcional](../development/PRODUCTION_EFFICIENCY_STANDARD.md) substitui três capturas/validações estéticas longas por ward. Os dados continuam planejamento até comprovada construção.

> **Construído localmente em 29/12/2026 (M a P).** Os 12 bairros e as 18 ligações deste plano existem no jogo, numa candidata local. Não publicada, e o U-GATE continua pendente. Estado e testes: [QA](../development/qa/GT-D-QA.md). O que ficou diferente do papel está na seção 9. Executa o [plano de produção](../development/PHASES-3-5-PRODUCTION_PLAN.md); nomes e números são hipóteses, IDs passam a valer quando o bairro abrir.
> Os dados estão em [`world/plans/downtown-plan.json`](plans/downtown-plan.json), fora do código do jogo. [`tools/check-downtown-plan.ps1`](../tools/check-downtown-plan.ps1) confere e desenha: hoje, **0 problemas**.
> Trabalho, licenças, missões e equipamento: [progressão](../systems/GT-D-PROGRESSION-PLAN.md). Código: [preflight](../systems/GT-U07-PHASE-3-PREFLIGHT.md).

![Planta e corte](maps/downtown-topology.png)

## 1. A forma da cidade
Uptown cresce para oeste e para cima. Downtown começa a leste, 300 studs abaixo da praça de Clockgate, e **desce para dentro da rocha**. Cada distrito fica mais fundo que o anterior, e a descida muda o jogo: em DOWN, um entregador cai em segundos aonde levaria um minuto a pé; em UP, o mesmo poço o devolve. Quem mora embaixo planeja o dia pela volta.

| Distrito | Bairros | Build | Marco à vista | O que só se faz ali |
|---|---|---|---|---|
| **Scrapmarket** | Dropgate, Tin Bazaar, Rivet Yard | M / GT-D01 | O sino da Bell Drop, que toca antes de cada virada | Começar, ler um recibo falso, entregar por baixo da rede |
| **Rust District** | Furnace Row, Copper Sump, Ropeworks | N / GT-D02 | A torre do forno | Carga frágil no calor, guinchos à mão, cisterna que muda de lado |
| **Black Rail** | Switchyard, Iron Span, Freight Vaults | O / GT-D03 | A ponte de ferro sobre o vão | Carga pesada e manifestos. **Nenhum trem anda:** é um pátio parado, e o jogo diz isso |
| **The Hollows** | Lantern Ward, Deep Foundry, Echo Archive | P / GT-D04 | A praça das lanternas | Devolver o que nunca chegou. The Abyss aparece no fundo, com placa de fechado |

**Não é Uptown com outra cor.** Em cima, ruas largas, madeira clara, verde e latão, e o perigo é o céu aberto. Embaixo, ruas estreitas cavadas na rocha, tijolo escuro, lona vinho, teto quase sempre perto, e o perigo é o buraco no chão. Em cima as redes ficam no alto; embaixo, ficam sob os pés.

## 2. Regras de cada bairro
1. Dois caminhos para fora, sempre. O verificador recusa um bairro com um só.
2. De um bairro ao vizinho há caminho a pé **coberto nas duas fases**.
3. Todo poço tem rede ou piso de parada em cima e embaixo, corrimão na borda, placa com a fase e uma escada coberta ao lado.
4. Uma área segura com checkpoint, pelo menos dois endereços com trabalho e um marco que se reconhece de longe.
5. Nenhum poço passa de um terço de uma fase subindo. O maior do plano, The Drain, tem 230 studs: 8,8 s.
6. Porta fechada se diz fechada: os trilhos e The Abyss têm placa e luz apagada, nunca um marcador do guia. The Divide, em Dropgate, **abriu na build Q** ([sistemas](../systems/GT-W-WORLD-SYSTEMS.md)).

## 3. Ligações
Estimativas pelas medidas de Uptown: 16 studs/s a pé, três studs de escada coberta para cada stud de altura, queda a 60 e subida a 26. **Não são tempos medidos.** Cada uma será medida em blocos cinza antes de receber arte.

| Ligação | De → para | Coberto | Poço | Altura | DOWN / UP |
|---|---|---:|---|---:|---|
| Bell Stair | Dropgate → Tin Bazaar | 205 studs, 13 s | The Bell Drop | 35 | 0.6 s / 1.3 s |
| Strap Stair | Dropgate → Rivet Yard | 197 studs, 12 s | Strap Hoist | 40 | 0.7 s / 1.5 s |
| Cloth Walk | Tin Bazaar → Rivet Yard | 250 studs, 16 s | Awning Drop | 75 | 1.2 s / 2.9 s |
| Slag Stair | Tin Bazaar → Furnace Row | 230 studs, 14 s | Slag Chute | 70 | 1.2 s / 2.7 s |
| Belt Bridge | Rivet Yard → Ropeworks | 290 studs, 18 s | Belt Drop | 90 | 1.5 s / 3.5 s |
| Cable Corridor | Furnace Row → Ropeworks | 241 studs, 15 s | nenhum | 55 | a pé |
| Sump Stair | Furnace Row → Copper Sump | 275 studs, 17 s | The Overflow | 85 | 1.4 s / 3.3 s |
| Winch Stair | Ropeworks → Copper Sump | 440 studs, 28 s | Winch Shaft | 140 | 2.3 s / 5.4 s |
| Ore Line | Furnace Row → Switchyard | 365 studs, 23 s | Ore Drop | 115 | 1.9 s / 4.4 s |
| Span Gate | Ropeworks → Iron Span | 380 studs, 24 s | Counterweight | 120 | 2 s / 4.6 s |
| Signal Stair | Switchyard → Iron Span | 223 studs, 14 s | Signal Lift | 50 | 0.8 s / 1.9 s |
| Vault Door | Switchyard → Freight Vaults | 212 studs, 13 s | nenhum | 20 | a pé |
| Crane Stair | Iron Span → Freight Vaults | 230 studs, 14 s | Crane Drop | 70 | 1.2 s / 2.7 s |
| Lamplighter's Way | Iron Span → Lantern Ward | 590 studs, 37 s | Lamp Well | 190 | 3.2 s / 7.3 s |
| Copper Deep | Copper Sump → Deep Foundry | 710 studs, 44 s | The Drain | 230 | 3.8 s / 8.8 s |
| Foundry Arch | Lantern Ward → Deep Foundry | 200 studs, 12 s | Ember Flue | 60 | 1 s / 2.3 s |
| Quiet Stair | Lantern Ward → Echo Archive | 320 studs, 20 s | Echo Well | 100 | 1.7 s / 3.8 s |
| Archive Hoist | Freight Vaults → Echo Archive | 680 studs, 42 s | Paper Drop | 220 | 3.7 s / 8.5 s |

## 4. Primeira etapa em plantas: GT-D01
![Plantas e cortes da GT-D01](maps/downtown-gtd01-blueprint.png)

### Dropgate, o hub
Quem chega pisa na plataforma coberta, a oeste, e vê de frente o sino pendurado sobre a rede da praça. O balcão do Undercounter fica à esquerda, a doze passos. A leste, um poço desce para o bazar e outro sobe para o pátio dos rebites. O primeiro trabalho não sai do bairro: do balcão até Old Sallow, debaixo do sino.
- **Três vistas principais:** da plataforma de chegada para o sino; da borda da Bell Drop para baixo, com o bazar aceso; do alto da Strap Stair para a praça inteira.
- **Rota em DOWN:** cair pela Bell Drop. **Em UP:** subir pela Strap Hoist. **Coberta:** Bell Stair e Strap Stair.

### Tin Bazaar
Uma rua só, comprida, com bancas dos dois lados e redes remendadas no lugar do teto. The Scales, a balança de Marguerite Tell, fica no meio; o forno de Pim, no fim de uma travessa. As casas sobem empilhadas por trás das bancas do norte.
- **Vistas:** a rua vista da Bell Stair; o forno de Pim aberto à noite; a Awning Drop de baixo, com os toldos em camadas até o pátio.

### Rivet Yard
O bairro mais alto do Scrapmarket. Um pátio de trabalho com rede por cima, porque ali é em UP que se cai. A oficina de correias de Dov Hask move volantes que se veem pela janela.
- **Vistas:** a torre dos volantes contra a rocha; a oficina por dentro; o vão da Awning Drop olhando para o bazar.

## 5. Direção visual, vista nas pranchas
Pranchas abertas em 28/12. Nada delas será copiado: servem de proporção, material e luz.

| Onde | Prancha e quadrante | O que se vê | Como vira peça do jogo |
|---|---|---|---|
| Chegada em Dropgate | [REF-002](../references/boards/REF-002-downtown-city.png) A | Terraço de ferro com guarda-corpo, casas-torre rebitadas com janelas âmbar sobre rocha negra, roda raiada enorme, bandeiras vinho, caixotes em guinchos, névoa azul no vão | Módulo de casa-torre em 3 alturas; roda como peça única com 1 material; névoa pela atmosfera, não por partículas |
| Tin Bazaar | REF-002 B | Redes e toldos vinho, verde-azulado e creme, lanternas em gaiola, chão de pedra com poças, engrenagens e barris, balcão com vendedor | Toldos do kit de Uptown com lona vinho; rede como teto; poças são só uma textura |
| Oficinas e balcões | REF-002 D | Mesa de tábuas com mapa, ferramentas na parede, prateleiras com pacotes, janela redonda de ventilador com luz fria, lâmpada âmbar | Sala com trabalho: 1 mesa, 1 parede de ferramentas, 1 janela-ventilador, 1 lâmpada |
| Casas e bordas | [REF-008](../references/boards/REF-008-gravity-infrastructure.png) C e D | Argolas presas na rocha, rede preta sobre a varanda, painéis vermelhos com argolas de latão, escada de ferro; um entregador preso por corrente e um caixote na rede | Argola na rocha usa a mesma âncora de Uptown; painel de grade em vinho; rede de borda |
| Gente do Undertow | [REF-007](../references/boards/REF-007-factions-characters.png) C e D | Jeans carvão, cachecol vinho, pacotes em tiras, remendos, mosquetão; veteranos com ombreiras rebitadas | O jogador usa o próprio avatar. Só moradores vestem isso; quem joga recebe cachecol e bolsa opcionais |
| Rust District | [REF-005](../references/boards/REF-005-delivery-cargo.png) B e D; REF-002 A | Lanterna de vidro com planta, caixa de ferro vermelha com cantoneiras; mochila remendada, armação de ferro com lanterna, carrinho de duas rodas | Carga frágil e pesada com aparência de baixo; o carrinho é enfeite parado |
| Black Rail | [REF-006](../references/boards/REF-006-transport-machines.png) C; REF-002 C; [REF-003](../references/boards/REF-003-vertical-world.png) C | Locomotiva vermelho-escura com faróis e vagão gradeado; trilho curvo com passarela, caixa d'água e guindaste; estação com luz azul e pontes empilhadas | Uma locomotiva e três vagões **parados**, 12 mil triângulos no total; faróis acesos; passarela ao lado do trilho |
| The Hollows | REF-003 A e C; REF-002 A | Terraços âmbar sob a cidade clara, cachoeiras, elevador treliçado, arcos de pedra | Praça das lanternas com 12 luzes, só 4 com sombra; cachoeira com 1 textura que corre |
| Equipamento | [REF-004](../references/boards/REF-004-gear-traversal.png) A, C e D; REF-005 D; [REF-K01](../references/boards/REF-K01-uptown-equipment.png) | Guincho de mão com corda, mochila com núcleo de vidro, luva com manômetro e manivela | Mesmos quatro lugares do corpo, ferro escuro e cobre no lugar de verde e latão. O gancho de lançar **não** entra: a âncora do jogo é outra |

**Paleta:** ferro `#3A3634`, tijolo queimado `#6E3B34`, vinho `#7A2430`, cobre `#B5713C`, lona creme `#CDBB97`, luz âmbar `#F2A33D`, verde-azulado só em canos e vidro `#3F6F6B`. Verde e latão ficam para Uptown.

**Legível sem ler:** borda de poço sempre com chevron amarelo e preto; argola sempre clara sobre fundo escuro; caminho coberto sempre com lâmpada quente. As três regras já valem em cima.

## 6. Orçamento por bairro
| | Dropgate | Outros |
|---|---:|---:|
| Triângulos à vista, qualidade alta | 220 mil | 180 mil |
| Draw calls, pior vista | 180 | 150 |
| Dados de arte | 12 MB, na entrada de quem nasce ali | 4 MB, por aproximação |
| Silhueta | — | 12 mil triângulos |
| Luzes com sombra | 4 | 4 |
| Materiais novos, em todo Downtown | 8 de 512 px | |

Modo simples obrigatório: ruas, poços, redes, argolas, balcões e placas funcionam sem nenhuma malha, como em Uptown.

## 7. Portas entre as etapas
Cada bairro passa por: blocos cinza jogáveis e medidos → planta com 0 problemas → suíte `WARD` → três vistas aprovadas → arte. Um distrito só abre com os três bairros, a rota coberta entre eles e a volta até Dropgate conferidas nas duas fases.

## 8. O que os criadores precisam decidir
1. A posição: a leste e abaixo, com 300 studs entre a praça de Clockgate e Dropgate.
2. As profundidades jogáveis (−260 a −760) no lugar dos números do lore, como foi feito em Uptown.
3. Os nomes dos doze bairros e dos moradores.
4. Trocar de lado depois da primeira escolha: proibir, permitir uma vez ou dar um segundo perfil (D-016).

## 9. Como ficou, depois de construído (29/12/2026)
Cada bairro é uma planta em `src/gt002/art/wards/` e um arquivo de dados em `src/gt002/shared/Wards/`. As coordenadas abaixo são o centro de cada um; y é a altura.

| Bairro | Centro (x, y, z) | O que se reconhece de longe |
|---|---|---|
| Dropgate | 300, −300, 0 | o sino da Bell Drop |
| Tin Bazaar | 445, −335, −115 | os toldos e as balanças |
| Rivet Yard | 435, −260, 115 | a roda da oficina de correias |
| Furnace Row | 600, −405, −60 | a torre do forno |
| Ropeworks | 625, −350, 160 | as redes e os tambores de cabo |
| Copper Sump | 560, −490, 60 | a cisterna |
| Switchyard | 780, −520, −90 | a locomotiva parada e a caixa-d'água |
| Iron Span | 815, −470, 110 | a ponte de ferro sobre o vão |
| Freight Vaults | 955, −540, −10 | a porta redonda do cofre |
| Lantern Ward | 815, −660, 215 | a árvore com doze lanternas |
| Deep Foundry | 655, −720, 170 | o sino novo dentro do molde |
| Echo Archive | 925, −760, 120 | as estantes de cartas devolvidas |

**Diferenças do papel**
- The Abyss, em Lantern Ward, é um portão fechado, com placa. Nenhum marcador do guia aponta para ele. The Divide, em Dropgate, também era até a build P; **desde a Q ele abre** e leva ao Lift Exchange.
- Os trens são peças paradas. Nenhum anda, e nenhum texto promete que andem.
- As águas de Lantern Ward são tiras fixas, sem efeito que se mexa.
- As rotas de desafio de cada equipamento não foram feitas (GT-D-G1 no backlog).
