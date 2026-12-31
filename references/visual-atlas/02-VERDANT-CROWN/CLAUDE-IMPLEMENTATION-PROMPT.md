# GT-ATLAS-02 — PROMPT DE IMPLEMENTAÇÃO — VERDANT CROWN — COROA VIVA

**COPIAR/ENVIAR ESTE PROMPT AO CLAUDE SOMENTE NO MOMENTO DE AUTORIZAR ESTA ILHA.**  
Referências originais MISTERS Studio, agrupadas na mesma pasta. Este é um roteiro de produção, não autorização para iniciar todas as ilhas. Data: 31/12/2026.

## 0. Missão e escopo

Claude, você será o responsável técnico por transformar o pacote de referências desta região em um mapa de aventura real e jogável no Roblox, com acabamento profissional. Eu NÃO quero um mapa de caixas e plataformas genéricas, nem uma mera interpretação que lembra vagamente as cores das pranchas. Quero que a geometria, silhueta, espaços abertos, volumes, escala aparente, composição, materiais, luz, rotas e lei local sejam reconhecíveis quando eu jogar. Este é um mapa integrado, não uma apresentação de screenshots: precisei de planta, várias vistas, módulos e detalhes porque você deve construir o lugar inteiro, inclusive reverso e partes que não aparecem na vista principal.

**Limite deste despacho:** Segunda ilha principal, somente após aceite da primeira e despacho separado. Nenhuma alteração retroativa no mapa de Gravity Town ou aquisição de poderes automática.

Antes de escrever código, abra AGENTS.md e as direções vigentes no repositório, incluindo D-RESET-01, D-PLAY-04/05/06/08/09/10 e D-FAST-02 quando disponíveis. Confirme a branch correta do trabalho e o commit/candidato atual que o criador aprovou para esta etapa. A branch `feature/gt-visual-production-atlas` é exclusivamente uma biblioteca de design; leia-a sem misturar o código-base antigo ao trabalho atual, sem trocar silenciosamente o checkout ativo e sem merge para main. Faça uma alteração isolada na branch de implementação autorizada; se a base ou o despacho estiverem ambiguamente definidos, pare e solicite a decisão. Preserve funcionalidades, dados, movimento e arte já aprovados. Não publique, não mude permissões, configurações de conta, monetização, custos, assets externos, nem reescreva lore ou ordem de ilhas. Não comece outra região.

## 1. Leia TODAS as referências antes da modelagem

Arquivos desta pasta:
- [01-MASTER.jpg](01-MASTER.jpg): Planta, seção, volume e composição da ilha inteira. É a referência principal da geometria proposta; preservar as proporções e a silhueta.
- [02-VIEWS.jpg](02-VIEWS.jpg): Quatro pontos de vista da MESMA ilha: chegada, direção oposta, flanco e face inferior/alternativa. Reconciliar no mesmo espaço 3D.
- [03-KIT.jpg](03-KIT.jpg): Famílias de módulos reutilizáveis: anatomia dos objetos, materiais, variação, juntas e espessura — são referências para modelar, não meshes já entregues.
- [04-LANDMARKS.jpg](04-LANDMARKS.jpg): Aproximações, marcos, caminhos ocultos e saída; construir os espaços conectados antes de pormenorizar.
- [05-LIFE-LAW.jpg](05-LIFE-LAW.jpg): Lei/campo, leitura de direção, vida local e atividade; os símbolos e mecânicas derivam da regra escrita, não de erros de legenda.

Leia ainda [dossiê local](README.md), [atlas do mundo](../00-WORLD-ATLAS/README.md), [planta técnica de relação entre regiões](../00-WORLD-ATLAS/02-TOPOLOGY-DIAGRAM.png), [contrato de produção](../PRODUCTION_CONTRACT.md), [materiais e módulos](../MATERIAL-AND-MODULE-LOCK.md) e [DIREÇÃO DE ILUMINAÇÃO PROFISSIONAL](../PROFESSIONAL-LIGHTING.md). Abra as imagens em tamanho completo; não apenas miniaturas nem nomes de arquivos. As placas geradas podem conter texto, seta, vista ou escala inconsistentes; trate detalhes de design aprovados e lei escrita como fonte de verdade, e use conceito de arte para a aparência. Se houver incompatibilidade visual entre prancha e planta, preserve uma única modelagem coerente, justifique a solução e confirme divergências relevantes com o criador antes de alterá-las. Nenhum número impresso define studs reais, recompensa, duração ou física. Não copie IP externo ou assets de outros jogos.

## 2. Identidade visual não negociável
Uma árvore-mundo monumental cujas raízes abraçam várias massas de rocha, com tronco e copa em camadas, aldeias crescidas nas cavidades, pontes de raízes verdadeiras e jardins nas faces inferiores. As raízes são TERRENO, não tubos decorativos sobre uma ilha plana. A silhueta do topo ao fundo deve parecer uma árvore ancestral, não cidade de pedra pintada de verde. Madeira mel/escura, musgo vivo, flores violeta e folhas verdes, casca com sulcos amplos, veios dourados pequenos que dão orientação. Cachoeiras e céu aberto entre grandes raízes. Não encher o vazio de folhas ou névoa.

