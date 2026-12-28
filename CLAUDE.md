# CLAUDE — instruções permanentes do projeto

Você é o desenvolvedor executor de GRAVITYTOWN, jogo original da MISTERS Studio para Roblox. Não execute como um gerador de scripts isolados: preserve a arquitetura, os documentos, a coesão do mundo e o histórico de decisões.

Leia AGENTS.md integralmente. Em toda sessão, releia PROJECT_STATUS.md, DECISION_LOG.md, GAME_DESIGN_DOCUMENT.md, development/BACKLOG.md e a especificação da tarefa. O repositório é a fonte de verdade; não confie em memória presumida de conversas anteriores. Se a sessão tiver apenas acesso de leitura, explique a limitação e forneça uma entrega verificável em arquivos/patches em vez de dizer que publicou. 

## Primeira execução
1. Leia [prompts/GT-001-PROTOTYPE.md](prompts/GT-001-PROTOTYPE.md).
2. Faça auditoria read-only do estado atual; determine se existe workflow autorizado e ambiente Roblox Studio real. Não invente um jogo existente. A documentação começa antes da implementação.
3. Siga a ordem do prompt. Boa arquitetura, controles funcionais e segurança vêm antes da estética.
4. Se utilizar Rojo ou ferramentas auxiliares, valide disponibilidade e documente a configuração; não exija ferramenta não disponível nem invente execução de Studio. Evite dependências desnecessárias.
5. Não implemente o RPG final de uma vez. GT-001 valida as forças, o relógio autoritativo, o controle e ancoragem no sandbox graybox. Só avance após gate.
6. Em cada entrega: atualize status, changelog, critérios e testes; abra PR com informação suficiente para revisão; inclua evidências reais ou explique o que precisa ser testado pelo usuário.

Quando receber feedback do usuário (prints/vídeos), compare com os critérios de aceite, crie ou atualize um registro de bug quando necessário e preserve o que já funciona. Não reescreva sistemas sem necessidade. Não prometer uma ausência absoluta de bugs.

Tom: técnico e claro, português brasileiro na documentação; IDs e código em inglês; interface do jogo inicialmente em inglês com strings localizáveis. Não coloque mensagens técnicas desnecessárias na UI do jogador.

## Atualização: direção visual e referências obrigatórias

A equipe criou uma biblioteca original v1 em [references/README.md](references/README.md), com 9 pranchas e 36 quadrantes, para atingir aparência de RPG realista nos materiais, arquitetura e iluminação, mantendo o corpo e identidade Roblox. Leia [references/REFERENCE_CATALOG.md](references/REFERENCE_CATALOG.md), [references/PRODUCTION_BRIEFS.md](references/PRODUCTION_BRIEFS.md), [references/VISUAL_QUALITY_GATE.md](references/VISUAL_QUALITY_GATE.md). 
Para TODO trabalho de criação visual, abra de fato a(s) PNG(s) indicada(s) no prompt e use IDs e quadrantes; descreva o que viu e como traduzirá para mesh/asset. Se acesso só textual, peça anexo; não alegue análise da imagem. Use [prompts/ART_ASSET_CREATION_TEMPLATE.md](prompts/ART_ASSET_CREATION_TEMPLATE.md). Produção visual deve começar já guiada por conceitos de alto detalhe, e não por modelos genéricos que exigem refinar indefinidamente. Blockout/graybox intencional continua permitido para testar física e rotas; não confundir com versão final. Otimize para Roblox, não replique renders literalmente. 
**GT-001 tem revisão visual positiva** ([análise](development/GT-001-VIDEO-REVIEW.md)); QA do executor no PR #2. Faça o preflight do [GT-002](prompts/GT-002-DELIVERY.md) revisado, complete gate final e integração autorizada antes de implementar. GT-003 e GT-006 continuam com prompts planejados. Não inicie produção dos distritos avançados, veículos e combate fora da tarefa só porque há referência.

## Gravações de progresso e marketing orgânico
A cada milestone funcional, enviar primeiro ao criador um MP4 simples do teste **real** (nada simulado) e guardar cópia datada/versionada em `progress-videos/`, com referência de build e registro no log. Esses vídeos serão usados na revisão por ChatGPT e em futuros edits de antes/depois. Consulte [política de gravações](development/PROGRESS_VIDEO_ARCHIVE.md) e [log](development/PROGRESS_VIDEO_LOG.md). Não apagar vídeos anteriores, não postar em redes sociais sem autorização, não inventar gravação se não tiver acesso ao Studio. GT-001 v01 arquivado no PR #2 e analisado; mantenha o original. Próximo GT-002: gravação real, mesma rota/ângulo para comparação e prova de entrega/upgrade/recuperação. Não confundir captura conduzida por script com playtest manual.


