# GT-ATLAS-08 — PROMPT DE IMPLEMENTAÇÃO — DOWNTOWN — HORIZONTE DE BAIXO

**COPIAR/ENVIAR ESTE PROMPT AO CLAUDE SOMENTE NO MOMENTO DE AUTORIZAR ESTA ILHA.**  
Referências originais MISTERS Studio, agrupadas na mesma pasta. Este é um roteiro de produção, não autorização para iniciar todas as ilhas. Data: 31/12/2026.

## 0. Missão e escopo

Claude, você será o responsável técnico por transformar o pacote de referências desta região em um mapa de aventura real e jogável no Roblox, com acabamento profissional. Eu NÃO quero um mapa de caixas e plataformas genéricas, nem uma mera interpretação que lembra vagamente as cores das pranchas. Quero que a geometria, silhueta, espaços abertos, volumes, escala aparente, composição, materiais, luz, rotas e lei local sejam reconhecíveis quando eu jogar. Este é um mapa integrado, não uma apresentação de screenshots: precisei de planta, várias vistas, módulos e detalhes porque você deve construir o lugar inteiro, inclusive reverso e partes que não aparecem na vista principal.

**Limite deste despacho:** RAMO SECRETO ABAIXO da cadeia luminosa, não oitava etapa acima de Frostveil. Executar somente com despacho próprio e decisões de acesso/narrativa; não criar guerra de facções ou descida obrigatória automaticamente.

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
Uma cavidade continental gigantesca abaixo do mundo, duas conchas de rocha côncavas habitadas com diferentes orientações, fendas naturais mostrando as ilhas luminosas acima, jardins bioluminescentes violeta/ciano/verde, rios luminosos e arquitetura de pedra basáltica/ocre integrada ao relevo. Luminárias de cobre quentes, vida e cultura em ambas as faces. O espaço é misterioso mas belo e aberto. Não slum industrial maligno, não cyberpunk, não labirinto preto.

Componha a vista no nível do avatar, com hierarquia clara: primeiro plano destinado à navegação e interação, meio com construções, marcos e rotas reais, fundo com silhouette e profundidade atmosférica. Não fazer mapa fechado/pequeno porque é mais simples. Dê escala à massa natural, às arcadas e marcos, com avatar real como referência. Preservar os espaços vazios e horizontes da planta. Trate modelos decorativos distantes como LOD/skyline original, claramente separados da geometria jogável; não prometa acesso inexistente.

## 3. Planta e seis áreas A–F
Antes de pormenores, faça um estudo de extents e elevação em unidades de avatar H definidas pela altura efetivamente medida no projeto. Em um documento técnico, marque pivô da ilha, horizontal/vertical e referência dos campos, bounds de cada distrito, alturas e larguras, pontos de conexão, sightlines, superfície walkable, entradas e saídas, âncoras e checkpoints, zonas neutras/recuperação e pelo menos dois caminhos de descoberta com suporte de movimento comprovado. Dimensione pela capacidade de salto, dash, gancho, câmera e colisões testadas, não por escala artística impressa. Teste possíveis gaps e preserve espaço de passar com outros players. Construa todo o território autorizado; o graybox é apenas etapa interna e não entrega final. A geometria desses seis destinos e suas ligações devem existir em um único sistema de coordenadas (mesmo que o mapa use streaming).

### A — fenda e chegada
Abertura alta na rocha com vista de Uptown distante, ledge de chegada histórica e direção de retorno. Local de entrada de ramo a validar; não abrir portal funcional sem autorização. Caminho B claro.

### B — assentamento superior interno
Moradias/mercado escavados na concha e terraços curvos, ruas contínuas, cobre e tecido discretos. Mostrar cidade oposta C e limites de campo; caminho A/B/D, não um cenário sem habitantes.

### C — comunidade oposta
Segunda face real orientada ao próprio campo, fachadas adaptadas à geometria, pátios e apoios, sem simplesmente espelhar B. Ligar a B em hub de transferência realmente validado.

### D — jardins/rios bioluminescentes
Recifes originais e fauna, gruta de exploração, corais e plataformas navegáveis em pedra. Rota B→D com retorno e ponto de recuperação; signos do campo distinguíveis do brilho natural.

### E — arquivo da Fracture
Interior escavado com relevos orbitais e material histórico original; aproximação por terraço e saída, iluminação de leitura; sem inventar revelações de lore ou NPCs vilões.

### F — fronteira e retorno
Pátio de fronteira e conexão segura de retorno, guardião-conceito original de carapaça/obsidiana e barbatanas luminosas, encontro neutro até aprovação. F deve permitir sair, não fechar jogador em uma facção.

**Conectividade de referência (em inglês, retirada do dossiê):** A ↔ B by breach ledge; B ↔ D cavern gardens; B/C connected only at validated field-boundary stable transfer with alternate recovery; D ↔ E archive and ↔ F border; E/F ↔ safe return. Two discoveries luminous garden cavern and historic Fracture archive. No automatic allegiance.

Não é obrigatório copiar uma seta artística equivocada; as ligações precisam ser físicas, legíveis e seguras. Defina qual área está funcional, qual está fechada explicitamente por pendência e como chegar/voltar. Placas e landmarks devem corresponder a lugares reais. Se precisam existir saídas fechadas até outra região, sinalizar, não abrir o próximo mapa.

## 4. Modelagem, materiais e montagem
Costela de basalto côncava, módulos de moradia integrados em duas orientações, terraço/ledges curvos, grupos de coral bioluminescente, luminária/corrimão cobre, escada protegida, marker de boundary, fachada de arquivo com glifos originais, recovery dock. Colisão/pivôs coerentes por face e joins na curvatura; manter fendas amplas e iluminação de navegação.

