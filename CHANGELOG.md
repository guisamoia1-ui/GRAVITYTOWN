# Changelog

## v0.31.0-master03-s061 — 2027-01-01 (GT-M03-S06.1 Capital Viva, candidata local; gate da Ilha 1 à espera do criador)
Reforma definitiva da Ilha 1, pelo contrato espacial do criador. Nenhum preço, prêmio ou perfil salvo mudou.

**Added**
- Alturas novas: o oeste sobe em degraus até o palácio, 246 studs acima da praça do Coração.
- Quatro SkyLines altas, quatro torres de embarque e um refúgio no céu, ao norte.
- Dois arcos e duas torres de poço embaixo da ilha, andados nos dois sentidos da gravidade.
- **Arraia Orbital**: só se enfrenta com a cidade para cima, no teto do refúgio. Guarda as feridas de uma virada para outra.
- **Carga à deriva** nos Bonded Stores: três caixas que fugiram do cais.
- Oito casas novas, cores por bairro, ofícios, torre do globo, guindaste e portal do Instituto.
- Três quedas-d'água para fora da ilha; folhas, galhos e capim; vento.
- Fast Mode com botão próprio, sem sombras projetadas.
- Suíte `ALOFT`, com 36 itens.

**Changed**
- Rocha em blocos inclinados, no lugar das pontas repetidas.
- HARBOR_ROAD pertence ao bairro do Observatório.

**Fixed**
- Escada das torres de embarque, que deixava um quarto de stud para passar.
- Rocha atravessando avenidas, terra sobre pisos de loja, móveis atravessando paredes.

**Tests:** [relatório](development/qa/GT-M03-S061-QA.md), com a mesma falha conhecida: entregas curtas pagam demais.

## v0.30.0-master03-s06 — 2027-01-01 (GT-M03-S06, candidata local; gate da Ilha 1 à espera do criador)
Revisão final da Ilha 1. Nenhum sistema, valor ou rota mudou.

**Added**
- Bosques misturados, canteiros e 16 recantos com luz nas encostas que eram só grama.
- Trepadeiras, lilases, flores e lanternas na galeria inferior.
- Anéis de luz no golpe contra o guardião.

**Changed**
- Na luta, a câmera fica um pouco ao lado, para o corpo não cobrir o guardião.

**Fixed**
- Buraco no canto da grande escada do Instituto: quem caía ficava preso embaixo do pátio.
- Placa dentro do ringue do guardião.
- Cabo da SkyLine cruzando a tela logo depois de soltar.

**Tests:** [relatório](development/qa/GT-M03-S06-QA.md), com a mesma falha conhecida: entregas curtas pagam demais.

## v0.29.0-master03-s05 — 2027-01-01 (GT-M03-S05, candidata local; aguardando os criadores)
O Instituto se explica sozinho, nas duas línguas. Nenhum valor de força, crédito ou recomendação mudou.

**Added**
- **Gravity Index da prancha UI-01**, com as abas PROVAS e EXPLORAÇÃO; abre no atril, no menu e na tecla J.
- **Português e inglês**, com troca na hora pelo menu, inclusive nas placas da cidade.
- Cartão de descoberta com gravura do lugar.

**Changed**
- O agente da primeira lição vem andando, ajoelha e encaixa o módulo no cinto.
- A página do guardião mostra o que falta e oferece CONTINUAR ou PREPARAR; nunca tranca.

**Fixed**
- Grama no piso do mirante do Long Pier; rocha em três arcos do Instituto.
- Textos que ficavam na língua antiga depois da troca.

**Tests:** [relatório](development/qa/GT-M03-S05-QA.md), com a mesma falha conhecida: entregas curtas pagam demais.

## v0.28.0-master03-s04 — 2027-01-01 (GT-M03-S04, candidata local; aguardando os criadores)
Razões para ir mais longe, e placas que dizem para onde. Nada de crédito ou força novos; gravidade e relógio não mudaram.

**Added**
- **Seis pedras de órbita**: a pé, por gancho, por salto com dash e com a gravidade virada. Dão uma linha no índice; as seis, um título em texto.
- **O teto da galeria inferior**: quando a cidade vira, quem está lá embaixo fica de pé nele.
- Uma placa em cada uma das 21 praças; mastro em Riggers' Rest; ilhota a oeste de Kite Green; mirante e portão fechado no fim do Long Pier.
- Caminhos calçados até as estações de SkyLine da praça central e do Instituto.

**Changed**
- O Exploration Index tem 35 linhas; eram 29.
- Uma casa da praça central mudou de lugar para abrir o caminho.

**Fixed**
- A estação da praça central só se alcançava por dentro de uma loja.
- O gancho não chegava ao telhado da estação de trem.

**Tests:** [relatório](development/qa/GT-M03-S04-QA.md), com a mesma falha conhecida: entregas curtas pagam demais.

## v0.27.0-master03-s03 — 2027-01-01 (GT-M03-S03, candidata local; aguardando os criadores)
A luta que se lê. Vida, dano, recompensas, gravidade e relógio não mudaram.

**Added**
- **Training Guardian novo**, feito no Blender segundo a prancha BOSS-01: fecha numa bola, abre em quatro conchas.
- Pista do salto no chão, com a largura verdadeira do golpe, para o guardião e os Driftlings.
- Círculo e setas do pulso de campo; círculo da ajuda em volta do amigo caído.
- Placa no portão, faixa SAFE ENTRY e duas torres de descanso que o gancho alcança.

**Changed**
- A mira trava 0,25 a 0,28 s antes do salto (`CR-0.2`, hipótese à espera de vocês).

**Fixed**
- A linha do salto era mais estreita que o golpe.
- O círculo do pulso não aparecia e repetia um erro a cada quadro.

**Tests:** [relatório](development/qa/GT-M03-S03-QA.md), com a mesma falha conhecida: entregas curtas pagam demais.

## v0.26.0-master03-s02 — 2027-01-01 (GT-M03-S02, candidata local; aguardando os criadores)
A primeira rota de SkyLines. Gravidade, relógio, dash, preços e recompensas não mudaram.

**Added**
- **SkyLines, rota piloto:** High Square, Star Grove e Gravity Institute, com ramal para Bonded Stores. Entra-se pela plataforma ou prendendo uma argola com o gancho; o direcional acelera, freia e escolhe o lado no desvio; o pulo solta.
- Cinco modelos feitos no Blender: torre, pilar do desvio, poste, carrinho e argola.
- Placas do desvio, ícones no minimapa, pose e som provisório da tirolesa, movimento reduzido.
- Suíte `LINES`, com 21 verificações e dois jogadores.

**Fixed**
- Pular de uma linha, dar dash e lançar o gancho: a espera caiu de 0,6 para 0,3 s.
- Empurrar na diagonal não freia mais; depois de uma argola, o direcional decide o lado.
- No celular, as placas do desvio ficam longe da missão e dos botões.

