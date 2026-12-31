# GT-ATLAS-01 — PROMPT DE IMPLEMENTAÇÃO — GRAVITY TOWN — BERÇO

**COPIAR/ENVIAR ESTE PROMPT AO CLAUDE SOMENTE NO MOMENTO DE AUTORIZAR ESTA ILHA.**  
Referências originais MISTERS Studio, agrupadas na mesma pasta. Este é um roteiro de produção, não autorização para iniciar todas as ilhas. Data: 31/12/2026.

## 0. Missão e escopo

Claude, você será o responsável técnico por transformar o pacote de referências desta região em um mapa de aventura real e jogável no Roblox, com acabamento profissional. Eu NÃO quero um mapa de caixas e plataformas genéricas, nem uma mera interpretação que lembra vagamente as cores das pranchas. Quero que a geometria, silhueta, espaços abertos, volumes, escala aparente, composição, materiais, luz, rotas e lei local sejam reconhecíveis quando eu jogar. Este é um mapa integrado, não uma apresentação de screenshots: precisei de planta, várias vistas, módulos e detalhes porque você deve construir o lugar inteiro, inclusive reverso e partes que não aparecem na vista principal.

**Limite deste despacho:** Primeira ilha. Somente após revisar o resultado GT-RESET-01 do Claude e ter autorização do criador. Não destruir, substituir ou reconstruir de forma cega o candidato existente.

Antes de escrever código, abra AGENTS.md e as direções vigentes no repositório, incluindo D-RESET-01, D-PLAY-04/05/06/08/09/10 e D-FAST-02 quando disponíveis. Confirme a branch correta do trabalho e o commit/candidato atual que o criador aprovou para esta etapa. A branch `feature/gt-visual-production-atlas` é exclusivamente uma biblioteca de design; leia-a sem misturar o código-base antigo ao trabalho atual, sem trocar silenciosamente o checkout ativo e sem merge para main. Faça uma alteração isolada na branch de implementação autorizada; se a base ou o despacho estiverem ambiguamente definidos, pare e solicite a decisão. Preserve funcionalidades, dados, movimento e arte já aprovados. Não publique, não mude permissões, configurações de conta, monetização, custos, assets externos, nem reescreva lore ou ordem de ilhas. Não comece outra região.

## 1. Leia TODAS as referências antes da modelagem

Arquivos desta pasta:
- [01-MASTER.jpg](01-MASTER.jpg): Planta, seção, volume e composição da ilha inteira. É a referência principal da geometria proposta; preservar as proporções e a silhueta.
- [02-VIEWS.jpg](02-VIEWS.jpg): Quatro pontos de vista da MESMA ilha: chegada, direção oposta, flanco e face inferior/alternativa. Reconciliar no mesmo espaço 3D.
- [03-KIT.jpg](03-KIT.jpg): Famílias de módulos reutilizáveis: anatomia dos objetos, materiais, variação, juntas e espessura — são referências para modelar, não meshes já entregues.
- [04-LANDMARKS.jpg](04-LANDMARKS.jpg): Aproximações, marcos, caminhos ocultos e saída; construir os espaços conectados antes de pormenorizar.
- [05-LIFE-LAW.jpg](05-LIFE-LAW.jpg): Lei/campo, leitura de direção, vida local e atividade; os símbolos e mecânicas derivam da regra escrita, não de erros de legenda.

Referências de prioridade máxima para o Instituto, além da prancha geral:
- [GT-DPLAY10-GRAVITY-INSTITUTE.jpg](GRAVITY-INSTITUTE/boards/GT-DPLAY10-GRAVITY-INSTITUTE.jpg)
- [GT-RESET02-GI-CONNECTION.jpg](GRAVITY-INSTITUTE/boards/GT-RESET02-GI-CONNECTION.jpg)
- [GT-RESET02-GI-KIT.jpg](GRAVITY-INSTITUTE/boards/GT-RESET02-GI-KIT.jpg)
- [GT-RESET02-GI-MASTER.jpg](GRAVITY-INSTITUTE/boards/GT-RESET02-GI-MASTER.jpg)
- [GT-RESET02-GI-VIEWS.jpg](GRAVITY-INSTITUTE/boards/GT-RESET02-GI-VIEWS.jpg)
- [Especificação técnica do Instituto](GRAVITY-INSTITUTE/README.md). A especificação de câmara aberta tem precedência sobre a interpretação gráfica da galeria geral.