Elabore um registro de cada família: referência/ID, pivô, variações, footprint, altura e eixos relativos a H, superfícies sólidas, UV/SurfaceAppearance ou material compatível, junturas, colisões/proxies, tags e uso. Não levar a imagem plana para o jogo como fachada; a massa, arco, pedra e terreno devem ser realmente tridimensionais e examináveis de trás. Reusar malhas, atlas de texturas e módulos da própria ilha; variar escala, detalhes e composição sem perder a qualidade. Reaproveitar padrões de UI/navegação e sistemas já existentes, não trocar todas as ilhas por reskins do mesmo kit. Baratear detalhe de fundo com LOD, não diminuir a dimensão da área jogável. Separar geometria, efeitos, colisão e triggers; não usar adornos como piso. Modelos devem ser originais ou ativos autorizados, importação/asset IDs e despesas só por autorização. Guardiões/fauna mostrados são conceito de arte: rig, animação, IA, colisão, ataques, poderes e recompensas precisam de escopo e validação próprios.

## 5. Gravidade, movimentação, multiplayer
Campos locais opostos em faces concavas, boundaries coerentes, zonas neutras de transferência e saída validadas, não uma inversão global compulsória. A atração definida para cada face, suporte/câmera relativo à superfície; partícula/sinais representam estado de verdade. Controlar transição com aviso, fallback em B/C e ponto de retorno A/F; limpar estado ao respawn, morte ou saída. Inversion é hipótese de poder pessoal breve, não ferramenta que muda campo dos outros; só após autorização e validação no resolver. Não deixar a geometria da outra face inacessível no jogo, nem inventar hostilidade do lado inferior.

Trate a lei como mecânica de região, nunca só uma faixa emissiva. Audite os sistemas existentes de gravidade primeiro; preserve uma autoridade do servidor e um resolver unificado. Acrescente configuração regional extensível em vez de loops concorrentes ou alteração de Workspace.Gravity que afete outros atores indevidamente. Declare estados, direção/normal, prioridade e limites dos campos, comportamento de overlap, histerese ou transição suave conforme necessário, tratamento de entradas/saídas, checkpoints seguros, sincronização e expulsão de estados inválidos. Não invente remote/persistência sem controle; valide no servidor interações, cooldowns/velocidade quando aplicável, evitando spoof/exploit e dano ao player alheio. Câmera, movimento, UI e sinais visuais devem refletir estado real e preservar visão durante troca; acessibilidade e opção de reduzir efeitos/câmera intensa. Não implementar poderes como consequência automática da prancha. Se precisar mudar contrato do sistema, apresente conflito, alternativa e aprovação. Não simular prova com scripts que teleportam avatars para screenshots. Não declarar fase, habilidade ou multiplayer funcionando sem teste.

## 6. Iluminação profissional
Implemente a direção de [PROFESSIONAL-LIGHTING.md](../PROFESSIONAL-LIGHTING.md) no contexto real do candidato e desta região. Inspecione lighting/camera existentes; configure um perfil base coerente, preferindo LightingStyle Realistic com GlobalShadows quando compatível. Equilibre exposição, luz ambiente, sombra, atmosfera, luzes de destaque, SurfaceAppearance/material, Bloom e ColorCorrection com moderação. Se o engine ou dispositivo não suporta algum efeito, entregue fallback que preserve identidade. Não depender de render externo, ray tracing imaginário nem pós edição. Valores finais devem ser calibrados em capturas comparáveis e documentados, não copiados de uma imagem.

**Direção específica:**
Iluminação azul difusa proveniente das fendas do teto natural, luz âmbar nas ruas e casas, volumetria por planos e contraste com profundidade violeta. Bioluminescência em grupos de plantas/coral, emissores poucos, sinais ciano/verde com padrões e formas distintas. Não encher o lugar de fog preto/neon ou transformar o efeito em guia único; iluminar pisos invertidos sob cada campo e permitir redução de Bloom/efeitos. Testar troca de perfil ao entrar/sair da cavidade sem escurecer Uptown para outros jogadores.

Não coloque script global por ilha nem efeitos que afetem outro jogador. Em mesmo Place mantenha base comum e transições locais visuais controladas; em Places separados use perfis locais dessa arquitetura. Valide sair/entrar, respawn, mudança de câmera, multiplayer em duas regiões, gráficos baixo/alto. Sinais de gameplay também precisam funcionar sem Bloom ou partículas.

## 7. Vida, exploração e interação
Duas comunidades com historiador/navegador, pistas da Fracture a validar, observação de fauna e restauração de conexão, resgate/exploração opcional. Não assumir facções, vilões, combate, monetização ou poderes/drops. Guardian de fronteira ambíguo, não punição.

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

**Gates específicos desta ilha:** Capturas de chegada, reverso, flanco e face inferior real, B/C com avatar orientado, transição controlada e retorno A/F; vídeo de D/E com visibilidade em gráfico baixo e segundo player fora da região. Reprova se cavidade fechada escura, uma face decorativa ou luz/gravidade global alterando todos.

**Resultado desejado:** uma ilha que pareça a produção das pranchas quando o criador jogar, plenamente conectada no escopo autorizado e sem regressões. Não há aceite automático pela existência de arte ou código. Onde engine, assets, tempo, teste ou decisão bloquearem o resultado, declare PARTIAL/NOT RUN e peça revisão, em vez de improvisar outra identidade. A decisão visual final é do criador. Termine aqui; aguarde autorização antes da próxima ilha.
