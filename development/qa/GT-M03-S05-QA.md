# GT-M03-S05 — Instituto, agentes, índice e progressão

**Estado:** candidata local, testada no Studio por roteiro. Nada foi publicado. **Ninguém jogou ainda.**
**Arquivo:** `build/GravityTown-GTM03S05-preview.zip`, com um `.rbxlx` dentro. SHA-256 do lugar: `d0a5458901f507a4052026b7d69bcc2f73b9c2d15f88eafb9502d76f2def6a88`; do ZIP: `1dbfa72f11c6a333bcb863559e912724c5f388bfff1aee98df1b457d31d196a8`. Código: commit `b911b3a`.
**Base:** S04, commit `94a1d70`. O arquivo dela não mudou.
**Referência aberta:** GT-P03-UI-01, seis quadros: tela de jogo, índice, escolha de treino, prontidão, descoberta e celular. Também GT-R03-GI-01 (a câmara), GT-R03-FEEL-02 (o agente ajoelhado) e GT-R03-NPC-01 (uniformes).
**Ambiente:** 01/01/2027, Windows 11, Roblox Studio, RTX 3060, 16 GB.

PASS: rodou e fez o esperado. PARTIAL: existe, e falta o que a linha diz. NOT RUN: não rodou.

## O que já existia e foi mantido
A câmara única que monta só o treino pedido, com sessão por pessoa e validação no servidor; as três provas; o guardião; o grupo; o Exploration Index. **Nenhum valor mudou:** força, controle, resistência, créditos, medalhas e recomendações são os mesmos. O que mudou foi como se vê, se lê e se chega.

## O que mudou
![Prancha e jogo](gtm03s05/01-prancha-e-jogo.jpg)

| Pedido | O que foi feito | Resultado |
|---|---|---|
| Índice da prancha UI-01 | placas azul-petróleo de canto cortado, fio duplo de ouro, brasão no alto, mostrador, três barras, desenhos de asa, setas e gancho: [provas](gtm03s05/03-indice-provas.jpg) | PASS |
| Um índice só | provas e exploração viraram duas abas da mesma página: [exploração](gtm03s05/04-indice-exploracao.jpg). Abre no atril, no menu e na tecla J | PASS |
| Escolher e ver a câmara reagir | “Preparar” monta a prova, a câmara avisa que é só da pessoa e o objetivo muda: [câmara](gtm03s05/05-camara-pronta.jpg). “Guardar” desmonta | PASS, `LIVING` e filme |
| Resultado e registro | terminar a prova acende a medalha, grava o melhor tempo e mexe o mostrador, na mesma página | PASS, filme |
| Prontidão do guardião | página própria: o que falta, as barras contra o recomendado, CONTINUAR e PREPARAR. Nunca tranca: [página](gtm03s05/07-guardiao-prontidao.jpg) | PASS, `PARTY` |
| Cartão de descoberta | gravura original do lugar, nome e “registrado” | PASS |
| Agente como na FEEL-02 | vem andando, ajoelha ao lado de quem caiu, encaixa o módulo no cinto e volta: [lição](gtm03s05/02-agente-e-estabilizador.jpg) | PASS |
| Português e inglês | todo o texto do jogo nas duas línguas, com troca na hora pelo menu, inclusive as placas da cidade: [inglês](gtm03s05/08-em-ingles.jpg) | PASS, 7 testes novos |
| Celular | índice e prontidão cabem em pé e deitado, no emulador de iPhone 14 | PARTIAL: **emulador, não aparelho** |
| Rocha nos arcos do Instituto | as três pontas saíram | PASS |
| Grama no fim do pier (era da S06) | o piso do mirante ficou limpo | PASS |

## Situações
| Situação | Resultado |
|---|---|
| Dois jogadores com provas diferentes ao mesmo tempo | PASS, `LIVING` |
| Cancelar, sair no meio, cair e repetir | PASS, `LIVING` |
| Corpo R6 na lição do agente | PASS: cai, levanta e recebe o módulo |
| Quem não pediu treino | PASS: vê a câmara vazia e passa livre |
| Sair do jogo e voltar; perfil antigo; quem já tinha o dispositivo | PASS, `RETURN`, na memória do Studio |
| Enfrentar o guardião sem estar pronto | PASS: o jogo avisa e deixa |
| Prêmio repetido, ou pedido pelo cliente | PASS: recusado, `PARTY` |
| Trocar a língua com uma página aberta | PASS |
| Duas pessoas em línguas diferentes | NOT RUN |

