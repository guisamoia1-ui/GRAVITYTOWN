# Template obrigatório — criação de cena/equipamento/personagem

**Usar para produção de assets, nunca como autorização para começar fase bloqueada.** Se uma task exige graybox, preservar escopo. Leia CLAUDE.md, GDD, world/ART_DIRECTION.md, references/README.md, references/PRODUCTION_BRIEFS.md e references/VISUAL_QUALITY_GATE.md.

## Brief de criação
- GT-ID e gate:
- Asset ID estável / nome:
- Objetivo e função no loop:
- Imagem(s) obrigatórias (caminho completo no repo + REF-ID + quadrante A/B/C/D):
- Elementos visuais a preservar (silhueta, proporção relativa, acabamento, paleta, materiais, detalhes móveis, suporte de carga):
- Estilo: RPG realistic-stylized com materiais PBR e escala de avatar Roblox blocado. Original, não recriação de franquia.
- Variação de facção/tier e consistência com assets existentes:
- Tamanho relativo ao avatar, espaço de câmera/colisão, medidas finais a partir da build:
- Estados/animações necessários e attachments:
- Otimização, materiais/UV, LOD e teste de performance:
- Escopo excluído:
- Critérios de aceite:

## Prompt ao Claude
Abra de fato as PNGs no repositório/clone antes de começar. Analise os painéis exatos e diga quais características vai transferir. Não alegue visão se não puder ler imagem; peça anexo. Faça a primeira versão de produção já com acabamento, silhueta e linguagem do brief — não entregue forma primitiva genérica como modelo final. Um blockout temporário explicitamente identificado pode validar escala/física. Preserve o que já funciona. Use detalhe seletivo: qualidade de RPG realista, sem comprometer desempenho e estética Roblox, geometrias/pivôs/attachments encaixados. Não importar PNG como mesh nem copiar IP de terceiros. Não desenvolver feature fora do gate.

## Entregáveis e revisão
1. Asset fonte/implementação reprodutível, nome/versão e origem.
2. Render 3/4, laterais/costas conforme necessário, screenshot com avatar para escala.
3. Foto/screenshot da integração no ambiente com iluminação de facção.
4. Matriz de qualidade e testes PASS/FAIL/NOT RUN, limitações e comparação com refs.
5. Atualizar changelog, status, PR e docs relacionadas. Se a referência não cobre um aspecto, adicionar nova prancha ou brief original antes de modelar o objeto final. Não publicar material privado.
