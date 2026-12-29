# GT-W01 a GT-W03 — QA da fase 4, World Alpha (builds Q, R e S)

**Estado:** implementado e testado no Studio, por roteiro. Nada foi publicado. **U-GATE, D-GATE e W-GATE continuam pendentes**, e nada aqui os aprova.
**Arquivo final:** `build/GravityTown-GTW03-preview.zip`, com um único `GravityTown-GTW03-preview.rbxlx` dentro. SHA-256 do lugar: `ed61ebf0fc2b1c13d60a308b71aa785e95ba5abdbe72b05d4b7a76c8b4ecc491`; do ZIP: `a6d2123d683b7cf005501a2156ab373882650e15464a7ba10dcdf89c7533dd3d`. Código do commit `a19480f`.
**Pedido:** [despacho Q a S](../../prompts/GT-W-AUTONOMOUS-Q-S-WORLD-ALPHA.md) · [padrão enxuto, D-FAST-02](../PRODUCTION_EFFICIENCY_V2.md) · [como cada sistema funciona](../../systems/GT-W-WORLD-SYSTEMS.md)
**Ambiente:** 29/12/2026, Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB. Dois clientes de lados opostos, neste mesmo computador; um terceiro entra atrasado em The Divide.

**Como ler.** PASS: rodou nesta branch e passou. FAIL: rodou e falhou. NOT RUN: não rodou. BASELINE: passou na build P e não foi repetido, porque nada daquilo mudou. BASELINE não é PASS.

## Estado de cada etapa
| Etapa | Entrega | Commit | Estado |
|---|---|---|---|
| **Q** | The Divide: Bridge Market, Inspection Bridge e Lift Exchange | `46e350a` | completa, testada por roteiro |
| **R** | Resgate, carga grande para dois, elevador, Salvage Yard, Cargo Shield e Tether | `8208861` | completa, testada por roteiro |
| **S** | Gravity Operations e a missão The Same Manifest | `ba3996f` | completa, testada por roteiro |

"Completa" quer dizer que dá para jogar do começo ao fim no Studio. Ninguém além do roteiro jogou.

## Matriz: cada critério do despacho
### Q, The Divide
| Critério | Resultado |
|---|---|
| Perfis novos dos dois lados chegam, se encontram e veem a outra cidade de longe | PASS |
| Entrega neutra paga uma vez, na Reputação de quem entrega; trabalho do rival e o lado NEUTRAL recusados | PASS |
| Ida e volta pelo caminho coberto e pelos poços (`LINKS`, 19/19 e 16/16) | PASS |
| Cair, morrer e chegar atrasado voltam para um lugar certo | PASS |
| Teto de contratos neutros por fase | PASS |
| Uma rodada com rede ruim simulada | 45/47: trabalho, lugares e pagamentos iguais aos da rede boa; o **desenho** do Bridge Market passou dos 40 s do teste (GT-W-T3) |
| Uma jornada com o relógio do jogo, 60 s + 60 s | PASS 47/47, em 143 s, no código da candidata |

### R, trabalho em dupla
| Critério | Resultado |
|---|---|
| Resgate: pedir, aceitar, devolver em mãos; pago uma vez, depois da entrega | PASS |
| Recusar, repetir o pedido, ajudante que tenta ficar com a caixa ou entregá-la | PASS |
| Carga grande para dois, de lados opostos; cada um pago uma vez no próprio perfil | PASS |
| Um sai no meio: o outro termina sozinho, e quem saiu não recebe | PASS |
| Pedido repetido três vezes seguidas não paga de novo | PASS |
| Elevador com dois dentro, atravessando a virada da gravidade; um morre no caminho | PASS |
| Reclaimer avisa antes, toma só o que é do pátio; escudo e cabo com espera | PASS |
| Nada sobra no mundo depois de sair, morrer ou terminar | PASS |