Leia ainda [dossiê local](README.md), [atlas do mundo](../00-WORLD-ATLAS/README.md), [planta técnica de relação entre regiões](../00-WORLD-ATLAS/02-TOPOLOGY-DIAGRAM.png), [contrato de produção](../PRODUCTION_CONTRACT.md), [materiais e módulos](../MATERIAL-AND-MODULE-LOCK.md) e [DIREÇÃO DE ILUMINAÇÃO PROFISSIONAL](../PROFESSIONAL-LIGHTING.md). Abra as imagens em tamanho completo; não apenas miniaturas nem nomes de arquivos. As placas geradas podem conter texto, seta, vista ou escala inconsistentes; trate detalhes de design aprovados e lei escrita como fonte de verdade, e use conceito de arte para a aparência. Se houver incompatibilidade visual entre prancha e planta, preserve uma única modelagem coerente, justifique a solução e confirme divergências relevantes com o criador antes de alterá-las. Nenhum número impresso define studs reais, recompensa, duração ou física. Não copie IP externo ou assets de outros jogos.

## 2. Identidade visual não negociável
O jogador chega a uma capital aberta, grandiosa e acolhedora. Três massas de terra crescentes enormes, afastadas por um vazio central real, orbitam em alturas diferentes o Heart suspenso. As massas são largas como bairros e não como pequenas plataformas. A arquitetura tem pedra marfim com juntas e bevels, pórticos altos, telhas teal e bronze discreto; jardins floridos nas bordas, água caindo para o céu, arcadas profundas, tecido e bandeiras orbitais. Preserve a silhueta do atlas, perspectiva com céu visível e distância até as outras ilhas. Use camadas de horizonte para revelar a espiral sem desbloqueá-la.

Componha a vista no nível do avatar, com hierarquia clara: primeiro plano destinado à navegação e interação, meio com construções, marcos e rotas reais, fundo com silhouette e profundidade atmosférica. Não fazer mapa fechado/pequeno porque é mais simples. Dê escala à massa natural, às arcadas e marcos, com avatar real como referência. Preservar os espaços vazios e horizontes da planta. Trate modelos decorativos distantes como LOD/skyline original, claramente separados da geometria jogável; não prometa acesso inexistente.

## 3. Planta e seis áreas A–F
Antes de pormenores, faça um estudo de extents e elevação em unidades de avatar H definidas pela altura efetivamente medida no projeto. Em um documento técnico, marque pivô da ilha, horizontal/vertical e referência dos campos, bounds de cada distrito, alturas e larguras, pontos de conexão, sightlines, superfície walkable, entradas e saídas, âncoras e checkpoints, zonas neutras/recuperação e pelo menos dois caminhos de descoberta com suporte de movimento comprovado. Dimensione pela capacidade de salto, dash, gancho, câmera e colisões testadas, não por escala artística impressa. Teste possíveis gaps e preserve espaço de passar com outros players. Construa todo o território autorizado; o graybox é apenas etapa interna e não entrega final. A geometria desses seis destinos e suas ligações devem existir em um único sistema de coordenadas (mesmo que o mapa use streaming).

### A — praça inicial
Praça ampla nivelada e segura; fonte orbital real em relevo/volume, piso de pedra com inlay, portas de entrada da cidade, barracas pequenas nas bordas. A câmera de chegada deve mostrar o Heart, o Instituto à direita na composição proposta e parte do horizonte, sem bloquear o caminho com UI. A rota A→C é ampla, sem saltos obrigatórios.

### B — Instituto
Construa a câmara EXATAMENTE na direção do pacote GRAVITY-INSTITUTE: enormes paredes laterais articuladas em arcos, ornamentos orbitais, DECKS de lançamento e chegada, plataforma superior e galeria, vazio central, grandes anéis físicos suspensos com passagens livres, âncoras reais, recuperação e céu aberto. Não usar a cúpula/galeria coberta da prancha regional como teto da câmara. Manter o efeito grande da imagem, não miniaturizar os anéis. Abra as cinco imagens específicas; comparar frente, reverso, lateral, planta/corte e conexão exterior. A→C→B tem entrada física sem teleporte falso.