**Tests:** [relatório](development/qa/GT-M03-S02-QA.md), com a mesma falha conhecida: entregas curtas pagam demais.

## v0.25.0-master03-s01 — 2027-01-01 (GT-M03-S01, candidata local; aguardando os criadores)
A primeira inversão. Força da gravidade, relógio de 60 s, dash, preços e recompensas não mudaram.

**Added**
- **Lição da primeira subida:** uma inversão pessoal sem ajuda, com um mortal para a frente; o agente entrega o estabilizador; a segunda subida é de pé. Dá para pular, parar e repetir.
- **Estabilizador de Orientação (S0)**, grátis, no cinto. Liga e desliga no menu, com os pés no chão ou num anel. Fica salvo.
- **Torre do sino** em Archive Hill, que balança e toca a 10 e a 3 segundos da virada. A virada tem uma onda na câmera e no som, só para quem está exposto.
- Um agente da gravidade na praça, com jaleco marfim, óculos redondos de aro escuro e o emblema.
- Oito sons originais candidatos, em `assets/audio/candidates`. **O jogo ainda não os usa.**

**Changed**
- Poses de subida, direção, dash, gancho e pouso, pela prancha FEEL-01. Só imagem: a velocidade é a mesma.
- Com o estabilizador desligado, dirige-se 15 % menos no ar, e o bônus do Orbit Mk1 espera.
- Os bipes dos segundos 5 a 1 saíram: ficam os dois toques do sino e o relógio na tela.

**Fixed**
- Câmera atrás de colunas: ela passa pela coluna; se não há espaço, o avatar aparece em contorno.
- A placa do treino cobria o nome do bairro; os passantes atravessavam o disco da lição.

**Tests:** [relatório](development/qa/GT-M03-S01-QA.md), com a mesma falha conhecida: entregas curtas pagam demais.

## v0.24.0-master03-s00 — 2026-12-31 (GT-M03-S00, candidata local; aguardando os criadores)
Diagnóstico da GT-RESET-03 e acabamento visual da Ilha 1. Física, relógio, contas, preços, textos e colisões não mudaram.

**Added**
- **[MASTER-PROGRESSION](development/MASTER-PROGRESSION.md)**, o registro que diz qual é a próxima etapa do plano mestre.
- **Mar de nuvens sob o Gravity Institute**, no lugar de rocha e grama.
- Estandartes, glicínias, bancas, mesas e flores na arcada da chegada.

**Changed**
- Luz ambiente mais clara e quente; pedra mais polida; céu de azul mais leve.
- Piso das praças grandes em anéis de pedra e bronze.

**Fixed**
- Lâmpadas, vitrais e setas da ilha inteira pareciam apagados: o motor não deixa brilhar uma peça com textura.
- `check-walks` parava com erro desde a GT-RESET-01.

**Tests:** [relatório](development/qa/GT-M03-S00-QA.md), com a mesma falha conhecida: entregas curtas pagam demais. O engasgo de 2 s da entrada aparece também num lugar vazio: é do Studio.

## v0.23.0-living-island — 2026-12-31 (GT-RESET-03, candidata local; aguardando os criadores)
A primeira ilha ganhou motivos para sair do caminho. Física, relógio, contas, preços e pesos do Gravity Index não mudaram.

**Added**
- **Instituto adaptável:** a câmara fica vazia, e monta só o treino que a pessoa prepara. **Hook Trial**, prova nova.
- **Agentes do Instituto**, com uniforme, e roupa por ofício para os moradores.
- **Galeria inferior**, sob a praça alta, com um mapa antigo para achar.
- **Corrida dos telhados**, na Roofline: cinco marcas em até 90 segundos.
- **Pulso Orbital**, evento público para 1 a 4 pessoas, com gravidade própria que troca a cada 8 segundos.
- **Exploration Index**, aba do painel que já existia: 29 registros e cinco títulos em texto. Não dá força nem créditos.

**Changed**
- **A ilha se lê como três massas**, com vazio entre elas e ligações largas. O Coração está mais alto e maior.
- Luz com mais contraste e sombra azulada; bronze, laje e pedra novos.
- Formas de longe mais leves: 20 a 26 % menos triângulos na qualidade alta, com a mesma silhueta.

**Fixed**
- Com a gravidade para cima dentro de um campo próprio, esquerda e direita estavam trocadas. Vinha da GT-RESET-01.
- Painel das provas cortado no telefone em pé.

**Tests:** [relatório](development/qa/GT-RESET-03-QA.md), com a mesma falha conhecida: entregas curtas pagam demais. As builds anteriores não mudaram.

## v0.22.0-visual-fidelity — 2026-12-31 (GT-RESET-02, candidata local; aguardando os criadores)
A primeira ilha ganhou outro corpo, feito a partir das dez pranchas. Nenhuma regra, preço ou conta mudou.

**Added**
- **126 modelos originais no Blender**, com 80 formas para longe: 24 casas, marcos, penhascos, quedas, árvores e peças de rua. Nada de fora e nenhum upload.
- **Coração Orbital** com núcleo, três anéis inclinados e feixe, no centro da ilha.
- **Céu próprio**, pintado nas seis direções, com mar de nuvens embaixo e as seis próximas ilhas ao longe.
- Porto celeste com navios, dois decks e o portal.

**Changed**
- **A ilha virou um anel em volta do Coração**, aberto ao norte: 17 bairros, 21 praças e 29 ruas. [Planta](world/GT-RESET02-GRAVITY-TOWN-RING.md)
- **O Gravity Institute é uma câmara aberta só**, com vazio, cinco anéis, pista de parede, deck invertido, galerias e globo. As duas provas usam a câmara inteira, com tempos de medalha novos.
- Chegada em outro ponto da praça, com a fonte, o Coração e o Instituto à vista. A primeira aula leva até a Grand Ascent.
- Luz, pedra, bronze, telhado e folhas novos.
- A arte e o céu entram em fatias. O pior engasgo da entrada caiu de 2,07 para 0,79 s.
- De longe, cada bairro é uma peça só, com a mesma silhueta. O pico de chamadas de desenho caiu 20 %; os triângulos subiram 47 %.

**Fixed**
- No Instituto, a câmera atravessava o piso quando se olhava para cima.
- Outros quatro defeitos, no [relatório](development/qa/GT-RESET-02-QA.md).

**Tests:** [relatório](development/qa/GT-RESET-02-QA.md), com a mesma falha conhecida: entregas curtas pagam demais. As builds anteriores não mudaram.

## v0.21.0-gravity-first — 2026-12-31 (GT-RESET-01, candidata local; aguardando os criadores)
GRAVITYTOWN passa a ser um RPG de aventura gravitacional. A cidade virou **uma ilha só**, e o jogo começa aprendendo a voar, não entregando caixas. O relógio da gravidade, as contas salvas, os contratos e os preços não mudaram.

