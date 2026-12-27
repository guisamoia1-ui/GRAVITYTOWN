# GT-U06 — QA da build K (Uptown funcionalmente completa, candidata local)

**Estado:** implementada e testada no Studio. Nada desta etapa foi publicado. **O U-GATE não está aprovado:** só os criadores podem aprová-lo.
**Arquivo final:** `build/GravityTown-GTU06-preview.rbxlx`, SHA-256 `0b3f1762bbf8ae04aa19a2891a745ee463196eda75b38a9a512f57e51c293875`, código do commit `db39ad6`. As etapas K0 a K4 são commits em ordem, com um único arquivo no fim.
**Especificação:** [prompt](../../prompts/GT-U06-BUILD-K-FUNCTIONAL-COMPLETION.md) · [progressão e equipamentos](../../systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md) · [brief REF-K01](../../references/REF-K01-EQUIPMENT-BRIEF.md)

## K0. Linha de base: a build J, antes de qualquer mudança
**Data:** 2026-12-27 · **Arquivo:** `GravityTown-GTU05-preview.rbxlx`, SHA-256 `d13ff1581d6b5892c8f4962eaf8c9966a55e665a53d58206475d568322c66ed5`, conferido antes dos testes · **Ambiente:** Windows 11, Roblox Studio, RTX 3060, 16 GB, sessões de vários clientes no mesmo computador.

| Verificação | Resultado hoje | Repetida agora? |
|---|---|---|
| Unitários | 165 de 165 (33 + 23 + 16 + 24 + 41 + 28) | sim |
| `GT001` · `GT002LOOP` · `GT002ART` | 46 de 46 · 52 de 52 · 29 de 29 | sim |
| `GT004U` · `GT005` · `GTU01` · `TAPS` | 37 de 37 · 35 de 35 · 26 de 26 · 8 de 8 | sim |
| `CROWD` | 9 de 9 | sim |
| `WARD` Roofline · White Stairs · Bonded Stores · Glasshouse Terraces | 32 de 32 · 68 de 68 · 41 de 41 · 44 de 44 | sim, um bairro por distrito |
| `WARD` dos outros 11 bairros e `TOUR` | 460 de 460 · 47 de 47 | **não**: resultado da [build J](GT-U05-QA.md), no mesmo arquivo e no mesmo dia. Repetidos depois sobre a build K |

A soma das integrações do GT-U05 confere: 645 + 47 + 9 + 233 = 934.

**Dados e dinheiro na J.** Conferido por `GT005` (clientes reais, armazenamento em memória) e pelos unitários de perfil:
- falha de gravação, nova tentativa e aviso honesto ao jogador (`RETRYING`, `GUEST`, `LOST`);
- saída logo depois de um pagamento: o dinheiro fica gravado e a trava é liberada;
- outro servidor assume o perfil: quem perdeu a trava não ganha mais nada e não sobrescreve;
- perfil danificado ou de versão futura: não é tocado, e a pessoa joga como visitante;
- contrato pago uma vez e compra feita uma vez, mesmo com pedidos repetidos.

Nenhum P0 ou P1 local novo. **NOT RUN:** Data Store real, internet entre máquinas, celular físico, jogador novo.

## K1. Licenças
Cinco licenças, dadas só pelo servidor, em ordem, depois de uma entrega, de uma missão ou ao carregar o perfil. Elas abrem **trabalho**, nunca ruas.

| Licença | Pede | Seguindo só o livro, sai depois de |
|---|---|---|
| Rookie Courier | — | início |
| Certified Courier | 7 Rep · Local, Upper e Return | 5 entregas · 620 Cr ganhos |
| Garden Runner | 18 Rep · 3 trabalhos de Old Uptown ou do Upper District | 17 entregas · 1.860 Cr |
| Harbor Courier | 38 Rep · 4 trabalhos dos jardins, um deles frágil | 28 entregas · 3.480 Cr |
| Capital Courier | 65 Rep · 4 trabalhos do porto, um deles pesado | 44 entregas · 6.000 Cr |

