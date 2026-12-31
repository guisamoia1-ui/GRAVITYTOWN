# GRAVITYTOWN — Entrega por ilha ao Claude
**31/12/2026 | prontidão da direção artística e dos prompts, não do jogo.**
Pasta exclusiva de referências: `references/visual-atlas/` na branch `feature/gt-visual-production-atlas`. Não mesclar esta branch no código ativo para obter as imagens. Leia em separado, por URL/ref, ou pelos arquivos locais que o criador fornecer, mantendo o checkout/candidato de implementação correto.

## Ordem de despacho
1. Esperar o Claude terminar a tarefa que já estava executando. Conferir de verdade a branch/commit, build, screenshots, vídeo, testes e o que ficou de fora. Não descartar o trabalho atual para partir do zero. Se ainda houver GT-RESET-01 incompleto, priorizar essa correção.
2. **Somente primeira ilha:** enviar [GT-ATLAS-01 — Gravity Town](01-GRAVITY-TOWN/CLAUDE-IMPLEMENTATION-PROMPT.md) e pedir que abra TODOS os arquivos da pasta, inclusive as cinco referências do [Instituto](01-GRAVITY-TOWN/GRAVITY-INSTITUTE/). Anexar a direção de iluminação, atlas, produção e material kit. Não enviar os oito comandos de implementar ao mesmo tempo.
3. Comparar o resultado real com as pranchas, revisar os gaps e aprovar ou pedir correção. Se ainda estiver parcial, corrigir essa ilha antes de abrir outra.
4. Depois de aprovada a anterior, enviar o próximo prompt individual, confirmando novamente o escopo, branch e base do candidato.

| Ordem | Pasta/prompt | Lei regional / identidade | Estado de autorização |
|---|---|---|---|
| 1 | [Gravity Town](01-GRAVITY-TOWN/CLAUDE-IMPLEMENTATION-PROMPT.md) | UP/DOWN vertical, Instituto aberto e capital de crescentes | revisar trabalho atual primeiro |
| 2 | [Verdant Crown](02-VERDANT-CROWN/CLAUDE-IMPLEMENTATION-PROMPT.md) | atração radial das raízes e árvore-mundo | despacho futuro |
| 3 | [Azure Sanctum](03-AZURE-SANCTUM/CLAUDE-IMPLEMENTATION-PROMPT.md) | convergência/empuxo dos corredores aquáticos e esfera do oceano | despacho futuro |
| 4 | [Sunfall](04-SUNFALL/CLAUDE-IMPLEMENTATION-PROMPT.md) | paredes opostas e atração horizontal | despacho futuro |
| 5 | [Tempest Veil](05-TEMPEST-VEIL/CLAUDE-IMPLEMENTATION-PROMPT.md) | correntes direcionais e vórtice | despacho futuro |
| 6 | [Frostveil](06-FROSTVEIL/CLAUDE-IMPLEMENTATION-PROMPT.md) | UP torna underside o piso e DOWN a rota exterior | despacho futuro |
| Em estudo | [Meridian / Mar Nulo](07-MERIDIAN/CLAUDE-IMPLEMENTATION-PROMPT.md) | baixa gravidade e corrente suave, fronteira celestial | **opcional; confirmar antes de implementar** |
| Ramo inferior | [Downtown](08-DOWNTOWN/CLAUDE-IMPLEMENTATION-PROMPT.md) | campos locais opostos em cavidade habitada | **despacho separado; não oitavo degrau** |

## Mensagem curta de despacho (adaptar ao caso)
Claude, primeiro leia o trabalho vigente e o candidate/branch atual, sem reset, e o AGENTS.md. As referências visuais estão na branch de design `feature/gt-visual-production-atlas`, em `references/visual-atlas/`. Abra o START-HERE-TOMORROW, PROFESSIONAL-LIGHTING, PRODUCTION_CONTRACT e MATERIAL-AND-MODULE-LOCK, mas **execute exclusivamente** o arquivo CLAUDE-IMPLEMENTATION-PROMPT.md da pasta [ILHA AUTORIZADA]. Abra todas as pranchas locais em tamanho completo. Preserve o candidato e sistemas já aprovados; produza mapa inteiro no escopo autorizado com sua gravidade própria, iluminação de nível profissional e evidências comparáveis. Não inicie as outras regiões. Não publique nem misture a branch de design com o código. O aceite exige resultado real e revisão do criador; não declare sucesso com conceitos ou graybox.

## Recursos
- [Catálogo das 47 pranchas](REFERENCE-CATALOG.md)
- [Padrão de iluminação profissional](PROFESSIONAL-LIGHTING.md)
- [Contrato visual e aceitação](PRODUCTION_CONTRACT.md)
- [Padrão de materiais/módulos](MATERIAL-AND-MODULE-LOCK.md)
- [Atlas e topologia](00-WORLD-ATLAS/)
- [Checklist de comparação de referência](PRODUCTION_CONTRACT.md)

Não abra futuros sistemas automaticamente. Os prompts detalham **alvos**, não confirmam novas features, estatísticas, poderes, receitas ou regras ainda em estudo. Reavaliar pós-candidato toda manhã; nenhuma tarefa está agendada para disparar sem autorização do criador.
