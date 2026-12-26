# GT-005 — QA do progresso salvo e do preflight de mundo (candidato)

**Data:** 2026-12-26 · **Código testado:** `aa7bd86` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW. Não aprovado: falta a revisão dos criadores. **Não publicado.**

| Build | SHA-256 |
|---|---|
| **D** `build/GravityTown-GT005-preview.rbxlx` | `6c6a7dba934a67a3b64a4eb19dfae959823588d82f5f5800aed1b64a36b07672` |
| C `build/GravityTown-GT004U-preview.rbxlx` (intocada, é a publicada em privado) | `04995e45d94d51c68f97f6a5eba239a1ce7593accd9d784aef979d6e0b544044` |
| B `build/GravityTown-GTU01-preview.rbxlx` (intocada) | `621f3602a0595168d734b0a6a6f340ce8de5fc469ee32ca84c45e3a607cd83a8` |
| A `build/GravityTown-GT002.rbxlx` (intocada) | `9cd8954ab87056f075a967c1e6154d263c074824e83ec3065cc556aa4a37bb26` |
| `build/GravityLab.rbxlx` (GT-001, intocada) | `742e16f21eda6091bf090949b2e67fc8693d95693d1ce338aa07de79ebf29054` |

**Resumo:** o progresso é salvo, sobrevive a sair e voltar, e nenhuma falha simulada apagou ou duplicou dinheiro. Tudo isso com a gaveta **de memória** do Studio. As duas verificações instáveis do GT-001 têm causa conhecida e pararam de oscilar. No caminho apareceram dois defeitos reais do jogo, um toque curto que se perdia e uma cena de câmera fora de hora, ambos corrigidos.

**NOT RUN, e sem aprovação:** Data Store real do Roblox · celular físico · a experiência publicada em outro aparelho · gamepad · jogador novo sem instrução.

## 1. Build C publicada: o que se sabe
| Pergunta | Resposta em 26/12 |
|---|---|
| Qual build está no ar? | A **C**, versão 2 do place, gravada às 12:47 (Brasília). Nada foi publicado depois dela |
| Está privada? | Sim. Só a conta dona entra |
| A cidade completa aparece? | **Não.** Aparece a versão simples, com todas as ruas, balcões e contratos. O Roblox bloqueia malhas geradas até o dono ligar "Enable Mesh / Image APIs" (GT-004U-P1) |
| Entra pelo celular? | **NOT RUN.** Telefone e tablet estão habilitados, mas ninguém relatou um acesso. Só um aparelho responde |

Eu abri a versão publicada no meu Studio para conferir. Não republiquei nem mudei nenhuma opção.

## 2. Testes automáticos na build D
| Verificação | Resultado |
|---|---|
| Unitários `UnitTest` · `GT002` · `GTU01` · `GT004U` · `GT005` | **136/136** (33 · 22 · 16 · 24 · 41) |
| Multicliente `GT005` (nova) | **35/35** (67 s) |
| Multicliente `GT004U` | **37/37** (65 s) |
| Multicliente `GTU01` | **26/26** (86 s) |
| Multicliente `GT002ART` | **29/29** (43 s) |
| Multicliente `GT002LOOP` | **52/52** (66 s) |
| Multicliente `GT001` | **46/46** (88 s) |
| Toques curtos `TAPS` (nova) | **8/8** (63 s) |

## 3. Persistência
Contratos do backlog técnico: P01 (salvar e voltar), P02 (erro e demora) e P03 (repetição e falsificação).

| Situação | O que acontece | Provado por |
|---|---|---|
| Sair e voltar | Credits, Rep, Mk II, licença e o ponto do turno voltam | Suíte, com a mesma conta voltando ao servidor |
| Sair com uma caixa | A caixa se perde. O dinheiro, não | Suíte |
| Sair um instante depois de receber | O pagamento está salvo e a trava, livre | Suíte |
| Voltar com a gravidade em UP | Chega em piso coberto | Suíte |
| Perfil ainda na mão de outro servidor | "Closing your last shift"; nenhum valor é mostrado até abrir | Suíte e unitário |
| Perfil estragado ou de versão futura | Entra como convidado; o original fica igual, byte a byte | Suíte e unitário |
| Gravação falhando | Continua pagando, avisa, tenta de novo com espera crescente | Suíte e unitário |
| Outro servidor assumiu o perfil | Este para de pagar e avisa | Suíte e unitário |
| Resposta perdida: gravou, mas veio erro | Lê a própria marca e não grava duas vezes | Unitário |
| Oito compras ao mesmo tempo | Um Mk II, uma cobrança | Suíte |
| Cliente pede dinheiro, licença ou passos do turno | Nada muda | Suíte |
| Servidor fechando | Grava todos em paralelo, com limite de 25 s | Unitário |
| Mudança de versão do perfil | Converte em ordem; nunca volta atrás | Unitário |