Componha a vista no nível do avatar, com hierarquia clara: primeiro plano destinado à navegação e interação, meio com construções, marcos e rotas reais, fundo com silhouette e profundidade atmosférica. Não fazer mapa fechado/pequeno porque é mais simples. Dê escala à massa natural, às arcadas e marcos, com avatar real como referência. Preservar os espaços vazios e horizontes da planta. Trate modelos decorativos distantes como LOD/skyline original, claramente separados da geometria jogável; não prometa acesso inexistente.

## 3. Planta e seis áreas A–F
Antes de pormenores, faça um estudo de extents e elevação em unidades de avatar H definidas pela altura efetivamente medida no projeto. Em um documento técnico, marque pivô da ilha, horizontal/vertical e referência dos campos, bounds de cada distrito, alturas e larguras, pontos de conexão, sightlines, superfície walkable, entradas e saídas, âncoras e checkpoints, zonas neutras/recuperação e pelo menos dois caminhos de descoberta com suporte de movimento comprovado. Dimensione pela capacidade de salto, dash, gancho, câmera e colisões testadas, não por escala artística impressa. Teste possíveis gaps e preserve espaço de passar com outros players. Construa todo o território autorizado; o graybox é apenas etapa interna e não entrega final. A geometria desses seis destinos e suas ligações devem existir em um único sistema de coordenadas (mesmo que o mapa use streaming).

### A — chegada na raiz inferior
Berço de pedra integrado à raiz, enseada segura com símbolo de semente, vista do tronco/copa e B. Percurso sobre raiz larga mostra o primeiro exemplo de direção local; bordas e recessos dão profundidade, sem salto obrigatório.

### B — aldeia no tronco
Moradias em cavidades e terraços orgânicos, portas de madeira/rocha integrada, caminhos com casca/musgo, cartógrafo/botânico e placas de direção. Conectar fisicamente B→C, B→D e B→E. Não copiar arcos civis de Uptown.

### C — santuário da copa
Clareira superior no coração da árvore, semente luminosa abraçada por arcos vivos, vegetação em segundo plano e espaço de encontro/descanso. O fluxo de pólen/folhas revela a atração. Marque a ligação com F.

### D — jardim inferior
Viveiro secreto em cavidade protegida sob a copa, raiz de lado e pequenas pontes vivas, água e flora. Caminho de descoberta com retorno a B; não uma sala isolada por teleporte.

### E — observatório das raízes
Área ampla de treino radial, duas faces acessíveis da mesma raiz com superfície sólida, volume livre para reorientação e plataforma neutra de recuperação. Sinais radiais e frutos/pólen seguindo o campo real. Não esconder a transição atrás de efeitos.

### F — clareira do guardião e saída
Anel orgânico de raízes com espaço, guardião original de galhadas ramificadas e máscara mineral, linha de visão para copa, trilha de saída e retorno seguros. Encontro ambiental opcional conforme aprovação; bloquear mecânica futura não provada.

**Conectividade de referência (em inglês, retirada do dossiê):** A ↔ B via lower root; B ↔ C through trunk and upper limb; B ↔ D through lower branch nursery; B/C ↔ E on radial training surface; C/E ↔ F and F ↔ departure upper root. Two discoveries D grotto and high canopy branch sanctuary.

Não é obrigatório copiar uma seta artística equivocada; as ligações precisam ser físicas, legíveis e seguras. Defina qual área está funcional, qual está fechada explicitamente por pendência e como chegar/voltar. Placas e landmarks devem corresponder a lugares reais. Se precisam existir saídas fechadas até outra região, sinalizar, não abrir o próximo mapa.

## 4. Modelagem, materiais e montagem
Raiz curva com shelf navegável, junção raiz/pedra, radículas secundárias, portal esculpido, casa-pod em cavidade, ponte viva, arco-semente, luminária, vegetação modular em copa/pendente e flores, rocha abraçada. Separar malha decorativa de proxies sólidos contínuos e simplificados. A direção da casca e das veias deve acompanhar o eixo da raiz. Guardião é visual de conceito, não rig/IA pronta.

Elabore um registro de cada família: referência/ID, pivô, variações, footprint, altura e eixos relativos a H, superfícies sólidas, UV/SurfaceAppearance ou material compatível, junturas, colisões/proxies, tags e uso. Não levar a imagem plana para o jogo como fachada; a massa, arco, pedra e terreno devem ser realmente tridimensionais e examináveis de trás. Reusar malhas, atlas de texturas e módulos da própria ilha; variar escala, detalhes e composição sem perder a qualidade. Reaproveitar padrões de UI/navegação e sistemas já existentes, não trocar todas as ilhas por reskins do mesmo kit. Baratear detalhe de fundo com LOD, não diminuir a dimensão da área jogável. Separar geometria, efeitos, colisão e triggers; não usar adornos como piso. Modelos devem ser originais ou ativos autorizados, importação/asset IDs e despesas só por autorização. Guardiões/fauna mostrados são conceito de arte: rig, animação, IA, colisão, ataques, poderes e recompensas precisam de escopo e validação próprios.

