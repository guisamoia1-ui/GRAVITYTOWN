# DOWNTOWN — licenças, trabalho, história e equipamento

> **Atualização 29/12 D-NIGHT-02:** executar os dados existentes localmente conforme [M–P](../prompts/GT-D-AUTONOMOUS-M-P-OVERNIGHT.md); U-GATE externo pendente. Números e Tether Core hipóteses, preferir variante equivalente de stats seguros em vez de atrasar P com novo sistema. Não criar moeda, loja ou progressão paga. Testes proporcionais [D-FAST-01](../development/PRODUCTION_EFFICIENCY_STANDARD.md).

> **Construído localmente em 29/12/2026 (M a P).** Licenças, 48 contratos, 12 missões, 8 páginas e 6 peças estão no jogo, numa candidata local e não publicada. O U-GATE continua pendente. [QA](../development/qa/GT-D-QA.md). O que mudou do papel está na seção 7. Os números vêm de [`downtown-plan.json`](../world/plans/downtown-plan.json), conferidos por [`check-downtown-plan.ps1`](../tools/check-downtown-plan.ps1).
> Mapa e bairros: [topologia](../world/DOWNTOWN_TOPOLOGY.md) · Código: [preflight](GT-U07-PHASE-3-PREFLIGHT.md).

## 1. A escada do Undertow
Mesmos cinco degraus e mesmos números de Reputação que em cima. Nenhum degrau pede dinheiro, equipamento ou sorte com a fase, e licença nunca fecha rua.

| Licença | Reputação | Trabalho que pede | O que abre |
|---|---:|---|---|
| Street Runner | 0 | — | Cinco trabalhos do Scrapmarket |
| Smuggler | 7 | First Drop, Under Counter e Long Way Up | O resto do Scrapmarket e o começo do Rust District |
| Freerunner | 18 | 3 diferentes de Smuggler, no Scrapmarket ou no Rust | Carga frágil, Copper Sump |
| Enforcer | 38 | 4 diferentes de Freerunner no Rust District, um deles frágil | Black Rail, carga pesada |
| Underlord | 65 | 4 diferentes de Enforcer em Black Rail, um deles pesado | The Hollows |

**Conferido no papel:** antes de cada degrau existem contratos suficientes para escolher, e nenhum pede algo que só ele abre. Fazendo cada trabalho e missão **uma vez**, a Reputação disponível é 9 de 7, 27 de 18, 44 de 38 e 66 de 65. O último degrau é justo demais: quem pular uma missão terá de repetir alguma entrega. Rever na GT-D03.

"Contrabando" aqui é correio sem carimbo: pão, cartas, peças. Nada de armas, drogas ou gente.

## 2. Contratos
Quarenta e oito: 39 normais, 4 frágeis, 3 pesados e 2 expressos. **Tempo e pagamento são estimativas** por distância, com a mesma fórmula que descreve os 56 contratos de Uptown (55 Credits mais 0,25 por stud). Pela conta, rendem de 259 a 357 Credits por minuto, perto dos 238 a 377 medidos em cima. Só valem depois de medidos em blocos cinza.