### S, Gravity Operations
| Critério | Resultado |
|---|---|
| Rodada completa com os dois lados; placar e pagamento conferidos | PASS |
| Só um lado aparece: vira trabalho em conjunto | PASS |
| Quem não se inscreveu não é tocado | PASS |
| Sair no meio; fechar e abrir de novo | PASS |
| Equipamento igual durante a rodada, e o de cada um de volta depois | PASS |
| Cedo demais desde a última vez: joga, e não recebe | PASS, depois de corrigido (GT-W-F1) |
| The Same Manifest por uma operação **e** sozinho pelo pátio | PASS |

## Testes por arquivo
| Teste | Onde rodou | Resultado |
|---|---|---|
| Textos (`check-strings`) | candidata | PASS, 2.378 textos |
| Plantas dos três bairros (`check-wards`) | R e S | PASS, 0 problemas |
| Unitários, nove grupos | candidata | PASS 228/228 |
| Unitários do mapa (`UnitTestGTU02A`) | arquivo anterior, com o mesmo mapa | PASS 28/28 |
| `WORLD`, DIVIDE, relógio encurtado e relógio do jogo | R e candidata | PASS 47/47 e 47/47 |
| `WORLD`, LIFT e CREW | candidata | PASS 56/56, 0 avisos |
| `WORLD`, YARD, RESCUE e OPERATION | candidata | PASS 117/117, 0 avisos |
| `LINKS`, as sete passagens a pé de The Divide, com carga normal, pesada e frágil | candidata | PASS 19/19 (Uptown) e 16/16 (Downtown) |
| `GT001`, física e relógio | candidata | PASS 46/46 |
| `GT004U`, primeiro turno | candidata | PASS 37/37 |
| `GT002LOOP`, contrato e pagamento | candidata | PASS 52/52 |
| `GTU06`, licenças, equipamento e cargas | candidata | PASS 106/106 |
| `SIDES`, escolha de lado | candidata | PASS 66/66 |
| `GT005`, salvar e voltar (memória do Studio) | candidata | PASS 35/35 |
| `ENTRY`, os primeiros 30 s em cada lado | candidata | PASS 5/5 e 5/5 |

"Candidata" é o código de jogo do arquivo final, que não mudou desde o commit `ba3996f`. Depois dele mudaram só os roteiros de teste (`716499d`, `36d2bf7`, `d8306a5` e `a19480f`). Por isso as cenas `WORLD` rodaram de novo. A última rodada, a de 117, foi num arquivo idêntico, byte a byte, ao que saiu do ZIP; a de LIFT e CREW, um commit de teste antes.

**Entrada:** o que cada lado precisa baixar para começar segue abaixo do limite de 25 MB, conferido por unitário. Nos primeiros 30 s, Downtown passou de 19,8 para 27,5 MB, porque agora The Divide fica ao lado de Dropgate. Uptown ficou igual, 36,9 MB.

**Não foram repetidas, de propósito (D-FAST-02):** as jornadas completas de Uptown e Downtown, os 27 bairros um a um, `TOUR`, `ROUTES`, `GTU01`. Ficam como BASELINE da P.

## Conferido na tela
A carga grande no chão e nas costas, o elevador parado e subindo, o pátio, o Reclaimer com o círculo de alcance, o escudo, a linha do Tether e as placas na tela. As referências usadas foram REF-005, REF-006, REF-008 e REF-009.

## Vídeo
Uma tomada de 1 min 30 s, com dois cortes declarados: carga em dupla, elevador, Bridge Market e o começo de uma operação em conjunto. É um roteiro, a cerca de 15 quadros por segundo, e não um playtest. O que aparece, o que foi preparado e o que ficou de fora estão no [registro](../PROGRESS_VIDEO_LOG.md). O ensaio achou o GT-W-G3, ainda aberto: no topo do elevador, dentro da cabine, o guia aponta para o lado errado.

