# Economia e monetização

> **D-PLAY-02 (30/12):** proposta de transferência de facção após lock por Robux é hipótese comercial a validar; [especificação](GT-B02-EXPERIENCE-EVOLUTION.md). Escolha inicial gratuita e consciente; não vender erro inicial, reputação, poder ou escolha de lado. Apenas mock Studio desativado por padrão se houver capacidade; preço e compra reais não autorizados, considerar alternativa conquistável. As demais regras de equilíbrio permanecem.

**Status:** hipótese de design, sem vendas reais antes de autorização e análise das regras Roblox vigentes. Não fixar preços em Robux neste documento.

## Três recursos
Credits: moeda de contratos, upgrades e equipamentos. Reputation: progresso de facção, rank/licenças; não comprável. Gravity Parts: recursos de missões especiais/exploração e crafting futuro. Garantir propósito de cada recurso; não adicionar moeda sem justificar.

Payout = base de template + bônus validados de risco/qualidade/tempo/coop. Definir caps e evitar negativos/overflow. Só servidor calcula/credite. Exemplo de tuning sandbox, não economia final: 100 Credits entrega básica, 125–150 entrega vertical (tempo/risco medidos), 300 primeiro upgrade; alterar a partir de ganhos por minuto e conclusão. Tabela de números do code config é fonte única; não confundir exemplo com requisito. Evitar multiplicador sobre multiplicador ilimitado. Sem comprar Reputation, vantagem PvP ou progresso narrativo obrigatório. Cargas fracassadas sem prêmios duplicados.

## Sinks e equilíbrio
Compra incremental (âncora/gancho/controle/capacidade), craft, cosméticos. Nenhuma taxa obrigatória que torne falhar punição econômica extrema. Balanço entre facções: mediana Credits/min, rep/min, sucesso/falha e tempo de rota por tier; observar custo do primeiro upgrade (alvo ~5–10 min no slice) e novos distritos. Se uma rota domina, corrigir a diferença de risco/tempo ou prêmio, não nerfar aleatoriamente. Ajustar inflação e caps antes de lançamento.

## Monetização: portfólio planejado
| Produto | Classificação | Limites propostos |
|---|---|---|
| Uniforme, mochila, VFX, emblema, decoração de sede | Cosmético | nenhuma alteração de colisão, legibilidade/atributo |
| +1 slot extra de carga | vantagem PvE | limite de capacidade/controle, pontos equivalentes acessíveis por progressão |
| Boost de Credits PvE (ex. +25%) | pay to progress | cap, sem rep ou pontuação competitiva; valor experimental |
| Equipamento antecipado | pay to progress | item também atingível grátis; teto igual no PvP, não vender indispensável |
| Premium/VIP | conveniência e cosmético | transparência, sem fila de prioridade que impede jogar |
| Private server futuro | conveniência social | sem farm privilegiado injusto ou isolado do progresso validado |

Pay to win moderado no sentido de produtividade/velocidade econômica PvE pode ser avaliado, não vitória comprada. Modelo evita gear dominante e compra de pontos de facção, vantagens exclusivas em combate/ranking, compras aleatórias pagas, perda de compras por morte, venda de rerolls compulsivos e pressão. Sem caixas pagas ou timers enganosos; preço, benefício e duração claros.

## Implementação posterior
Compra validada por mecanismos autorizados da plataforma; receipt/entitlement process idempotente, lidar com reconnect/retry, cancelamento, falha, dados offline; nunca aceitar "comprei" declarado pelo cliente. Não ativar Marketplace, testar dinheiro real ou preços sem autorização. Checar documentação e políticas atuais quando implementar. Não adicionar monetização ao GT-001/GT-002.

## Métricas e gates
Conseguir jogar sem pagar, equilíbrio competitivo testado, compreensão de produtos, compra segura, nenhuma perda/duplicação e transparência. Não inferir conversão sem lançamento/telemetria. Reavaliar pay-to-progress se distorcer progressão ou reputação.