| Contrato | Build | De → para | Licença | Carga | Paga | DOWN / UP |
|---|---|---|---|---|---:|---|
| `FIRST_DROP` | M | Dropgate → Dropgate | Street Runner | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `UNDER_COUNTER` | M | Dropgate → Tin Bazaar | Street Runner | normal | 100 Cr, 2 Rep | 11 s / 13 s |
| `LONG_WAY_UP` | M | Tin Bazaar → Dropgate | Street Runner | normal | 100 Cr, 2 Rep | 13 s / 11 s |
| `BELT_BUCKLES` | M | Rivet Yard → Dropgate | Street Runner | normal | 100 Cr, 1 Rep | 10 s / 12 s |
| `NIGHT_BREAD` | M | Tin Bazaar → Tin Bazaar | Street Runner | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `TIN_RECEIPTS` | M | Dropgate → Rivet Yard | Smuggler | normal, uma por fase | 100 Cr, 1 Rep | 12 s / 11 s |
| `RIVET_BUCKETS` | M | Rivet Yard → Tin Bazaar | Smuggler | normal | 110 Cr, 1 Rep | 13 s / 16 s |
| `PATCHED_CANVAS` | M | Tin Bazaar → Rivet Yard | Smuggler | normal | 120 Cr, 1 Rep | 16 s / 15 s |
| `BAZAAR_SCALES` | M | Tin Bazaar → Tin Bazaar | Smuggler | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `COAL_TOKENS` | N | Tin Bazaar → Furnace Row | Smuggler | normal | 100 Cr, 1 Rep | 10 s / 14 s |
| `HOT_RIVETS` | N | Furnace Row → Rivet Yard | Smuggler | normal | 170 Cr, 2 Rep | 30 s / 26 s |
| `FURNACE_SHIFT` | N | Furnace Row → Furnace Row | Smuggler | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `SPARE_ROPE` | N | Ropeworks → Rivet Yard | Smuggler | normal | 120 Cr, 1 Rep | 18 s / 14 s |
| `CABLE_DRUM` | N | Ropeworks → Furnace Row | Smuggler | normal | 120 Cr, 1 Rep | 15 s / 15 s |
| `WINCH_HANDLES` | N | Rivet Yard → Ropeworks | Smuggler | normal | 110 Cr, 1 Rep | 12 s / 18 s |
| `PUMP_LEATHERS` | N | Ropeworks → Copper Sump | Smuggler | normal | 130 Cr, 1 Rep | 10 s / 28 s |
| `SCRAP_MANIFEST` | N | Dropgate → Furnace Row | Smuggler | normal | 150 Cr, 2 Rep | 21 s / 27 s |
| `GAUGE_GLASS` | N | Furnace Row → Copper Sump | Freerunner | fragile | 110 Cr, 1 Rep | 9 s / 17 s |
| `SUMP_LENSES` | N | Copper Sump → Ropeworks | Freerunner | fragile | 140 Cr, 1 Rep | 28 s / 13 s |
| `MERCURY_VIALS` | N | Copper Sump → Tin Bazaar | Freerunner | fragile | 160 Cr, 2 Rep | 32 s / 23 s |
| `COPPER_PLATES` | N | Copper Sump → Furnace Row | Freerunner | normal | 110 Cr, 1 Rep | 17 s / 11 s |
| `VALVE_KEYS` | N | Copper Sump → Copper Sump | Freerunner | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `NET_WEIGHTS` | N | Ropeworks → Dropgate | Freerunner | normal | 160 Cr, 2 Rep | 28 s / 26 s |
| `FLOOD_BOOK` | N | Copper Sump → Dropgate | Freerunner | normal | 210 Cr, 2 Rep | 44 s / 34 s |
| `BELLOWS_SKIN` | N | Rivet Yard → Furnace Row | Freerunner | normal | 160 Cr, 2 Rep | 23 s / 30 s |
| `SALVAGE_TAGS` | N | Furnace Row → Ropeworks | Freerunner | normal, uma por fase | 120 Cr, 1 Rep | 15 s / 15 s |
| `SIGNAL_OIL` | O | Furnace Row → Switchyard | Enforcer | normal | 120 Cr, 1 Rep | 12 s / 23 s |
| `POINTS_LEVER` | O | Switchyard → Switchyard | Enforcer | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `RAIL_CHAIRS` | O | Furnace Row → Iron Span | Enforcer | heavy | 180 Cr, 2 Rep | 26 s / 35 s |
| `SPAN_BOLTS` | O | Switchyard → Iron Span | Enforcer | normal | 110 Cr, 1 Rep | 14 s / 13 s |
| `SAFE_DOOR` | O | Freight Vaults → Switchyard | Enforcer | heavy | 110 Cr, 1 Rep | 13 s / 13 s |
| `NIGHT_WAYBILL` | O | Switchyard → Freight Vaults | Enforcer | normal, uma por fase | 110 Cr, 1 Rep | 13 s / 13 s |
| `BRAKE_BLOCKS` | O | Ropeworks → Iron Span | Enforcer | normal | 130 Cr, 1 Rep | 12 s / 24 s |
| `VAULT_LEDGER` | O | Freight Vaults → Dropgate | Enforcer | normal | 280 Cr, 3 Rep | 63 s / 51 s |
| `CRANE_CHAIN` | O | Iron Span → Freight Vaults | Enforcer | heavy | 110 Cr, 1 Rep | 11 s / 14 s |
| `LAST_TRAIN` | O | Switchyard → Tin Bazaar | Enforcer | express | 180 Cr, 2 Rep | 37 s / 26 s |
| `BUFFER_GREASE` | O | Copper Sump → Switchyard | Enforcer | normal | 180 Cr, 2 Rep | 29 s / 34 s |
| `SPAN_WATCH` | O | Iron Span → Iron Span | Enforcer | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `LAMP_WICKS` | P | Iron Span → Lantern Ward | Underlord | normal | 150 Cr, 2 Rep | 10 s / 37 s |
| `SMALL_LAMPS` | P | Lantern Ward → Lantern Ward | Underlord | normal, uma por fase | 90 Cr, 1 Rep | 8 s / 8 s |
| `BELL_METAL` | P | Deep Foundry → Dropgate | Underlord | normal | 340 Cr, 3 Rep | 89 s / 51 s |
| `CASTING_SAND` | P | Copper Sump → Deep Foundry | Underlord | normal | 170 Cr, 2 Rep | 12 s / 44 s |
| `MOULD_FRAMES` | P | Lantern Ward → Deep Foundry | Underlord | normal | 100 Cr, 1 Rep | 10 s / 12 s |
| `RETURNED_MAIL` | P | Freight Vaults → Echo Archive | Underlord | normal | 160 Cr, 2 Rep | 12 s / 42 s |
| `QUIET_SHELF` | P | Echo Archive → Lantern Ward | Underlord | normal | 120 Cr, 1 Rep | 20 s / 12 s |
| `INK_AND_LEAD` | P | Deep Foundry → Echo Archive | Underlord | normal | 160 Cr, 2 Rep | 23 s / 32 s |
| `ECHO_PLATES` | P | Echo Archive → Iron Span | Underlord | fragile | 220 Cr, 2 Rep | 57 s / 27 s |
| `NO_ADDRESS` | P | Echo Archive → Dropgate | Underlord | express | 400 Cr, 3 Rep | 106 s / 67 s |