- Os unitários percorrem o grafo inteiro: não há ciclo, tudo é alcançável e **nenhuma licença depende de compra**.
- Pular o primeiro turno não tira nenhuma licença e não trava ninguém.
- Uma conta da build J é reconhecida ao entrar: recebe as licenças que já mereceu, mantém o Mk II e não paga de novo.

## K2. Equipamentos
Preços e números são **experimentais**. Tudo se compra só com Credits, no balcão de verdade, e nenhum trabalho exige equipamento.

| Equipamento | Lugar | Cr | Licença e balcão | O que muda | O que custa | Triângulos |
|---|---|---:|---|---|---|---:|
| Gravity Controller Mk II | pulso | 300 | Rookie · Dispatch | controle no ar ×1,15 | não soma com o Mk III | 806 |
| Linekeeper Harness | cintura | 650 | Certified · Halyard & Daughter | alcance da argola 12 → 15 studs, com cabo | recarga 0,35 → 0,65 s | 1.573 |
| Gravity Controller Mk III | pulso | 1.100 | Garden Runner · Quillon's Apothecary | controle no ar ×1,30 | ocupa o lugar do Mk II | 1.194 |
| Fragile Cargo Cradle | costas | 1.300 | Garden Runner · The Seed Store | uma queda forte tira metade | não leva carga pesada | 2.200 |
| Freight Harness | costas | 1.800 | Harbor Courier · Warehouse Nine | controle com carga pesada 0,75 → 0,90 | não protege carga frágil | 1.722 com o fardo |
| Windrunner Core | peito | 2.800 | Capital Courier · The Observatory | sobe a 30 studs/s em UP, em vez de 26 | 18 studs/s para os lados, em vez de 20 | 1.618 com os anéis |

O conjunto mais pesado tem uns 6.600 triângulos, para um limite de 8.000. Possuir e vestir são coisas separadas, e só se troca de equipamento no chão, sem encomenda e em lugar seguro.

**Medido no jogo:** subida de 31,2 studs/s com o Windrunner e 27,2 sem ele. Partindo do repouso, 15 studs/s para o lado em 0,217 s com o Mk III e em 0,267 s sem nada. Os valores de subida ficam pouco acima dos limites porque o avatar ainda está freando até eles.

**No corpo do jogador**, fotografado no Play: [as seis peças de frente, de lado e de costas, o conjunto e outros dois corpos](gtu06/equipment-worn.jpg) · [a carga com e sem as peças de costas](gtu06/cargo-worn.jpg) · [o modo simples, sem malhas](gtu06/equipment-plain-fallback.jpg) · [os modelos](gtu06/equipment-models.jpg). O avatar é R15; o corpo pequeno e o alto usam as mesmas peças, ajustadas ao tamanho do membro.

## K3. Cargas
| Tipo | Onde | Regra, decidida no servidor |
|---|---|---|
| Normal | os outros 50 contratos | igual à build J |
| Frágil | Seedlings, Potted Herbs | condição 100; −15 por batida a 28 studs/s ou mais, −8 com o Cradle (metade, em pontos inteiros). O pagamento cai até 30%; a reputação não |
| Pesada | Harbor Flour, Sealed Crate | controle no ar ×0,75, ou ×0,90 com o Freight Harness |
| Expressa | Sky Letter, The True Hour | +20% de Credits dentro do prazo, contado da retirada; fora dele, paga o normal. Nenhuma licença depende disso |

### Rotas das cargas especiais
Suíte `ROUTES`: dois clientes, um sem comprar nada e outro com todos os equipamentos, com a gravidade parada em cada fase. Segundos com a carga nas costas, seguindo o guia.

