# GT-ATLAS-06 — PROMPT DE IMPLEMENTAÇÃO — FROSTVEIL — MUNDO ESPELHADO

**COPIAR/ENVIAR ESTE PROMPT AO CLAUDE SOMENTE NO MOMENTO DE AUTORIZAR ESTA ILHA.**  
Referências originais MISTERS Studio, agrupadas na mesma pasta. Este é um roteiro de produção, não autorização para iniciar todas as ilhas. Data: 31/12/2026.

## 0. Missão e escopo

Claude, você será o responsável técnico por transformar o pacote de referências desta região em um mapa de aventura real e jogável no Roblox, com acabamento profissional. Eu NÃO quero um mapa de caixas e plataformas genéricas, nem uma mera interpretação que lembra vagamente as cores das pranchas. Quero que a geometria, silhueta, espaços abertos, volumes, escala aparente, composição, materiais, luz, rotas e lei local sejam reconhecíveis quando eu jogar. Este é um mapa integrado, não uma apresentação de screenshots: precisei de planta, várias vistas, módulos e detalhes porque você deve construir o lugar inteiro, inclusive reverso e partes que não aparecem na vista principal.

**Limite deste despacho:** Sexta ilha principal, após Tempest. Esta é a cidade invertida: construir geografia e gameplay coerentes, não uma cidade normal com câmera virada.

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
Uma ilha colossal de gelo facetado e rocha escura, espessura legível. Capital inteira habitada presa na FACE INFERIOR, palácios, torres e telhados pendem em direção ao céu baixo. Acima, borda externa, lago espelhado, montanha, cavernas, refúgio aquecido; abaixo, ruas, comércio e palácios invertidos, contrafortes de gelo e arcos de transição. Aurora verde, cristal ciano/lavanda, âmbar em lugares seguros. Preservar escala e abertura; não construir a capital somente no topo.

Componha a vista no nível do avatar, com hierarquia clara: primeiro plano destinado à navegação e interação, meio com construções, marcos e rotas reais, fundo com silhouette e profundidade atmosférica. Não fazer mapa fechado/pequeno porque é mais simples. Dê escala à massa natural, às arcadas e marcos, com avatar real como referência. Preservar os espaços vazios e horizontes da planta. Trate modelos decorativos distantes como LOD/skyline original, claramente separados da geometria jogável; não prometa acesso inexistente.

## 3. Planta e seis áreas A–F
Antes de pormenores, faça um estudo de extents e elevação em unidades de avatar H definidas pela altura efetivamente medida no projeto. Em um documento técnico, marque pivô da ilha, horizontal/vertical e referência dos campos, bounds de cada distrito, alturas e larguras, pontos de conexão, sightlines, superfície walkable, entradas e saídas, âncoras e checkpoints, zonas neutras/recuperação e pelo menos dois caminhos de descoberta com suporte de movimento comprovado. Dimensione pela capacidade de salto, dash, gancho, câmera e colisões testadas, não por escala artística impressa. Teste possíveis gaps e preserve espaço de passar com outros players. Construa todo o território autorizado; o graybox é apenas etapa interna e não entrega final. A geometria desses seis destinos e suas ligações devem existir em um único sistema de coordenadas (mesmo que o mapa use streaming).

### A — borda de chegada
Terraço estável externo junto a gelo e lago, vista da rampa B. Marcação de recuperação/retorno sem depender de estado invertido. Arquitetura do início é horizontal externa.

### B — arco de transferência
Curva estrutural contorna a borda real até a face inferior. Marque claramente boundary e estado; degraus/apoio/corredor compatíveis com orientação; não conectar por menu/teleporte que esconda a ausência física.

### C — capital UNDER
Praça e vias com pisos anexos ao underside; fachadas voltadas ao chão local, telhados/torres fisicamente apontam para céu abaixo, NPCs e lojas em coisas sólidas e coerentes. Use copa de cristais e mirantes. Interior/ruas claros o bastante para atravessar, não subir em teto decorativo.

### D — caverna espelhada
Gruta conectada à capital/borda, lago/constelação, painéis facetados e caminhos de descoberta, retorno verificável. Puzzles de reflexão são propostas, não mecânica garantida por arte.

### E — refúgio DOWN
Abrigo externo de luz quente e zona segura, recuperação no estado DOWN, caminho A/B. Mostrar contraste térmico visual sem inventar dano/temperatura.

### F — corte prisma/saída
Palácio e terraço invertidos na face inferior perto de transição final, guardião prisma original de placas reflexivas e aletas cristalinas assimétricas, espaço de encontro seguro. Não copiar guardião da Coroa Viva nem criar bosses obrigatórios sem autorização.

**Conectividade de referência (em inglês, retirada do dossiê):** A ↔ B rim safe entry; B ↔ C in UP local orientation; B/A ↔ E refuge and DOWN external path; C ↔ D mirror cavern and ↔ F under-palace arena with validated orientation access. Both phases return to E / A; discoveries D under-ice constellation and protected mirror pocket.

Não é obrigatório copiar uma seta artística equivocada; as ligações precisam ser físicas, legíveis e seguras. Defina qual área está funcional, qual está fechada explicitamente por pendência e como chegar/voltar. Placas e landmarks devem corresponder a lugares reais. Se precisam existir saídas fechadas até outra região, sinalizar, não abrir o próximo mapa.

## 4. Modelagem, materiais e montagem
Fachada palaciana invertida com base presa à rocha, terraço underside, costela de cristal, contraforte e glacial icicle, arco de transferência com âncora, abrigo térmico, painel de constelação/espelho, luminária prisma, rail e piso de gelo. Pivôs orientados aos eixos do mundo e piso local; volumes com colisão contínua. Separar família de guardião prisma das raízes vivas.

