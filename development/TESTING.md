# Quality gates e matriz de testes

Nenhum agente deve usar "sem bugs" como garantia. O objetivo é prevenir erros comuns, demonstrar comportamento e diminuir regressões. Cada critério recebe PASS, FAIL ou NOT RUN + evidência (build/commit, dispositivo, teste, resultado). NOT RUN não é PASS.

## Matriz mínima GT-001
| ID | Cenário | Resultado esperado |
|---|---|---|
| G01 | Iniciar servidor DOWN e aguardar duas transições | 1 evento por phaseId, tempo coerente, direção muda |
| G02 | Cliente B entra no meio de UP | snapshot correto, countdown coerente, sem esperar novo ciclo |
| G03 | Jogador ancorado quando UP ativa | continua em posição segura; soltar funciona |
| G04 | Jogador solto UP/DOWN | trajetória coerente e cap; controle horizontal |
| G05 | Agarrar alvo distantes/inválidos | rejeição, sem teleporte/force |
| G06 | Spam de anchor/release | sem estado impossível ou cooldown abusado |
| G07 | Reset/respawn durante UP e durante DOWN | forças limpas, spawn seguro, controle restaurado |
| G08 | Atingir teto/piso/limite superior | parar/recuperar, sem clipping ou ficar no limbo |
| G09 | Objetos não interativos em inversão | arquitetura fica fixa; dummy selecionado responde |
| G10 | Aviso de 10/5s e troca | UI/indicadores claros, sem duplicar ou negativo |
| G11 | Mobile virtual/desktop | interação acessível, câmera não gira inesperadamente |
| G12 | 2 clientes com inputs simultâneos | mesma fase e sem interferir estado de outro |
| G13 | Leave de um cliente durante interação | cleanup, outro não afetado, sem erro |
| G14 | Stress por 5 ciclos | sem conexões/forças acumulando; logs inspecionados |
| G15 | Teste de pausa/lag/reentrada | rejeição segura; snapshot reconcilia |

## Matriz GT-002+
| ID | Cenário | Esperado |
|---|---|---|
| D01 | Aceitar, pegar e entregar no destino | recompensa/reputação uma vez, próximo objetivo |
| D02 | Tentar entregar sem pickup/fora do destino | rejeita |
| D03 | Duas requisições de deliver concorrentes/replay | somente uma recompensa |
| D04 | Reset/queda/cancelamento com cargo | limpeza ou recuperação, sem duplicação |
| D05 | Rejoin/desconectar ao entregar | comportamento documentado, nenhuma concessão dupla; persistência gate |
| D06 | Inventário cheio/saldo insuficiente | erro claro, sem saldo negativo |
| D07 | Repetir compra/requests inválidos | idempotente, sem crédito arbitrário |
| D08 | Contrato local durante UP e DOWN | rota acessível em ambas as fases sem espera obrigatória |
| D09 | Retirar, ancorar/soltar, subir e entregar na Upper Dock | caixa visível/única, pouso local estável, payout correto, não teleporta |
| D10 | Pegar retorno e descer pela abertura quando DOWN | entrega no térreo e recuperação possível, sem atalho R |
| D11 | Mesma rota com/sem Gravity Controller Mk II | benefício único, perceptível/medido, caps preservados |
| D12 | Carregar/ancorar/voar com câmera perto da rede, desktop e mobile | avatar/carga/destino legíveis, sem clipping impeditivo; teste 2 clientes e dispositivo físico |
| F01 | Escolha e spawn de ambos lados | contratos, ambiente e reputação coerentes |
| F02 | Avanço sem pagar | jogador acessa rota/equipamento essencial |
| F03 | Side A/B com mesmo tier | compare rewards/min e tempo; corrigir desbalanceamento significativo |
| M01 | safe zone e ataque indevido | não afeta alvo |
| M02 | Entrada/saída de contested | aviso e consentimento, limites enforce server |
| M03 | Dois jogadores, eventos/contratos simultâneos | estado isolado e fase igual |
| P01 | Save e rejoin | preserva estado aprovado; não tratar sessão como persistência |
| P02 | Save/load erro ou timeout | não sobrescreve dados antigos, ação segura |
| P03 | Replay/transação intermitente | sem perda/duplicação |