| Contrato | Só pelo caminho coberto | Fase que tem atalho, sem nada | Com equipamento |
|---|---:|---:|---:|
| Seedlings | 31,8 s (DOWN) | 19,2 s (UP), condição 85 | 18,7 s, condição 100 (92 em outra medida) |
| Potted Herbs | 17,3 s | não há atalho | 17,2 s |
| Flour for the Fleet (`HARBOR_FLOUR`) | 1.447 studs, uns 90 s, calculado | 37,3 s (UP) | 36,4 s |
| Sealed Crate | 8,0 s | não há atalho | 8,0 s |
| Sky Letter | 41,1 s (DOWN) | 28,2 s (UP) | 27,8 s |
| The True Hour | 142,0 s (UP) | 100,0 s (DOWN) | 100,2 s |

- **Prazos expressos** fixados depois da medida: Sky Letter 50 s e The True Hour 150 s. O caminho coberto cabe nos dois, sem folga para erros; o atalho dá folga. Quem perde o prazo recebe o normal.
- **O equipamento quase não muda o tempo destas rotas**, porque o guia já escolhe o melhor caminho e as subidas são curtas. Ele muda o controle, o alcance e o que se perde numa queda. Os criadores precisam sentir se isso basta.
- Duas linhas da suíte ficaram sem número: em DOWN parado para sempre, o guia manda esperar a virada no pé do Grain Hoist, porque a espera é mais curta do que a volta coberta. No jogo a virada vem em até 60 s. A volta coberta existe e foi medida no mapa.

## K4. História, interface e entrega da arte
**The Courier's Ledger.** O capítulo junta o que a cidade já tinha: oito páginas, do primeiro turno a The Last Page. Cada página cheia ganha uma frase; no fim vem o título gratuito **Uptown Courier**. A única missão nova passa por Elspeth, Cordelia e Mara. Ela deixa uma pista original: três recibos da noite anterior à primeira virada, carimbados UP ONLY, e um pacote para uma rua que não existe.

**Interface.** O menu ganhou EQUIPMENT e LEDGER. Os dois painéis têm um desenho próprio para celular em pé. O quadro de contratos mostra o tipo de carga, o bônus expresso e o prazo **antes** de aceitar. O cartão mostra a condição da carga e o tempo que resta. Imagens: [computador](gtu06/panels-desktop.jpg) · [celular emulado, 640 × 360](gtu06/panels-phone-emulated.jpg).

**Arte por aproximação (GT-U06-N1).** Tamanho dos dados dentro do arquivo, não tráfego de rede:

| | Build J | Build K |
|---|---:|---:|
| Enviado a todos na entrada | 57,7 MB (uns 20,6 MB comprimidos) | **23,8 MB** (uns 8,7 MB) |
| Enviado só a quem se aproxima | — | 35,3 MB no total, de 2,5 a 5,9 MB por bairro |

- O servidor só entrega nomes de uma lista fixa, um de cada vez, com cota por pessoa. Pedidos inventados, repetidos ou malformados não recebem nada.
- Pisos, paredes, redes, argolas, balcões e checkpoints **não** dependem disso: estão sempre no lugar.
- **Defeito encontrado e corrigido:** na primeira versão, tudo ia de uma vez, e depois de um salto pela cidade as mensagens do jogo esperavam atrás de 12 MB de desenhos; uma resposta passou de 2,5 s. Agora as peças saem em ritmo constante, o bairro mais próximo primeiro. Medido: no pior caso, a resposta leva 51 ms durante a mesma entrega.
- O preço: quem é **teleportado** para outro distrito vê a silhueta por uns 6 s. Andando ou voando, o bairro chega antes da pessoa.
- Tudo isso foi medido neste PC. **Nada aqui prova** tempo de entrada em rede móvel nem 30 FPS em celular.


### A jornada inteira, do zero, no relógio real
Dois jogadores por roteiro, contas vazias, sem preparo nenhum: sem licença dada, sem dinheiro dado, sem mover ninguém. Cada um escolhe trabalhos como uma pessoa escolheria, segue o guia da cidade e joga com as mesmas ações de uma pessoa. O ciclo é o do jogo (60 s + 60 s). Um deles **nunca compra**. O outro compra cada peça assim que pode pagar, no balcão certo.

