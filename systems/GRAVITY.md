# Gravity & traversal — v0.1

Status: design contract; exact Roblox physics implementation and tuning not verified. GT-001 scope first.

## Player fantasy / rules
A cada ciclo coletivo o sentido da atração muda. Soltar-se de propósito permite viajar; agarrar-se evita ser levado. Fase DOWN atrai soltos para baixo e permite o jogo terrestre; fase UP atrai soltos para cima. Prédios, plataformas, corrimãos e redes ficam fixos. Apenas avatares/cargas/props autorizados são afetados; não inverta colisões, mapa ou câmera. DOWN beneficia a exploração profunda; UP eleva e permite retorno. Sem controle, o jogador progride pelo eixo mas não pode ignorar checkpoints/licenças. Fenômeno é previsível, não aleatório a cada jogador.

## Estado autoritativo
- Hipótese inicial: DOWN por 60s, UP por 60s; aviso começa aos 10s restantes e intensifica nos últimos 5s. Aviso é subestado visual, não muda aceleração antes da transição. Configurar durações para tuning, sem duplicar constants. Relógio diegético aproxima 18h durante a preparação; preserve um minuto UP. Não usar cronômetros independentes que driftam.
- Snapshot de servidor: cycleId, phase DOWN/UP, phaseStartedAt, phaseEndsAt, clock reference; replicação para clientes existentes, late join e respawn. UI deriva tempo remanescente, arredonda corretamente, não exibe negativo/duas transições. Sinais de áudio/visual uma vez por fase ID. Cliente não muda fase.
- Servidor habilita transição uma vez; testes incluem join em qualquer fase, pausa de replicação, atraso e troca simultânea. Uma única propriedade/serviço é fonte de verdade do estado. Não depender de loops concorrentes.

## Estados de movimento
| Estado | Comportamento | Saída |
|---|---|---|
| GROUNDED | caminhar/saltar em DOWN ou área estável | soltar, fase muda, perder contato |
| ANCHORED | preso a um ponto válido; sem ganho vertical livre | ação soltar, âncora destruída/invalidada, reset |
| FREE | força por fase e direção horizontal controlável | colisão segura, agarrar ou recover |
| TETHERED | puxado/controlado por conexão validada | soltar, chegar, timeout, invalidar |
| RECOVERING | breve proteção e retorno ao checkpoint válido | voltar a estado coerente com fase atual |
Estados são individuais e reconciliados no servidor; não coexistir ANCHORED e TETHERED. Limpar forças/conexões em morte, reset, personagem substituído, desconexão. Não prender câmera ou input em estado antigo.

## Inputs provisórios
- Desktop: movimento WASD, Jump normal quando permitido; interação/âncora contextual (ex. E), ação explícita soltar; gancho em fase posterior (apontar, lançar e soltar). Mobile: joystick, botões contextuais com ícones/labels; não exigir teclas.
- Gamepad futuro; evitar binds conflitantes com Roblox. Feedback: destaque de ponto ancorável, ícone preso/solto, alvo rejeitado com motivo curto; previsão legível da próxima inversão.
- Em voo: controle horizontal com aceleração limitada, amortecimento; velocidade sobe até cap por classe; não permitir teleporte/client force arbitrário. Fixar teto máximo e piso mínimo em sandbox, com retorno automático. Camera yaw/pitch normal; reduzir shake/flash; determinar comportamento ao tocar teto sem deixar avatar preso.
- Ancoragem: interação válida apenas em raio e linha de visão (ou marcação segura explicitamente configurada); server verifica proximidade e alvo autorizado. Fase UP não desafia a âncora; soltar transfere para FREE. Galhos/parede decorativa não são ancoráveis por acidente. Sem travar Roblox avatar permanentemente.
- Forças: escolher implementação consistente, sem múltiplas forças concorrentes; não depender de inverter globalmente o cenário inteiro. Considerar força por assembly/gravidade efetiva, massa, inércia, propriedade de rede e reconciliação; validar no Studio em vez de supor que uma API resolve. Impedir velocidade/posição impossível do cliente e tratar correção suave.
- Cargo: físico visual ligado ao jogador por estado lógico de posse, afetado quando solto; GT-001 usa props dummy. Não transformar cada detalhe do cenário em corpo solto.
- Queda: checkpoints por região/rota, recuperação sem apagar progressão. Sem dano inevitável na troca. Se o jogador ultrapassa limite, usa auto-resgate; não queda sem fim.

## Parâmetros iniciais (não catálogo final)
Duração DOWN/UP, warning, aceleração vertical, velocidade terminal, assistência horizontal, drag/frenagem, alcance e cooldown da âncora, min/max altitude, recovery delay, proteção de spawn. Todos em config compartilhada; servidor valida. Medir tempos de rota em studs reais, não fixar valores absurdos por altitudes narrativas.

## Gate GT-001
1. Dois ciclos completos sem drift/duplicação; dois clientes concordam com fase, e late join recebe fase.
2. Avatar ANCHORED permanece seguro, FREE se move coerentemente nos dois sentidos, respawn/soltar limpa estado. Teste controle mobile e desktop.
3. Alvos inválidos/repetição/requests distantes não ancoram.
4. Colisões, teto e limites não prendem ou lançam infinitamente. Recuperação segura mesmo em UP.
5. UI conta e avisa corretamente, sem spam.
6. Forças/NPC/props seletivas não afetam edifícios. Logs limpos.
7. Implementação descrita, parâmetros ajustáveis, teste documentado como PASS/FAIL/NOT RUN. Testes manuais em Studio se acessível; se não, estado não verificado.

## Questões de tuning
60/60 é divertido? Jogadores ficam sem ação? Quais acelerações/caps permitem alcançar a meta e voltar? Qual assistência para celular? Qual tempo ideal de recuperação? Experimento A/B manual ou playtest documentado, não assumir resultado.