## Defeitos achados e corrigidos
| ID | Gravidade | O que acontecia | Conserto |
|---|---|---|---|
| GT-W-F1 | P1 | O pátio e as operações pagavam de novo antes da hora | a espera é conferida no próprio pagamento, no `Ledger` (D-111); o painel avisa antes |
| GT-W-F2 | P1 | O elevador parava com alguém dentro: a peça central do avatar tinha passado de 1.024 bytes de dados | os dados da viagem foram para o Humanoid, e os do Tether para o modelo (D-112); um teste mede a folga |
| GT-W-F3 | P2 | O guia apontava para o primeiro turno no meio da carga em dupla | o trabalho em andamento conduz, e o turno espera |
| GT-W-F4 | P2 | O Reclaimer aparecia como uma caixa, e o escudo e o cabo não apareciam | o construtor de arte trocava o nome dos modelos |
| GT-W-F5 | P3 | No elevador, a tela mostrava `state.riding` | texto criado; um teste exige texto para todo estado |

**Defeitos dos próprios testes, corrigidos:**
- LIFT e CREW usavam o mesmo sinal, `called`. Na sequência, o ajudante aceitava cedo demais, e duas conferências falhavam. Na primeira vez atribuí isso a respostas atrasadas, e estava errado.
- No RESCUE depois do YARD, a entrega em mãos podia cair com a gravidade para cima, com os dois longe um do outro. O jogo recusava com razão, e as cenas seguintes falhavam em cadeia.
- O RESCUE pedia ajuda mais rápido do que o limite permite. O CREW punha um jogador fora do telhado com a gravidade virada.
- Ao separar os sinais por cena, os nomes ficaram longos demais para uma pasta só (1.024 bytes por objeto), e uma rodada travou no fim. Agora cada sinal é um objeto.
- Na OPERATION, a conferência "uma página vai para um só jogador" não provava nada: o sinal "não peguei" era gravado como "peguei". Agora o sinal pode dizer não, e quem conta as páginas é o servidor.
- Uma linha ambígua impediu o conjunto de carregar numa rodada, que perdeu 3 minutos.
- Três unitários antigos esperavam uma única decisão no jogo inteiro.

Nenhum limite foi afrouxado.

## O que não foi testado
| Item | Estado |
|---|---|
| Celular físico, toque, gamepad | **NOT RUN** |
| Salvamento real (Data Store) | **NOT RUN** |
| Internet real, jogo publicado, outras contas | **NOT RUN** |
| Mais de dois jogadores numa operação, times desiguais jogados de verdade | **NOT RUN**; a regra tem unitários |
| Contas de aliados combinando resultado, ou alguém parado | regra coberta por unitários (zero páginas, zero pagamento; espera por perfil); **NOT RUN** com contas reais |
| Jogador novo: entende o convite, o elevador e a operação? É divertido? | **NOT RUN** |

## Tempo desta etapa
| Trecho, em 29/12 | Relógio |
|---|---|
| Q: leitura, plano, três espaços, contratos, missão, testes e commit | 10:47 às 11:35, 48 min |
| R e S, feitos juntos: regras, arte, telas, testes e dois commits | 11:35 às 12:28, 53 min |
| Candidata: regressão, consertos dos roteiros, congelar, compactar | 12:28 às 13:23 |
| Vídeo, documentos e envio | 13:23 às 13:53 |

Foram 18 aberturas do Studio, 4 delas para o vídeo. **O que mais custou:** depois das 12:28, nada do jogo mudou. O tempo foi para defeitos dos meus próprios roteiros, que só apareceram com as cenas em sequência. **Para a fase 5:** rodar as cenas juntas desde a primeira vez, e dar nome próprio a cada sinal.

**Rodadas repetidas:** LIFT e CREW cinco vezes, RESCUE quatro, OPERATION três. Duas foram por defeito do jogo (o assento do elevador e o pagamento repetido da operação); as outras, por defeito do roteiro.

## Riscos abertos
Os mesmos do [backlog](../BACKLOG.md), seção GT-W: T1 (P1, nada visto fora do Studio), T2, T3, A1, B1 e G3 (P2), V1, V2, G1 e G2 (P3).