**108 de 108 verificações, 24,7 minutos, nenhuma recuperação forçada.**

| Momento | Nunca compra | Compra tudo que pode |
|---|---|---|
| Gravity Controller Mk II (300 Cr) | – | 0,6 min |
| `CERTIFIED` | 0,9 min · 5 entregas | 0,9 min · 5 entregas |
| Linekeeper (650 Cr) | – | 2,6 min |
| `GARDEN_RUNNER` | 3,5 min · 13 entregas | 4,6 min · 13 entregas |
| Mk III (1.100 Cr) | – | 6,7 min |
| `HARBOR_COURIER` | 10,9 min · 28 entregas | 10,2 min · 25 entregas |
| Fragile Cradle (1.300 Cr) | – | 12,9 min |
| Freight Harness (1.800 Cr) | – | 21,3 min |
| `CAPITAL_COURIER` | **18,4 min** · 45 entregas | **23,2 min** · 44 entregas |
| Fim da medida | 48 entregas · 5.950 Cr · 68 Rep | 47 entregas · 6.210 Cr · 71 Rep |

- **Não comprar não trava ninguém.** Quem nunca compra chega à última licença, e até antes: o outro gasta tempo indo aos balcões.
- **Ninguém chegou ao Windrunner nesta medida.** Ele custa 2.800 Cr e só abre com a última licença. Pelo ritmo medido, faltavam de 6 a 9 minutos de trabalho.
- **Dinheiro por minuto:** 238 a 377 para quem nunca compra e 191 a 284 para quem compra, entre a primeira e a última licença. Na build J eram 198 a 335, com média perto de 264. Não houve inflação, então **nenhum preço nem pagamento foi mudado**.
- **É mais rápido que a hipótese** (certificação em 3 a 6 min, Capital em 35 a 60). O roteiro sabe o caminho, não lê, não erra e não para para olhar. **Isto não é o tempo de uma pessoa.** O tempo real só sai do playtest.
- Os trabalhos de poucos segundos dentro do quarteirão fundador (Local, Tower, Return) sustentam o começo. Os dois primeiros não se repetem na mesma fase: voltam quando a gravidade vira.
- Uma medida anterior, antes do conserto do guia, deu 105 de 112. As falhas estão na tabela de defeitos.
- Diário completo, entrega por entrega: [journey-diary.txt](gtu06/journey-diary.txt).

## Testes automáticos sobre o arquivo final
Rodados em 27/12 no Roblox Studio 0.751, com clientes reais na mesma máquina. Tudo nesta tabela rodou sobre o arquivo final, já fechado.

| Suíte | Resultado | O que cobre |
|---|---|---|
| Unitários | **209 de 209** | 33 + 23 + 16 + 24 + 41 + 44 + 28; inclui o mundo inteiro |
| `GTU06` | **105 de 105** | licenças, seis compras, balcões, encaixes, cargas, prazos, dois jogadores, entrada tardia, pedidos inválidos, morte e volta |
| `JOURNEY` | **108 de 108** | do zero à última licença, com e sem compras |
| `GT001` | **46 de 46**, três vezes | a física, o relógio, a âncora e a recuperação originais |
| `GT002LOOP` · `GT002ART` | **52 de 52** · **29 de 29** | entrega, pagamento, compra; arte do quarteirão fundador |
| `GT004U` · `GTU01` · `CROWD` | **37 de 37** · **26 de 26** · **9 de 9** | primeiro turno e toque; torre e telhados; gente na rua |
| `GT005` | **35 de 35** | dados: falhas, nova tentativa, trava entre servidores, perfil danificado ou futuro |
| `TAPS` | **8 de 8** em três de quatro rodadas; 7 de 8 em uma | toques muito curtos |
| `WARD`, 15 bairros | **653 de 653** | cada bairro a pé e pelos atalhos, contratos, moradores, missões |
| `TOUR` | **47 de 47** | a cidade inteira, com a arte chegando por aproximação |
| `ROUTES` | 22 de 24 medidas | rotas das cargas especiais; as duas sem número estão explicadas em K3 |