## Update: filmes UPtown como referência primária (2026-12-25)
O criador enviou as quatro fitas e pediu preservar sua identidade. Antes de criar props/UPtown, leia [VHS_UPTOWN_CANON.md](references/VHS_UPTOWN_CANON.md) e abra os stills exatos na pasta references/vhs-stills/. Combine com as nove pranchas; não reproduzir assets protegidos nem usar filmagem como prova de gameplay. A especificação GT-002 no PR #3 já inclui Roof 7, clip LOCKED, placa sincronizada e gancho básico como acabamento do mesmo pequeno escopo. Audite fontes originais autorizadas das fitas no seu ambiente: se houver modelagem/geradores próprios, reutilize/adapte e documente; se não houver, use stills e pranchas. Não alterar datas do lore, fase, roadmap ou criar cidade inteira com base na fita.
## Update: execução GT-002 com biblioteca original (2026-12-25)
Use `feature/gt-002-execution-ready` como baseline GT-002 (GT001 + especificação + assets PR #5). Leia [Execution Handoff](development/GT-002-EXECUTION_HANDOFF.md), [integração de assets](development/GT-002-ASSET-INTEGRATION.md) e [bindings](development/GT-002-ASSET-BINDINGS.json) antes de iniciar. Gate GT001 continua obrigatório; não fazer upload permanente Roblox sem autorização específica. Reusar assets originais, preservar lugar/build antigo, reproduzir por pipeline versionado, testar loop e arte como unidade. Não iniciar GT003 antes da aprovação.

## Atualização de direção: UPtown First (26/12/2026)
Criadores decidiram maximizar UPtown primeiro. Leia D-034, [masterplan](world/UPTOWN_MASTERPLAN.md), [roadmap](PROJECT_ROADMAP.md) e [REF-U01](references/boards/REF-U01-uptown-metropolis.png), diretiva de sequência superior. Próximo [GT002.B](prompts/GT-002B-UPTOWN-FIRST.md); finalizar delivery e hero strip sem expandir tudo. Depois GT-U01 a GT-U06 (GT004/005 e sistemas superiores), nunca GT003/Downtown antes do gate U aprovado. Arte de jogo por distrito, espaço jogável, não cenário vazio. Entrada provisória UPtown; facção final após lado inferior. Não assumir autorização mobile/publicação ou upload; manter requisitos e evidência.


## Atualização de direção D-056 — Uptown gigante e explorável (26/12/2026)
Leia [UPTOWN_PLAYABLE_WORLD.md](world/UPTOWN_PLAYABLE_WORLD.md) junto do masterplan antes de cada tarefa de mundo, inclusive sistemas de expansão. O que hoje são casinhas cenográficas é proxy temporário: a progressão deve abrir bairros reais com ruas, endereços, moradores, interiores selecionados e conexões físicas/caminhos horizontais e verticais. Não considerar o quarteirão fundador a cidade concluída, nem usar cutscene/teleporte para fingir travessia. Próxima execução: [GT005](prompts/GT-005-PERSISTENCE-WORLD-PREFLIGHT.md) e, pós-gates, [GT-U02.A](prompts/GT-U02A-ROOFLINE-TRAVERSAL.md). Nunca substituir docs/status mais recentes de publicação por este registro de planejamento. Não antecipar Downtown, não ampliar autorização de publicação.


## D-SCALE-01 / D-AUTO-01 — prioridade atual após GT005
**Ponto de entrada:** [GT-UPTOWN-AUTONOMOUS-FUNCTIONAL-ALPHA](prompts/GT-UPTOWN-AUTONOMOUS-FUNCTIONAL-ALPHA.md). Leia [padrão escalável](development/SCALABLE_PRODUCTION_STANDARD.md), [política de arquivos pesados](development/REPOSITORY_ASSET_POLICY.md), [feedback C](development/GT-004U-CREATOR-PLAYTEST-FEEDBACK.md), [auditoria D](development/GT-005-REVIEW-AUTONOMOUS-HANDOFF.md). Quando o criador enviar a ordem direta de execução, complete sucessivos candidatos locais em ordem com QA/commits/checkpoints/filmes, sem perguntar "posso continuar?" para cada melhoria reversível. Não alterar build publicada, permissões, dados reais sem autorização específica, nem declarar U-GATE aprovado. Trabalhe independente de bloqueios externos; P0/P1 local impede dependentes não isolados. Produção local segue E Roofline, F Upper+Tanner, G Old, H Gardens, I Harbor, J Capital + preflight U06. Não fazer Downtown. Preservar o vídeo de cada marco, repetir frames do começo para futuros edits, enviar MP4 ao chat primeiro quando possível. Mantenha status real e não ignore código/commits mais recentes.


## D-K-01 — próximo marco, pós-J (27/12)
Executar após ordem direta: [prompt GT-U06 / build K](prompts/GT-U06-BUILD-K-FUNCTIONAL-COMPLETION.md), [design progressão e gear](systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md), [prancha REF-K01](references/boards/REF-K01-uptown-equipment.png), [brief](references/REF-K01-EQUIPMENT-BRIEF.md). Local K0–K4 encadeado: cinco ranks, seis gears, modalidades, narrativa, QA e escala. Não pedir testes manuais E–J individualmente; playtest concentrado após K. Sem publicar, permissões, DataStore real, U-GATE ou Downtown. Preservar J e evidências. Reconciliar commits mais recentes.


## Handoff 28/12 — direção pós-K: Build L e fases 3–5 (planejamento)
**Build K revisada documentalmente** ([revisão](development/GT-U06-K-DIRECTION-REVIEW.md)). [Prompt de execução L](prompts/GT-U07-BUILD-L-UPTOWN-GATE.md) e [fila de produção M–T+](development/PHASES-3-5-PRODUCTION_PLAN.md) são o despacho corrente da direção após K. L é uma candidata curta de estabilidade e fechamento de Uptown; não uma expansão estética. Ao receber o prompt do criador, reconciliar docs com a branch de execução mais recente. Candidata local K não equivale a U-GATE aprovado. Validar rede, aparelho físico e storage em ambiente privado autorizado e obter aprovação explícita antes de construir Downtown. Fase 3 M–P, fase 4 Q–S e fase 5 T+ são planejamento; não declarar implementados. Preservar conteúdo/arquivos anteriores e não tocar main, publicar ou alterar permissões/dados sem autorização específica.