**Added**
- **Gravity Town reconstruída inteira:** 17 bairros, 21 praças e 27 ruas numa ilha em meia-lua, com montanha, rios, lago e o núcleo luminoso na baía. [Cobertura, zona por zona](world/GT-RESET01-GRAVITY-TOWN-COVERAGE.md)
- **Gravity Institute:** átrio com três galerias, torre de voo, cubo de seis faces e terraço do guardião.
- **Primeira Ascensão:** ser erguido, aprender o dash, conquistar o gancho, voar uma rota, vencer uma criatura, resgatar alguém e conhecer as provas.
- **Dash**, **Flight Trial**, **Trial of Vectors** com gravidade para os lados, e **Orbit Stabilizer** para quem domina a primeira.
- **Criaturas** que avisam antes de atacar, golpe e desvio; **resgate** carregando a pessoa nas costas.
- **Gravity Index** com três eixos reais, **Gravity Party** de 2 a 4 e o **Training Guardian**, com prontidão individual e da equipe. [Sistemas](systems/GT-RESET01-ADVENTURE-SYSTEMS.md)
- Espiral de seis ilhas no horizonte, só paisagem.
- **Pombas e gaivotas.** As pombas levantam voo 7 segundos antes de cada virada.
- Sino aos 3 segundos, onda e distorção na virada, e os sons de tudo o que é novo.

**Changed**
- O gancho agora se conquista. Quem já jogava continua com ele.
- O começo antigo, com o primeiro turno de entregas e a escolha de lado, não aparece nesta ilha.
- O arquivo do jogo caiu de 124 para 61 MB, e a memória usada, cerca de 31 %.

**Not in this build**
- Downtown e The Divide. O código e os planos foram guardados, e a T2.A-X.1 continua jogável.

**Fixed**
- Os defeitos achados nesta etapa estão no [relatório](development/qa/GT-RESET-01-QA.md).

**Tests:** [relatório](development/qa/GT-RESET-01-QA.md), com um FAIL conhecido: entregas curtas pagam demais. As builds anteriores não mudaram.

## v0.20.0-sensory-polish — 2026-12-30 (GT-B02 / T2.A-X.1, candidata local; aguardando os criadores)
A mesma Uptown, agora com o que fazer nas praças, materiais com relevo, um cinto de ancoragem de verdade e som. Mapa, contratos, preços, licenças, salvamento e o relógio da gravidade não mudaram.

**Added**
- **Treze tipos de ambiente** em 30 praças dos cinco distritos: cafés, oficinas, mercados, correios, viveiros, jardins, terraços de leitura, mirantes, cais e outros.
- **Gravity Lock Harness:** todo courier usa um cinto com mosquetão e cabo. A mão leva o mosquetão até a argola, e o clique só toca quando o servidor confirma. Os outros jogadores veem e ouvem.
- **Som:** 30 sons, com passos conforme o piso, ambiente e relógio da virada, mais conversas de moradores com legenda e duas músicas. Painel de volumes no menu.
- **Moradores com ofício:** servem, martelam, contam caixas, leem, cuidam das plantas e conversam.
- Céu pintado, água que se move, árvores e canteiros novos, pedra e tijolo com relevo.
- Fila dos sons gravados, com os textos de geração, em `assets/audio/MANIFEST.json`. Tudo **PENDING**: nada foi gerado, comprado ou enviado.

**Changed**
- Letras e painéis maiores em telas grandes.
- Montar um bairro não trava mais a tela: o trabalho é dividido em fatias.
- Ao entrar, a primeira praça aparece antes: a rocha debaixo da ilha e o relevo das paredes vêm depois dela.
- O recibo mostra primeiro o que mudou o pagamento.
- Poeira na corrida, faísca no pouso forte e um tremor leve, que se desliga no menu.

**Fixed**
- Quem morresse preso numa argola continuava preso para o servidor.
- Quem entrava depois não via a carga, o cinto nem o equipamento que os outros já usavam. O defeito vinha da build M.
- A seta do guia cortava a quina de uma casa.
- O painel de som ficava ilegível na tela de um celular.
- Ao lado de uma galeria, a câmera podia parar dentro de um pilar.
- O teto das galerias era um plano liso; agora é um forro de tábuas.
- Os demais estão no [relatório](development/qa/GT-B02-T2AX1-QA.md).

**Tests:** [relatório](development/qa/GT-B02-T2AX1-QA.md). As builds anteriores não mudaram.

## v0.19.0-night-of-convergence — 2026-12-30 (GT-B02 / T2.A-X, candidata local; aguardando os criadores)
Uma Uptown quase nova, com mais que o dobro de chão para explorar, e um começo de jogo que se joga. Preços, licenças, reputação, salvamento e o relógio da gravidade não mudaram.

**Added**
- **Uptown reconstruída:** 15 bairros redesenhados nos cinco distritos, ilhas de rocha contínua, viadutos de pedra, a rampa Grand Ascent e a Grand White Stair. [Mapa antes e depois](world/GT-B02-UPTOWN-REBUILT.md).
- **Moradores que andam pela cidade** e correm para um teto ou uma argola quando a gravidade vai virar.
- **The Courier's Trial:** três provas antes de escolher um lado, com recomendação, comparação e confirmação gratuita.
- **The Last Counterweight:** a queda até Downtown, para quem escolhe o lado de baixo.
- **Gravity Convergence:** no Salvage Yard, os dois lados correm para domar um contrapeso solto, com seis postos. Sozinho ou só com um lado, vira cooperação.
- Contrato **STATION_GLASS**: carga frágil com rota coberta ou pelos telhados. As encomendas de vidro têm caixa própria, com o vidro à vista.
- Protótipo de troca de facção, **desligado**, sem preço nem loja.

**Changed**
- **O gancho vale nos 31 bairros**, e não só em Clockgate.
- **Relógio da gravidade:** diz a gravidade de agora, a próxima e quanto falta, com aviso nos últimos 10 segundos.
- **Minimapa:** uma planta colorida da cidade, com os caminhos cobertos, os andares e a rota.
- A caixa balança nas costas, e um tranco forte aparece no corpo e na placa da carga.
- As redes douradas saíram de Uptown. Downtown ainda tem as dela.
- Os prazos de dois contratos expressos cresceram com as ruas: `SKY_LETTER` tem 95 s, e `TRUE_HOUR` tem 250 s.

**Fixed**
- Os defeitos achados nesta etapa estão no [relatório](development/qa/GT-B02-T2AX-QA.md).

**Tests:** [relatório](development/qa/GT-B02-T2AX-QA.md). As builds anteriores não mudaram.

## v0.18.0-freedom-of-movement — 2026-12-29 (GT-B01 / build T1.5, candidata local; aguardando os criadores)
Uma cidade para correr e escalar. Contém a T1 inteira. Contratos, preços, licenças, facções, salvamento e o relógio da gravidade não mudaram.

