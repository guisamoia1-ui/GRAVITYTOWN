# GT-M03-S06.2 — Grande Chegada / gravidade que vira o mundo
**Direção do criador, 02/01/2027 (Curitiba).** Handoff de produto + auditoria. Não é build, nem aprovação. S07, Ilha 2 e publicação continuam bloqueadas.

## Comece aqui, nesta ordem
1. [Auditoria de S06.1 e evidências](01-AUDITORIA-S061.md).
2. [Prancha V01 — Grande Chegada](boards/GT-S062-V01-GRAND-ARRIVAL.jpg), arte original conceitual, NÃO captura do Studio.
3. [Planta T01 — geometria e horizonte](boards/GT-S062-T01-ENTRY-PLAN.png), contorno e nodos extraídos do mapa real, adições propostas.
4. [Contrato espacial e primeiro minuto](02-ENTRADA-PONTE-E-DESCOBERTA.md).
5. [Contrato de câmera, movimento e exploração gravitacional](03-GRAVIDADE-JOGAVEL.md).
6. [Prompt definitivo de execução para Claude Code](PROMPT-S062-GRANDE-CHEGADA.md).
7. [Gate de aprovação e matriz de replay](04-GATE-FINAL.md).

## Base e hierarquia
- Candidata runtime: `feature/gt-m03-s061-island-one-final-standard`, HEAD auditado `bf900528b8ef3e7a2bfab7793c8b4bab3a67989e`, código declarado no QA `414b42f`, v0.31.0. Leia e confirme o HEAD local antes de alterar; se avançou, preservar as mudanças novas e registrar diff.
- Contrato S06.1 existente: [00-START-HERE](../S06.1-ISLAND-ONE-FINAL-STANDARD/00-START-HERE.md), [visão](../S06.1-ISLAND-ONE-FINAL-STANDARD/07-VISION-AND-NONNEGOTIABLES.md), [espaço](../S06.1-ISLAND-ONE-FINAL-STANDARD/04-SPATIAL-REFORM-AND-PLACEMENT.md), [addendum 08](../S06.1-ISLAND-ONE-FINAL-STANDARD/ADDENDUM-08-DISCOVERY-AND-GRAVITY-CAMERA.md). Este S06.2 complementa, não substitui todo o anterior.
- [Creature Forge — território](https://github.com/guisamoia1-ui/GRAVITYTOWN/blob/2f606e5f16390954e2a1f4c0c2631a970e2984bf/references/visual-atlas/CREATURE-FORGE/06-ISLAND-DISCOVERY-ZONING.md) e [câmera](https://github.com/guisamoia1-ui/GRAVITYTOWN/blob/2f606e5f16390954e2a1f4c0c2631a970e2984bf/references/visual-atlas/CREATURE-FORGE/07-GRAVITY-RELATIVE-CAMERA.md).
- **O desenho de entrada do criador é uma restrição espacial, não decoração:** I ao sul, ponte norte-sul, cidade à frente, visão das ilhas à esquerda. O vídeo anexado de 21,53 s é só referência de técnica de viaduto, não fonte de assets. Não fazer cópia do mapa do vídeo.
- A prancha é uma meta de composição e qualidade, não um layout alternativo: coordenadas/ordem de bairros do mapa técnico mandam. A prancha mostra temas genéricos no horizonte; a lista e as posições reais de `horizon.json` prevalecem. Se a ilha de floresta ficar à direita, não despachar cópia visual falsa à esquerda; preservar a geografia de destino.
- Acabamento localizado: não reconstruir outra vez as 17 áreas; atacar os pontos que falham a experiência. Todo novo trabalho fora da Ilha 1 é contrato reutilizável, não produção das outras ilhas.
