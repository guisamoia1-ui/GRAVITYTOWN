# Player experience — UI, tutorial, acessibilidade e retenção

## Jornada inicial
1. Primeira entrada apresenta lado acima/abaixo, visual e duas escolhas com benefícios/estilo, não longas cutscenes. Confirmar escolha e spawn. Jogador mantém seu próprio avatar.
2. Caminhe até central, receba uma caixa pequena, primeiro destino visível. Uma entrega terrestre ensina pick-up e recompensa sem esperar o relógio.
3. Relógio anuncia UP; NPC aponta âncora/gancho. Em local seguro, segure e solte deliberadamente, suba ou desça a uma plataforma.
4. Complete primeira rota vertical, ganhe Reputation/Credits e explique uma melhoria. Se falhar, checkpoint e dica contextual.
5. Mostrar a cidade que ainda não pode acessar, licença/contrato claro e objetivo seguinte. Não inundar com janelas, loja ou popup de dinheiro.

## HUD mínimo
- Fase "GRAVITY UP IN 00:XX" durante DOWN; "GRAVITY DOWN IN 00:XX" durante UP/retorno. Sinal sem ambiguidade sobre estado atual; ícone seta e texto além de cor. Aviso 10/5s; sem flash exagerado.
- Contrato ativo: destino/indicador, cargo condition apenas se aplica, tempo se expressa. Sem spam de setas; ícone de interação quando necessário.
- Controle preso/solto e gancho válido, ação contextual; rejeição curta. Credits e Reputation próximos de compra/progresso, não cobrindo cena.
- Menus: contratos, equipamentos, reputação/rota e configuração. Strings em inglês inicialmente via chaves localizáveis; não hardcode texto disperso.
- Desktop e mobile com layout adaptável, botões tocáveis, joystick/câmera natural. Testar gamepad depois. Escala UI e texto legível, zonas de toque, contraste, reduzir movimento (shake, animações fortes), volume separado; sinais visuais para áudio. Não girar câmera automaticamente 180°.

## Retenção saudável
Curto prazo: primeira entrega ~2–4 min, primeiro upgrade ~5–10 min são hipóteses; primeira ação em menos de um minuto, sem espera ociosa. Médio: rota, licença, clientes. Longo: novos distritos, coleção de equipamentos, mistérios/VHS, eventos opcionais/coop/guildas. Sem necessidade de entrar diariamente para não perder itens conquistados; não prometer retenção sem playtests. Eventos e capítulos com oportunidade flexível. Não usar dark patterns, paid chance ou notificações falsas.

## Teste qualitativo
Pedir a iniciante identificar fase, escolher quando soltar, localizar destino, recuperar após falha e explicar próximo objetivo. Registrar tempo e confusões por tarefa, dispositivo, build, sem coletar dados pessoais. Feedback de vídeo: confirmar timestamp e evidência observável; distinguir bug, sugestão, ambiguidade de design e opinião. Priorizar bloqueios sobre polimento.
