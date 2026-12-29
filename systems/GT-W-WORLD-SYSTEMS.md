# The Divide: bairros, trabalho em dupla, pátio e operações (GT-W01 a GT-W03, builds Q, R e S)

**Estado:** implementado e testado localmente, por roteiro. Não publicado. Resultados e limites no [QA](../development/qa/GT-W-QA.md).
**Todos os números daqui são hipóteses** (EXPERIMENTO). Eles ficam em `src/gt002/shared/FieldConfig.luau` e nas fichas dos bairros.

## 1. O lugar
The Divide liga as duas metades da cidade por três espaços neutros, que se atravessam a pé, na vertical ou na horizontal. **Neutro é um tipo de lugar, não um terceiro lado.** Ninguém escolhe ser neutro, e o servidor não aceita esse valor num perfil.

| Espaço | Altura | O que se faz ali | Liga com |
|---|---:|---|---|
| **Bridge Market** | −90 | mercado e praça sobre o vão; o balcão dos mediadores (Arbiters' Desk) e o Plaza Post | Tramshed (Uptown) e Inspection Bridge |
| **Inspection Bridge** | −190 | ponte de inspeção, com a balança que pesou os dois recibos | Bridge Market e Lift Exchange |
| **Lift Exchange** | −300 | terminal do elevador de carga, baia da carga grande e a porta do pátio | Inspection Bridge e Dropgate (Downtown) |

- **Sempre há um caminho coberto**, nas duas fases da gravidade. Os poços são atalhos: descem rápido em DOWN e sobem rápido em UP.
- **A própria cidade continua acessível** a qualquer momento. BACK TO SAFETY nunca leva para o outro lado.
- **A cidade do outro lado é vista de longe**, como silhueta. A arte dela não é baixada, e os portões dela não abrem.
- **Contratos neutros:** seis, com um teto por fase, para não valer mais ficar ali do que na própria cidade. Pagam reputação do lado de quem entrega.

## 2. Resgate de carga
1. Um mensageiro cai com uma encomenda. O contrato termina, como sempre, e a caixa fica **onde ele pisou por último**, por 150 s.
2. O dono pode buscá-la sozinho ou pedir ajuda (uma vez a cada 45 s).
3. Quem está livre por perto recebe um convite. **Nada acontece sem um sim**, e só o primeiro sim vale.
4. O ajudante pega a caixa, leva até o dono e a entrega em mãos. Ele não consegue entregá-la no balcão nem ficar com ela.
5. O dono entrega e recebe **80%**, sem bônus. Só então o ajudante recebe 45 Credits e 1 de Reputação.

**Contra abuso:** a mesma dupla é paga uma vez a cada 10 minutos; seis ajudas por hora; uma caixa perdida duas vezes acabou; jogar a encomenda fora não conta como perda.

## 3. Carga grande, para dois
Uma caixa grande demais para uma pessoa, da baia do Lift Exchange até o Plaza Post.

| Papel | O que faz |
|---|---|
| **CARRIER** | leva a caixa nas costas, mais pesado, e entrega no fim |
| **STEADY** | firma a caixa em três postos do caminho: 3 s em cada um, com os dois por perto |

- Os dois são de **qualquer lado**. Cada um recebe 150 Credits e 2 de Reputação, no próprio perfil, uma vez. Quem não firmou ao menos dois postos não recebe.
- **Sozinho também dá:** 8 s em cada posto, 125 Credits e a mesma Reputação.
- Se um sai, cai a conexão ou morre, o outro continua sozinho do último posto. Ninguém fica preso.
- A caixa volta ao último posto se o carregador cair. Na quarta queda, o trabalho acaba.
- Espera de 5 minutos entre dois pagamentos.

## 4. Elevador de carga
`DOCKED → BOARDING → CLOSING → MOVING → DOCKED`, 14 s de viagem entre o Lift Exchange e o Bridge Market.

**O chão do elevador não empurra ninguém.** Um piso que se move esmaga, lança ou deixa cair quando dois computadores discordam. Aqui o carro é um desenho cuja posição sai do relógio comum, e quem está dentro é segurado no próprio lugar, como quem segura uma argola. Morrer, sair ou usar BACK TO SAFETY solta na hora. A porta do poço só abre com o carro ali. A escada ao lado funciona sempre.

## 5. O pátio (Salvage Yard)
Atrás do Lift Exchange há um pátio marcado com faixas e placas. Ninguém precisa entrar.

- **Reclaimer**, uma máquina que patrulha e **toma de volta** o que carregam na frente dela. Ela avisa antes: a lâmpada fica vermelha por 1,3 s. **Não machuca, não empurra e não toca** no contrato, no dinheiro nem no equipamento de ninguém. Quem está de mãos vazias não interessa a ela.
- **Dá para contorná-la:** esperar, dar a volta, passar por cima com a gravidade em UP, ou usar as ferramentas.
- **Ferramentas emprestadas na porta**, só para uso ali:

| Ferramenta | O que faz | Limite |
|---|---|---|
| **Cargo Shield** (REF-009 B) | segura a máquina por 2,5 s | 8 s entre usos |
| **Tether** (REF-009 C) | puxa uma caixa ou página solta, ou para a máquina por 4 s | 26 studs, linha livre, 6 s entre usos |

- Três caixas levadas das estantes ao balcão são uma corrida: 90 Credits, 1 de Reputação e uma página do manifesto. Espera de 4 minutos.
- Nenhuma ferramenta funciona contra outro jogador.

## 6. Gravity Operations
Uma rodada voluntária, no mesmo pátio. Os dois lados procuram as páginas **do mesmo manifesto** e as levam ao próprio balcão.

`IDLE → SIGNUP (25 s) → ACTIVE (até 120 s) → RESULT (9 s) → RESET (5 s) → IDLE`

- **Só entra quem se inscreve no balcão da antessala.** Quem não se inscreveu pode assistir ou trabalhar; nada ali o alcança.
- **O time é o lado do perfil.** Não se escolhe no evento.
- **Equipamento igual para todos** enquanto a rodada dura. O que é de cada um continua seu e volta no segundo em que ela acaba ou que a pessoa sai.
- **Vence quem levar 6 páginas** ou tiver mais quando o tempo acabar. A máquina toma dos dois lados. Um atrapalha o outro sendo mais rápido até uma página solta; não há golpe, empurrão nem roubo.
- **Só um lado apareceu?** Vira um trabalho em conjunto contra o relógio: 3 páginas por pessoa, até 9.
- **Sair é imediato:** um botão, ou andar para fora por 12 s.
- **Pagamento:** 110 Credits e 2 de Reputação para quem levou ao menos uma página; 130 para o lado vencedor. Zero páginas, zero pagamento. No máximo uma vez a cada 5 minutos por perfil.
- Sem Robux, sem perda, sem ranking e sem contagem de "abates".
- O ciclo não depende do relógio da gravidade. Com a gravidade em UP, as páginas soltas flutuam sob a rede.

## 7. A história
**Both Halves** (Q) junta os dois recibos: um único pacote, pesado inteiro, para uma porta azul. A linha do endereço foi cortada.

**The Same Manifest** (S) começa com algo para fazer, e não com texto: conseguir uma página do manifesto, **numa operação ou sozinho no pátio**. Depois, cada casa diz o que quer com a mesma página:

| Quem | O que quer | Por que não é vilão |
|---|---|---|
| **Aldwyn**, Skyward Union | selar por um ano | teme o pânico de quatrocentas famílias, e assina o selo junto |
| **Renske**, Undertow Syndicate | ler em voz alta, na ponte | nove equipes trabalharam naquela noite e nunca foram pagas |

O jogador decide, com a Odile. **As duas respostas pagam igual e fecham a mesma página**; mudam só o que ela diz. A resposta fica no perfil. A causa da inversão **não** é revelada: o manifesto mostra um pacote e um passageiro que entraram pelo meio, sem linha para onde saíram.

O caderno ganhou a aba **THE DIVIDE**, com três páginas. O capítulo de cada cidade se completa sem elas.

## 8. O que o servidor garante
- O cliente só pede; o servidor confere lugar, lado, vez, mãos livres e tempo.
- **Um pagamento por ocorrência**, por perfil: o recibo guarda o identificador, e nada que começou antes do último pagamento do mesmo tipo é pago. Isso vale mesmo depois de o recibo ser esquecido.
- O estado temporário vive só na memória do servidor. Sair, morrer ou ser desconectado encerra a parte de cada um e devolve o equipamento.
- Perfis antigos não mudam de formato: o que é novo cabe nos campos que já existiam.