## 3. Capítulo: The Missing Address
Em cima, The Courier's Ledger termina com uma encomenda para uma rua que não existe e três recibos de antes da primeira virada, carimbados UP ONLY. Embaixo, alguém guarda o outro lado desses recibos. Oito páginas, na ordem das licenças:

| Página | Quem conta | O que se descobre |
|---|---|---|
| 1. The First Drop | Bettany Crane, Dropgate | O sino toca antes da virada porque alguém embaixo sabe a hora. Ninguém em cima avisa |
| 2. The Tin Receipt | Marguerite Tell, Tin Bazaar | Um recibo de lata traz o mesmo número de um dos três de Uptown, carimbado DOWN ONLY |
| 3. Copper Debt | Ysolde Marrow, Copper Sump | O livro da cisterna registra água que caiu para cima um dia antes da data oficial |
| 4. Under the Net | Nell Tarrow, Ropeworks | As redes foram encomendadas antes de alguém precisar delas |
| 5. Switchyard Manifest | Conrad Vale, Switchyard | Um vagão chegou lacrado, com o endereço raspado |
| 6. The Lamps | Mother Quill, Lantern Ward | As lanternas têm nomes de ruas. Uma delas não está em mapa nenhum |
| 7. The Missing Address | Severin Lull, Echo Archive | A rua existe. Alguém a tirou dos dois mapas |
| 8. The Unsent Letter | Severin Lull e Old Sallow | A carta tem remetente e nunca saiu. O jogador escolhe: guardar, devolver ou entregar ao sino |