### C — mercado/boulevard
Rua larga com degraus baixos/rampos, arcadas, lojas com profundidade e NPCs em pontos laterais. Brincar com níveis de fachada, água/jardins e vistas, nunca bloquear caminho com enfeites. Conceber ligações C→D e C/B→E antes de decorar.

### D — jardim residencial
Mirantes, escadas sustentadas, pátios e jardins pendurados; recorte de rocha visível, rota secreta de gancho/âncora com retorno. Use flores e ciprestes em grupos; não lotar todas as superfícies. A descoberta precisa levar a um lugar, não só um baú aleatório.

### E — Skyport
Plataforma alta acessível pelo boulevard, arco orbital, área de aterrissagem, sinal de destino e recuperação. Mostrar Verdant Crown no horizonte sem iniciar a próxima ilha e sem prometer veículo/viagem inéditos; saída bloqueada de forma explícita se não aprovada.

### F — Heart
Grande marco central suspenso com núcleo e anéis monumentais, vazio e profundidade em volta. Não preencher o vazio com uma ponte linear, não obrigar o player a entrar no núcleo. Instale mirante e retorno seguros na face interna. Diferencie marco de objeto de gameplay.

**Conectividade de referência (em inglês, retirada do dossiê):** A ↔ C ↔ B; C ↔ D by real crescent crossing; B/C ↔ E via broad elevated boulevard; inner recovery/view near F but Heart itself not mandatory route. Main path A–C–B–E; two discoveries D garden/mirador and inner-crescent overlook.

Não é obrigatório copiar uma seta artística equivocada; as ligações precisam ser físicas, legíveis e seguras. Defina qual área está funcional, qual está fechada explicitamente por pendência e como chegar/voltar. Placas e landmarks devem corresponder a lugares reais. Se precisam existir saídas fechadas até outra região, sinalizar, não abrir o próximo mapa.

## 4. Modelagem, materiais e montagem
Modularizar pilares com capitel, arquivolta, lintel, suporte curvo e junta de arco; variações de fachada, telhado teal, varanda, janela, muro de contenção, piso com inlay, corrimão/planter, fonte/Heart, âncoras, anel em segmentos, galeria, deck e Skyport. Preserve massa de rocha aparente de baixo; as peças precisam ter espessura e traseira. A maior parte da cidade deve existir em malha/estrutura de verdade, não decal. Documentar kit GI separado e montagem.

Elabore um registro de cada família: referência/ID, pivô, variações, footprint, altura e eixos relativos a H, superfícies sólidas, UV/SurfaceAppearance ou material compatível, junturas, colisões/proxies, tags e uso. Não levar a imagem plana para o jogo como fachada; a massa, arco, pedra e terreno devem ser realmente tridimensionais e examináveis de trás. Reusar malhas, atlas de texturas e módulos da própria ilha; variar escala, detalhes e composição sem perder a qualidade. Reaproveitar padrões de UI/navegação e sistemas já existentes, não trocar todas as ilhas por reskins do mesmo kit. Baratear detalhe de fundo com LOD, não diminuir a dimensão da área jogável. Separar geometria, efeitos, colisão e triggers; não usar adornos como piso. Modelos devem ser originais ou ativos autorizados, importação/asset IDs e despesas só por autorização. Guardiões/fauna mostrados são conceito de arte: rig, animação, IA, colisão, ataques, poderes e recompensas precisam de escopo e validação próprios.

## 5. Gravidade, movimentação, multiplayer
Preservar resolver e clock UP/DOWN existentes, seus contratos e sistemas de movimento, dash, gancho e checkpoints. A superfície inferior de um deck superior precisa ser o piso quando UP, e o chão normal quando DOWN. Não falsificar gravidade por teleporte de avatar ou câmera apenas. No Instituto, dividir o volume em área neutra de aproximação, zona de treino pessoal autorizada e plataforma de saída/recuperação; coordenar com o resolver já existente, não com um segundo loop. Compare dois jogadores, um treinando outro no mundo; validar estado de entrada/saída, fase, reposição de âncora, morte/respawn, dash/gancho, toque. Não conceder skill/recompensa sem gatilho aprovado. O trajeto de anéis deve funcionar nos estados propostos; avançados ainda não provados ficam fechados.

