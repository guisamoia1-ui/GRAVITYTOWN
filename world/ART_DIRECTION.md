# Direção artística e narrativa audiovisual

Objetivo: jogo original que pareça um lugar vivido, reconhecível como o universo das fitas UPtown, não um parque genérico de simulator.

## UPtown First: escala de metrópole
Veja [masterplan](UPTOWN_MASTERPLAN.md) e [REF-U01 — visão panorâmica original](../references/boards/REF-U01-uptown-metropolis.png). A cidade é um conjunto conectado de bairros de verdade, não ilhas ou props separados. Formar ruas jogáveis e hierarquia de 3 planos (detalhe tátil próximo, circulação de rua, camadas e skyline distante). Entregar arte reconhecível em cada distrito; testar densidade, escala, colisão, câmera, memória e legibilidade antes de ampliar. Fotogramas das fitas continuam canon primário. Downtown virá depois da cidade superior validada.

## UPtown
Forma: blocos de tijolos, madeira, telhados, relógios, toldos com listras, cobre/latão, tubulações, maquinaria, elevadores, redes de proteção, passarelas. Paleta verde desaturado, creme, tijolo ferrugem, cobre e luz solar dourada. NPCs com expressão, roupas de trabalho, ferramentas coerentes. Atmosfera aconchegante com perigo previsível. Sinos e sinais de fase sincronizados.

## Downtown
Cidade inferior estratificada, oficinas de sucata e reaproveitamento, estruturas reforçadas, trilhos, passarelas e guinchos, aço escuro e placas gastas, luz âmbar/vermelho contida e zonas frias. Visualiza improvisação sem tornar a cena ilegível; pessoas criaram soluções para uma vida difícil. Contraste de materiais, iluminação, sons e comportamento, mesma linguagem Roblox estilizada. Original, nada de copiar personagens, arte ou cenários de outros animes/jogos.

## Legibilidade e asset pipeline
- Jogador/caixa/âncora/corrimão/ponto de entrega se leem a distância. Paleta de segurança e sinais não dependem só de cor. Repetir símbolos úteis, não texto decorativo.
- Não adicionar números gigantes, neon aleatório, excesso de VFX, UI redundante ou estética pay-to-win. Raridade visível em detalhe/material, não tamanho obrigatório.
- Câmera estável, efeitos de gravidade opcionais/reduzíveis, silhuetas e animações expressivas Roblox. Física de itens marcados, cenários fixos; usar animação e efeitos para NPCs sem simular toda a cidade.
- Assinatura visual de cada facção em uniformes, ferramentas, caixas, estações, emblemas originais. Evitar excesso de detalhe em mobile.
- Para cada asset: ID, versão, autor/proveniência/licença, dimensões/escala, pivô, colisão, materiais, tags, LOD/otimização, screenshots e uso. Asset list por tarefa. Não subir vídeo/arquivos pesados confidenciais ao repo público.
- Greybox antes de arte final. Três estágios: blockout aprovado → modelagem/material/pivô/colisão → iluminação/VFX/teste. Prints de comparação, testes em diferentes dispositivos, revisões por gate.

## Áudio e marketing
Sino de 10/5s, sinal da inversão, impacto de ancoragem, estado da caixa, retorno da gravidade, ambience de mercados/oficinas. Áudio original/licenciado, não depender de ouvir para jogar. Vídeos VHS do protagonista podem lançar capítulos; episódio mostra ação real presente no jogo ou é claramente ficção. Thumbnail com uma ação legível (caixa escapando + subir), paisagem própria e identidade MISTERS. Não prometer features não implementadas. Cenas seguem bible e time do fenômeno; nenhum arco novo altera baseline sem decisão.

## Baseline visual v1: referência de produção
[Biblioteca visual](../references/README.md), [catálogo](../references/REFERENCE_CATALOG.md) e [briefs](../references/PRODUCTION_BRIEFS.md) definem o alvo de RPG realistic-stylized: ambientes e materiais cinematográficos, aparência física plausível, avatares Roblox blocados. As fitas continuam base da identidade: verde e cobre, relógios, mercados, redes, cordas, comércio. REF-001/002 diferenciam arquitetura das facções; REF-003 mostra escala vertical; REF-004/005/009 detalhe mecânico de props e progressão; REF-006 máquinas; REF-007 personagens; REF-008 infraestrutura de gameplay. Não imitar estilo de IP existente. Preservar sinalização, leitura do caminho e desempenho; adaptar dimensões e geometria ao Studio. Antes de produção, ler visualmente painel específico e usar quality gate; cenas conceituais não são assets já implementados.


## Canon visual das fitas — v1.1
[Catálogo primário VHS](../references/VHS_UPTOWN_CANON.md): 12 fotogramas selecionados de nossas quatro fitas. UPtown é uma civilização adaptada à gravidade; anéis, correntes, redes, mesas, relógios e transporte devem comunicar sua função. Use frames como referência principal para elementos já mostrados, as pranchas para completar vistas/detalhes e Downtown, e GDD para mecânica. Estilo tactile realistic-stylized: material plausível, verde profundo/cobre/creme, tijolo, madeira, tecido, luz dourada; personagens Roblox expressivos. Não exigir equivalência a render cinematográfico em tempo real. Sem VHS overlay, tremor ou blur obrigatório no gameplay. Arte modular, colisão simples, simulação seletiva, placas server-synced, comparação in-game com refs. Reaproveitar fonte de modelagem própria se disponível e aprovada, não extrair 3D de MP4 ou redistribuir terceiros. GT-002.B aplica nos props e hero strip, GT-U01/GT006 formam rua/landmark, GT-U02 a U05 expandem bairros superiores; GT007–009 mecânicas adicionais. GT003 fica após GT-U06.