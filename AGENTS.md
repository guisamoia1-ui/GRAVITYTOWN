# Contrato de desenvolvimento — GRAVITYTOWN

> **D-ART-04 — Living City / rota monumental (30/12/2026):** esclarecimento posterior do criador complementa FULL UPTOWN REBUILD; exige vias/rampas longas e largas chegando a destinos reais, escala de metrópole, NPCs circulando e reagindo à gravidade, entrega frágil com escolhas de rota e cuidado real. [Escopo obrigatório](world/GT-B02-LIVING-CITY-ROUTES.md). Usar WORLD-04/WORLD-01 como alvo de composição/arquitetura e preservar sistemas reais CargoRules/Crowd. Integrar ao bloco A, não abrir outro projeto nem pausar para outra aprovação. A expansão só conta se explorável; FULL REBUILD dos cinco distritos, B/C/D e gates existentes permanecem.

> **D-ART-03 — ESCOPO SUPERSEDENTE (30/12/2026): FULL UPTOWN REBUILD.** Criador exige quase um mapa novo, maior e integralmente reconstruído, não apenas um trecho exemplar. [Escopo obrigatório](world/GT-B02-UPTOWN-FULL-REBUILD-SCOPE.md). O bloco A de T2.A-X inclui TODOS os cinco distritos e bairros jogáveis Uptown; o piloto é só checkpoint interno. Redesenhar layout e ampliar área explorável, permitir mudança de coordenadas com migração/integridade. O antigo T2.B de propagação passa para A; não parar por aprovação de um trecho. B/C/D do BIG PROMPT continuam depois de A conforme prioridade e capacidade. Gate humano após candidata integrada; se parcial, informar cobertura real. Downtown global e release continuam pendentes.

> **D-PLAY-02 — direção de experiência noturna (30/12/2026):** novo feedback do criador: ampliar além de entregas; gancho universal em superfícies aptas, tempo/mini-mapa claros, prólogo de provas e afinidade antes da facção, revelação da Downtown em queda original, rivalidade por objetivos. [Especificação de produto](systems/GT-B02-EXPERIENCE-EVOLUTION.md) · [BIG PROMPT T2.A-X](prompts/GT-B02-T2AX-NIGHT-WORLD-EXPERIENCE.md). **A prioridade artística D-ART-02 continua;** executar A→B→C→D localmente sem aprovações intermediárias, uma candidata saudável, QA proporcional e evidência antes/depois. T2.B/T2.C e T3 continuam aguardando revisão humana. A transferência por Robux é hipótese comercial, não ativar compras; escolha inicial gratuita e consciente, sem punição por skill. Não publicar, mudar settings, gastar, DataStore real ou merge main.

> **D-ART-02 — revisão humana T1.5 / Fase 5 (29/12/2026):** a aparência do mundo foi **reprovada pelo criador** (redes-gaiola, pilares/flutuantes, falta de massa, skyline pobre, exploração sem atratividade). [Revisão](development/GT-B02-T2A-HUMAN-ART-REVIEW.md) · [Guia WORLD-04](references/GT-B02-WORLD-ART-DIRECTION.md) · [Despacho T2.A](prompts/GT-B02-T2A-VISUAL-REBUILD.md). Próxima tarefa READY após despacho: reconstrução macro Uptown visível + rota exemplar completa, passes de geometria/segurança/LOD, material/arquitetura, luz/atmosfera e integração. **Não escalar T1.5 globalmente**; não construir Downtown/Divide antes da validação T2.A e expansão Uptown. Preserve gameplay, D-ART-01, D-FAST-02, colisões, IDs e gates externos. Uma candidata local, evidência proporcional, nenhuma publicação/settings/gastos/merge. A revisão anterior não aprovou a arte. T2.A requer nova revisão humana do resultado.

