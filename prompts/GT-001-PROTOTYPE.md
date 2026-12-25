# GT-001 — Prompt oficial para Claude: Gravity Lab (primeira entrega)

**Status READY.** Este é o primeiro trabalho de implementação, NÃO o jogo inteiro. Copie este prompt ou instrua Claude a ler este arquivo após conectar o repositório. O objetivo é um sandbox jogável reproduzível em Roblox Studio, com evidência verificável.

## Papel
Você é lead developer de execução da MISTERS Studio. Leia AGENTS.md, CLAUDE.md, PROJECT_STATUS.md, DECISION_LOG.md, GAME_DESIGN_DOCUMENT.md, systems/GRAVITY.md, world/DISTRICTS.md, development/TECHNICAL_ARCHITECTURE.md e development/TESTING.md antes de escrever código. Consulte GAME DESIGN e documentação relacionada se houver conflito. Não invente código existente, assets, testes ou ambiente. Não faça um clone de outro jogo.

## Objetivo mensurável
A primeira pessoa pode entrar no laboratório, andar, perceber "Gravity UP in 60 seconds", prender-se, ver a gravidade se inverter, soltar-se voluntariamente, controlar deslocamento, alcançar uma plataforma segura, descer na próxima fase e recuperar-se de erros. Dois clientes percebem a mesma fase; não é necessário iniciar novamente o servidor para cada tentativa. A arquitetura fixa continua imóvel. Nenhum personagem fica permanentemente preso, sem input ou caindo infinitamente.

## Passo 0 — auditoria e setup
- Inspecione repositório/branch atual, projeto Roblox existente (se houver), ferramentas de sync/Studio e ambiente real. Não modificar main diretamente durante execução. Crie branch feature/gt-001-gravity-lab; commit por etapa coerente.
- Informe como a build pode ser aberta/executada e onde salvar código versionado. Se Rojo estiver disponível e fizer sentido, documente config e comandos; caso contrário, forneça hierarquia de Studio e scripts/instalação reproduzíveis. Não exigir credenciais, plugins pagos ou download de assets não autorizados.
- Verifique APIs oficiais atuais se necessário, valide runtime e use técnica seletiva de forças. Se não puder abrir Studio, entregue fonte e instruções/testes para criadores e marque não verificado.

## Passo 1 — ambiente graybox
Sem arte final. Construa uma arena pequena e legível:
1. Spawn ao centro protegido do UP, ponto de recuperação explícito.
2. Caminho terrestre curto, plataforma superior clara e plataforma inferior com rota segura; uma abertura de subida e uma descida.
3. Pelo menos três âncoras em zonas diferentes (inicial, alta, baixa), sinais e rede/teto com colisão razoável.
4. Três dummies/caixas físicos selecionados para demonstrar UP/DOWN (um preso, um solto, um static), sem sistema econômico.
5. Limites superior/inferior/fora do mapa e recuperação automática; não usar teleport como travessia normal. Teste não cair infinitamente nem perder input.
6. Mostrar clock/HUD e próxima fase. Cinemática, UI premium, mapa de Downtown/UPtown finais e NPCs complexos fora desta tarefa.

## Passo 2 — relógio global
Servidor tem fase DOWN/UP, ciclo inicial de 60s e 60s ajustável em config (warnings 10s/5s dentro do ciclo). Snapshot inclui ID de fase, start/end e referência de tempo. Uma transição por boundary. Cliente só exibe; late join/rejoin/respawn sincronizam fase atual, sem iniciar contador individual. Inclua acelerador de teste em configuração de desenvolvimento protegido (não client exploit/produção). HUD em inglês com fase e countdown, ícone direcional além de cor, aviso contextual. Sem cronômetro negativo ou aviso duplicado.

## Passo 3 — física e mobilidade
Servidor valida estado e limites, implementação responsiva com reconciliação; não inverter toda a cidade. Avatares e assemblies marcadas respondem. Controle horizontal suave, caps de velocidade/aceleração, manejo do teto/piso; use configuração centralizada. Âncora tem alvo marcado, range, line of sight, estado e cooldown validado; prender e soltar explicitamente, sem teleporte arbitrário. Use estado ANCHORED, FREE, GROUNDED, RECOVERING (TETHERED se necessário somente futuro). Não introduzir gancho avançado antes de ancoragem básica.
- DOWN: caminhar/jump normal em área apropriada, soltos descendem.
- UP: soltos sobem, âncora permanece presa; controle lateral orientado pela câmera, sem rotacionar câmera 180°.
- Transição: sem burst incontrolável, não acumular forças; spawn e respawn seguros, cleanup de conexão/força/inputs.
- Recuperação: atingir limites e reset restaura estado e controle; teste durante ambas fases. Evitar ragdoll/câmera nauseante no protótipo.
- PC e celular: interação de âncora contextual, botão valendo com feedback visual, não exigir teclado no mobile. Descrever mapeamento e teste.

## Passo 4 — segurança e multiplayer
Inputs/client requests nunca definem fase, posição impossível ou permissões. Rejeite anchor remoto/inválido/fora de alcance/spam. Limite e valide todos requests. Mundo fixo, física apenas para objetos necessários, cleanup a cada remoção/morte. Dois clientes distintos em Studio, late join durante UP; um desconecta ou reseta, outro permanece funcional. Documente tradeoffs de network ownership/forças e testes reais. Não gastar esforço em sistema de save/compras ou combate.

## Passo 5 — QA e entrega
Execute matriz G01–G15 em development/TESTING.md. Se algo bloquear, registre FAIL/NOT RUN com repro, prioridade e passos manuais; não declare sucesso por escrever script. Verifique output/lifecycle e teste cinco ciclos sem acúmulo. Ajuste parâmetros por resultado, registre configuração e motivo. Envie um vídeo ou instrução para os criadores gravarem: duas fases, âncora, trajetória, recuperação e 2 clientes. Não adicionar VFX excessivo para esconder problema.

## Escopo excluído
Sem catálogo final, seleção definitiva de facções, combate, monetização, mundo completo, persistência em produção, capítulos, NPCs complexos, pets, gamepasses, UI de loja, assets premium ou publicação pública do jogo. Não altere a visão criativa. Não iniciar GT-002 automaticamente até revisão/gate do GT-001.

## Entregáveis
1. Arquivos de código e graybox reproduzível ou instruções Studio detalhadas, com árvore de serviços/onde inserir cada peça; todos defaults em configuração.
2. RUNBOOK ou README de implementação com passos de instalação, iniciar jogo/2 clients, controles e reset; versão das ferramentas; como reproduzir build.
3. Relatório de QA para cada G01–G15 com PASS/FAIL/NOT RUN e evidência. Problemas, limitações e configuração de teste.
4. Atualize PROJECT_STATUS.md (estado real), CHANGELOG.md, BACKLOG subtarefas; materialize decisões significativas em DECISION_LOG.md. Não apagar histórico.
5. PR com referência GT-001, commit, explicação dos componentes, riscos, testes, instruções e próximo passo. Sem merge automático por alegação.
6. Se build não foi aberta/rodada: estado IMPLEMENTED_UNVERIFIED e solicite teste exato ao usuário. Se houver P0/P1, corrigir antes de expansão.

## Critério de aceite
A matriz G deve ser demonstrada e o sistema deve ser agradável o suficiente para o criador testar. Não confunda velocidade de desenvolvimento com qualidade. Entregue por etapa, sem reescrever o que funciona. A próxima tarefa terá as entregas e os upgrades apenas após validação do movimento.
