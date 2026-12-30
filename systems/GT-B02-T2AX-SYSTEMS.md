# GT-B02 T2.A-X — o que existe no jogo agora

Descreve o que está no código, e não o que foi planejado. A intenção está em [GT-B02-EXPERIENCE-EVOLUTION](GT-B02-EXPERIENCE-EVOLUTION.md). O que foi testado, e com que resultado, está no [relatório de QA](../development/qa/GT-B02-T2AX-QA.md). O mapa novo tem [documento próprio](../world/GT-B02-UPTOWN-REBUILT.md).

## 1. Gancho em toda a cidade
- Vale nos 31 bairros, e não só em Clockgate. As beiradas são achadas sozinhas em cada telhado, terraço, ponte, cais, muro e sacada que tenha chão atrás. Ninguém precisa marcar pontos.
- Alcance de 38 studs, puxão de até 60 studs/s. A carga frágil chega inteira; a pesada puxa mais devagar.
- O servidor confere alcance, caminho livre para o corpo, chão atrás da beirada e lado do jogador. A marca na tela usa a mesma regra.
- As coberturas inclinadas não seguram o gancho; os patamares delas, sim.
- Desligar: `GravityConfig.Hook.Enabled = false`.

## 2. Relógio e minimapa (Gravity Instrument 2.0)
- O relógio diz três coisas: para onde a gravidade puxa agora, qual vem depois e quanto falta. Uma barra mostra a fase inteira. Nos últimos 10 segundos ele muda de cor e diz o que fazer; nos últimos 5, em vermelho. "SHELTERED" aparece quando há teto.
- A conta vem do relógio do servidor. Sem sincronização, ele avisa em vez de inventar.
- O minimapa é uma planta da cidade desenhada a partir do próprio mapa: ruas, praças, telhados, água e jardins. O verde-azulado marca os caminhos cobertos, seguros nas duas fases. Há uma régua de andares, o próximo ponto e a rota.
- Clicado, vira a planta grande, com o nome dos bairros e as linhas entre eles.

## 3. The Courier's Trial
- Quem chega pela primeira vez trabalha três vezes antes de escolher um lado: entrega na mão, argola e gancho, e a subida do Grand Ascent com a troca de gravidade. São dez passos curtos.
- Depois de cada trabalho vem uma pergunta com duas respostas boas. **Só as respostas contam.** Tempo, quedas e caminho não contam nada.
- No fim o jogo recomenda um lado, mostra os dois com o mesmo destaque e pede uma confirmação. Pode-se contrariar a recomendação. Empate ou prova pulada: sem recomendação.
- Quem sai no meio volta para o mesmo passo. Quem já tem lado não faz a prova.
- Regras em `TrialRules`; o servidor decide em `Trial`. A escolha antiga é recusada antes da hora.

## 4. The Last Counterweight
- Só para quem escolhe Downtown: a câmara do selo, o portão no chão, a queda pelo poço de contrapesos, da luz quente para a azul, e a cidade de baixo.
- Quem decide a hora de entrar é o jogador. Dá para pular a qualquer momento. Com movimento reduzido, vira um corte simples.
- É só imagem, no computador de quem joga: o avatar já está em segurança em Dropgate. Sair no meio não muda nada.

## 5. Gravity Convergence
- **Onde:** Salvage Yard, no Lift Exchange, terreno neutro. **Como:** na mesa do pátio, por vontade própria. Nada chama quem está longe.
- Um contrapeso gigante se solta e balança sobre a rede. Seis postos domam a força dele:

| Posto | Onde | Fica fácil com | Tempo |
|---|---|---|---|
| Regulador, 2 | no chão aberto, à vista da máquina do pátio | gravidade para baixo | 2 s |
| Turbina, 2 | em plataformas perto da rede | gravidade para cima, ou gancho | 2 s |
| Registro, 2 | nas laterais, sob o teto | qualquer uma | 3,2 s; em dupla, 1,2 s |

- Cada posto conta uma vez por pessoa a cada troca de gravidade. Isso obriga a circular e a usar as duas fases.
- **Equilíbrio:** cada lado precisa de 7 pontos por pessoa, então times de tamanhos diferentes têm o mesmo trabalho. Um lado não bloqueia o outro: o mesmo posto serve aos dois.
- **Sozinho ou só um lado:** vira cooperação contra o relógio, com 6 pontos por pessoa.
- 25 s de inscrição, até 120 s de rodada. Equipamento igual para todos. Sem combate.
- Quem não faz nada em 50 s é liberado, para não atrapalhar o time. Sair é uma tecla.
- Pagamento igual ao das operações que já existiam, com o mesmo intervalo entre prêmios. A bandeira do lado vencedor fica 5 minutos no Lift Exchange.
- Desligar: `FieldConfig.Convergence.Enabled = false`. A operação antiga, "The Same Manifest", continua igual e na mesma mesa.

## 6. Cidade viva
- Moradores andam pelas ruas de Uptown e do Divide: 8, 16 ou 24 por vez, conforme a qualidade gráfica. Cada distrito tem a sua gente.
- Dez segundos antes da virada eles olham para cima e correm para um teto ou uma argola. Com a gravidade para cima, uns seguem andando no abrigo e outros ficam pendurados. Depois voltam ao que faziam.
- Não têm colisão e não mexem em carga, pagamento ou física. São desenhados no computador de cada um, então dois jogadores não veem as mesmas pessoas.
- **Downtown ainda não tem moradores andando.**

## 7. Carga frágil
- As regras de dano continuam as mesmas: condição 100, perda em pancada acima de 28 studs/s, uma perda por pancada.
- Novo contrato **STATION_GLASS**: vidro da estação de Clockgate até o alto do Roofline. Há o caminho coberto, longo e seguro, e o de cima, com gancho e gravidade.
- A caixa balança nas costas, e um tranco forte aparece no corpo e na placa da carga.

## 8. Troca de lado, só protótipo
- `FactionTransfer` calcula o que a troca guardaria e recusaria. **Está desligado** e só liga dentro do Studio, por um atributo de teste.
- Não tem preço, produto, loja nem botão.