> **D-FLOW-02 — Build T1.5 / Freedom of Movement (29/12/2026):** ao receber o despacho do criador, finalizar a T1 tecnicamente e executar [T1.5](prompts/GT-B01-T15-FREEDOM-OF-MOVEMENT.md) em branch descendente da candidata real, piloto local de corrida, gancho e uma rota de descoberta. Exceção explícita à espera de D-FLOW-01 somente para este piloto antes da revisão humana; nenhuma expansão global T2/T3, publicação, settings, gastos ou merge; D-FAST-02 e P0/P1 exigidos. Após T1.5, parar para revisão humana integrada T1 + T1.5.

> **D-FLOW-01 — corrida, gancho e descoberta (29/12):** [Gravity Flow & exploração vertical](systems/GT-B02-GRAVITY-FLOW-EXPLORATION.md). Direção do criador: corrida expressiva, mobilidade rápida, ampla liberdade de escalada por gancho e mundo desejável de explorar. Não interromper/ampliar T1 em curso; validar primeiro slice e iniciar protótipo de gancho no começo de T2 após revisão humana. Detalhes são hipóteses de teste; preservados D-ART-01, D-FAST-02, física, cargo e gates externos.

> **D-ART-01 — Visual Canon Lock (aprovação explícita do criador, 29/12):** as três pranchas GT-B01 são o alvo artístico oficial obrigatório, não inspiração livre. [Regra de produção e aceite](references/VISUAL_CANON_LOCK.md). Reproduzir a identidade, composição, arquitetura, paleta, materiais, iluminação, acabamento, HUD e movimento com fidelidade máxima em 3D jogável; não tratar como imagem estática ou prometer igualdade de pixels. T1 produz área exemplar, T2 escala após feedback. D-EXPERIENCE-01/D-FAST-02 e gates externos mantidos.

> **D-EXPERIENCE-01 — direção pós-S, Fase 5 (29/12):** fases 1–4 candidatas locais implementadas. T1/GT-B01 é **Experience First**: sensação de movimento, entrega satisfatória, HUD/minimapa real e terminal hero slice. [Prompt T1](prompts/GT-B01-T1-PLAYABLE-EXPERIENCE.md) · [Experience Bible](systems/GT-B01-EXPERIENCE-BIBLE.md) · [Referências originais](references/PHASE5_EXPERIENCE_BOARDS.md) · [Auditoria S](development/GT-W-REVIEW-BETA-EXPERIENCE.md). Execute após despacho, em branch local isolada sem aprovações de microtarefas; faça T1 e espere breve revisão humana antes de escalar ilhas/arte (T2) e QA final (T3). U/D/W-GATE externo pendente, sem publicar/configurar/gastar/merge main. D-FAST-02 mantido; agrupar cenas desde início.

> **D-FAST-02 / D-WORLD-01 — direção atual, após P (29/12/2026):** fases 1–3 implementadas localmente; próxima fila **Q–S World Alpha**, autorizada para execução local isolada após o despacho do criador, sem revisão intermediária. [Despacho](prompts/GT-W-AUTONOMOUS-Q-S-WORLD-ALPHA.md) · [Padrão enxuto](development/PRODUCTION_EFFICIENCY_V2.md) · [Revisão P](development/GT-D-REVIEW-WORLD-ALPHA.md). Prevalece sobre esperas de gate para início local de Q–S e cadência antiga de QA/vídeos/builds. U/D/W-GATE externos pendentes; não publicar, settings/API, DataStore real, gastos, merge main ou exclusão. P0/P1 crítico local bloqueia dependência. Um ZIP final, vídeo curto se viável. Fase 5 T+ ainda não iniciada.

> **D-FAST-01 / D-NIGHT-02 — direção vigente 29/12/2026, após L:** ao receber o despacho direto do criador, executar M–P em branch local isolada, sem aprovação intermediária. [Despacho da noite](prompts/GT-D-AUTONOMOUS-M-P-OVERNIGHT.md) · [QA proporcional](development/PRODUCTION_EFFICIENCY_STANDARD.md). Substitui a exigência histórica de esperar U-GATE para *iniciar código local* de Downtown e a exigência de QA/vídeo/binário extensos por microbuild. U-GATE real continua PENDENTE; não autoriza aprovar/promover/publicar jogo, main, settings/API, DataStore real ou gastos. Não pedir permissão durante a fila; pular ações externas e registrar NOT RUN, respeitar P0/P1. Um checkpoint integrado + um vídeo final curto, preserve masters e A–L. Leia L e docs mais recentes.