A causa da primeira virada **não** é revelada, e o texto não a insinua como fato: isso continua reservado aos criadores. A escolha final muda uma fala, nunca o progresso nem o pagamento.

### Missões fora do capítulo
| Missão | Quem pede | Passos | Rep |
|---|---|---|---:|
| No Credit | Pim Arkwell | entregar Night Bread → Bettany → Pim | 1 |
| The Long Belt | Dov Hask | entregar Belt Buckles → Old Sallow → Dov | 1 |
| The Cold Shift | Harl Venn | entregar Furnace Shift → Pim → Harl | 1 |
| The Wrong Whistle | Tamsin Poole | entregar Span Watch → Conrad → Tamsin | 2 |

Doze ao todo, contando as oito páginas. Usam a mesma lista de passos de hoje: falar ou entregar.

## 4. Moradores
| Pessoa | Onde e o que faz | Quer | Contradição | Uma fala |
|---|---|---|---|---|
| Bettany Crane | Undercounter Dispatch, Dropgate | Que nenhuma encomenda se perca | Diz que não anota nada e tem trinta anos de cadernos | *"No names, no stamps. Sign here."* |
| Old Sallow | Debaixo do sino, Dropgate | Que alguém ouça o sino direito | Toca a hora para todos e não tem relógio | *"It rings before. Think about that."* |
| Marguerite Tell | The Scales, Tin Bazaar | Peso justo | A balança dela é honesta; os recibos, não | *"I sell tin. The paper is a courtesy."* |
| Pim Arkwell | Pim's Oven, Tin Bazaar | Parar de fiar | Fia para todo mundo | *"Last time. I said that last time."* |
| Dov Hask | Belt Workshop, Rivet Yard | Uma correia que não gaste | Sua melhor correia o deixaria sem trabalho | *"It'll outlive you. Bad for business."* |
| Harl Venn | O forno, Furnace Row | Manter o fogo aceso | Tem medo do escuro, não do calor | *"Cold's worse. Cold is quiet."* |
| Ysolde Marrow | A cisterna, Copper Sump | Ser paga pela água | Também deve, e sabe a quem | *"The water keeps better books than you."* |
| Nell Tarrow | Ropeworks | Que as redes nunca sejam usadas | Conta cada pessoa que cai nelas | *"Four hundred and six. All fine. All stupid."* |
| Conrad Vale | Switchyard | Que o trem volte | Assina todo dia a chegada de um trem que não vem | *"On time. As always."* |
| Tamsin Poole | A guarita da ponte, Iron Span | Uma noite sem alarme | Dá os alarmes para não ficar sozinha | *"Heard a whistle. Didn't you?"* |
| Imke Rood | Os cofres, Freight Vaults | Uma chave que falta | Já a encontrou e não abriu | *"Some doors are doing their job."* |
| Mother Quill | A praça, Lantern Ward | Que toda lanterna tenha nome | Uma tem, e ela não diz qual é | *"That one's lit for someone late."* |
| Garrick Oum | O sino novo, Deep Foundry | Fundir um sino melhor | Só ele sabe que o velho não está rachado | *"Perfect bell. Shame about the note."* |
| Severin Lull | As prateleiras, Echo Archive | Devolver tudo | Guarda uma carta que é dele | *"Everything here was sent. Nothing arrived."* |

Moradores comuns não são vilões. Ninguém pede dinheiro ao jogador nem o engana com pagamento.

## 5. Equipamento
Seis peças, nos mesmos quatro lugares do corpo e com os mesmos seis números que o jogo já limita. Equivalentes às de cima, com outra feição. **Ninguém precisa comprar nada para subir de licença.**

