# GT-M03-S02 — Piloto das SkyLines

**Estado:** candidata local, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou ainda.**
**Arquivo:** `build/GravityTown-GTM03S02-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `acfbbee072a7b9ff4a1960cfbcaae02ad3fb858ca5f720e985598c8c7d3e1174`; do ZIP: `81dc8c532f08261a352637348b1b9c23ea5bddfee1f23c9d852256628c683a01`. Código: commit `ea1070e`.
**Base:** S01, commit `a21efee`. O arquivo dela não mudou.
**Referências abertas:** prancha GT-R03-TR-01 (rede, plataforma, entrada por gancho, deslizar, desvio, soltar e dash), TR-02 e a folha de rotas vivas. A cabine que aparece na TR-02 não foi feita, como o prompt manda.
**Ambiente:** 01/01/2027, Windows 11, Roblox Studio, RTX 3060, 16 GB.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

## O que existe agora
![Prancha e jogo](gtm03s02/01-prancha-e-jogo.jpg)

Uma rota só, com três plataformas e um desvio: **High Square ↔ Star Grove ↔ Gravity Institute**, e um ramal para **Bonded Stores**. [Mapa da rota](gtm03s02/05-mapa-da-rota.jpg). São 395 studs de cabo; a pé, o mesmo caminho dá uma volta pelo viaduto.

| Pedido | O que foi feito | Resultado |
|---|---|---|
| Entrar pela plataforma | três torres com escada; aperte `E` e segure | PASS |
| Entrar pelo gancho | cinco argolas sob o cabo; quem prende a argola passa a deslizar | PASS |
| Deslizar, acelerar, frear | 40 studs por segundo, até 54; para trás freia e inverte | PASS |
| Escolher no desvio | as placas mostram as saídas de verdade, e o direcional escolhe: [desvio](gtm03s02/03-desvio.jpg) | PASS |
| Soltar, dash, gancho | solta com a velocidade que tinha, sem ganhar nada extra | PASS, no filme |
| Passar pela virada na linha | quem está pendurado continua pendurado: [virada](gtm03s02/04-virada-na-linha.jpg) | PASS, no filme, com o relógio real de 60 s |
| Caminho público livre | nenhum cabo ou torre fecha rua; os 17 bairros foram conferidos | PASS |
| Filme contínuo | 29 s, uma tomada, som real | [filme](../../progress-videos/2027-01-01_GT-M03-S02_d4da631_v01_skylines-pilot.mp4) |

**Não mudou:** força da gravidade, relógio, dash, preços, recompensas. Andar de SkyLine não paga nada.

## Situações
| Situação | Resultado |
|---|---|
| Dois jogadores na mesma linha, cada um para um lado do desvio | PASS, `LINES` |
| Cabo de 126, 191 e 78 studs: distância do corpo ao cabo | PASS, no máximo 0,15 stud |
| Gancho longe demais | PASS: recusado, com o motivo |
| Gancho na argola com uma parede no meio | **NOT RUN** à parte (corrigido na S03: este relatório dizia PASS) |
| Obstáculo na linha | PASS: solta quem vem, não o prende |
| Linha fechada pelo servidor | PASS: recusada, com o motivo |
| Dentro do campo pessoal de um treino | PASS: recusado, com o motivo |
| Estabilizador desligado | PASS: o mesmo trecho em 7,60 s, igual a ligado |
| Corpo R6 com movimento reduzido | PASS: pendura com os dois braços, mesma linha |
| Celular emulado, deitado | PASS **só como emulação**: [tela](gtm03s02/02-celular-emulado-r6.jpg) |
| Gráfico no nível baixo | PASS: cabo, torres e argolas continuam lá |
| Sair do jogo pendurado; morrer pendurado | PASS, `LINES` |
| Voltar ao lugar seguro pendurado | PASS, conferido à mão |
| Gancho antigo e o transporte antigo (`RIDING`) | PASS, nas suítes antigas |

## Defeitos achados e corrigidos
- Soltar, dar dash e lançar o gancho falhava em silêncio: havia 0,6 s de espera. Agora são 0,3 s.
- Empurrar o direcional na diagonal freava e mandava de volta para a plataforma.
- Depois de prender uma argola por baixo, o lado em que se saía era quase sorte. Agora o direcional decide.
- Num obstáculo, o jogador ficava preso deslizando parado.
- No celular, as placas do desvio cobriam primeiro a missão, depois o botão do gancho.
- A argola enchia a câmera ao passar por ela. Agora ela desaparece de perto.

## O que ainda difere da prancha
| Diferença | Nível | Onde tratar |
|---|---|---|
| Logo depois de soltar, o cabo cruza a tela bem de perto por meio segundo | P3 | S06 |
| O pilar do desvio é mais fino que o da prancha; o anel de bronze fica no alto | P3 | decisão de vocês |
| O gancho prende de 38 studs, não da distância que a prancha sugere | nenhum | regra do gancho que já existia |
| Os sons do cabo são provisórios | P1 do som | escuta e autorização de vocês |

## Testes
| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **407 de 408** |
| SkyLines, 2 jogadores (`LINES`) | PASS, 21 de 21 |
| Entrada, 1 jogador (`ENTRY`) | PASS, 5 de 5; primeiro passo em 4,4 s |
| Ilha viva, 2 jogadores (`LIVING`) | PASS, 31 de 31 |
| Equipe e guardião, 2 jogadores (`PARTY`) | PASS, 34 de 34 |
| Salvar e voltar, 2 jogadores (`RETURN`) | PASS, 26 de 26, na memória do Studio |
| Plantas, caminhos e textos | PASS, 17 bairros, 2.979 textos |

`LINES` rodou na build final. Os demais rodaram na montagem anterior, `d4da631`: depois dela só mudou a posição das placas no celular. Três testes de tempo do grupo GT005 falharam quando os doze grupos rodaram juntos; sozinho, o grupo deu 41 de 41.

**A falha que fica** é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês.

## Desempenho
Gráfico alto, mesma máquina e mesma corrida de 60 studs por segundo.

| | S01 | **Agora** |
|---|---:|---:|
| Leste: p50 · p95 · p99 | 16,7 · 19,2 · 22,9 ms | **16,7 · 18,6 · 22,8 ms** |
| Leste: chamadas, típico · pico | 371 · 778 | **385 · 823** |
| Leste: triângulos, típico · pico | 451 · 936 mil | **497 · 943 mil** |
| Oeste: p50 · p95 · p99 | 16,6 · 18,8 · 24,3 ms | **16,6 · 19,3 · 25,2 ms** |
| Oeste: pior quadro | 57 ms | **115 ms** |
| Oeste: chamadas, típico · pico | 248 · 672 | **289 · 999** |

**Leitura:** o quadro típico é o mesmo. O oeste ficou com picos maiores; a S06 mede de novo, com a ilha completa.

## O que não foi testado
- Nenhuma pessoa jogou: se a linha diverte é com vocês.
- Celular, controle, outro computador, internet e salvamento de verdade.
- Três ou mais pessoas na linha ao mesmo tempo.

## Como testar em 5 minutos
1. Abra o `.rbxlx` no Studio e aperte **Play**. Faça os primeiros passos até ganhar o gancho.
2. Suba na torre de **High Square** e aperte `E`. **A velocidade parece boa?**
3. Antes do pilar, empurre para a direita. **Deu para entender as placas?**
4. Pule da linha, dê dash e prenda uma argola. **Dá vontade de repetir?**
5. Espere a virada pendurado. **Assusta ou diverte?**

## Arquivos tocados
`src/shared` (linha, simulação, entrada, gancho) · `src/gt002/client` (`SkyLook`, `ForkSign`, `LineWatch`, poses) · `assets/gravity-town/models` (cinco modelos) · `tools/blender`, `tools/art` · `tests`.