Aplicável a Claude, ChatGPT, humanos e quaisquer ferramentas que trabalhem neste repositório.

## Missão e papéis
- A MISTERS Studio (criadores) é proprietária da direção e aprova mudanças fundamentais; testa builds no Roblox Studio e fornece gravações/screenshots.
- Claude é responsável por execução e implementação, integração de sistemas, código, assets próprios, testes e relatórios.
- ChatGPT atua como direção de game design, especificação, planejamento, revisão crítica e manutenção documental com base no repositório e nas evidências recebidas.
- Nenhum agente deve alegar acesso contínuo, testes que não executou, resultados não medidos ou comunicação automática entre chats. O GitHub é o mecanismo de sincronização; a equipe deve compartilhar links de commits, PRs e evidências.
- Não recriar personagens, layouts, enredos ou assets de obras existentes. As inspirações são abstratas, não uma licença para copiar.

## Antes de trabalhar
1. Leia PROJECT_STATUS.md, DECISION_LOG.md, GAME_DESIGN_DOCUMENT.md, a tarefa no BACKLOG e os documentos relacionados. Leia CLAUDE.md.
2. Confira branch, commit, estrutura e instruções existentes. Não sobrescreva trabalho de outro colaborador; não force push.
3. Identifique requisitos aprovados, parâmetros experimentais e pendências. Proponha alternativas quando houver conflito, sem decidir silenciosamente mudanças de visão.
4. Informe qual tarefa foi selecionada, escopo, dependências, entregáveis e plano de teste.
5. Use branch feature/gt-XXX-descricao ou fix/gt-XXX-descricao. PRs pequenos, nenhuma tarefa concluída apenas pelo texto de um prompt.

## Definition of Done
- Critérios de aceite da tarefa demonstrados, não apenas código escrito.
- Estado de jogo autoritativo no servidor onde necessário; cliente não decide dinheiro, reputação ou dados persistentes.
- Reentrada, respawn, desconexão, falha, transições do ciclo e multiplayer revisados quando pertinentes.
- Testes executados e resultados (pass/fail/not run) registrados; se Studio indisponível, não chamar de concluído, listar passos manuais.
- Logs sem erros inesperados, sem loops de física descontrolados, sem duplicação de recompensas, sem travamento da câmera.
- Código e documentação consistentes, sem segredos/personal data, sem recursos copiados.
- Relatório de entrega com versão, commit/PR, arquivos, testes, mudanças, limitações, riscos e próximo passo.
- Atualizar PROJECT_STATUS.md e CHANGELOG.md quando houver progresso real; registrar decisão material em DECISION_LOG.md; preservar histórico.
- Toda alteração de design aprovada deve ser rastreável ao documento canônico. Valores de tuning não são garantias.

## Gestão de trabalho
Status permitidos: PROPOSED, READY, IN_PROGRESS, BLOCKED, IMPLEMENTED_UNVERIFIED, VERIFIED, DONE. DONE exige integração e evidência. Builds incompletas ficam claramente identificadas.

Se encontrar um problema, registrar repro (build, dispositivo, preparação, passos, esperado, observado, severidade), hipótese e solução; não confundir evidência com hipótese. Prioridade P0 (não jogável, perda de dados, segurança), P1 (bloqueio importante), P2 (polimento), P3 (ideia). Corrigir P0 imediatamente antes de expansão. Evitar ciclos intermináveis: agrupar feedback por gate, corrigir regressões e não parar o projeto para alterações cosméticas enquanto o loop não foi validado.

