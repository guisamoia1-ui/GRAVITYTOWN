# Mundo vertical e distritos

**Ordem de produção (2026-12-26):** [UPtown First](UPTOWN_MASTERPLAN.md). Os cinco distritos da cidade superior serão produzidos primeiro, com expansão de cima concluída no escopo U-GATE antes de implementar Downtown. A tabela é visão final do universo, não mapa pronto.

Mapa proposto, nomes e alturas experimentais. Altitudes em metros fictícios para ambientação, não equivalência direta a studs. A geometria real será definida por distância de voo, visibilidade, streaming e escala do avatar.

| Região | Altitude de referência | Atividade |
|---|---:|---|
| The Zenith | +10000 | Região desconhecida, objetivo futuro |
| Sky Capital | +5000 | Metrópole, cargas luxuosas, tecnologia |
| Cloud Harbor | +2000 | Dirigíveis e portos de cargas |
| Hanging Gardens | +800 | Estufas, espécimes, carga frágil |
| Upper District | +150 | Telhados, Roof 7, pontes, estações |
| Old Uptown | +baixo | Spawn UPtown, mercado e central |
| The Divide | 0 | Rotas neutras e áreas de conflito voluntário |
| Scrapmarket | -baixo | Spawn Downtown, oficinas e central clandestina |
| Rust District | -150 | Fábricas, recuperações e passagens |
| Black Rail | -800 | Trilhos, corredores, contrabando e cargas |
| The Hollows | -2000 | Civilização profunda, tecnologia própria |
| The Abyss | -10000 | Mistério e objetivo futuro |

## Regras de level design
- Cada distrito apresenta silhueta distinta, NPCs/entregas próprias, vista de metas, plataformas seguras e checkpoints. Rota de retorno documentada sempre; o jogador não deve ficar preso fora da fase correta.
- Caminhos UP e DOWN são design intencional, com rotas equivalentes em ganhos por tempo; Downtown beneficia-se da descida no DOWN e usa UP para retornar.
- Redes e tetos bloqueiam saída não autorizada, mas pontos de lançamento abertos sinalizam onde subir/descer. Âncoras com destaque consistente; não usar superfícies falsas. Rotas alternativas reais e não meras decorações.
- Zonas: segura, PvE de risco e disputa opt-in. Contratos comuns nunca atravessam disputa por acidente. Spawn, checkpoints, classificação e limites explícitos.
- Todo mapa tem no mínimo: saída/entrada, destino, alternativas, leitura visual de fase, recuperação de carga, ponto de retorno; testar caminhos em ambas fases, inclusive queda e reset.
- Um único servidor/mapa compacto no protótipo; streaming/segmentação posterior com validação. Não usar teleportos arbitrários no core loop em vez da gravidade. Não renderizar milhares de detalhes antes de medir.

## Slice graybox
Arena GT-001 isolada: piso seguro, telhado/rede, plataforma acima, plataforma abaixo acessível, corredores, zona de queda e limite superior, pontos de ancoragem e objetos de teste. Escalas escolhidas por teste, não canonizadas. GT-002.B: 3 terminais e hero strip no lab existente. GT-U01 a GT-U06: cinco bairros superiores conforme masterplan, escala horizontal e vertical, circulação e gates. GT-003/dual factions fica para depois do U-GATE; a divisão e os bairros de baixo não são metas da próxima implementação.