- **`TAPS`, a rodada incompleta:** 4 de 52 toques duraram menos que um quadro do cliente e o motor não os viu; o limite do teste é 3. Todo toque que o motor viu chegou ao servidor, nas quatro rodadas. Acontece enquanto os bairros vizinhos são montados, logo depois de entrar.
- `WARD` da Observatory Quay cresceu de 50 para 58 com a missão nova.
- **NOT RUN:** celular físico e 30 FPS · Data Store real · servidor do Roblox e internet entre máquinas · gamepad · jogador novo.

## Desempenho, J e K nas mesmas condições
Mesmo PC, mesma câmera, mesmo roteiro, uma build de cada vez. Os quadros estão no limite de 60 por segundo nas duas, então eles **não** mostram folga nem dizem nada sobre um celular.

| Medida | Build J | Build K |
|---|---:|---:|
| Arte presente no cliente ao entrar | 58,6 MB em 1.093 peças | **23,8 MB** em 410 peças |
| Recebido até a praça aparecer, pelo medidor do motor (pouco confiável, ver abaixo) | 18,5 e 45 MB | 7,7 · 8,0 · 10,3 MB |
| Recebido em 30 s, parado na praça, pelo mesmo medidor | 18,6 e 45 MB | 29,8 · 30,5 · 32,9 MB |
| Quadros acima de 25 ms nos primeiros 60 s, dois clientes | 66, o último aos 16 s; pior depois da praça pronta: 177 ms | 61, o último aos 24 s; pior depois da praça pronta: 179 ms |
| Praça desenhada depois que o script começa | 6,0 s | 6,0 s |
| Praça: chamadas de desenho · triângulos | 266 · 320 mil | 266 · 320 mil |
| Glasshouse Terraces | 141 · 215 mil | 141 · 215 mil |
| Long Pier | 99 · 160 mil | 100 · 160 mil |
| White Stairs | 96 · 170 mil | 96 · 170 mil |
| Observatory Quay | 88 · 154 mil | 88 · 154 mil |
| Pior quadro nessas cinco paradas | 19 ms | 19 ms |
| Memória do processo do Studio | 4.168 a 4.191 MB | 4.182 a 4.218 MB |
| Vistas de todas as esquinas acima de 300 chamadas ou 400 mil triângulos | 4 de 2.552 | **2 de 2.552** (304 chamadas; 414 mil triângulos) |

- "Recebido" soma o medidor do motor (`DataReceiveKbps`), com o cliente no mesmo computador do servidor. **Na rajada de entrada ele erra:** a mesma build J deu 18,5 e 45 MB. As duas builds só se comparam com segurança pelo tamanho da arte presente na entrada, na primeira linha. Nada disso é tráfego de internet.
- Na K, a cidade não fica mais leve no total: ela chega depois, e só o que está perto. Parado na praça por 30 s, o cliente já pede os bairros vizinhos. Quem dá a volta inteira recebe quase tudo.
- **Os engasgos ao montar os bairros vizinhos são os mesmos da J, só que terminam mais tarde** (24 s depois de entrar, e não 16 s), porque a arte chega em ritmo. Num celular eles serão maiores: é o primeiro ponto a olhar no aparelho.
- O ganho está na entrada. Desenho, triângulos e memória ficaram iguais, como esperado: os equipamentos somam no máximo 6.600 triângulos por pessoa.
- A varredura das 2.552 vistas espera a arte de todos os bairros próximos antes de contar. Nenhuma esquina foi medida incompleta.
- **NOT RUN:** celular físico, 30 FPS em celular, rede móvel, servidor do Roblox.