**Added**
- **Gravity Hook**, no piloto de Clockgate: olhe para um telhado e use `G`, `R2` ou o botão Hook. Com a gravidade para baixo, ele leva até a beirada e põe em pé; para cima, segura o corpo. Funciona com carga, e o servidor confere tudo.
- **Lamplighters' Walk**, a rota pelos telhados: escada de incêndio, passarelas, jardim, passagem atrás do relógio e o mirante **North Dial**, com atalho até Upper Street e Roof 7.
- Lançador de latão no braço, cabo, marca discreta de onde o gancho pega e sons próprios.
- Avisos de descoberta, e uma vista da cidade na primeira parada no mirante.

**Changed**
- **Corrida:** passos desenhados pela distância percorrida, sem patinar; corpo, braços e ombros acompanham arrancada, freada e curva; pose de salto e joelhos que cedem no pouso.
- O minimapa mostra os telhados e o andar em que eles ficam.

**Fixed**
- GT-B01-F6: com a pose nova, pular a mureta perdia velocidade.
- GT-B01-F7: correr contra uma parede fazia o avatar tremer.
- GT-B01-F11: as setas de latão até Launch apareciam pela metade e pretas, desde a T1.
- GT-B01-F12: num celular deitado e muito largo, a imagem de entrada não cobria as laterais, desde a T1.

**Tests:** [relatório](development/qa/GT-B01-T15-QA.md). As builds anteriores não mudaram.

## v0.17.0-experience-t1 — 2026-12-29 (GT-B01 / build T1, candidata local; aguardando os criadores)
A primeira etapa da fase 5: menos coisa nova para fazer, e mais prazer em fazer. Contratos, preços, licenças, facções e o relógio da gravidade não mudaram.

**Added**
- **Grand Dispatch Terminal**, na entrada de Uptown: saguão de ferro e vidro, torre com relógio romano, locomotiva e vagões, esteira com caixas, máquina de triagem, escada para a galeria, passarela e gente trabalhando.
- **Movimento "Gravity Flow":** corrida de 21 studs/s que passa a 27 em linha reta, sem tecla nova; inclinação do corpo, passos, vento e pouso.
- **Pulo de mureta** nos trilhos de latão marcados, conferido pelo servidor.
- **Entrega:** a caixa passa de mão em mão, trava com som, e a chegada tem carimbo e recibo.
- **Minimapa** com as ruas de verdade, o norte para cima, o próximo ponto e o andar; clicado, abre um mapa grande.
- **Assist Mode**, no menu: traz de volta o marcador com distância e deixa as dicas na tela.
- Vagões e placa de direções em Dropgate, como contraste.

**Changed**
- Tela: uma missão por vez, relógio da gravidade no centro, dinheiro e reputação só quando mudam.
- O primeiro turno ensina pela ação, uma dica por vez.
- Os balcões do Dispatch e da Mara mudaram de lugar na rua, com os mesmos IDs (D-T1-01).
- A arte ocupa cerca de um terço a menos (D-T1-05).

**Fixed**
- GT-W-G3: no topo do elevador, a seta apontava para o lado errado.
- GT-B01-F5: na plataforma de lançamento, pouco antes da virada, o guia mandava voltar para o saguão em vez de esperar a subida.
- A cidade sem desenho não aparece mais na entrada: a tela de escolha espera a chegada ficar pronta.
- `check-wards` voltou a compilar.

**Tests:** [relatório](development/qa/GT-B01-T1-QA.md). As builds anteriores não mudaram.


## v0.16.0-world-alpha — 2026-12-29 (GT-W01 a GT-W03 / builds Q, R e S, candidata local; aguardando os criadores)
As duas cidades se encontram. Uptown e Downtown não mudaram de conteúdo, preço ou física.

**Added**
- **Q, The Divide:** Bridge Market, Inspection Bridge e Lift Exchange, entre Tramshed e Dropgate. Seis contratos neutros com teto por fase, os mediadores e a missão Both Halves.
- **R, trabalho em dupla:** resgate da encomenda de outra pessoa, com convite e aceite; carga grande para dois mensageiros, com caminho equivalente para quem está só.
- **R, elevador de carga** entre o Lift Exchange e o Bridge Market. Quem está dentro é segurado no lugar; o piso não empurra ninguém.
- **R, Salvage Yard:** uma máquina que toma de volta o que vê carregado, sem machucar ninguém, e duas ferramentas emprestadas, Cargo Shield e Tether.
- **S, Gravity Operations:** rodada voluntária entre os dois lados, com inscrição, equipamento igual para todos, saída imediata e versão em conjunto quando só um lado aparece.
- **S, The Same Manifest:** missão que começa numa página conseguida no pátio, sozinho ou numa operação, e termina numa decisão entre o que os dois lados querem.
- Aba THE DIVIDE no caderno. Suíte `WORLD`, com seis cenas para dois jogadores de lados opostos.

**Changed**
- A porta de The Divide, em Dropgate, abriu. Um caminho desce de Tramshed.
- Cair ou morrer com uma encomenda deixa a caixa na rua por 150 s, para buscar. O contrato continua terminando, como antes, e devolvê-la paga 80%.

**Tests:** [relatório](development/qa/GT-W-QA.md). As builds anteriores não mudaram.


## v0.15.0-downtown-alpha — 2026-12-29 (GT-D01 a GT-D04 / builds M a P, candidata local; aguardando os criadores)
Downtown inteira, jogável do primeiro acesso ao último degrau. Uptown não mudou de conteúdo, preço ou física.

**Added**
- **Escolha de lado** no primeiro acesso: Uptown ou Downtown, uma vez. Perfis antigos continuam em Uptown, sem pergunta e sem perda (formato do perfil: versão 3).
- **M, Scrapmarket:** Dropgate, Tin Bazaar e Rivet Yard, com o primeiro turno de Downtown.
- **N, Rust District:** Furnace Row, Copper Sump e Ropeworks.
- **O, Black Rail:** Switchyard, Iron Span e Freight Vaults, com a carga pesada e a expressa de Downtown.
- **P, The Hollows:** Lantern Ward, Deep Foundry e Echo Archive, com o fim da história: uma carta que o jogador decide guardar, devolver ou dar ao sino.
- 48 contratos, 12 missões, 8 páginas, 5 licenças e 6 equipamentos com silhueta própria.
- Suíte `SIDES` (escolha de lado com dois jogadores) e uma verificação de plantas para os bairros de Downtown.

**Changed**
- O servidor confere o lado do jogador em contratos, compras e missões.
- A silhueta de longe de um bairro só é enviada a quem é daquele lado. O limite de entrada continua em 25 MB.
- `LINKS` atravessa os portões de Downtown, com dois jogadores ao mesmo tempo.

**Tests:** [relatório](development/qa/GT-D-QA.md). As builds anteriores não mudaram.


