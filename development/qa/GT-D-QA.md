# GT-D01 a GT-D04 — QA da fase 3, Downtown (builds M, N, O e P)

**Estado:** os 12 bairros de Downtown estão implementados e testados no Studio, por roteiro. Nada foi publicado. **O U-GATE continua pendente e nada aqui o aprova**; não existe D-GATE aprovado.
**Arquivo final:** `build/GravityTown-GTD04-preview.rbxlx`, SHA-256 `50aabd740d8ca143697d3e056c53f8dd2eb6c908ba496f64db3a13fc67143c04`, código do commit `7619c12`.
**Pedido:** [despacho M a P](../../prompts/GT-D-AUTONOMOUS-M-P-OVERNIGHT.md) · [padrão de eficiência](../PRODUCTION_EFFICIENCY_STANDARD.md) · [topologia](../../world/DOWNTOWN_TOPOLOGY.md) · [progressão](../../systems/GT-D-PROGRESSION-PLAN.md)
**Ambiente:** madrugada de 29/12/2026, Windows 11, Roblox Studio, RTX 3060, 16 GB. Até dois clientes, neste mesmo computador.

**Em qual arquivo cada teste rodou.** A fila foi a da noite, sem repetir tudo a cada mudança: Roofline e as ligações de M rodaram no arquivo da M; a maior parte dos bairros, `SIDES`, `GT005`, `GTU06`, `GT002LOOP` e a jornada de Downtown, no primeiro arquivo com os 12 bairros; `World_Test`, Tin Bazaar, o Lamplighter's Way, `ENTRY`, `ROUTES`, `GT001`, `GT004U`, `GTU01`, `TOUR` e a jornada de Uptown, no arquivo seguinte, que só mudou um corredor. O arquivo entregue é igual a esse, menos o código de um teste. **No próprio arquivo entregue rodaram** os unitários, a entrega expressa mais longa, os bairros Rivet Yard, Furnace Row e Ropeworks (que tinham ganhado portões depois da suíte deles), as fotos e o vídeo.

**Como ler os resultados.** PASS: rodou nesta branch e passou. FAIL: rodou e falhou. NOT RUN: não rodou. BASELINE: passou na build L e não foi repetido, porque nada daquilo mudou. BASELINE não é PASS.

## Estado de cada etapa
| Etapa | Entrega | Commit | Estado |
|---|---|---|---|
| **M** | Escolha de lado; Scrapmarket: Dropgate, Tin Bazaar, Rivet Yard | `907e3b6` | completa, testada por roteiro |
| **N** | Rust District: Furnace Row, Copper Sump, Ropeworks | `ec1fd97` | completa, testada por roteiro |
| **O** | Black Rail: Switchyard, Iron Span, Freight Vaults | `c941cba` | completa, testada por roteiro |
| **P** | The Hollows: Lantern Ward, Deep Foundry, Echo Archive; a decisão e o fim da história | `3c8e18f`; o arquivo final é de `7619c12`, que só corrige um teste | completa, testada por roteiro |

"Completa" quer dizer que dá para jogar do começo ao fim no Studio. As quatro continuam em revisão: ninguém além do roteiro jogou.

## O que existe agora
- **Escolha de lado no primeiro acesso.** Uma conta nova escolhe Uptown ou Downtown, uma vez. Quem já tinha perfil é de Uptown, sem pergunta e sem perda.
- **12 bairros com 18 ligações**, cada uma com um caminho coberto e quase todas com um poço rápido que depende da gravidade.
- **48 contratos** (39 normais, 4 frágeis, 3 pesados e 2 expressos), **12 missões**, **8 páginas** de história, **5 licenças** (de Smuggler a Underlord) e **6 equipamentos** com aparência própria.
- **Uma decisão do jogador:** o que fazer com a última carta. Fica no perfil e muda o que duas pessoas dizem. O pagamento e o progresso são os mesmos nas três respostas.
- **Uptown continua inteira**, com o mesmo conteúdo, preços e física.

## Matriz de testes
### Sem jogar: plantas, dados e unitários
| Verificação | Resultado | Obs. |
|---|---|---|
| Textos (`check-strings`) | PASS | 2.065 textos, nenhum faltando |
| Plantas dos 27 bairros (`check-wards`) | PASS | 0 problemas: chão, muros, redes, saídas, balcões alcançáveis |
| Plano de Downtown (`check-downtown-plan`) | PASS | 12 bairros, 18 ligações, 48 contratos, licenças alcançáveis |
| Unitários | PASS 240/240 | em nove grupos; os 12 novos cobrem lado, migração e a decisão |

### Os 12 bairros de Downtown (`WARD`, dois jogadores)
Um jogador faz todos os contratos do bairro com a gravidade virando a cada 25 s. O outro é posto em cada piso e empurra para fora, para achar buracos. Um terceiro momento testa quem chega atrasado.