## Defeitos encontrados e corrigidos nesta etapa
| O que era | O que foi feito |
|---|---|
| Depois de um salto pela cidade, as respostas do servidor esperavam atrás de 12 MB de desenhos | As peças saem em ritmo constante, o bairro mais próximo primeiro |
| Um bairro deixado para trás e revisitado podia ficar em silhueta por vários segundos: a cota de desenhos tinha acabado | A cota cobre a cidade inteira uma vez, e o cliente pede de novo em 1,5 s |
| Os painéis novos não cabiam em um celular em pé | Desenho próprio para essa posição |
| Um teste do observatório fazia a última missão antes da penúltima | Defeito do teste, não do jogo: as missões agora seguem a ordem do livro |
| O guia cobrava a espera pela gravidade em cada rua aberta do caminho. Da Roofline para a Roof 7, mandava descer até a praça e subir de novo | A espera é contada uma vez por virada. Essa viagem caiu para 23 s |
| Quem estava na rua aberta quando a gravidade virava era mandado em linha reta, através de um prédio, e podia cair | O guia segue a própria rua até o próximo toldo. 24 entregas com viradas a cada 20 s: nenhuma queda |
| O título do quadro de contratos aparecia como texto cru, `{license} · {title}`: duas frases tinham a mesma chave | Corrigido. A montagem agora confere todos os textos (`tools/check-strings.ps1`): chave repetida, inexistente ou sem valor impede o arquivo |
| **Herdado, das builds F a J:** três placas de bairros diferentes dividiam a chave. A torre do relógio dizia WHITE SQUARE, e a padaria do quarteirão fundador dizia IGNACE | Cada placa tem a sua chave. As builds congeladas não mudam |
| O trecho do guia de playtest que dá Credits e licenças não funcionava: um `]]` no meio encerrava o texto | Corrigido e testado colando no Studio |
| A suíte da física original (`GT001`) perdeu até 6 das 46 verificações na build K, em pontos diferentes a cada rodada | O teste começava enquanto o cliente ainda montava os bairros vizinhos, e um toque de 50 ms caía dentro de um engasgo. Agora ele espera a montagem terminar: 46 de 46 em três rodadas seguidas, com a mesma física. **O que sobra para o jogador:** nos primeiros 24 s, um toque muito curto ainda pode se perder em um engasgo, como na J nos primeiros 16 s |

## Riscos abertos
- **Celular físico, 30 FPS, Data Store real, internet entre máquinas e jogador novo: NOT RUN.** Nada neste relatório substitui esses testes.
- **O equipamento quase não encurta as rotas de hoje.** Ele muda controle, alcance e o que se perde numa queda. Se os criadores acharem pouco, a resposta é desenhar rotas que peçam mais dele, não aumentar os números.
- **Prazos expressos medidos por roteiro**, que não erra nem olha a paisagem. Uma pessoa pode achar 50 s apertado.
- **Preços e licenças são hipóteses.** Os tempos por licença vêm de um roteiro; só gente de verdade diz se são bons.
- O mapa da cidade, com o celular em pé, continua pequeno, como na build J.

## Vídeos
- **Build K, 3 min 22 s:** `progress-videos/2026-12-27_GT-U06_db39ad6_v01_uptown-progression.mp4`. Duas compras reais, as seis peças no corpo, cada função com e sem a peça, a farinha pesada e a carta expressa sem cortes, e o Ledger.
- **J e K lado a lado, 30 s:** `progress-videos/2026-12-27_GT-U06_db39ad6_v01_compare-build-J.mp4`. Mesma rota, mesma câmera, mesmos comandos. No Grain Hoist, a subida levou 8,0 s na J e 6,9 s na K.
- **O que foi preparado:** licenças, Credits e a posse das peças foram dados pela cópia de gravação, e o entregador foi colocado em cada ponto de partida. Comprar, vestir, segurar, cair, voar e receber passaram pelas regras do jogo. **O vídeo não é prova da progressão:** essa prova é a jornada do zero, acima.
- Detalhes, minutos e limites: [PROGRESS_VIDEO_LOG](../PROGRESS_VIDEO_LOG.md).