## Automação disponível
G, D e A têm suítes multicliente repetíveis (`GT001`, `GT002LOOP`, `GT002ART`) e testes unitários. Comandos e valores esperados no [runbook do GT-002](GT-002-RUNBOOK.md#testes). Rodar as três depois de qualquer mudança no núcleo, nos contratos ou na cidade. Elas não substituem celular físico nem playtest com pessoas.

P01, P02 e P03 têm a suíte `GT005` e 41 testes unitários, com o armazenamento em memória do Studio ([runbook](GT-005-RUNBOOK.md#rodar-os-testes)). Passar nela não prova o Data Store real.

Toques curtos (GT-001-B1) têm a suíte `TAPS`, com um cliente. Rode depois de mexer no botão de segurar, em `PlayerInput` ou em `PressLatch`.

## Playtest manual
- Jogador novo: consegue identificar fase, primeiro contrato, ancoragem, carregar/entregar, próximo upgrade? medir tempo e observar confusão.
- Jogador experiente: sensação de controle, diferença entre upgrade e habilidade, risco da carga, rotas alternativas, falhas recuperáveis. Fase não deve produzir espera ociosa.
- Comparar dispositivos mobile/desktop e dois clientes Studio. Medir frame time/calor/memória quando disponível e registrar configuração; meta inicial de 30 FPS mobile a validar, não proclamar resultado sem medição.
- Gravação mínima de cada gate: mostrar versão/build, ciclo completo, ancoragem/soltar, travessia, retorno/checkpoint, dois clientes quando pertinente; incluir output/logs. Screenshots úteis para leitura UI, não prova de multiplayer/segurança. Se usuário mandar vídeos, registrar timestamp e comportamento observável.

## Bug report
Use GT-ID, build/commit, data, ambiente, preparação, passos numerados, esperado, observado, frequência, severidade, screenshots/timestamps ou link autorizado, hipótese (se separada), teste de regressão, status. P0 antes de qualquer expansão; P1 antes de gate final; P2/P3 priorizados depois dos fundamentos.

## Report template
- Build/commit/PR:
- Escopo, arquivos:
- Test ID → PASS/FAIL/NOT RUN + evidência:
- Problemas conhecidos:
- Decisões/tuning (motivo, alternativa):
- Repro/como testar:
- Próxima ação e estado (IMPLEMENTED_UNVERIFIED se Studio indisponível):

## Arquivo audiovisual de evolução
Para cada milestone, registrar captura real curta conforme [política](PROGRESS_VIDEO_ARCHIVE.md) e [log](PROGRESS_VIDEO_LOG.md), enviar ao criador em primeiro lugar, guardar cópia em progress-videos/ e preservar a versão antiga. Não confundir vídeo ou relato de usuário de algumas ações com aprovação de toda a matriz. Captura pode documentar ações observáveis, mas não substituir testes técnicos/G regressão.

## Gate visual e importação GT-002
A01–A09 definidos em [GT-002-ASSET-INTEGRATION.md](GT-002-ASSET-INTEGRATION.md): rebuild limpo, fidelidade, proxies, caixa independente, fase visual, multiplayer, câmera, performance e autoria. Complementam G/D, todos NOT RUN até testes na build real. Verificar 3D Importer/alternativa local persistente e reabrir place; não assumir que GLB reaberto ou screenshot de place vazio comprova jogo integrado. Manter relatório por asset e fallback, aprovação estrita para upload permanente.

## Matriz MASTER HANDOFF 03, S06.1
Resultados: [relatório](qa/GT-M03-S061-QA.md). Suítes: as sete, no arquivo final, e os doze grupos unitários.
| ID | Cenário | Esperado |
|---|---|---|
| M48 | Ir da torre da Archive Hill ao Long Pier só por SkyLine, e voltar | sete docas, ninguém preso, subida a pé em cada torre |
| M49 | Andar L01 a L05 com a gravidade para baixo e para cima | há chão dos dois lados e volta para a cidade |
| M50 | Arraia sozinho e em dupla | só se alcança com a cidade para cima; os dois recebem o registro |
| M51 | Morrer com uma caixa da carga à deriva | a caixa volta ao lugar, nada se perde |
| M52 | Ligar e desligar o Fast Mode na mesma praça | as mesmas formas, sem sombras; volta tudo ao desligar |
| M53 | Jogar 20 minutos pelos 17 bairros | a memória não cresce, nenhum erro |
| M54 | Entrar a pé nas lojas em ladeira | chão limpo, móvel nenhum atravessa parede |

## Matriz MASTER HANDOFF 03, S06
Resultados: [relatório](qa/GT-M03-S06-QA.md). Suítes: as seis, no arquivo final, e o grupo unitário `GTRESET`.
| ID | Cenário | Esperado |
|---|---|---|
| M43 | Lutar com o guardião, também com movimento reduzido e corpo R6 | o guardião aparece inteiro; a câmera não gira sozinha |
| M44 | Soltar da SkyLine | nenhum cabo opaco perto da tela |
| M45 | Cair no canto da grande escada do Instituto | há chão; dá para sair andando |
| M46 | Mudo e volume, pelos botões | com mudo, o medidor vai a zero; o volume acompanha a barra |
| M47 | Praça da chegada em alta e em baixa | as mesmas formas, o mesmo céu |

## Matriz MASTER HANDOFF 03, S05
Resultados: [relatório](qa/GT-M03-S05-QA.md). Suítes: `LIVING`, `PARTY`, `RETURN`, e o grupo unitário `GTRESET`.
| ID | Cenário | Esperado |
|---|---|---|
| M37 | “Preparar” no índice, depois “Guardar” | a câmara monta só para quem pediu; depois desmonta |
| M38 | Terminar uma prova e abrir o índice | medalha, melhor tempo e mostrador novos |
| M39 | Abrir o guardião sem estar pronto | diz o que falta; CONTINUAR funciona |
| M40 | Trocar a língua com uma página aberta | tudo muda na hora, inclusive as placas |
| M41 | Primeira lição, corpo R15 e R6 | o agente vem, ajoelha, encaixa o módulo e volta |
| M42 | Toda frase em inglês tem par em português | teste unitário, sem chave faltando |

## Matriz MASTER HANDOFF 03, S04
Resultados: [relatório](qa/GT-M03-S04-QA.md). Suíte: `STONES`, 2 jogadores, e o grupo unitário `GTRESET`.
| ID | Cenário | Esperado |
|---|---|---|
| M31 | Ler uma pedra de longe, com nome inventado, ou antes das lições | recusado |
| M32 | Ler a mesma pedra duas vezes | conta uma vez |
| M33 | Estar na galeria quando a cidade vira para UP | fica de pé no teto, anda e lê a pedra de lá |
| M34 | A gravidade volta a DOWN com a pessoa no teto | desce ao chão, sem dano |
| M35 | Ler as seis | título em texto; créditos e Gravity Index iguais |
| M36 | Da placa da praça central ao Instituto | a pé, sem salto, até a estação; sai na rua |

## Matriz MASTER HANDOFF 03, S03
Resultados: [relatório](qa/GT-M03-S03-QA.md). Suíte: `PARTY`, 2 jogadores, e o grupo unitário `GTRESET`.
| ID | Cenário | Esperado |
|---|---|---|
| M24 | Ficar na pista, e um passo fora dela | dentro apanha, fora não |
| M25 | Sair de lado depois que a mira trava | o salto passa reto e o guardião abre |
| M26 | Atacar com ele fechado e aberto | aberto vale o dobro |
| M27 | Pulso de campo, dentro e fora da luta | só quem luta flutua, com aviso |
| M28 | Amigo caído | ajudado, volta com mais vida |
| M29 | Gancho até a torre de descanso | sobe, e o guardião não o persegue |
| M30 | Ficar parado no terraço; dar só o último golpe | não recebe; recebe conforme participou |

## Matriz MASTER HANDOFF 03, S02
Resultados: [relatório](qa/GT-M03-S02-QA.md). Suíte: `LINES`, 2 jogadores.
| ID | Cenário | Esperado |
|---|---|---|
| M16 | Subir numa torre e apertar `E` | pendura e desliza; quem só passa não é puxado |
| M17 | Empurrar para um lado antes do desvio | a placa muda, e vai para lá |
| M18 | Empurrar para trás | freia, para e volta |
| M19 | Pular, dar dash, prender uma argola | volta a deslizar; nenhuma velocidade extra |
| M20 | Estar pendurado na virada | continua pendurado |
| M21 | Parede, linha fechada, campo de treino | solta ou recusa, com o motivo |
| M22 | Morrer, sair ou pedir resgate pendurado | nada fica preso |
| M23 | Celular deitado e de pé | placas fora dos botões e da missão |

## Matriz MASTER HANDOFF 03, S01
Resultados: [relatório](qa/GT-M03-S01-QA.md). Valem também os cenários da S00 e da GT-RESET-03, abaixo.
| ID | Cenário | Esperado |
|---|---|---|
| M06 | Entrar pela primeira vez e pisar na luz | sobe, um mortal, desce; recebe o módulo; sobe de pé; ganha o dash |
| M07 | Pular a lição no meio do mortal | o corpo endireita, desce devagar; módulo ligado e dash na mão |
| M08 | Morrer ou parar durante a lição | nada preso: de pé, sem prêmio repetido |
| M09 | Desligar o estabilizador no ar | recusado, com o motivo |
| M10 | Desligar, sair e voltar | continua desligado; ligar devolve o bônus do Mk1, e só ele |
| M11 | Um jogador com e outro sem, lado a lado | cada um com o seu |
| M12 | Esperar a virada a céu aberto e sob um teto | sino a 10 e a 3 s; a onda só a céu aberto |
| M13 | Tirar e pôr o som durante a virada | nada fica abafado |
| M14 | Movimento reduzido ligado | sem mortal; a mesma lição |
| M15 | Parar atrás de uma coluna | a câmera passa por ela, ou aparece o contorno do avatar |

## Matriz MASTER HANDOFF 03, S00
Resultados: [relatório](qa/GT-M03-S00-QA.md). Valem também os cenários da GT-RESET-03, abaixo.
| ID | Cenário | Esperado |
|---|---|---|
| M01 | Olhar por cima da grade do Instituto | nuvens até os arcos, com aberturas para o céu; nada sólido |
| M02 | Cair através das nuvens | volta ao último ponto seguro |
| M03 | Lâmpadas, vitrais e setas, na sombra e em gráfico baixo | continuam acesos |
| M04 | Ir de A a E e voltar, a pé | nenhum trecho barrado |
| M05 | Peso do bairro mais rico (`Shelf_Test`) | abaixo do limite |

## Matriz GT-RESET-03
Resultados: [relatório](qa/GT-RESET-03-QA.md). Valem também os cenários da GT-RESET-02 e da GT-RESET-01, abaixo.
| ID | Cenário | Esperado |
|---|---|---|
| L01 | Entrar no Instituto sem falar com ninguém | câmara vazia; nenhum anel no ar |
| L02 | Dois jogadores preparam provas diferentes | cada um vê só a sua; o servidor não desenha nada |
| L03 | Trocar de prova, parar no meio, sair andando | a câmara volta a ficar vazia; nada fica preso |
| L04 | Descer à galeria, ler o mapa e voltar | a pé, sem ferramenta especial além do dash; quem cai volta ao alto da escada |
| L05 | Corrida dos telhados | cinco marcas em 90 s; conta uma vez |
| L06 | Pulso Orbital, uma e duas pessoas | dá para vencer; quem só olha não ganha registro |
| L07 | No teto, empurrar para a direita da tela | o avatar vai para a direita da tela |
| L08 | Cliente mentir que descobriu, venceu ou preparou | o servidor recusa |
| L09 | Pulso e luta com 3 ou 4 pessoas; celular | **NOT RUN** |

## Matriz GT-RESET-02
Resultados: [relatório](qa/GT-RESET-02-QA.md). Valem também todos os cenários da GT-RESET-01, abaixo.
| ID | Cenário | Esperado |
|---|---|---|
| V01 | Pranchas GT-01 a GT-05 e as cinco do Instituto, lado a lado com o jogo | cada diferença escrita, com motivo |
| V02 | Olhar para cima em 52 lugares, em 24 direções | a câmera não entra no piso |
| V03 | Céu para cima, para baixo, de lado e com a gravidade invertida | nenhuma costura, nenhum cinza do motor |
| V04 | Gráficos no mínimo | marcos, casas distantes e Coração continuam com a mesma forma |
| V05 | Cair pelo vazio do Instituto e em volta da ilha | volta a um lugar aberto em até 10 s |
| V06 | Entrar no jogo | nenhum quadro acima de 1 s; nenhum toque perdido |
| V07 | Celular de verdade | **NOT RUN** |

## Matriz GT-RESET-01
Resultados: [relatório](qa/GT-RESET-01-QA.md). Os roteiros estão em `tests/gtreset`.
| ID | Cenário | Esperado |
|---|---|---|
| R01 | Conta nova entra, é erguida, usa o dash, conquista o gancho | cada ferramenta vem uma vez, e fica depois de sair e voltar |
| R02 | Duas pessoas, uma na câmara do Instituto e outra fora | cada uma com a sua gravidade; o relógio da cidade não muda |
| R03 | Convite aceito, recusado, vencido, repetido | ninguém entra sem dizer sim; sem insistência |
| R04 | Líder sai, membro morre, luta perdida | a equipe continua; o próximo assume |
| R05 | Prontidão com índice alto e eixo baixo, e com dado faltando | "treine antes" e "desconhecido", nunca "pronto" |
| R06 | Guardião vencido sem fazer nada | sem prêmio para quem não participou; um recibo por pessoa |
| R07 | Resgate com queda, morte e saída | a pessoa resgatada nunca se perde, e o prêmio vem uma vez |
| R08 | Pombas com alguém perto e antes da virada | levantam voo; voltam só com a praça calma |
| R09 | 3 e 4 clientes na mesma equipe | **NOT RUN** |
| R10 | Celular de verdade, do começo ao guardião | **NOT RUN** |
