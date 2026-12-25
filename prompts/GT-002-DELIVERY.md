# GT-002 — Delivery Loop: contrato, carga e primeira progressão

**Estado PROPOSED / BLOQUEADO até gate GT-001.** O prompt é a preparação oficial para o próximo trabalho; não iniciar automaticamente enquanto o criador/QA não demonstrar GT-001 funcional em Roblox Studio. O primeiro prompt atual não deve ganhar escopo retroativamente.

## Leia/veja antes de qualquer alteração
CLAUDE.md, AGENTS.md, PROJECT_STATUS.md, GAME_DESIGN_DOCUMENT.md, systems/GRAVITY.md, systems/DELIVERY.md, systems/EQUIPMENT.md, systems/FACTIONS_PROGRESSION.md, systems/ECONOMY_MONETIZATION.md, development/TESTING.md, references/README.md e references/PRODUCTION_BRIEFS.md.

**Referências de imagem obrigatórias:**
- [REF-005 — delivery cargo](../references/boards/REF-005-delivery-cargo.png): A caixas/escala, C mochila UP, D mochila DOWN futura. B é referência para contratos futuros, não implementar três tipos complexos agora.
- [REF-004 — traversal gear](../references/boards/REF-004-gear-traversal.png): A gancho (proporção e carretel), D controle; B/C guia de identidade, não adicionar catálogo todo.
- [REF-008 — infrastructure](../references/boards/REF-008-gravity-infrastructure.png): A anel/segurança, B docking, D ideia de caixa presa e rota durante inversão.
- [REF-001 — UPtown city](../references/boards/REF-001-uptown-city.png): D central/esteira, C plataforma; referência de prop/layout, não mapa inteiro.
- [REF-009 — tools](../references/boards/REF-009-gravity-tools-combat.png): D evolução do controle, referência visual do primeiro upgrade; combate excluído.

Se não conseguir abrir PNG de fato, peça que o criador anexe as refs específicas. Não improvisar estética. As imagens guiam o acabamento de props no slice e futura versão de produção, mas um laboratório graybox GT-001 não precisa ser reconstruído. Realistic-stylized PBR, avatar blocado, escala e legibilidade testadas.

## Objetivo
Provar que o ato de entregar é divertido: contrato válido, pickup, carga física visual segura, travessia UP e DOWN, entrega, recompensa idempotente, uma melhoria perceptível; falha/recuperação sem soft-lock. Preservar serviço de fase e controle GT-001. Não implementar todos distritos ou monetização.

## Escopo e implementação
1. Verifique gate GT-001 e estado/commit real. Faça branch feature/gt-002-delivery-loop; reproduza a build anterior e registre regressão G relevante. Se P0 ou P1 impede, pausar e corrigir, não maquiar.
2. Central pequena: balcão de pickup, área de entrega com destino visível e sinalização. Ref REF-001 D, REF-008 B. Um slot de contrato ativo, oferta legível com tipo, destino e recompensa. IDs/config únicos; não depender de nome decorativo.
3. Um contrato comum por rota (uma curta, uma elevada, um retorno/descida se viável). Server state OFFERED → ACCEPTED → PICKED_UP → IN_TRANSIT → DELIVERED/FAILED/CANCELLED. Validar elegibilidade, proximidade, cargo, destino, dono, prazo quando aplicável. Resultados idempotentes, sem confiar no cliente.
4. Crie caixa e mochila inicial legíveis conforme REF-005 A/C; encaixe em avatar, amarração/attachments visual, estado lógico server. Versão de produção dos props segue quality gate; se precisar dummy para testar, declare e substitua apenas no gate visual. Não usar PNG como modelo 3D. No protótipo, evitar colisões/forças instáveis: caixa carregada pode ser visual anexada; solta recuperável em ponto válido.
5. Gancho básico baseado em REF-004 A (ferramenta fantasiosa com corda e carretel), comportamento de traversal limitado a valid target/range/LOS/cooldown e cap. Se gate/entrega exigir, mantenha âncora existente sem alterar arquitetura. Controle mobile e desktop, feedback contextual. Não introduzir arma, combate ou física extra.
6. Entrega válida aplica Credits e Reputation uma vez, status terminal, feedback. Falha/cancelamento/rejoin limpa estado/visual e permite novo contrato; sem perda de equipamento ou pagamento. Economia de sessão; documentar que persistência não existe se ainda não feita. Não comprar/vender Robux.
7. Loja mínima de teste com uma melhoria de alcance ou controle, REF-004 D/REF-009 D; custo/saldo server, ganho perceptível e cap. Parâmetros de tuning em config. Sem vários upgrades inúteis.
8. Tutorial no máximo instruções contextuais: pegar, segurar, soltar, entregar. A primeira entrega deve acontecer aproximadamente em 2–4min e upgrade 5–10min (hipóteses), sem espera ociosa. Medir, não inventar.
9. Teste matriz D01–D07 (D05 conforme persistência), G regressão, mobile, 2 clientes com entregas simultâneas. Reportar PASS/FAIL/NOT RUN, vídeo ou roteiro de gravação, issues P0/P1 e limitações.

## Critérios de aceite
- Uma pessoa pega carga autorizada e entrega com objetivo compreensível; usa inversão de modo deliberado em rota vertical.
- Caixa não duplica, não fica invisível/sem tocar, não se perde para sempre; falha recuperável e cancelamento seguro.
- Requisições simultâneas/replay e tentativa fora do destino não pagam.
- 2 jogadores independentes, mesma fase; um reseta ou desconecta, outro permanece funcional; UI clara e adaptada.
- Upgrade único modifica sensação sem quebrar alcance/cap/travessia; sem saldo negativo.
- Render/print dos props de produção com escala e comparação às refs (ou declare explicitamente graybox e issue de arte); não afirmar que viu imagem/render inexistente.

Entregue PR, código reproduzível, documentação, changelog, status/backlog e relatório de QA. Não começar seleção de facções, mapa final, PvP ou veículos antes de validar GT-002. A próxima tarefa será GT-003 somente após gate.
