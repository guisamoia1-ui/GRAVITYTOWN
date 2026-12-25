# Visual Quality Gate — referência → asset → gameplay

Aplicável ao estágio de produção artística, não ao graybox GT-001. Objetivo: evitar qualidade genérica e refino sem direção, sem sacrificar estabilidade e desempenho.

## Antes de modelar (visual brief)
- ID do asset/GT-ID, função e uso, imagem(s) exata(s) e quadrantes, leitura visual obrigatória, paleta/materiais, detalhes/pontos móveis, escala comparativa com avatar e cenário, estados, colisão/attachments, LOD/tuning, escopo excluído.
- Conferir imagem real (se não disponível, reportar NOT VIEWED e pedir anexo). Resolver inconsistência entre pranchas pelo GDD e ART_DIRECTION, registrar escolhas. Se faltou referência específica, fazer concept original e registrar antes da modelagem final, não inventar objeto genérico.
- Criar batch de peças coerentes, mantendo identidade. Um graybox para validação funcional/documentado é permitido; não confundir com primeira versão de produção.

## Checklist de revisão de modelo
| Critério | Evidência |
|---|---|
| Silhueta e função | vista 3/4, distância normal de jogo e comparação com quadrante |
| Materiais realistas estilizados | close de madeira/metal/tecido e luz no mundo, sem excesso de bloom |
| Proporções | avatar Roblox de escala, encaixe, espaço de câmera e manobra; vistas de costas/lado |
| Geometria e pivôs | partes móveis e attachments claros, colisão simples, collision groups/tags corretos |
| Variações de facção/tier | equivalência funcional e diferença de materiais/identidade, evolução perceptível sem exagero |
| Estados visuais | dock, anchor, free, carry, unpack, damage quando aplicável; não insinuar mecânica não implementada |
| Acessibilidade e gameplay | leitura mesmo sem cor/áudio, estado claro e sem microdetalhe que confunde |
| Performance | medir em Studio, perf test mobile e multiplayer quando aplicável, orçamento definido por teste |
| Origem/licença | original/autorizada, sem ativos copiados; referência e versão documentadas |
| QA | PASS/FAIL/NOT RUN e evidência, não chamar render de prova de física |

## Entrega ao repositório
Nome estável de asset, arquivo fonte permitido e ID, render/screenshots autorizados (não dado privado), referências usadas, material/LOD/pivô/attachments, versões, erros, teste e próximo passo. Separar /references (ideia) de assets jogáveis (implementação); não carregar pranchas no place. Se código visual/asset faltar, declarar. Não reescrever GT-001 para encaixar arte; a revisão só tenta garantir o próximo estágio.