| Peça | Lugar | Preço | Licença · balcão | Efeito | Contrapartida | Prancha |
|---|---|---:|---|---|---|---|
| Scrap Dial | pulso | 300 | Street Runner · Undercounter | Controle no ar ×1,15 | não soma com a Dual Coil | REF-K01 01; REF-004 D |
| Rivetline | cintura | 650 | Smuggler · Belt Workshop | Âncora a 15 studs, em vez de 12 | recarga de 0,65 s, em vez de 0,35 | REF-K01 02; REF-007 D |
| Dual Coil | pulso | 1.100 | Freerunner · Furnace Row | Controle no ar ×1,30 | ocupa o lugar do Scrap Dial | REF-K01 03; REF-004 D |
| Shock Crate | costas | 1.300 | Freerunner · Copper Sump | Batida tira metade da condição | exclui o Rail Harness | REF-K01 04; REF-005 D |
| Rail Harness | costas | 1.800 | Enforcer · Switchyard | Carga pesada controla ×0,90, em vez de ×0,75 | não protege carga frágil | REF-K01 05; REF-005 D |
| Tether Core | peito | 2.800 | Underlord · Lantern Ward | **Hipótese, só com protótipo** | a definir | REF-K01 06; REF-004 C |

**Aparência:** nas pranchas de Uptown, as peças são azul-petróleo com latão polido e couro. As de baixo trocam por ferro escuro, cobre e lona vinho, com remendo e parafuso à vista, e mantêm a silhueta de cada lugar do corpo. O ponteiro e a luz âmbar continuam: são o que diz ao jogador que a peça está ligada. Até 1.800 triângulos cada; o conjunto, até 8.000.

**Tether Core.** A ideia é descer com controle: em DOWN, frear a queda enquanto se segura o botão da âncora perto de uma argola. O risco é virar um jeito de flutuar para sempre. Protótipo isolado antes de prometer: queda nunca acima de 60, subida nunca acima de 26, uso só com argola a 15 studs, no máximo 3 s seguidos. Se não divertir sem quebrar rota, a peça passa a ser a versão de baixo do Windrunner.

**Lição da build K:** equipamento quase não encurta as rotas de Uptown, porque o guia já escolhe o melhor caminho. Em Downtown, cada peça nasce com uma rota de desafio que só existe para ela, sempre opcional e nunca num contrato de licença:
| Peça | Rota de desafio |
|---|---|
| Scrap Dial e Dual Coil | Slag Chute com três aros fora do centro |
| Rivetline | Argolas a 14 studs sob a Belt Bridge |
| Shock Crate | Copper Sump pelo Overflow, em vez da escada |
| Rail Harness | Crane Drop com carga pesada, pousando na plataforma estreita |
| Tether Core | The Drain com parada no meio |

## 6. O que falta provar, na ordem
1. Blocos cinza de Dropgate com um poço e a volta coberta, medidos nas duas fases.
2. Um jogador novo entende por que se começa embaixo, sem ler nada antes.
3. A mesma conta de Credits por minuto dos dois lados, com roteiro automático igual ao `JOURNEY`.
4. O Tether Core num mapa de teste separado.

## 7. O que mudou do papel para o jogo (29/12/2026)
| Tema | No papel | No jogo | Motivo |
|---|---|---|---|
| Reputação de Safe Door, Crane Chain e Brake Blocks | 1 | **2** | Sobrava 1 ponto antes do último degrau. Agora são 69 pontos disponíveis para os 65 pedidos (D-098) |
| Tether Core | freio de queda, em protótipo | os mesmos números do Windrunner, com aparência própria (D-099) | Nenhuma física nova sem protótipo separado |
| Last Train e No Address | sem prazo definido | bônus até 90 s e 200 s; depois, pagamento normal (D-101) | O prazo cabe no caminho coberto |
| The Missing Address | pede a página 5 | pede também a página 6 | As páginas são lidas na ordem |
| The Unsent Letter | três respostas | guardar, devolver ou dar ao sino. Guardada uma vez no perfil; muda quatro falas e nada mais (D-100) | Era o combinado |
| Nomes de balcão | Signal Box | **Yard Office** | Tramshed, em Uptown, já tem um Signal Box |
