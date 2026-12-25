# Registro de decisões

Estados: BASELINE (direção aceita em conceito), EXPERIMENTO (a testar), ABERTO (sem decisão), SUPERSEDED (substituída). Uma baseline guia o projeto, não comprova implementação.

| ID | Estado | Decisão | Motivo |
|---|---|---|---|
| D-001 | BASELINE | GRAVITYTOWN é um RPG multiplayer Roblox de entregas e domínio da gravidade, com progressão vertical de simulator. | Identidade própria, loop claro. |
| D-002 | BASELINE | UPtown (ordem, heróis) e Downtown (rebeldes/vilões) fazem parte do mesmo universo; escolha inicial de facção. | Narrativa e rivalidade. |
| D-003 | BASELINE | Entregas são atividade econômica e narrativa principal; exploração e combate servem ao loop. | Não diluir o diferencial. |
| D-004 | BASELINE | Gravidade UP e DOWN sincronizadas por servidor, controláveis por equipamentos; arquitetura permanece fixa. | Fenômeno coletivo e legível. |
| D-005 | EXPERIMENTO | 60s DOWN + 60s UP, avisos dentro do ciclo, dia acelerado. | Preserva a fita em que a inversão ocorre às 18h e dura um minuto; testar ritmo, não fixar arbitrariamente. |
| D-006 | BASELINE | Sem PvP obrigatório em hubs e contratos comuns; PvP opt-in em zonas disputadas. | Evita griefing e permite progressão casual. |
| D-007 | BASELINE | Lados assimétricos em estética/contratos mas equivalentes em potencial de progressão. | Evita desequilíbrio de população/economia. |
| D-008 | BASELINE | Credits, Reputation e Gravity Parts: três recursos com propósitos distintos. | Economia legível. |
| D-009 | EXPERIMENTO | Potência, controle, ancoragem, gancho e capacidade de carga independentes; upgrades não eliminam decisões. | Skill + progressão. |
| D-010 | BASELINE | Monetização cosmética e vantagens moderadas de PvE/progressão podem existir; competição equilibrada. Itens essenciais acessíveis sem pagamento. | Comercialmente sustentável sem dominar PvP. |
| D-011 | BASELINE | Validação graybox vem antes de produção de arte e do mundo completo. | Reduz retrabalho. |
| D-012 | BASELINE | A estética original das fitas: aconchegante, retrô industrial, relógios, redes, corrimãos, comércio; Downtown contraste próprio. | Coesão audiovisual. |
| D-013 | BASELINE | Lore, nomes, personagens, cenários, música e arte próprios; inspiração temática sem recriar obras existentes. | Identidade e respeito a direitos autorais. |
| D-014 | EXPERIMENTO | Hubs, The Divide, distritos superiores/inferiores; mapa compacto no protótipo. | Mundo expansível e vertical. |
| D-015 | ABERTO | Título comercial definitivo, nomes finais, altitudes, valores de balanceamento, preço de produtos e limites de população. | Precisam de pesquisa/testes. |
| D-016 | ABERTO | Troca de facção após tutorial/segundo slot; progresso permanente separado por personagem e sem abuso. | Resolver antes de produção de persistência. |
| D-017 | BASELINE | Repositório como memória persistente; PRs/testes, status honesto, revisão com evidências. | Colaboração ChatGPT/Claude/criadores. |

Para nova decisão: data, autor/equipe, ID, contexto, alternativas, decisão, impacto, documentos afetados, status. Não alterar baselines silenciosamente.

## D-018 — BASELINE: referência visual obrigatória (2026-12-25)
Pedido dos criadores: buscar realismo de RPG preservando identidade estética Roblox e retroindustrial das fitas. Biblioteca original v1 em [references/README.md](references/README.md): 9 pranchas, 36 quadrantes. Usar conceito visual específico por asset antes da modelagem de produção, com ID, painel e caminho no prompt. Realistic-stylized é alvo de materiais/luz/arquitetura; personagens conservam proporção blocada Roblox. Otimização e gameplay determinam implementação, não copiar renders literalmente. Não expandir GT-001 ou iniciar features futuras antes do gate. A estética e quality gate são baseline; detalhes, nomes, medidas e modelos permanecem sujeitos à validação.
