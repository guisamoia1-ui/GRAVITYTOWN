# Sistemas de aventura, como construídos (GT-RESET-01, com os lugares da GT-RESET-02)

> **31/12/2026:** as regras são as da GT-RESET-01. A GT-RESET-02 mudou os **lugares** e os tempos de medalha, para caber na câmara aberta. [Planta](../world/GT-RESET02-GRAVITY-TOWN-RING.md)

Direção: [Gravity First](GT-DPLAY07-GRAVITY-FIRST-ONBOARDING-AUDIO.md) · [Earned Ascension](GT-DPLAY09-EARNED-ASCENSION.md) · [Gravity Institute](GT-DPLAY10-GRAVITY-INSTITUTE.md) · [Party e prontidão](GT-DPLAY11-PARTY-READINESS.md). Este documento diz o que o código faz hoje. **Todos os números são um primeiro ajuste, para rever com pessoas jogando.**

O servidor decide tudo o que conta: posição, prova, golpe, resgate, índice e prêmio. A tela só mostra e pede.

## Um relógio, e campos pessoais
O relógio da cidade continua um só: 60 s para baixo e 60 s para cima, com aviso aos 10 s, batida nos 5 finais e um sino aos 3 s. O treino usa **campos locais**: dentro da câmara, cada pessoa tem a sua gravidade, e quem está fora não sente nada. Uma única conta resolve a força de cada avatar, sem somar campos. Quem ainda não foi erguido pela primeira vez, na praça da chegada, espera com a gravidade para baixo.

## Primeira Ascensão
Sete passos. O que se ganha tem marca própria na conta: refazer ou mudar os passos nunca tira nada de ninguém.

| Passo | O que a pessoa faz | Ganha |
|---|---|---|
| 1. LIFT | pisa na marca à frente de onde chega e é erguida: aviso de 3,2 s, subida de 4,3 s, pouso | Dash |
| 2. DASH | três anéis no ar, com o impulso, da fonte ao pé da Grand Ascent | — |
| 3. HOOK | na câmara do Instituto, sobe ao deck, à galeria e à meia-lua, cada uma pelo gancho | Gravity Hook, de vez |
| 4. ROUTE | Cliff Walk pelo ar: gancho, anel, impulso, anel e pouso nas ruínas | — |
| 5. CREATURE | vence uma criatura pequena, que avisa antes de saltar | — |
| 6. RESCUE | carrega uma pessoa nas costas até o abrigo | — |
| 7. TRIALS | lê o púlpito das provas | 120 créditos e 1 de reputação, uma única vez |

Cair, morrer ou sair do jogo não perde passo ganho. Quem já trabalhava na cidade numa versão anterior mantém o gancho e o dash.

## Dash
Impulso no ar de 74 a 42 studs/s em 0,24 s, com 1,05 s de espera. Não sobe acima do teto de subida, não atravessa parede e não muda o relógio.

## Gancho pelo mundo
Alcance de 38 studs, em 2.563 superfícies. Recusa com motivo: área, nada ali, longe ou parede no caminho. Prende de verdade antes de puxar.

## As duas provas do Instituto
| Prova | Como é | Ouro | Prata |
|---|---|---|---|
| Flight Trial | da plataforma de lançamento, por cinco anéis suspensos, até o deck do outro lado do vazio; a gravidade de quem voa respira: sobe, desce, sobe | 10 s sem erro | 26 s |
| Trial of Vectors | a câmara inteira como uma sala: deck, deck invertido, pista de parede e as duas alas. Pisar numa marca anuncia a próxima face, que vira chão | 40 s sem erro | 56 s |

Terminar uma vez é a **prova**. O **domínio** pede três voltas limpas. Ficar parado não rende nada: uma volta sem avanço termina em 120 s. Dominar a Flight Trial dá o **Orbit Stabilizer**, que segura o corpo no ar por 1,15 s. É conquista: não se compra, nem com créditos nem com Robux. Dominar a de vetores aumenta o Gravity control, sem ferramenta própria por enquanto.