## v0.14.0-uptown-gate-candidate — 2026-12-28 (GT-U07 / build L, candidata ao U-GATE; aguardando os criadores)
Etapa de estabilidade. Nenhum bairro, contrato, equipamento, preço ou licença mudou.

**Fixed**
- Numa rede lenta ou que perde pacotes, o que o jogador fazia ficava na fila atrás da arte dos bairros: até 16 s na build K, na rede ruim simulada. Agora o servidor só manda a próxima peça quando as anteriores chegaram (GT-U07-N1).
- Quem chegava correndo a um balcão e apertava o botão podia ser recusado, porque o servidor vê o personagem um pouco depois. Agora o pedido espera até 0,6 s por ele (GT-U07-N2).
- Um modelo que chegava tarde demais ficava parado e segurava a arte seguinte por até 90 s (GT-U07-N3).
- O quadro de contratos podia abrir e fechar na hora, se o botão fosse apertado no instante do pagamento (GT-U07-N4).
- Um toque mais curto que um quadro podia sumir enquanto a cidade era montada. Agora o jogo ouve a própria tecla e o toque vale (GT-U07-E2).
- A montagem de uma malha grande prendia um quadro inteiro com o jogador já andando. Agora ela é feita em porções curtas (GT-U07-E1).
- Uma licença reconhecida ao entrar só era gravada na próxima mudança da conta. Agora é gravada na hora.
- Com a gravidade para cima, o guia podia fazer esperar em lugar aberto, na ponte da Windlass Gallery e no Roof 7. A pessoa caía e perdia a carga. Agora se espera sempre sob cobertura (GT-U07-R1).

**Changed**
- Pagamentos, compras, licenças e missões são gravados cerca de 1 s depois. Antes, podiam esperar uns 6 s.
- A arte dos bairros só é entregue a quem está perto deles, pela posição que o servidor conhece, com cota por conta e ritmo máximo por jogador e por servidor.
- Montar e colocar a cidade dividem a mesma fatia de cada quadro. A fatia acompanha a velocidade do aparelho.

**Added**
- Suítes `ENTRY` (os primeiros 30 s de até três jogadores), `EARLY` (pedidos feitos correndo) e `LINKS` (os 22 portões com os quatro tipos de carga), a rede ruim simulada em oito suítes, e o modo de ciclo real da `ROUTES`.
- Testes que provam, com dados fictícios, que um bairro de outro distrito, uma segunda escada de licenças e um perfil da próxima versão cabem sem código novo.
- [Playtest único do U-GATE](development/GT-U07-GATE-PLAYTEST.md).
- Planejamento de Downtown, só documentos: [topologia](world/DOWNTOWN_TOPOLOGY.md), [progressão e história](systems/GT-D-PROGRESSION-PLAN.md), [preflight da fase 3](systems/GT-U07-PHASE-3-PREFLIGHT.md), e um verificador das plantas (`tools/check-downtown-plan.ps1`).

**Tests:** [relatório](development/qa/GT-U07-QA.md). As builds anteriores não mudaram.


## v0.13.0-uptown-progression — 2026-12-27 (GT-U06 / build K, candidato local; aguardando revisão dos criadores)
**Added**
- Cinco licenças, de Rookie Courier a Capital Courier. Elas abrem trabalho, nunca ruas, e nenhuma depende de compra.
- Seis equipamentos originais, vestidos no corpo e comprados com Credits em seis balcões: Mk II, Linekeeper Harness, Mk III, Fragile Cargo Cradle, Freight Harness e Windrunner Core.
- Carga frágil, pesada e expressa, decididas no servidor.
- The Courier's Ledger: painel com as licenças e as oito páginas da história, um título gratuito e a missão The Last Page.
- Painel EQUIPMENT com o modelo de verdade, efeito, contrapartida e o caminho até quem vende.
- Suítes `GTU06`, `JOURNEY` e `ROUTES`.

**Fixed**
- Três placas de bairros diferentes dividiam o mesmo texto desde a build F: a torre do relógio dizia WHITE SQUARE, e a padaria do quarteirão fundador, IGNACE. A montagem agora recusa textos repetidos, inexistentes ou sem valor.

**Changed**
- O guia espera a gravidade uma vez só no caminho entre bairros e nunca aponta através das casas para quem está na rua na hora da virada.
- A arte dos bairros é enviada quando alguém se aproxima, e não mais a todos na entrada.
- O perfil passou à versão 2. Contas da build J entram sem perder nada e sem pagar de novo.
- O Mk II, antes sempre ligado depois da compra, agora é vestido no pulso.

**Tests:** [relatório](development/qa/GT-U06-QA.md). As builds anteriores não mudaram.


## v0.12.0-sky-capital — 2026-12-27 (GT-U05, candidato local; aguardando revisão dos criadores)
**Added**
- Sky Capital: White Stairs, Archive Hill e Observatory Quay, com quatorze contratos.
- Três missões: Three Seals, The Old Hours e The Whole City, o circuito que cruza os cinco distritos.
- Capital Lift, White Lift, Page Lift e Meridian Lift, cada um com uma escada coberta ao lado.
- Teste que visita os 16 bairros a pé pelo mapa e confere entrada, volta, checkpoint e trabalho.

**Fixed**
- As janelas acima de cada loja eram desenhadas duas vezes, em posições diferentes, desde a build F (GT-U05-V1).
- Quatro contratos não tinham fala de quem recebe. O teste unitário que os acusou já existia.

**Changed**
- Jardineiras com menos plantas, mais cheias: até 11% menos triângulos nas ruas do quarteirão fundador, com as fachadas iguais.
- Os portões da capital, em Apothecary Walk e em Riggers' Rest, abriram.

**Tests:** [relatório](development/qa/GT-U05-QA.md). As builds anteriores não mudaram.

## v0.11.0-cloud-harbor — 2026-12-27 (GT-U04, candidato local; aguardando revisão dos criadores)
**Added**
- Cloud Harbor: Long Pier, Riggers' Rest e Bonded Stores, com dez contratos.
- Três missões: The Late Meridian, A Short Line e Unclaimed.
- Harbor Line e Grain Hoist: cada um é uma coluna da gravidade com uma escada coberta ao lado. Crow's Lift sobe até o topo dos mastros.
- Peças novas para qualquer bairro: dirigível atracado, guindaste, balança e aros de vela.

**Fixed**
- Entregadores atravessam uns aos outros: dois jogadores no mesmo balcão não se empurram mais (GT-004U-Q1).
- Quando uma parede prende a câmera atrás do avatar, ele some aos poucos em vez de cobrir a tela (GT-U03-Q1).
- Ao descer uma escada, a câmera ficava embaixo dela. Pisos e escadas dos bairros agora a seguram (GT-U04-C1).
- Pip e a estação da Roofline têm texto para as entregas que chegam do porto.
- Sella, da Roofline, saiu de trás da banca: o guia levava o jogador contra ela.