## 5. Gravidade, movimentação, multiplayer
Use setores de atração radial para o eixo/centro de cada raiz ou tronco autorizado, com alvos, raios, superfície de contato e zonas de transição explicitamente configurados. Evite normal singular no eixo e loops que puxam a pessoa através da madeira; nunca adotar força ilimitada nem ficar preso entre campos. Preserve aceleração, dash/gancho e entrada/saída no resolver existente; validar ao menos duas faces, mudanças suaves de orientação, câmera, aterrissagem, retorno a A/B e multiplayer. O desenho do pólen/fruto deve responder ao estado real. Bloomstep é somente proposta: apoio temporário em local válido, com colisão/ownership seguro se explicitamente aprovado; não ponte infinita. A guarda de borda não pode impedir reorientação autorizada.

Trate a lei como mecânica de região, nunca só uma faixa emissiva. Audite os sistemas existentes de gravidade primeiro; preserve uma autoridade do servidor e um resolver unificado. Acrescente configuração regional extensível em vez de loops concorrentes ou alteração de Workspace.Gravity que afete outros atores indevidamente. Declare estados, direção/normal, prioridade e limites dos campos, comportamento de overlap, histerese ou transição suave conforme necessário, tratamento de entradas/saídas, checkpoints seguros, sincronização e expulsão de estados inválidos. Não invente remote/persistência sem controle; valide no servidor interações, cooldowns/velocidade quando aplicável, evitando spoof/exploit e dano ao player alheio. Câmera, movimento, UI e sinais visuais devem refletir estado real e preservar visão durante troca; acessibilidade e opção de reduzir efeitos/câmera intensa. Não implementar poderes como consequência automática da prancha. Se precisar mudar contrato do sistema, apresente conflito, alternativa e aprovação. Não simular prova com scripts que teleportam avatars para screenshots. Não declarar fase, habilidade ou multiplayer funcionando sem teste.

## 6. Iluminação profissional
Implemente a direção de [PROFESSIONAL-LIGHTING.md](../PROFESSIONAL-LIGHTING.md) no contexto real do candidato e desta região. Inspecione lighting/camera existentes; configure um perfil base coerente, preferindo LightingStyle Realistic com GlobalShadows quando compatível. Equilibre exposição, luz ambiente, sombra, atmosfera, luzes de destaque, SurfaceAppearance/material, Bloom e ColorCorrection com moderação. Se o engine ou dispositivo não suporta algum efeito, entregue fallback que preserve identidade. Não depender de render externo, ray tracing imaginário nem pós edição. Valores finais devem ser calibrados em capturas comparáveis e documentados, não copiados de uma imagem.

**Direção específica:**
Sol filtrado pela vegetação com sombra leve, folhas verdes distintas e contraluz discreto. Use luz de madeira quente nos interiores B, fill verde-frio no D e semente âmbar como ponto focal C/F. A face inferior da raiz é jogável; iluminar o piso relativo ao avatar, não apenas a superfície superior. Evite partículas douradas cobrindo sinais e vegetação completamente escura. Use agrupamentos de folhagem/LOD, emissivos pequenos em vez de PointLight em cada veio.

Não coloque script global por ilha nem efeitos que afetem outro jogador. Em mesmo Place mantenha base comum e transições locais visuais controladas; em Places separados use perfis locais dessa arquitetura. Valide sair/entrar, respawn, mudança de câmera, multiplayer em duas regiões, gráficos baixo/alto. Sinais de gameplay também precisam funcionar sem Bloom ou partículas.

## 7. Vida, exploração e interação
Botânico, cartógrafo, residentes nas duas faces, descoberta do viveiro e coleta/pesquisa de sementes somente se autorizadas; fauna neutra polinizadora e saltadora de casca; pequena experiência de travessia radial. Não copiar as palavras Gravity Town/Meridian que aparecem por erro na prancha 05.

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

**Gates específicos desta ilha:** Capturar a árvore do lado contrário e em corte, caminhar B→C e B→D, gravar E com duas faces do MESMO tronco, mostrar partículas reais, recuperar de falha e retornar sem teleport enganoso. Uma ilha com tronco/decor e só piso horizontal reprova.

**Resultado desejado:** uma ilha que pareça a produção das pranchas quando o criador jogar, plenamente conectada no escopo autorizado e sem regressões. Não há aceite automático pela existência de arte ou código. Onde engine, assets, tempo, teste ou decisão bloquearem o resultado, declare PARTIAL/NOT RUN e peça revisão, em vez de improvisar outra identidade. A decisão visual final é do criador. Termine aqui; aguarde autorização antes da próxima ilha.