## Criaturas
Pedra que acordou com a gravidade. Percebe, se recolhe com um brilho por 0,95 s, salta em linha reta e, se erra, fica aberta por 1,9 s: aí o golpe vale o dobro. Há três na ilha, todas longe da chegada. Nenhuma derruba alguém de vez: a vida não passa de um mínimo, e ela se afasta.

## Resgate
Três lugares nas ruínas. A pessoa vai nas costas, à vista de todos, e pesa como carga pesada. Quem cai continua com ela. Quem morre a reencontra no último chão firme. Se o jogador sai do jogo, ela volta para as ruínas. O prêmio, 40 créditos e 1 de reputação, volta a valer depois de 150 s.

## Gravity Index
Três eixos, de 0 a 100, só com o que foi feito de verdade. Nada cresce com tempo, aparência ou companhia.

| Eixo | Vem de | Serve para |
|---|---|---|
| Force | criaturas e guardião vencidos | golpe até 40 % mais forte |
| Gravity control | Ascensão, provas e voltas limpas | ferramentas |
| Endurance | equipamento e pessoas resgatadas | até 35 % menos dano |

O índice é uma média com pesos 35, 40 e 25. Começa em 12 e chega a 29 depois dos sete passos.

## Gravity Party
De 2 a 4 pessoas. O convite dura 25 s, precisa de um sim e pode ser recusado; depois de um não, espera 40 s. São no máximo cinco convites em 30 s. O líder convida e pode passar o lugar. A equipe sobrevive a quedas, mortes e lutas perdidas. Quem sai do jogo sai da equipe; se era o líder, o próximo assume. Nada da party é salvo, e ainda não há como retirar alguém. **A party não dá bônus de força nem prêmio por convite.** Só a própria equipe vê os eixos de cada um.

## Prontidão e o Training Guardian
O guardião espera no terraço redondo ao norte do Instituto, com versões para 1, 2, 3 e 4 pessoas.

| Pessoas | Vida | Force | Control | Endurance |
|---|---:|---:|---:|---:|
| 1 | 900 | 38 | 45 | 28 |
| 2 | 1.550 | 30 | 38 | 24 |
| 3 | 2.150 | 28 | 36 | 22 |
| 4 | 2.700 | 26 | 34 | 22 |

**Os índices nunca são somados.** Cada pessoa é comparada com o que a versão pede de cada uma, com 20 % de folga. A equipe é comparada com o trabalho conjunto, também com 20 % de folga. Vale o pior dos dois resultados, com uma exceção: numa equipe, uma pessoa ainda aprendendo pode ser levada pelas outras. Se faltar dado de alguém, a resposta é "desconhecido", nunca "pronto". A tela diz o que melhorar e **não tranca a porta**.

O guardião vira a gravidade do terraço duas vezes por luta. Quem cai pode ser erguido por um amigo em 1,4 s. Em grupo só se entra com confirmação, e o líder chama quem está perto. Prêmio: 80 créditos e 1 de reputação para cada um que de fato lutou, desviou ou ajudou, de novo só depois de 300 s.

## Onde está no código
Tudo em `src/gt002/`, nas pastas `shared`, `server/Adventure` e `client`.

| Parte | Regras, sem servidor | Servidor | Tela |
|---|---|---|---|
| Ascensão | `AscensionRules` | `Ascension` | `AscensionGuide`, `TrialMarks`, `Reveal` |
| Campos | `FieldMotion`, `FieldConfig` | `Fields` | `AdventureHud`, `TurnWave` |
| Provas | `TrainingRules` | `Training` | `TrialsPanel`, `AdventureHud` |
| Criaturas | `CreatureRules` | `Creatures` | `CreatureLook` |
| Resgate | `RescueRules` | `Carry` | `AdventureHud` |
| Índice | `Preparation` | `Party` | `PartyPanel` |
| Party | `PartyRules` | `Party` | `PartyPanel` |
| Guardião | `EncounterRules` | `Encounters` | `PartyPanel`, `CreatureLook` |
