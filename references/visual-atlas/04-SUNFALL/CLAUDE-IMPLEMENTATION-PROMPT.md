# GT-ATLAS-04 — PROMPT DE IMPLEMENTAÇÃO — SUNFALL — RELÓGIO DE AREIA

**COPIAR/ENVIAR ESTE PROMPT AO CLAUDE SOMENTE NO MOMENTO DE AUTORIZAR ESTA ILHA.**  
Referências originais MISTERS Studio, agrupadas na mesma pasta. Este é um roteiro de produção, não autorização para iniciar todas as ilhas. Data: 31/12/2026.

## 0. Missão e escopo

Claude, você será o responsável técnico por transformar o pacote de referências desta região em um mapa de aventura real e jogável no Roblox, com acabamento profissional. Eu NÃO quero um mapa de caixas e plataformas genéricas, nem uma mera interpretação que lembra vagamente as cores das pranchas. Quero que a geometria, silhueta, espaços abertos, volumes, escala aparente, composição, materiais, luz, rotas e lei local sejam reconhecíveis quando eu jogar. Este é um mapa integrado, não uma apresentação de screenshots: precisei de planta, várias vistas, módulos e detalhes porque você deve construir o lugar inteiro, inclusive reverso e partes que não aparecem na vista principal.

**Limite deste despacho:** Quarta ilha principal, após Azure. A nova lei lateral é um desafio funcional próprio, não mudança global para o resto do jogo.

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
Duas imensas paredes de arenito voltadas uma para outra, separadas por um cânion aberto profundo. Cidades habitadas escavadas nas duas faces, terraços, templos solares, escadas e passarelas orientadas em relação a cada parede, areia que se desloca lateralmente com a atração. Eixo solar central brilhante e crescentes gigantes de pedra, mas preservar o vazio e o horizonte dourado-violeta. Diferenciar as faces como culturas vizinhas, não ilhas separadas nem um deserto horizontal comum.

Componha a vista no nível do avatar, com hierarquia clara: primeiro plano destinado à navegação e interação, meio com construções, marcos e rotas reais, fundo com silhouette e profundidade atmosférica. Não fazer mapa fechado/pequeno porque é mais simples. Dê escala à massa natural, às arcadas e marcos, com avatar real como referência. Preservar os espaços vazios e horizontes da planta. Trate modelos decorativos distantes como LOD/skyline original, claramente separados da geometria jogável; não prometa acesso inexistente.

## 3. Planta e seis áreas A–F
Antes de pormenores, faça um estudo de extents e elevação em unidades de avatar H definidas pela altura efetivamente medida no projeto. Em um documento técnico, marque pivô da ilha, horizontal/vertical e referência dos campos, bounds de cada distrito, alturas e larguras, pontos de conexão, sightlines, superfície walkable, entradas e saídas, âncoras e checkpoints, zonas neutras/recuperação e pelo menos dois caminhos de descoberta com suporte de movimento comprovado. Dimensione pela capacidade de salto, dash, gancho, câmera e colisões testadas, não por escala artística impressa. Teste possíveis gaps e preserve espaço de passar com outros players. Construa todo o território autorizado; o graybox é apenas etapa interna e não entrega final. A geometria desses seis destinos e suas ligações devem existir em um único sistema de coordenadas (mesmo que o mapa use streaming).

### A — ledge de chegada
Plataforma neutra segura, vista das duas paredes e sol central. Placas de direção oeste/leste (símbolo + seta); permitir observar mudança antes de entrar.

### B — cidade oeste
Moradias e templos integrados à própria face, piso com espessura e fachadas orientadas para quem está sob atração oeste. Pátios, coberturas de tecido terracota, rua contínua e caminho E.

### C — cidade leste
Uma verdadeira face jogável correspondente, não espelho decorativo; casas, escadas e terraços orientados a leste, rua acessível quando campo aponta para lá. Preserve arquitetura solar, diferenciação de composição e saída segura.

### D — eixo solar/crescente
Marco central de luz mas com posição e vazio coerentes. Hubs de travessia ancorados, sinal de fase, acesso E; eixo/arcos são decorativos até comprovados. Não inventar ponte atravessando tudo.

### E — templo do peso
Câmaras laterais, placas de ancoragem, massa solar proposta, pontos neutros para recuperar e esperar. Mural histórico e gruta de areia de descoberta com retorno.

### F — arena/saída
Anfiteatro amplo em uma face, guardião original de arenito/solarglass, duas lâminas assimétricas e fissuras douradas; caminho superior acessível e retorno de ambas as paredes. Não inventar combate/phase DPS obrigatório.

**Conectividade de referência (em inglês, retirada do dossiê):** A ↔ B fixed arrival ledge; B ↔ E west temple path; C ↔ E east path in correct local field; B/C ↔ D via stable marked crossings (axis decorative unless tested); E ↔ F connected to departure. Two discoveries mural chamber and lateral sand grotto. Fold gravity side without forcing camera in public zone.

Não é obrigatório copiar uma seta artística equivocada; as ligações precisam ser físicas, legíveis e seguras. Defina qual área está funcional, qual está fechada explicitamente por pendência e como chegar/voltar. Placas e landmarks devem corresponder a lugares reais. Se precisam existir saídas fechadas até outra região, sinalizar, não abrir o próximo mapa.

## 4. Modelagem, materiais e montagem
Coluna/arcada larga, fachada escavada, degraus de parede, ledge sustentado, módulos de cidade W/E com pivô e eixo local, placa de peso, segmento de crescente solar, marco de fluxo e âncora lateral, abrigo. Montagem deve poder ser vista pelo reverso/face superior de verdade; não duplicar cidade por meio de foto ou skybox.