**Changed**
- O portão do porto, na Roofline, abriu, e Millrace ganhou uma segunda ligação.
- A câmera testa só os volumes perto do avatar: no máximo 89 dos 1.185 da cidade. O custo por quadro caiu de 241 para 16 µs no PC de teste.

**Tests:** [relatório](development/qa/GT-U04-QA.md). As builds anteriores não mudaram.

## v0.10.0-hanging-gardens — 2026-12-26 (GT-U03, candidato local; aguardando revisão dos criadores)
**Added**
- Hanging Gardens: Glasshouse Terraces, Apothecary Walk e Waterstair, com oito contratos.
- Três missões: The Sleeping Orchid, An Inch Missing e Three Simples.
- Vine Lift e Herb Lift: cada um é uma coluna da gravidade com uma escada coberta ao lado.
- Peças novas para qualquer bairro: estufas, bacias, comportas, alambiques e canteiros.

**Changed**
- Os portões dos jardins, na Roofline e em Kite Green, abriram.

**Fixed**
- A câmera não fica mais atrás da parede dos fundos nas salas com balcão.
- O guia não para mais no portão entre dois bairros.

**Tests:** [relatório](development/qa/GT-U03-QA.md). As builds anteriores não mudaram.

## v0.9.0-old-uptown — 2026-12-26 (GT-U02.C, candidato local; aguardando revisão dos criadores)
**Added**
- Tramshed e Millrace: os quatro bairros de Old Uptown estão abertos, com sete contratos novos.
- Sistema de missões por dados: conversa, condição, passos, pagamento único e progresso salvo.
- Três missões: The Late Eleven, A Parcel Without an Address e The Quiet Wheel.
- Atalhos da gravidade: o elevador dos bondes e The Sluice.

**Changed**
- O perfil salvo guarda o passo de cada missão. Um perfil antigo continua válido.
- A borda leste do poço e a ponta do mercado do quarteirão fundador ganharam portas para os bairros novos.

**Tests:** [relatório](development/qa/GT-U02C-QA.md). As builds anteriores não mudaram.

## v0.8.0-upper-district — 2026-12-26 (GT-U02.B, candidato local; aguardando revisão dos criadores)
**Added**
- Tanner's Steps, Chimney Row e Kite Green: ruas, casas, balcões, moradores, checkpoints e nove contratos, só com plantas e conteúdo.
- Segunda rota até o Upper District, por Tanner's Steps e Chimney Row. O percurso agora forma um circuito.
- Três atalhos da gravidade: Hoistway, The Flue e Updraft.
- `UptownViewCost`: mede o custo de desenho a partir de todas as ruas, com um atributo no console.
- Teste que percorre cada entrega de porta a porta seguindo o guia, nas duas fases.

**Changed**
- De outro bairro, a mais de 100 studs, a cidade é desenhada sem ferragens, plantas e miudezas; no próprio bairro, o limite é 140. Placas de texto somem quando não dá mais para ler.
- O guia leva até a soleira de cada coluna e mede a rua na planta, não na escada.

**Known issues**
- Quatro vistas do quarteirão fundador ainda passam do limite de triângulos, no máximo 8,5% (GT-U02A-C1).
- Uma falha intermitente no teste do convidado, sem causa provada (GT-U02B-Q1).

**Tests:** [relatório](development/qa/GT-U02B-QA.md). As builds A a E não mudaram.

## v0.7.0-roofline — 2026-12-26 (GT-U02.A, candidato local; aguardando revisão dos criadores)
**Added**
- Roofline, o primeiro bairro fora do quarteirão fundador: torre com escada coberta, coluna de gravidade, doca, ponte habitada, Ridge Street, travessa, pátio, passadiço e estação.
- Três contratos com a licença Certified Courier: Rope for the Loft, Number Three e Empty Spools.
- Cidade em dados: um bairro é uma planta em JSON e um módulo de conteúdo. Mapa, limites, checkpoints, guia, contratos, falas e testes saem deles, sem mexer nos sistemas.
- Guia por ruas: a etiqueta leva pelo caminho coberto ou pelo atalho da fase, e diz quando esperar.
- `MAP OF UPTOWN` no menu: os 16 bairros, quais estão abertos e "me leve até lá".
- Verificador de plantas (`tools/check-wards.ps1`): buracos, frestas entre redes, corredores bloqueados e objetos na rua, em menos de um segundo por bairro.
- Suíte `WARD`, que serve para qualquer bairro, e 19 testes unitários.

**Changed**
- Cada bairro é montado quando alguém chega perto e sai de cena quando se afasta; de longe fica a silhueta.
- A atendente e o quadro mostram o trabalho que pede licença, com o motivo quando ainda não dá para aceitar.

**Known issues**
- Três vistas passam do orçamento de desenho por até 1,7% (GT-U02A-C1).
- Celular físico, Data Store real e jogador novo de verdade: não testados.

**Tests:** [relatório](development/qa/GT-U02A-QA.md). As builds A, B, C e D não mudaram.

## v0.6.0-courier-file — 2026-12-26 (GT-005, candidato; aguardando revisão dos criadores)
**Added**
- Progresso salvo: Credits, Reputação, Mk II, licenças, entregas e o ponto do primeiro turno voltam com o jogador. O jogo só diz que salvou depois da confirmação.
- Primeira licença, Certified Courier: 7 de Reputação com Local, Upper e Return entregues. É a que vai abrir Roofline; hoje a atendente diz que a rua ainda está em obras.
- Estados honestos na tela: carregando, tentando de novo, visita sem gravação, perfil aberto em outro servidor.
- `CityMap`: 16 bairros com ID estável. Só dados; nenhuma construção nova.
- [Topologia de Uptown](world/UPTOWN_TOPOLOGY.md) com mapa em escala, e [plano da primeira travessia](development/GT-U02A-CROSSING-PLAN.md) com blockout medido, fora da build.
- Suítes `GT005` e `TAPS` (toques curtos) e 41 testes unitários.

**Changed**
- Avisos entram em fila: recibo, licença e fim de turno aparecem um de cada vez.
- `tools/build-town.ps1` gera a build D e recusa também o nome da build C.

**Fixed**
- GT-004U-V1: o quadro de contratos não cobre mais o botão de segurar.
- GT-004U-V2: a etiqueta do destino não cobre mais `BACK TO SAFETY`.
- GT-001-Q1: as verificações `G02` e `G04` da suíte `GT001` pararam de oscilar, com causa conhecida. A física não mudou.
- GT-001-B1: um toque curto em `HOLD ON` ou `BACK TO SAFETY` não se perde mais em condição normal. O cliente segura o toque até o servidor confirmar que o viu. As regras de movimento não mudaram.
- A cena de chegada não toma mais a câmera de quem já andou (defeito da build C).
- As suítes não confundem mais o acerto de relógio de quem entra tarde com fim de prazo.
- As falas não cobrem mais o botão de pular no tablet em pé.