Elabore um registro de cada família: referência/ID, pivô, variações, footprint, altura e eixos relativos a H, superfícies sólidas, UV/SurfaceAppearance ou material compatível, junturas, colisões/proxies, tags e uso. Não levar a imagem plana para o jogo como fachada; a massa, arco, pedra e terreno devem ser realmente tridimensionais e examináveis de trás. Reusar malhas, atlas de texturas e módulos da própria ilha; variar escala, detalhes e composição sem perder a qualidade. Reaproveitar padrões de UI/navegação e sistemas já existentes, não trocar todas as ilhas por reskins do mesmo kit. Baratear detalhe de fundo com LOD, não diminuir a dimensão da área jogável. Separar geometria, efeitos, colisão e triggers; não usar adornos como piso. Modelos devem ser originais ou ativos autorizados, importação/asset IDs e despesas só por autorização. Guardiões/fauna mostrados são conceito de arte: rig, animação, IA, colisão, ataques, poderes e recompensas precisam de escopo e validação próprios.

## 5. Gravidade, movimentação, multiplayer
Regra inequívoca: UP atrai em direção ao underside da ilha; para quem se prende à face inferior, aquele é o piso. DOWN sustenta a borda/rotas externas e recuperação. Corrigir quaisquer labels invertidos das pranchas; a geometria deve refletir a lei escrita. Configure campos, estados, transição no arco B, ponto de aterrissagem/recuperação e retorno A/E. O avatar em C precisa estar de pé relativamente ao piso inferior e a câmera orientada para a normal de forma controlada; não apenas mover a câmera. Não desconectar ou prender se fase muda, garantir sinal visual, área segura e controle PC/toque. Frost Trace proposto caminho temporário escorregadio/traço; só aprovação técnica, nunca criação ilimitada de piso ou imunidade. Validar que outro jogador no topo não é afetado por campo local.

Trate a lei como mecânica de região, nunca só uma faixa emissiva. Audite os sistemas existentes de gravidade primeiro; preserve uma autoridade do servidor e um resolver unificado. Acrescente configuração regional extensível em vez de loops concorrentes ou alteração de Workspace.Gravity que afete outros atores indevidamente. Declare estados, direção/normal, prioridade e limites dos campos, comportamento de overlap, histerese ou transição suave conforme necessário, tratamento de entradas/saídas, checkpoints seguros, sincronização e expulsão de estados inválidos. Não invente remote/persistência sem controle; valide no servidor interações, cooldowns/velocidade quando aplicável, evitando spoof/exploit e dano ao player alheio. Câmera, movimento, UI e sinais visuais devem refletir estado real e preservar visão durante troca; acessibilidade e opção de reduzir efeitos/câmera intensa. Não implementar poderes como consequência automática da prancha. Se precisar mudar contrato do sistema, apresente conflito, alternativa e aprovação. Não simular prova com scripts que teleportam avatars para screenshots. Não declarar fase, habilidade ou multiplayer funcionando sem teste.

## 6. Iluminação profissional
Implemente a direção de [PROFESSIONAL-LIGHTING.md](../PROFESSIONAL-LIGHTING.md) no contexto real do candidato e desta região. Inspecione lighting/camera existentes; configure um perfil base coerente, preferindo LightingStyle Realistic com GlobalShadows quando compatível. Equilibre exposição, luz ambiente, sombra, atmosfera, luzes de destaque, SurfaceAppearance/material, Bloom e ColorCorrection com moderação. Se o engine ou dispositivo não suporta algum efeito, entregue fallback que preserve identidade. Não depender de render externo, ray tracing imaginário nem pós edição. Valores finais devem ser calibrados em capturas comparáveis e documentados, não copiados de uma imagem.

**Direção específica:**
Aurora, azul-noite/ciano e lavanda sem sacrificar leitura de jogo. Luz física nos pisos e arcos da cidade UNDER, luminárias de cristal com brilho localizado, interior do refúgio E âmbar suave. Superfícies de gelo facetadas com highlights e roughness controlados; evite transparência em cada bloco e sombras totalmente pretas debaixo. Reflexão de lago como material estilizado, não espelho real obrigatório. Perfil local independente e acessibilidade: reduzir aurora pulsante, Bloom e partículas; luz focada no caminho de UP e DOWN.

Não coloque script global por ilha nem efeitos que afetem outro jogador. Em mesmo Place mantenha base comum e transições locais visuais controladas; em Places separados use perfis locais dessa arquitetura. Valide sair/entrar, respawn, mudança de câmera, multiplayer em duas regiões, gráficos baixo/alto. Sinais de gameplay também precisam funcionar sem Bloom ou partículas.

## 7. Vida, exploração e interação
Archivista da aurora, residentes da capital UNDER, abrigo quente, descoberta de constelação e caverna, desafios de orientação. Fauna original pequena de gelo. Guardian/poder só se aprovado; não prometer pista ou recompensa por decorar.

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

**Gates específicos desta ilha:** Obrigatório corte e vista externa de baixo confirmando cidade fisicamente presa; captura em C no nível do avatar e em A/E com estado contrário, vídeo contínuo A→B→C→D/F→E/A, recuperação em perda de fase e dois jogadores. Reprova se capital sobre gelo normal e só gira a câmera.

**Resultado desejado:** uma ilha que pareça a produção das pranchas quando o criador jogar, plenamente conectada no escopo autorizado e sem regressões. Não há aceite automático pela existência de arte ou código. Onde engine, assets, tempo, teste ou decisão bloquearem o resultado, declare PARTIAL/NOT RUN e peça revisão, em vez de improvisar outra identidade. A decisão visual final é do criador. Termine aqui; aguarde autorização antes da próxima ilha.