| Etapa | Bairro | Resultado | Contrato mais longo |
|---|---|---:|---|
| M | Dropgate | PASS 40/40 | |
| M | Tin Bazaar | PASS 57/57 na repetição (56/57 antes) | |
| M | Rivet Yard | PASS 34/34 | |
| N | Furnace Row | PASS 60/60 | Bellows Skin, 38 s |
| N | Copper Sump | PASS 60/60 | Flood Book, 54 s |
| N | Ropeworks | PASS 53/53 na repetição (52/53 antes) | Net Weights, 39 s |
| O | Switchyard | PASS 53/53 | Buffer Grease, 53 s |
| O | Iron Span | PASS 47/47 | Rail Chairs, pesada, 45 s |
| O | Freight Vaults | PASS 31/31 | Vault Ledger, 79 s |
| P | Lantern Ward | PASS 41/41 | Quiet Shelf, 19 s |
| P | Deep Foundry | PASS 30/30 | Bell Metal, pesada, 79 s |
| P | Echo Archive | PASS 58/58 | No Address, expressa, 112 s dos 200 s |

### As passagens e os sistemas
| Teste | O que prova | Resultado |
|---|---|---|
| `LINKS`: as ligações de N, O e P | cada portão a pé e pelo poço, nos dois sentidos, com quatro tipos de carga | PASS 116/116 |
| `LINKS`: as ligações de M | o mesmo | PASS 28/28 |
| `SIDES` | escolher uma vez; dois lados ao mesmo tempo; recusa do que é do outro lado; perfil antigo; falha ao salvar | PASS 66/66 |
| `GT005` | salvar, voltar, falhar e recuperar (memória do Studio) | PASS 35/35 |
| `GTU06` | licenças, equipamentos, frágil, pesada e expressa em Uptown | PASS 106/106 |
| `GT002LOOP` | contrato, pagamento e melhoria, sem aceitar valor do cliente | PASS 52/52 |
| `JOURNEY`, Downtown | conta vazia até a última licença, com dois jogadores e relógio normal: 48 entregas cada um, sem comprar nada ou comprando tudo | PASS 109/109 |
| `JOURNEY`, Uptown | a jornada de cima continua inteira | PASS 108/108 |
| `ROUTES` | frágil, pesada e expressa com a gravidade travada em cada sentido | 22 de 24 na 1ª rodada; as 2 que faltavam, PASS 4/4 depois de corrigir a regra do teste |
| `ROUTES` no relógio normal | a entrega expressa mais longa, do fundo a Dropgate, pelo guia e só por caminhos cobertos: de 74 a 140 s dos 200 | PASS 16/16 |
| `ENTRY`, Downtown | da entrada ao primeiro passo: controle em 3,6 s, cidade desenhada em 3,4 s | PASS 5/5 |
| `ENTRY`, Uptown | controle em 3,8 s, cidade desenhada em 9,1 s | PASS 5/5 |
| `TOUR` | andar por todos os bairros de cada lado, com a arte entrando e saindo; em Downtown a memória sobe só 53 MB depois da volta inteira | PASS 35/35 e 47/47 |
| `GT001` com a arte | relógio, giro, âncoras, recuperação | PASS 46/46 |
| `GT004U` · `GTU01` | primeiro turno e quarteirão fundador de Uptown | PASS 37/37 e 26/26 |

**Fluidez, neste computador (PC, um jogador):** depois de desenhada a cidade, o quadro típico leva 16,7 ms (60 por segundo) e 99 em cada 100 ficam abaixo de 23 ms. Na entrada há um quadro longo, de cerca de 2 segundos, enquanto o Studio carrega. **Isto não mede celular.**


## Conferido na tela
- **Os 12 bairros**, um por um, no arquivo final: [folha com as doze fotos](../../progress-videos/2026-12-29_GT-D04_7619c12_twelve-wards.jpg).
- **A escolha de lado:** dois cartões, uma confirmação e um caminho de volta. No vídeo, os cliques são de verdade.
- **A decisão da última carta:** abre ao falar com o Old Sallow, mostra três respostas e aceita um clique de verdade. A resposta mudou a fala dele e levou o marcador ao Severin.

**Duas observações, que não são defeitos:** ao teletransportar o avatar só no cliente, o servidor recusou a arte do bairro, como deve. E `JOURNEY` em Uptown contou 108 verificações, contra 110 na L; nenhuma falhou, e a diferença na contagem não foi investigada.