## Defeitos achados e corrigidos
- Textos montados uma vez só, como “Back to safety” e o rodapé do mapa, ficavam na língua antiga depois da troca.
- Em português, palavras mais longas encostavam no contador da gravidade, na cidade e no treino.
- A grama do pier vinha de três lugares: o terreno, as plantas e a borda do penhasco.

## O que ainda difere da prancha
| Diferença | Nível | Onde tratar |
|---|---|---|
| O portal alto do Instituto não fica de frente para a chegada | P2 | decisão de vocês |
| O índice junta os quadros 2 e 3 da prancha numa página larga | P3 | escolha minha; dá para separar |
| A gravura da descoberta é um desenho por tipo de lugar, não uma vista de cada praça | P3 | S06 ou depois |
| O nome das praças fica em inglês nas duas línguas | P3 | decisão de vocês |

## Testes
| Teste | Resultado |
|---|---|
| Unitários, doze grupos | **418 de 419** |
| Câmara, treinos e Pulso, 2 jogadores (`LIVING`) | PASS, 31 de 31 |
| Equipe, prontidão e guardião, 2 jogadores (`PARTY`) | PASS, 35 de 35 |
| Salvar e voltar, 2 jogadores (`RETURN`) | PASS, 26 de 26, na memória do Studio |
| Pedras e galeria, 2 jogadores (`STONES`) | PASS, 20 de 20 |
| SkyLines, 2 jogadores (`LINES`) | PASS, 21 de 21 |
| Entrada, 1 jogador (`ENTRY`) | PASS, 5 de 5; primeiro passo em 4,4 s |

Tudo nesta tabela rodou **no arquivo final**. A falha que fica é a conhecida: `Wards_Test`, entregas curtas pagam demais. É preço, decisão de vocês.

## Desempenho
Gráfico alto, mesma máquina, corrida de 60 studs por segundo, segunda passagem, na mesma montagem com a ponte de teste.

| | S04 | **Agora** |
|---|---:|---:|
| Leste: p50 · p95 · p99 | 16,7 · 18,5 · 24,3 ms | **16,6 · 18,7 · 22,3 ms** |
| Leste: pior quadro | 44 ms | **48 ms** |
| Leste: chamadas, típico · pico | 388 · 932 | **379 · 858** |
| Oeste: p50 · p95 · p99 | 16,7 · 18,7 · 23,5 ms | **16,6 · 18,6 · 23,3 ms** |
| Oeste: pior quadro | 58 ms | **50 ms** |

**Leitura:** igual à S04, com picos menores na primeira passagem (40 e 53 ms). Com um jogador em janela própria, o pico de memória foi de 3,0 GB; na S04, 3,5. O engasgo de cerca de 2 segundos ao entrar continua, antes de a cidade aparecer: é do Studio.

## O que não foi testado
- Nenhuma pessoa jogou: se o índice se entende sem ajuda é com vocês.
- Celular de verdade, controle, outro computador, internet e salvamento de verdade, grupo de 3 e 4.

## Como testar em 5 minutos
1. Comece um jogo novo e deixe o agente ajudar. **Dá para entender o que ele colocou em você?**
2. No Instituto, abra o atril e escolha uma prova. **Ficou claro para onde ir?**
3. Termine e abra o índice com J. **Você viu o que mudou?**
4. Vá ao guardião e leia a página. **Ela convida ou assusta?**
5. Troque a língua no menu. **Alguma frase soa estranha em português?**

## Arquivos tocados
`src/shared` e `src/gt002/shared` (línguas e textos) · `src/gt002/client` (`TrialsPanel`, `PartyPanel`, `BoardKit`, `Engravings`, `Toasts`, `FirstLesson`, `Townsfolk`, `TownMenu`, `Retext`) · `tools/art` (terreno, plantas e penhasco) · `tests`.
