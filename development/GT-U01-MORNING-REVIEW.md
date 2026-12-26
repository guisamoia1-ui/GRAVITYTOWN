# GRAVITYTOWN — revisão da manhã (26/12/2026)

## Evidência e limites
Revisão de planejamento/direção do GitHub, não aprovação manual da build nem execução de testes. Consultados branches, PRs, commits, árvores, QA, runbooks, código/configuração de entrega e capturas `uptown-block.jpg`, `uptown-street.jpg`, `play-covered.jpg`. Os vídeos foram localizados, não reproduzidos nesta revisão. Os resultados de execução abaixo vêm dos relatórios do executor, não de uma nova execução independente.

| Marco | Branch | Commit de código | Build congelada |
|---|---|---|---|
| GT-001 | feature/gt-001-gravity-lab | baseline original preservada | build/GravityLab.rbxlx (158.679 bytes) |
| GT-002.B | feature/gt-002-execution-ready (PR #6) | 80eed8f + correção 7168662 | build/GravityTown-GT002.rbxlx (12.821.531 bytes) |
| GT-U01 | feature/gt-u01-old-uptown (PR #7, base PR #6) | 89699bc | build/GravityTown-GTU01-preview.rbxlx (21.739.401 bytes) |

Cabeças observadas antes deste commit: main a032abd; GT001 bb1ef56; GT002 branch 640daf7; GTU01 c89e9ed. Main intacta; PRs ainda abertos. Não mesclar agora. Builds existentes devem permanecer byte a byte intactas. SHA-256 reportados em [QA U01](qa/GT-U01-QA.md). Último handoff às 05:16 BRT: [relatório](qa/GT-OVERNIGHT-HANDOFF.md).

## Incidente de publicação / acesso
Criador relatou possível clique de terceiro numa autorização de publicação da GT-001 mobile depois da sessão noturna. GitHub não prova estado real de publicação Roblox: último relatório dizia que nada havia sido publicado, mobile físico e rede real NOT RUN. Estado atual: UNKNOWN, não concluir falha/sucesso, nem tomar clique de terceiro como autorização. Auditoria de leitura no Studio/Creator Dashboard: dono, experiência/universe ID, place ID, visibilidade, versão e hora, caminho da build, evidência de versão/hash se possível, link de jogo, motivo observado de acesso; se sem acesso, dizer exatamente o que falta. Não republicar, trocar visibilidade, editar permissões, apagar ou substituir experiência sem autorização explícita do criador. Se público inesperadamente, reportar imediatamente e propor correção para confirmação. Não colocar segredos ou imagens de informações pessoais no repo público.

## Progresso de verdade (QA do executor)
- GT002: Local/Upper/Return, uma carga, clip LOCKED, recompensa idempotente no servidor, reputação e Credits da sessão, Mk II 300/15% de controle lateral. Bug GT-001-B2 corrigido com regressão.
- GTU01: praça/torre, mercado, galeria, Tinker Row, terraço, pátio, mirante, ponte coberta, rede, cinco contratos, 15 moradores/corgi cenográficos. Regra memorável: coberto é seguro. Não há onboarding, diálogos, save, economia persistente ou áudio.
- 71/71 unitários + 153/153 verificações multicliente reportadas, entrada tardia, 60 FPS desktop limitado a 60, rebuild de hash idêntico reportado. Não confundir com validação física, rede real, jogo manual ou mobile. P1 mobile/rede permanece.
- Vista mais pesada 385k tris/450 draw calls, texturas 98 MB, cena monta em 6,6 s; aproximadamente 2x custo geométrico A. Não multiplicar bairros antes de medir/otimizar. Ver riscos de runtime EditableMesh e permissões/budgets publicados sem habilitar nada sem autorização.
- Mk II de 125 s para 51 s na rota roteirizada; preço fica 300 temporariamente até observar primeira sessão real. Local uma vez por fase; não abrir fazenda de recompensas. Espera de até 45 s em Roof 7: dar ação opcional, não mudar ciclo 60/60 sem dados.

## Direção visual observada
A galeria e a rua possuem linguagem convincente (arcos com pedra/tijolo, verde-petróleo, ferro/vidro, cobre, lanternas, placas integradas); a caixa LOCKED comunica a fantasia da entrega. O bairro visto de longe ainda parece uma pequena plataforma dentro de cenário repetitivo e simplificado; o horizonte, as nuvens maciças e a rede suspensa sem integração visual contrastam com o detalhe da rua. HUD disputa placas, excesso de lanternas amarelas/brilho e repetição de fachadas podem diminuir realismo. Não substituir a identidade original nem fazer mundo inteiro agora: melhorar enquadramento de entrada, silhueta e profundidade da vista, variação de fachadas e leitura do sistema; fazer a rede parecer infraestrutura útil preservando colisor/zona. Priorizar asset IDs de filmes originais e REF-U01, REF-001, REF-005, REF-008. Arte próxima com detalhe e distante com silhueta/LOD; nenhuma promessa de PBR ou asset upload. Referências não são garantia de performance.

## Decisão de produção
GT-004-U — First Shift + Mobile Readiness é candidato, autorizado para desenvolvimento quando o criador encaminhar o novo [prompt](../prompts/GT-004U-FIRST-SHIFT-MOBILE.md). Isso não equivale a aprovação dos gates nem à autorização de publicar. Base U01, branch nova, PR com base no U01, build C. Não recomeçar GT001/002. Primeiro turno guiado, vida local, melhorias visuais e redução do risco técnico. Prosseguir no trabalho local mesmo se mobile privado bloquear; não fechar P1 sem prova. Não começar U02, Downtown, facções, combate, save, veículos ou monetização. 