**Conexão que cai sem aviso.** Quem perde o sinal não se despede. O servidor levou **59 s** para perceber, nas duas vezes medidas, e até lá segura o perfil; quem volta vê "Closing your last shift". O pagamento feito um instante antes da queda estava salvo. Medido no Studio com rede simulada; o prazo do Roblox publicado ainda não foi medido.

**Limites honestos**
- A gaveta de memória imita as regras do Data Store, mas não a rede, as cotas nem os servidores reais. **Passar aqui não é passar lá.**
- Se um servidor cair antes da gravação seguinte, no pior caso 6 segundos com a gaveta saudável, o último pagamento se perde. Não há como pagar duas vezes.
- Depois de uma queda dessas, a trava antiga pode segurar a volta por até três minutos. A tela diz isso.

## 4. GT001-Q1: as duas verificações que oscilavam
As duas falhavam por causa do teste, não da física. As regras de movimento são as mesmas da build C, e nenhum limite foi afrouxado.

- **`G02`, entrada tardia.** O relógio `time()` de quem acaba de entrar começa perto de zero e, um instante depois, salta para o do servidor. O teste lia antes do salto. Agora espera a sincronização.
- **`G04`, direção no ar.** O teste tratava duas leituras seguidas como um passo só. Com o servidor ocupado, cabiam dois passos entre elas. Agora ele desconta exatamente o que a aceleração configurada permite nesse tempo a mais. O maior foi **3,38 studs/s em um passo**; o limite continua 4.

| Rodadas independentes, cada uma com cliente que entra tarde | Resultado |
|---|---|
| Normais | `G02` e `G04` passaram em todas: 11 rápidas e 1 completa antes das últimas correções, e 3 completas depois delas (46/46 cada) |
| Servidor travando de propósito, 30 a 60 ms a cada 0,12 a 0,35 s | 3 rápidas, **26/26** cada; maior passo 3,38 studs/s |
| Rede simulada, com atraso e variação | Atraso de 50 ms com variação de 30 ms por sentido e 0,5% de perda; ida e volta de até 136 ms. Em 5 rodadas, `G02` e `G04` passaram sempre; ver a nota |

**Nota sobre a rede ruim: a suíte inteira não passou nela.** Com a rede simulada, o aviso de saída de um cliente que fecha não chega ao servidor, que só nota a falta depois de 59 s. A `GT001` espera 20 s, e por isso o `G13` (sair segurando um anel) falhou em 3 rodadas; em 2 delas, a última linha do cliente também se perdeu. Repeti 2 rodadas numa cópia que espera 80 s: `G13` passou, e as 7 verificações do `G02` também. Nessas, só o `G12` acusou, porque a espera maior deixa acontecer viradas extras depois da contagem. A `GT005` deu 31/34 pelo mesmo motivo, com o dinheiro certo. Prazos das suítes: GT-005-Q1 no backlog.

**O mesmo salto do relógio enganava mais três suítes.** Neste ciclo ele derrubou uma verificação da `GT005` e duas da `GTU01`: um prazo de 40 s vencia na hora. Agora uma espera só termina quando o relógio do jogo **e** o real concordam. O resultado da seção 2 é da rodada seguinte à correção.

**Rodadas sem resultado.** Duas vezes o Studio devolveu vazio em vez de um relatório. O servidor da sessão anterior ainda estava fechando quando a nova abriu, e o Studio encerrou a chamada. Com um intervalo maior entre as sessões não voltou a acontecer.

## 5. Toque curto que se perdia (GT-001-B1)
Numa rodada da build D anterior, a `GT001` deu 43/46: o avatar aparecia preso ao anel e, logo depois, o servidor desfazia. O servidor lê o botão uma vez por passo; um toque curto podia cair num engasgo e nunca ser lido.

**Correção.** O cliente mantém um segundo sinal erguido até o servidor confirmar que viu o toque, no máximo 0,6 s, e a simulação soma os dois. Só alonga o que o jogador fez. As regras de movimento, os alcances e as velocidades não mudaram, e o cliente continua mandando só estado de botão.

| Toques que chegaram ao servidor | Antes | Depois |
|---|---|---|
| Um quadro, condição normal | 64 de 70 | 117 de 118 |
| 50 ms, condição normal | 70 de 70 | 117 de 118 |
| Os dois, com o servidor travando 80 a 140 ms sem parar | 56 de 64 | 160 de 168 |

Contei tudo que o teste apertou. Dos 10 que faltaram depois da correção, 7 nem foram registrados pelo motor no próprio cliente, por engasgo do PC. Os outros 3 são de rodadas em que eu ainda não media isso. Com a rede ruim da seção 4, a suíte `TAPS` também passou, 8/8.

Nenhum toque contou duas vezes. A suíte `TAPS` confere ainda que um toque de um quadro prende, solta e volta à segurança nos dois lados.