**Known issues**
- O Data Store real do Roblox não foi testado: no Studio, o progresso fica em memória e some ao parar o Play.
- Celular físico, gamepad e jogador novo de verdade: não testados.
- Na experiência publicada, a cidade completa continua bloqueada até o dono ligar a permissão (GT-004U-P1).

**Tests:** [relatório](development/qa/GT-005-QA.md). As quatro builds anteriores não mudaram, e a publicação privada continua com a C.

## v0.5.0-first-shift — 2026-12-26 (GT-004-U, candidato; aguardando revisão dos criadores)
**Added**
- Primeiro turno guiado em sete passos, da chegada no bonde ao retorno de Roof 7. Pode ser pulado e retomado, e cada jogador tem o seu.
- Falas curtas da atendente, de Mara, de Pip, de Nico e do guardião da torre; quem recebe uma entrega reage.
- Cenas curtas de câmera na chegada, no relógio e em Roof 7. O primeiro passo do jogador devolve o controle.
- Bonde e terminal na entrada leste, relógio de rua visível do spawn, painéis com os contratos reais, sinaleiros com bandeira e martelo, estação de visitantes e jornal que sobe em UP e volta em DOWN.
- Três níveis gráficos e um modo automático que mede o tempo de cada quadro.
- Versão simples da cidade para quando o aparelho não consegue criar as malhas.
- Checkpoint e passagem coberta no balcão do guardião.
- Suíte `GT004U` e 24 testes unitários.

**Changed**
- Horizonte refeito: bairros em alturas diferentes, torres de elevador, capital branca e neblina no vale.
- Materiais parecidos unidos em uma malha só; miudezas de vitrine e barraca aparecem de perto; aletas das placas sem cantos arredondados, que custavam 144 desenhos.
- Lampiões, vidros, caixotes e redes redesenhados.
- HUD reorganizado em telas pequenas, em pé e deitadas: relógio, cartão e avisos não se cobrem mais.
- `tools/build-town.ps1` gera a build C e recusa também o nome da build B.

**Fixed**
- GT-U01-V1: os vidros da galeria e da caixa ao lado dela não duplicam mais a imagem.
- GT-U01-V2: há um mostrador visível do ponto de chegada.
- GT-U01-V4: os caixotes do laboratório têm tábuas, cintas e cantoneiras de latão.
- Quem voltava à praça durante UP ficava ilhado sob o toldo da torre.
- Quem entra em um servidor em andamento via uma contagem errada por até 1,6 s. Agora vê a hora do servidor desde o início.