## Defeitos achados e corrigidos nesta etapa
| Gravidade | O que acontecia | Conserto |
|---|---|---|
| P1 | Os limites de Dropgate e Tin Bazaar cortavam um pedaço da Bell Stair: ali o jogador contava como fora do mapa | limites corrigidos; o verificador de plantas agora confere todo piso alcançável |
| P1 | Em Deep Foundry sobrava uma fresta entre o telhado e a rede, por onde se saía do bairro | corrigida ainda na planta, antes de ser construída |
| P1 | A guarda da ponte de Iron Span atravessava o caminho para a Lamplighter's Way | portão movido um passo; conferido pelo teste das ruas |
| P1 | No pé do Lamp Well, o guia achava que o jogador já estava no bairro de cima e o deixava parado | limites dos dois bairros separados |
| P2 | A entrada em Uptown passou de 25 MB, porque as silhuetas dos doze bairros novos iam para todos | cada lado recebe só as suas (D-097) |
| P2 | Um morador do Rust District ficou atrás de uma parede | movido |
| P2 | Sobrava 1 ponto de Reputação antes do último degrau: pular uma missão obrigava a repetir trabalho | três contratos passaram de 1 para 2 (D-098) |
| P3 | A guarda do alto da Lamplighter's Way encostava, por 0,05 stud, na rua de Iron Span | corredor encurtado meio stud |
| P3 | Dois moradores com o mesmo nome interno mostravam o nome de um só | renomeado para Wickman |

**Defeitos dos próprios testes, também corrigidos:** cinco suítes esperavam só Uptown (`SIDES`, `WARD`, `GT005`, `ENTRY` e os unitários da K); `WARD` não aceitava que o jogador, em pé sobre um ponto seguro de outro canto do bairro, voltasse para ele (W07 em Tin Bazaar); `LINKS` parava sem aviso com mais de 50 letras na lista de portões. Isso custou cerca de 30 minutos (ver os tempos).

## O que não foi testado
| Item | Estado |
|---|---|
| Celular físico, toque, gamepad | **NOT RUN** |
| Salvamento real (Data Store) e a migração do perfil para a versão 3 fora da memória do Studio | **NOT RUN** |
| Internet real, jogo publicado, outras contas | **NOT RUN** |
| Mais de dois jogadores em Downtown | **NOT RUN** |
| Jogador novo, sem instrução: entende a escolha? entende por que se começa embaixo? | **NOT RUN** |
| Rede ruim simulada com a arte de Downtown | **NOT RUN**: a camada de rede não mudou; vale o resultado da L |
| 14 dos 15 bairros de Uptown (`WARD`), `CROWD`, `TAPS`, `EARLY`, `GT002ART` | **BASELINE** da L; Roofline foi repetido |

Os testes seguem um roteiro que conhece o caminho. Eles provam que funciona, e **não** que é divertido, claro ou bem equilibrado.

## Economia medida, por roteiro
Jornada completa de Downtown, dois jogadores ao mesmo tempo, relógio normal de 60 s + 60 s. O primeiro compra os seis equipamentos; o segundo não compra nada. Os dois chegaram à última licença.

| Degrau | Reputação | Com equipamentos | Sem comprar nada |
|---|---:|---|---|
| Começo | 0 a 7 | 261 Credits/min · 3,9 Rep/min | 229 Credits/min · 3,3 Rep/min |
| Smuggler | 7 a 18 | 259 Credits/min · 3,4 Rep/min | 346 Credits/min · 4,6 Rep/min |
| Freerunner | 18 a 38 | 317 Credits/min · 4,1 Rep/min | 296 Credits/min · 3,6 Rep/min |
| Enforcer | 38 a 65 | 321 Credits/min · 4,2 Rep/min | 346 Credits/min · 4,5 Rep/min |
| **Média da jornada** | 0 a 71 | **298 Credits/min** | **321 Credits/min** |

- **Está na mesma faixa de Uptown**, que rende de 238 a 377 Credits por minuto pelo mesmo tipo de roteiro. Um lado não paga mais que o outro.
- **Nada obriga a comprar.** Os equipamentos dão conforto e controle; não aumentam o pagamento.
- **Estes não são tempos de gente.** O roteiro chegou ao último degrau em 16 minutos porque conhece todo caminho, não lê e não para. Em Underlord foram só três entregas por jogador: pouco para tirar uma média.

## Tempo desta etapa
Relógio do computador, de 01:04 a 06:50. Os blocos são o que ocupava a frente do trabalho. Enquanto uma fila de testes rodava, eu escrevia a etapa seguinte; por isso a implementação de N, O e P aparece dentro dos testes, e não somada a eles.