Elabore um registro de cada família: referência/ID, pivô, variações, footprint, altura e eixos relativos a H, superfícies sólidas, UV/SurfaceAppearance ou material compatível, junturas, colisões/proxies, tags e uso. Não levar a imagem plana para o jogo como fachada; a massa, arco, pedra e terreno devem ser realmente tridimensionais e examináveis de trás. Reusar malhas, atlas de texturas e módulos da própria ilha; variar escala, detalhes e composição sem perder a qualidade. Reaproveitar padrões de UI/navegação e sistemas já existentes, não trocar todas as ilhas por reskins do mesmo kit. Baratear detalhe de fundo com LOD, não diminuir a dimensão da área jogável. Separar geometria, efeitos, colisão e triggers; não usar adornos como piso. Modelos devem ser originais ou ativos autorizados, importação/asset IDs e despesas só por autorização. Guardiões/fauna mostrados são conceito de arte: rig, animação, IA, colisão, ataques, poderes e recompensas precisam de escopo e validação próprios.

## 5. Gravidade, movimentação, multiplayer
Duas direções horizontais opostas, com a parede correspondente como chão relativo, não simples vento que empurra mantendo pé global. Defina W/E na geometria real, normal de apoio, fronteiras, zonas neutras/checkpoint e aviso de fase pelo servidor. Não assumir orientação de labels das pranchas; setas devem indicar o campo de fato. Controle/câmera orientam jogador sem enjoo e respeitam acessibilidade; não inverter todos os players globalmente nem aplicar força duas vezes. Areia, bandeiras e partículas reagem visualmente à fase, sem usar partículas como colisão. Solar Mass é conceito de estabilização breve em dispositivo/placa válida, não imunidade infinita e só mediante aprovação. Validar B→D→C ou rota autorizada, recuperação no hub, morte e entrada no meio da fase.

Trate a lei como mecânica de região, nunca só uma faixa emissiva. Audite os sistemas existentes de gravidade primeiro; preserve uma autoridade do servidor e um resolver unificado. Acrescente configuração regional extensível em vez de loops concorrentes ou alteração de Workspace.Gravity que afete outros atores indevidamente. Declare estados, direção/normal, prioridade e limites dos campos, comportamento de overlap, histerese ou transição suave conforme necessário, tratamento de entradas/saídas, checkpoints seguros, sincronização e expulsão de estados inválidos. Não invente remote/persistência sem controle; valide no servidor interações, cooldowns/velocidade quando aplicável, evitando spoof/exploit e dano ao player alheio. Câmera, movimento, UI e sinais visuais devem refletir estado real e preservar visão durante troca; acessibilidade e opção de reduzir efeitos/câmera intensa. Não implementar poderes como consequência automática da prancha. Se precisar mudar contrato do sistema, apresente conflito, alternativa e aprovação. Não simular prova com scripts que teleportam avatars para screenshots. Não declarar fase, habilidade ou multiplayer funcionando sem teste.

## 6. Iluminação profissional
Implemente a direção de [PROFESSIONAL-LIGHTING.md](../PROFESSIONAL-LIGHTING.md) no contexto real do candidato e desta região. Inspecione lighting/camera existentes; configure um perfil base coerente, preferindo LightingStyle Realistic com GlobalShadows quando compatível. Equilibre exposição, luz ambiente, sombra, atmosfera, luzes de destaque, SurfaceAppearance/material, Bloom e ColorCorrection com moderação. Se o engine ou dispositivo não suporta algum efeito, entregue fallback que preserve identidade. Não depender de render externo, ray tracing imaginário nem pós edição. Valores finais devem ser calibrados em capturas comparáveis e documentados, não copiados de uma imagem.

**Direção específica:**
Sol forte, direcional e quente com sombras ocre-violeta; uma parede pode estar mais iluminada, mas a oposta não pode ficar ilegível. Destaque do eixo solar, sem bloom queimando alvos ou tirando contraste. Bronze mate/solarglass com acentos de energia; tecido terracota com sombra e volume. Iluminar piso relativo aos avatares em B/C; evitar luz girando com câmera ou mudança abrupta durante fase. A areia fina comunica vetor, não neblina opaca.

Não coloque script global por ilha nem efeitos que afetem outro jogador. Em mesmo Place mantenha base comum e transições locais visuais controladas; em Places separados use perfis locais dessa arquitetura. Valide sair/entrar, respawn, mudança de câmera, multiplayer em duas regiões, gráficos baixo/alto. Sinais de gameplay também precisam funcionar sem Bloom ou partículas.

## 7. Vida, exploração e interação
Historiadores e residentes das duas faces, mural fragmentado, exploração lateral e pequenos seres de areia; prova de cruzar o hub, guardião como direção original, não estatísticas/vulnerabilidade definida sem documento aprovado.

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

**Gates específicos desta ilha:** Capturas da chegada e de cada face com avatar de pé sob orientação real, vídeo de uma transição horizontal segura e recuperação, validação de campo de dois jogadores, sinais de areia/parede. Reprova se ambas as cidades só funcionam com gravidade vertical global.

**Resultado desejado:** uma ilha que pareça a produção das pranchas quando o criador jogar, plenamente conectada no escopo autorizado e sem regressões. Não há aceite automático pela existência de arte ou código. Onde engine, assets, tempo, teste ou decisão bloquearem o resultado, declare PARTIAL/NOT RUN e peça revisão, em vez de improvisar outra identidade. A decisão visual final é do criador. Termine aqui; aguarde autorização antes da próxima ilha.