**Known issues**
- Celular físico, controle físico, a experiência publicada fora do Studio e jogador novo de verdade: não testados.
- A build C está em um place privado, só para o teste no celular ([registro](development/qa/GT-ROBLOX-PUBLISH-AUDIT.md#publicação-privada-autorizada)).
- A cidade completa em uma experiência publicada depende de uma permissão que só o dono pode ativar ([detalhe](development/GT-004U-RUNBOOK.md#teste-no-celular)).
- O jogo não tem som.

**Tests:** [relatório](development/qa/GT-004U-QA.md). As três builds anteriores não mudaram.

## v0.4.0-clockgate-square — 2026-12-26 (GT-U01, candidato; aguardando revisão dos criadores)
**Added**
- Quarteirão fundador de Old UPtown: praça com a torre do relógio, mercado, galeria de vidro, Tinker Row, terraço norte, jardim coberto e pátio de carga.
- Ponte coberta de Roof 7 ao mirante da torre.
- Caminho todo coberto entre os balcões do térreo, seguro em UP e em DOWN.
- Dois contratos locais: Clock Parts e Fresh Fruit, 120 Credits e 1 Rep cada.
- Quatro âncoras na praça, uma rede sobre ela e um checkpoint na torre.
- Quinze moradores e um corgi, sem diálogo; torre cujo ponteiro mostra o tempo até a virada; sino que balança nos 10 segundos finais.
- Suíte `GTU01` (26 verificações) e 16 testes unitários.

**Changed**
- `gt002.project.json` virou `town.project.json`, e `tools/build-gt002.ps1` virou `tools/build-town.ps1`, que não escreve sobre builds congeladas.
- A cidade é montada a partir do jogador para fora.
- O quadro de contratos se ajusta à altura da tela.
- Dois testes antigos ajustados ao novo quadro e à terceira placa ([detalhe](development/qa/GT-U01-QA.md)).

**Known issues**
- Celular físico, gamepad e experiência publicada não testados. A cena tem cerca do dobro da geometria do GT-002.B.
- O Mk II sai em 51 s no melhor caso.

**Tests:** [relatório](development/qa/GT-U01-QA.md). `build/GravityLab.rbxlx` e `build/GravityTown-GT002.rbxlx` não mudaram.

## v0.3.0-old-uptown — 2026-12-26 (GT-002.B, aguardando revisão dos criadores)
**Added**
- Três contratos jogáveis: Local, Upper e Return, com carga visível, trava, Credits e Reputação de sessão.
- Gravity Controller Mk II: 300 Credits, 15% mais força de manobra no ar, dial no pulso.
- HUD de objetivo, quadro de contratos, marcador de destino e botões para toque.
- Primeiro trecho de Old UPtown: rua com Dispatch, Mara e seis lojas, piso, lampiões, toldos, portão do relógio, deck do Roof 7 e skyline.
- Suíte multicliente do loop (52 verificações) e 13 testes unitários novos.
- Runbook com playtest de 6 minutos, vídeo real e clipe com dois jogadores.

**Changed**
- `src/gt002/art/layout.json` virou `districts/old-uptown.json`: um arquivo por distrito.
- A câmera não entra mais nas construções.

**Fixed**
- GT-001-B2: a entrada não fica mais presa por até 8 s depois de um engasgo do servidor.

**Known issues**
- Celular físico, gamepad e experiência publicada não testados.
- O progresso acaba quando o jogador sai.
- Quem sobe logo na virada espera cerca de 45 s em Roof 7.

**Tests:** [relatório](development/qa/GT-002B-QA.md). `build/GravityLab.rbxlx` não mudou.

## v0.2.5-uptown-first — 2026-12-26 (direção de mundo e conceito)
- Criadores definem UPtown primeiro; GT003/Downtown adiado até GT-U06. Masterplan de cinco distritos grandes conectados, roadmap, gate U, prompt GT002.B, status/backlog/decisões e referências atualizados.
- REF-U01: conceito panorâmico original gerado para direção de escala/arquitetura/atmosfera (não screenshot, GLB ou gameplay).
- Zero mudanças em código/build/assets originais, testes, aprovação de mobile ou publicação. Zenith expansão futura; ordem e parâmetros documentados.

## v0.2.4-gt002-art-preparation — 2026-12-26 (GT-002, preparação; sem entregas ainda)
**Added**
- `build/GravityTown-GT002.rbxlx`: o Gravity Lab com Dispatch, quiosque da Mara e Roof 7, feitos com os 12 modelos originais obrigatórios.
- Pipeline reproduzível sem upload: `tools/build-art.ps1` e `tools/build-gt002.ps1`.
- Duas placas físicas que leem o mesmo relógio do HUD.
- Caixa Roof 7, caixote com etiqueta, trava OPEN/LOCKED, arnês e dial Mk II, prontos mas ainda sem jogo.
- 9 testes unitários de arte e suíte multicliente com entrada tardia.

**Changed**
- Luz de fim de tarde, só no place do GT-002.

**Fixed** (durante a preparação)
- A arte enviada pelo servidor fazia o recém-chegado perder a primeira ancoragem. Agora cada cliente monta as próprias peças.

**Known issues**
- GT-001-B2: a entrada pode levar até 8 s depois de um engasgo do servidor.
- Materiais com menos relevo que as fitas; as peças surgem de 3 a 5 s depois de entrar.
- Celular físico, gamepad e internet real não testados.

**Tests:** [relatório](development/qa/GT-002-PREFLIGHT-QA.md). A build e o código do GT-001 não mudaram.

## v0.2.3-gt002-handoff — 2026-12-25 (design e assets consolidados)
- Baseline de execução reúne GT001, canon VHS e biblioteca de 136 GLBs (PR #2/#3/#5), sem modificar fontes/arte original, build ou main.
- Handoff com layout, regras de interação/loop, batch de arte, paths e IDs, importação e A01–A09; atualizado prompt GT002, status/backlog/decisões/QA. Gate anterior preservado, nenhum teste Roblox executado nesta revisão.

## v0.2.2-vhs-canon — 2026-12-25 (documentação e referências)
- Quatro fitas UPtown analisadas e 12 stills autênticos catalogados em references/vhs-stills/ e VHS_UPTOWN_CANON.md; matriz de aplicação à mecânica/arte futura.
- GT-002 agora referencia Roof 7, clip LOCKED, sinalização diegética, cabo/âncora e source-asset audit, sem ampliar o gate de contratos/upgrade. GT-003/006 usam frames para mercado e landmarks; resgate/lifts ficam em GT-007/008/009.
- Atualizados catálogo/manifest, direção de arte, status, prompts e instruções de produção. Nenhuma alteração de scripts, place, testes executados, relógio ou gate GT-001.

## v0.2.1-gt001-review — 2026-12-25 (direção/QA documental, não muda build)
- Analisado vídeo real v01: núcleo visual de GT-001 aprovado; retorno natural DOWN confirmado por quadros intermediários. Nenhum teste de Studio reexecutado nesta revisão; QA e código permanecem no PR #2.
- Riscos de leitura de câmera/rede e ritmo de espera registrados; gate técnico não fechado (celular físico, evidência dois clientes/recuperação e revisão/integração).
- GT-002 detalhado: três rotas, carga visível, transações de sessão idempotentes, um upgrade real de manobra, contratos que não incentivam espera ociosa e referências visuais específicas. Preparação autorizada; execução depende do gate.
- Atualizados status, backlog, log audiovisual e decisões experimentais. Sem alterações de física, código, place, vídeo original ou monetização.

## v0.2.0-gravity-lab — 2026-12-25 (GT-001, não integrado à main)
**Added**
- Gravity Lab: arena graybox com áreas inferior, térrea e superior, cinco âncoras, três zonas estáveis, checkpoints e três caixotes de teste.
- Ciclo de gravidade DOWN/UP de 60 s + 60 s controlado pelo servidor, com HUD, contagem e avisos em 10 s e 5 s.
- Movimento previsto no cliente e decidido pelo servidor: subida e queda com limite, manobra no ar, prender-se, soltar-se e recuperação automática.
- Controles para teclado e toque. Gamepad mapeado, sem teste.
- Gerador do place sem dependências externas, 33 testes unitários e suíte multi-cliente automática.
- Runbook, relatório de QA e decisões D-019 a D-025.
- Primeiro vídeo de progresso em `progress-videos/`, com entrada no [log](development/PROGRESS_VIDEO_LOG.md).

**Fixed** (durante os testes; detalhes no relatório de QA)
- Caixotes soldados ao chão, botão de recuperação sem resposta, âncora mostrada e desfeita logo após entrar, fase piscando na virada e tranco ao pular preso.

**Known issues**
- Toque curto pode se perder se o servidor ou o cliente travar naquele instante (P2).
- Não testado em celular físico, com gamepad ou pela internet.

**Tests:** [relatório de QA](development/qa/GT-001-QA.md).

## v0.1.2-progress-archive — 2026-12-25
- Criador relatou teste positivo de gravidade e ancoragem no GT-001; registro do resultado informado, sem alegar verificação integral.
- Criado diretório `progress-videos/` e instruções de arquivo/log para capturas reais, revisão e marketing futuro antes/depois.
- Prompt GT-001-VIDEO-EVIDENCE criado; não altera o protótipo, não começa GT-002. Aguardando primeiro MP4 e build/QA restantes.

## v0.1.1-visual-reference — 2026-12-25
- Biblioteca `references/` com 9 pranchas originais PNG e 36 quadrantes (ambientes, mundo vertical, kit de mobilidade, cargas/mochilas, transporte, facções, infraestrutura, utilidade/combate).
- Catálogo com imagens reais, manifesto por ID/quadrante, briefs de produção e quality gate; estética realistic-stylized RPG compatível Roblox, preservando linguagem das fitas.
- Instruções CLAUDE/AGENTS/ART_DIRECTION/README atualizadas para abrir PNG e indicar ref específica em prompts de criação; preservar escopo graybox.
- Prompts GT-002, GT-003 e GT-006 preparados com caminhos de imagem e gates de dependência; template de asset novo.
- GT-001 está sendo finalizado segundo criador; nenhuma build/resultado foi verificada nesta atualização. Sem alterações em scripts, critérios GT-001, monetização ou física implementada.

## v0.1.0-design — 2026-12-25
- Inicialização do repositório GRAVITYTOWN.
- Consolidação da proposta aceita: universo original com UPtown/Downtown, facções, entregas, progressão, equipamentos, exploração, multiplayer, território, reputação e monetização.
- Documentação de sistema, direção artística, arquitetura de referência (não implementada), roteiro de desenvolvimento, testes e prompt GT-001.
- Status inicial: documentação pronta; nenhuma build Roblox, teste físico ou implementação de gameplay validada.
- Parâmetros de tuning, nomes e números identificados como experimentais/provisórios.

Próximas entradas devem separar Added, Changed, Fixed, Known Issues, Tests e limitações, com referências GT-ID e commit/PR.