## Escopo e responsabilidade
Não publicar experiência, monetização real, instalações pagas, alterações de visibilidade/permissões ou remover assets sem autorização específica. Não executar ações fora do escopo da tarefa. Não incluir pagamentos aleatórios, técnicas manipulativas ou bloqueios competitivos por dinheiro. Proteger o jogador e os dados.

## Política visual obrigatória (v1)
Toda tarefa de asset/cenário/personagem/equipamento deve incluir ID/caminho/quadrante de imagem de [references/REFERENCE_CATALOG.md](references/REFERENCE_CATALOG.md), além do brief e quality gate. Abrir o arquivo visual real, não fingir acesso. Se faltar referência, criar/registrar conceito original ou solicitar imagem específica *antes* de produzir arte definitiva. Preparar primeira versão artística com silhueta, materiais, proporções, detalhes, iluminação e animação adequados ao alvo RPG realistic-stylized/Roblox. Graybox de mecânica é exceção explícita e temporária, não entrega de arte final. Registrar comparação da build/asset às refs, escala, material, recursos e testes. Referências não substituem arquitetura funcional nem licenças. Não redistribuir imagens/arte de terceiros não autorizadas; links de crédito podem complementar.


Atualização v1.1: para objetos/cidade vistos nas fitas originais UPtown, [VHS_UPTOWN_CANON.md](references/VHS_UPTOWN_CANON.md) é referência primária. Use ID VHS/timecode e abra o still, além de pranchas complementares por quadrante. Filme é ficção, não evidência técnica. Priorizar segurança/legibilidade/performance, auditando fonte original quando disponível. Não ampliar gates nem republicar vídeos completos sem autorização.

## D-SCALE-01 e D-AUTO-01 — Functional Complete First
Leia [padrão escalável](development/SCALABLE_PRODUCTION_STANDARD.md), [política de assets](development/REPOSITORY_ASSET_POLICY.md) e [fila autônoma Uptown](prompts/GT-UPTOWN-AUTONOMOUS-FUNCTIONAL-ALPHA.md). Priorize loop completo, continuidade, extensibilidade/IDs/config, dados, multiplayer e UX essencial; refinamentos P2/P3 em lotes. Quando o criador enviar o prompt, produza candidatos locais sucessivos sem aguardar revisão estética; validação de release e autorizações externas permanecem obrigatórias. Não crie conteúdo Downtown antes de U-GATE. Vídeos reais no chat primeiro, preservação histórica e registro; ver archive/log. Nunca sobrescrever status mais recente.


## D-K-01 — candidato K
Próximo escopo após J: [prompt](prompts/GT-U06-BUILD-K-FUNCTIONAL-COMPLETION.md), [design](systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md), [REF-K01](references/boards/REF-K01-uptown-equipment.png). Nenhuma aprovação de U-GATE, publicação, Downtown ou Robux. Progressão tranca trabalho, não rua; gear opcional de Credits; testes externos não inferidos. Preservar J e arquivo audiovisual.


## Handoff 28/12 — direção pós-K: Build L e fases 3–5 (planejamento)
**Build K revisada documentalmente** ([revisão](development/GT-U06-K-DIRECTION-REVIEW.md)). [Prompt de execução L](prompts/GT-U07-BUILD-L-UPTOWN-GATE.md) e [fila de produção M–T+](development/PHASES-3-5-PRODUCTION_PLAN.md) são o despacho corrente da direção após K. L é uma candidata curta de estabilidade e fechamento de Uptown; não uma expansão estética. Ao receber o prompt do criador, reconciliar docs com a branch de execução mais recente. Candidata local K não equivale a U-GATE aprovado. Validar rede, aparelho físico e storage em ambiente privado autorizado e obter aprovação explícita antes de construir Downtown. Fase 3 M–P, fase 4 Q–S e fase 5 T+ são planejamento; não declarar implementados. Preservar conteúdo/arquivos anteriores e não tocar main, publicar ou alterar permissões/dados sem autorização específica.