**O que resta.** Com o servidor travando sem parar, alguns toques ainda se perdem. E um toque mais curto que um engasgo do próprio aparelho pode não ser registrado pelo motor do Roblox; o jogo não tem como vê-lo. Nos dois casos, basta apertar de novo.

## 6. HUD no celular (simulado)
Cinco aparelhos no simulador do Studio (iPhone 7, iPhone 14, Galaxy A06, Galaxy S25 Ultra e iPad 9), em pé e deitados. Um script mede todas as peças da tela e acusa qualquer sobreposição.

| Cena | Resultado |
|---|---|
| Quadro de contratos aberto (V1) | `HOLD ON`, pular e `BACK TO SAFETY` livres nos 10 casos |
| Destino marcado, câmera em 24 direções (V2) | 240 vistas, nenhuma sobreposição |
| Menu aberto | Livre nos 10. **Antes da correção, cobria o `HOLD ON` no celular deitado:** defeito meu deste ciclo, pego por esta varredura |
| Visita sem gravação, com o aviso no cartão | Livre nos 10 |

![Quadro aberto, visita sem gravação e menu com a licença, em tela de celular](gt005/emulated-phone-hud.jpg)

Simulação mostra encaixe de tela, não conforto, calor nem FPS.

## 7. Preflight de mundo
- [Topologia de Uptown](../../world/UPTOWN_TOPOLOGY.md): 16 bairros com finalidade, conexões e altura; mapa em escala; orçamento por setor. É proposta.
- [Plano da travessia](../GT-U02A-CROSSING-PLAN.md): blockout medido com a física real. Não está na build D.
- `CityMap` só tem IDs e estados. A build D não ganhou uma casa a mais.

## 8. Defeitos encontrados e corrigidos neste ciclo
| Defeito | Onde nasceu | Correção |
|---|---|---|
| Uma recusa ("You already have it.") podia engolir a fala de agradecimento depois do recibo | Meu, neste ciclo, na fila nova de avisos | O tempo do aviso coberto continua correndo |
| Menu aberto sobre `HOLD ON` no celular deitado | Meu, neste ciclo | O menu ocupa o lugar do cartão |
| Fala da atendente sobre o botão de pular, no iPad em pé | Build C | A fala sobe em telas de toque |
| Quadro de contratos sobre `HOLD ON` (GT-004U-V1) | Build C | Painel mede os botões reais da tela |
| Etiqueta do destino sobre `BACK TO SAFETY` (GT-004U-V2) | Build C | A etiqueta desvia dos botões |
| O teste de entrada tardia usava um relógio que salta quando o cliente se sincroniza | Suíte `GT002LOOP` | Prazo em tempo real |
| A cena de chegada tomava a câmera de quem já tinha andado e parado perto do ponto de chegada; o primeiro toque no quadro só fechava a cena. Derrubou uma rodada da `GT004U` (24/37) | Build C | A cena só começa para quem está parado há um segundo e sem quadro aberto |
| Toque curto perdido (seção 5) | GT-001 | O cliente segura o toque até o servidor confirmar |
| Com duas falhas de gravação simuladas, a suíte lia o perfil 0,5 s depois da saída, no meio da nova tentativa, e gravava a cópia velha por cima (32/35). O jogo gravou certo: a tentativa seguinte passou 3 s depois | Suíte `GT005` | A suíte espera o perfil fechar e informa quanto levou |
| Sob telhado baixo e ao lado do vazio, um avatar em UP escapava por cima do guarda-corpo | Blockout | Rede do guarda-corpo ao telhado; vira regra para os próximos bairros |

**Sem causa provada.** Numa rodada anterior da `GT004U` (31/37), foi o outro jogador que não conseguiu o primeiro contrato. A cena de chegada não explica esse caso por inteiro. Não voltou em 4 rodadas seguidas da versão corrigida, e a suíte agora informa em que passo parou (GT-004U-Q1).

## 9. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-005-T1 | P1 | Data Store real: NOT RUN. Precisa da build D publicada no place privado, com autorização |
| GT-005-T2 | P1 | Mesma conta em dois aparelhos ao mesmo tempo: só simulado |
| GT-004U-P1 | P1 | Cidade completa bloqueada na versão publicada |
| GT-001-T1 | P1 | Celular físico |
| GT-004U-T1 | P1 | Jogador novo de verdade |
| GT-005-D1 | P2 | Conta de teste e lançamento usam armazéns diferentes. Decidir se o progresso de teste será descartado (é o que está previsto) |

## 10. Próximo passo
Com o sim dos criadores: ligar a cidade completa e testar a build C no celular; depois publicar a D no mesmo place privado e refazer o roteiro de sair e voltar ([runbook](../GT-005-RUNBOOK.md#antes-do-primeiro-teste-com-dados-reais)). Roofline começa depois disso e da revisão da topologia.
