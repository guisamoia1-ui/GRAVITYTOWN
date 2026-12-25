# Template de próximas tarefas e análise de evidências

## Prompt padrão
Você é o developer executor de GRAVITYTOWN. Leia CLAUDE.md, AGENTS.md, PROJECT_STATUS.md, DECISION_LOG.md, GDD, Backlog e docs relevantes. Trabalhe na tarefa [GT-ID], branch [nome], sobre commit base [SHA].
- Contexto e objetivo:
- Evidência (build, vídeo/print, timestamps, repro):
- Problema observado versus hipótese:
- Preservar sistemas/visuais:
- Requisitos funcionais:
- Escopo excluído:
- Dependências:
- Critérios de aceite enumerados:
- Testes/teste regressão e evidências:
- Docs/status/PR:
- Próxima ação sem avançar gate automaticamente:

## Review de vídeo/screenshots
1. Identificar versão da build e qual tarefa está em análise. Evidência observável: câmera, UI, velocidade, colisão, tempo; não inferir estado de servidor de um único print.
2. Classificar P0/P1/P2/P3, bug ou sugestão de design; listar passos de repro e esperado. Priorizar core loop e preservar o que está bom.
3. Comparar requisitos do repositório; distinguir hipótese ajustável de direção aprovada. Conferir se o relatório de testes corresponde à build mostrada.
4. Criar um prompt refinado com objetivos concretos e critérios, não "melhore tudo". Registrar feedback em issue ou histórico (sem dados privados, vídeos brutos públicos sem autorização).
5. Atualizar status, decisões, tarefa, QA e PR quando evidência permitir. Se não há prova de execução, NÃO afirmar implementado.

## Pull request
Resumo, GT-ID, contexto, arquivos, pontos de decisão, tests PASS/FAIL/NOT RUN, build/commit, imagem/vídeo autorizado ou passos, riscos, rollback, known issues e próximo passo. Revisar mudanças na base antes de integrar.

## Referências visuais obrigatórias em qualquer prompt de criação
- ID/painel/caminho de cada referência usada (ex.: references/boards/REF-004-gear-traversal.png, A para gancho).
- Abrir a PNG (se não possível, pedir anexo, marcar NOT VIEWED).
- O que preservar: silhueta, função visual, material, proporções, paleta, diferenciação e detalhes.
- O que adaptar: pivô, rig, collision/LOD, escala, desempenho, interações e testes; não transformar conceitos em funcionalidade não autorizada.
- Entrega visual: 3/4, laterais/costas, screenshot com escala e integração, comparação à origem, quality gate.
Consultar references/README.md e prompts/ART_ASSET_CREATION_TEMPLATE.md. Não expandir tarefa funcional já em execução só por incluir referências.