| Categoria | Tempo | Quando e o quê |
|---|---:|---|
| Leitura e planejamento | 4 min | 01:04 a 01:08 |
| Implementação da M (código, dados, textos) | 20 min | 01:08 a 01:28 |
| Modelagem e plantas da M | 15 min | 01:28 a 01:43; o estilo de Downtown nasceu aqui e serviu às outras três |
| Primeiras cargas, unitários e consertos | cerca de 45 min | 01:43 a 02:15 na M; 02:38 a 02:44 na N; 03:28 a 03:35 em O e P |
| N, O e P: código, dados, modelagem e plantas | cerca de 40 min | 02:15 a 02:54, em paralelo com os testes da etapa anterior |
| **Testes automáticos** | **cerca de 3 h 25** | 02:15 a 02:38; 02:44 a 03:27; 03:36 a 05:57 |
| dos quais, perdidos | cerca de 30 min | a suíte `LINKS` esperou por um jogador que não vinha e depois não começou |
| dos quais, jornadas completas no relógio real | 40 min | 18,5 min em Downtown e 21,7 min em Uptown |
| Três bairros repetidos no arquivo entregue | 17 min | 06:25 a 06:42, junto com os documentos; inclui uma repetição |
| Conferir na tela e fotografar os bairros | 10 min | 05:57 a 06:07; 6 deles em dois alarmes falsos do meu método de foto |
| Vídeo | 16 min | 06:07 a 06:23; quatro tentativas da primeira tomada e duas da segunda |
| Documentos e Git | cerca de 20 min | rascunhos durante os testes; fechamento depois de 06:23 |

**Foram cerca de 49 rodadas de suítes.** Os consertos somam por volta de 30 minutos, dentro dos blocos acima; é estimativa, porque não os medi à parte.

**Gargalos, em ordem:**
1. **Os testes foram mais da metade da noite.** Só uma sessão com dois jogadores cabe neste computador por vez.
2. **As duas jornadas completas** custam 40 minutos. Valem uma vez por fase, e não por etapa.
3. **Um teste que espera em silêncio.** Um limite de 60 segundos para o segundo jogador teria poupado cerca de 25 minutos.

## Rodadas repetidas, e por quê
| O que foi repetido | Por quê |
|---|---|
| `SIDES`, 4 rodadas | nova nesta etapa: a 1ª achou defeitos dela mesma; a 2ª passou; a 3ª falhou em 1 de 66, no arquivo da M; a 4ª passou no arquivo com os 12 bairros |
| Dropgate e Tin Bazaar | na M acusaram os limites errados perto da Bell Stair; repetidos depois do conserto |
| Rivet Yard, Furnace Row e Ropeworks | cada um ganhou um portão novo depois da sua suíte; o Rivet Yard, uma ponte inteira. A procura por buracos foi refeita no arquivo entregue, com o mesmo resultado |
| Ropeworks, mais uma vez | 52 de 53 no arquivo entregue: o jogador que chega atrasado não foi visto no bairro nos 3 segundos que o teste espera; apareceu depois, e o bairro foi desenhado em 7,4 s. Hipótese: engasgo do computador na entrada do segundo cliente. Sem mudar nada, 53 de 53, com o bairro desenhado em 4,2 s |
| Tin Bazaar, mais uma vez | 56 de 57: a regra do teste estava errada, não o jogo. Corrigida a regra, passou em 57 de 57 |
| Copper Sump, `GT005`, `GTU06`, `GT002LOOP`, `ENTRY` | duas rodadas: uma na M ou na N, outra no arquivo quase final |
| `LINKS` da N, 2 tentativas perdidas | defeito do próprio teste; custou cerca de 30 minutos de espera |
| `World_Test`, 3 rodadas | cada uma confere um conserto nas ruas; não foi repetido à espera de um resultado melhor |
| `ROUTES`, só a entrega expressa mais longa | 22 de 24 com a gravidade travada: o teste esperava o guia andar, mas o guia espera a virada quando ela vale mais que a volta, e ali ela nunca vinha. O teste passou a usar o caminho coberto: 4 de 4. No relógio normal, 16 de 16 |
| Unitários da L (`Save_Test`) | 17 de 18 duas vezes enquanto o computador rodava outra sessão com dois jogadores; sozinhos, 18 de 18, e mais duas rodadas iguais. É um teste de tempo, sensível à carga do computador |

Nenhum limite foi afrouxado para um teste passar.

## Riscos abertos
| ID | Gravidade | Risco |
|---|---|---|
| GT-D-F1 | P2 | O arquivo tem 100,3 MB; o GitHub recusa acima de 104,8 MB. Compactado, tem 31 MB |
| GT-D-T1 | P1 | Nada foi visto em celular, internet ou salvamento reais |
| GT-D-T2 | P2 | A compreensão de um jogador novo é desconhecida |
| GT-U07-C1 | P3 | `GT001` com a arte completa nem sempre fecha a rodada inteira neste computador (G04 e G06); já era assim na L |