Trate a lei como mecânica de região, nunca só uma faixa emissiva. Audite os sistemas existentes de gravidade primeiro; preserve uma autoridade do servidor e um resolver unificado. Acrescente configuração regional extensível em vez de loops concorrentes ou alteração de Workspace.Gravity que afete outros atores indevidamente. Declare estados, direção/normal, prioridade e limites dos campos, comportamento de overlap, histerese ou transição suave conforme necessário, tratamento de entradas/saídas, checkpoints seguros, sincronização e expulsão de estados inválidos. Não invente remote/persistência sem controle; valide no servidor interações, cooldowns/velocidade quando aplicável, evitando spoof/exploit e dano ao player alheio. Câmera, movimento, UI e sinais visuais devem refletir estado real e preservar visão durante troca; acessibilidade e opção de reduzir efeitos/câmera intensa. Não implementar poderes como consequência automática da prancha. Se precisar mudar contrato do sistema, apresente conflito, alternativa e aprovação. Não simular prova com scripts que teleportam avatars para screenshots. Não declarar fase, habilidade ou multiplayer funcionando sem teste.

## 6. Iluminação profissional
Implemente a direção de [PROFESSIONAL-LIGHTING.md](../PROFESSIONAL-LIGHTING.md) no contexto real do candidato e desta região. Inspecione lighting/camera existentes; configure um perfil base coerente, preferindo LightingStyle Realistic com GlobalShadows quando compatível. Equilibre exposição, luz ambiente, sombra, atmosfera, luzes de destaque, SurfaceAppearance/material, Bloom e ColorCorrection com moderação. Se o engine ou dispositivo não suporta algum efeito, entregue fallback que preserve identidade. Não depender de render externo, ray tracing imaginário nem pós edição. Valores finais devem ser calibrados em capturas comparáveis e documentados, não copiados de uma imagem.

**Direção específica:**
Dia de aventura claro levemente dourado: sombras azuladas suaves sob arcos, luz quente na pedra sem torná-la amarela, metal com highlight contido, telhas teal com roughness crível, vegetação viva e queda d'água translúcida. Faça o Heart brilhar com foco central, não estourar a cidade. Ilumine os anéis e suas passagens, os decks de UP e DOWN, fundo/parede de treino e o piso, sem fechar o céu. Na praça, controlar reflexo de bronze e água; na galeria, preencher sombras com luz de rebote simulada e poucos focos. Compare referência de câmara e praça de manhã e gráfico baixo.

Não coloque script global por ilha nem efeitos que afetem outro jogador. Em mesmo Place mantenha base comum e transições locais visuais controladas; em Places separados use perfis locais dessa arquitetura. Valide sair/entrar, respawn, mudança de câmera, multiplayer em duas regiões, gráficos baixo/alto. Sinais de gameplay também precisam funcionar sem Bloom ou partículas.

## 7. Vida, exploração e interação
Manter o núcleo do onboarding e treino já aprovado; NPC guia, cartógrafo e comerciante como interação ou ambiente conforme escopo; criatura aérea original pequena para treino opcional, sem inventar boss gigante ou entrega obrigatória. Mirante/jardim e rota de gancho são descobertas. Mostrar o que foi realmente implementado e o que continua conceito.

A ilha deve transmitir a existência de cultura e atividades mesmo sem combate. Use habitantes, sinalização, pontos de observação, arquitetura e fauna em quantidade proporcional à escala e ao desempenho. Diferencie interação efetivamente implementada (feedback de servidor, UI, lógica de sucesso/retorno) de ambientação ou conceito. Não inventar quests, cutscenes, lore, drops, raridades, stats, pagamento ou progressão para "preencher". Se houver aprovação explícita de desafio, desenhe aproximação com telegraph, área segura, onboarding claro, falha justa e retry; não comprometer rota pública ou avançar outra ilha.

## 8. Ordem de produção e checkpoints
1. Recuperar candidato/branch autorizada e medir estado real. Listar o que já atende, o que falta, diferenças visuais e conflitos com referências. Não reiniciar sem razão. Se fase anterior não passou, informar e corrigir antes de expandir.
2. Ler as cinco pranchas em conjunto; preparar planta/corte técnico real com ligações A–F, medidas relativas ao avatar, normas dos campos e conceito visual dos materiais. Não gerar horas de documentação redundante; use uma ficha executável por ilha.
3. Montar geografia principal, superfícies transitáveis e skyline, conectando A–F com rota/recovery real. Apresentar estrutura completa em vez de só um canto bonito.
4. Construir famílias modulares originais e montar toda a arquitetura, variações, vegetação, props e marcos. Ajustar em perspectiva de player. Não entregar graybox como final.
5. Integrar somente mecânica e atividades autorizadas; manter código original; provar campos, câmera/controle, colisões, mobilidade e segurança.
6. Aplicar o perfil de iluminação e efeitos regionais, fazer acabamento, legibilidade e otimização. Reconcile as quatro vistas no mesmo mapa real, comparando escala/abertura.
7. Rodar gates e corrigir P0/P1. Entregar um candidato e documentação curta de comparação/validação. Não publicar nem iniciar outra ilha sem revisão humana.

## 9. Entrega e critérios de aceite
- **Visual:** screenshots reais de chegada, reverso, flanco, superfície inferior/alternativa e quatro marcos/destinos conforme as cinco pranchas. Overhead/corte do candidato, staging com módulos montados, close de materiais, captura da luz e contraste na rota, gráfico baixo e alto. Reproduzir composição e escala, volume, céu, profundidade e materiais. Sem pós edição externa. Layout e captura devem pertencer ao mesmo mapa.
- **Estrutural:** vídeo curto contínuo da chegada até o ponto final autorizado, rota secreta/recuperação e retorno; sem cortes/teles que escondam lacunas. Identificar conectividade e superfície de cada estado. Compare com planta A–F.
- **Funcional:** testes da lei própria em estado normal/alternativo, atravessar limite, entrada/saída, falha, reset/respawn e isolamento de outro player. Testar PC/toque, câmera, colisões, dash/gancho e regressões do candidato. Diferenciar caso passado, falha, bloqueio e NOT RUN.
- **Performance:** medir frame rate/frame time, memória, draw calls/triângulos, streaming, a quantidade de luzes/partículas e qualidade gráfica, alvo de 60 FPS desktop e 30 FPS mobile de referência como meta, não resultado. Use dispositivos e qualidade documentados, relatório de regressão. Não reduza layout/silhueta apenas para bater números; procure otimização de malhas, VFX e LOD e apresente tradeoff.
- **Relatório:** por referência/área, colunas REF ID • captura correspondente • PASS/PARTIAL/FAIL/NOT RUN • diferença • correção ou blocker. Para funcional/performance, casos reais e método. Informar branch, commit, arquivos tocados, sistema de Lighting e valores efetivamente usados, estado de áreas, pendências, vídeo e evidência. Não fabricar screenshot, playtest, test output, PASS, FPS ou porcentagem de fidelidade.

**Gates específicos desta ilha:** Provar caminhada desde a chegada até a câmara sem carregar outra região; autênticas passagens pelos anéis, vista reversa do deck, teste de dois jogadores no campo de treino, retorno à cidade; frame de silhueta do Heart e três massas de terra. Comparação GI-00 a GI-04; prioridade P0: câmara aberta e conectada, sem teto, sem anéis miniaturizados.

**Resultado desejado:** uma ilha que pareça a produção das pranchas quando o criador jogar, plenamente conectada no escopo autorizado e sem regressões. Não há aceite automático pela existência de arte ou código. Onde engine, assets, tempo, teste ou decisão bloquearem o resultado, declare PARTIAL/NOT RUN e peça revisão, em vez de improvisar outra identidade. A decisão visual final é do criador. Termine aqui; aguarde autorização antes da próxima ilha.
