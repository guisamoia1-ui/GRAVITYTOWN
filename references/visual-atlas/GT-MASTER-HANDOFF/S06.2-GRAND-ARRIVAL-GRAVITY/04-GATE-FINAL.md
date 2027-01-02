# Gate final — o que conta como terminado
Aprovação é do criador após jogar; o executor pode entregar candidata técnica, nunca autoaprovar visual nem publicar. Registro por critérios PASS/PARTIAL/BLOCKED/NOT RUN, evidência e limite; sem mascarar testes por roteiro. Salvar build novo, branch feature separada, logs, hashes, versão, commits por etapa; manter v0.31.0 intacta, sem merge main.
## Matriz
| ID | Teste / evidência | Gate |
|---|---|---|
| E01 | Novo usuário, sem test flag: I spawn, teste RAW, equipar, mover com estabilidade, sair para I_exit, atravessar sem teleporte e entrar ARRIVAL. Orientação, checkpoint, gravidade estável e flags corretas. | P0 |
| E02 | Voltar com perfil concluído; morte/quit/rejoin em cada segmento, CP válido, sem progressão duplicada. Novo + veterano simultâneos. | P0 |
| E03 | 5 câmeras no trajeto: I_spawn (altura avatar), I_exit, metade olhando frente, metade virando à esquerda, ARRIVAL olhando para trás. 16:9 desktop e 9:16/landscape touch. Coração/Palace/Instituto reconhecíveis, arco e abismo legíveis de lado, pelo menos 2 ilhas à esquerda identificáveis sem câmera forçada; validar terceiro se não obstruído. | P1 artístico |
| E04 | Travessia a pé em 15–25s aproximados, sem prompts longos, sem colisão escondida ou pulo compulsório, vista para os dois lados, guarda-corpo segura. Fase vira no meio e não derruba novato. | P0 |
| A01 | Antes/depois nos mesmos C01–C08 e nas 5 câmeras E03; separar render conceitual de captura. Arborização com folhas/galhos, grama em escala humana, transição natural e vegetação ao pé de construções, variação de materiais; céu sem brilho que queime o coração. | P1 artístico |
| A02 | 10s fixos de bosque, grama e pano/folha em HIGH vs FAST, sem câmera animada; depois caminhar sem scripts, ver transição de LOD. Rocha/água e ponte de baixo com personagem para escala. | P2 |
| A03 | Rota 10–15min de pessoa nova sem instruções: 3 destinos percebidos, 2 escolhidos espontaneamente (um alto, um inferior), ao menos 1 recompensa alcançada e retorno sem perda. Registrar onde ficou perdido/entediado; se ninguém disponível NOT RUN e bloquear aprovação humana. | P1 |
| G01 | Lab seis eixos: 30+ transições (ou todas as combinações distintas), 180°/90°, singular gaze, zero inversão de W/A/S/D; UP = teto no chão da tela, HUD fixo, cabeças coerentes. Sem frames de roll espúrio, resets ou input perdido. Teste RAW separado (câmera não faz cambalhota). | P0 |
| G02 | PC/touch/gamepad, zoom e câmera em corredor/árvore/arcos com 2 jogadores em campos opostos; retículo, aim, dash, gancho, SkyLine, combate, estabilidade, death/respawn, troca FAST, reduced motion. | P0 |
| G03 | G01–G04 da tabela de mapa, jogar os percursos nos dois sentidos e fases; cada descoberta só remunera uma vez; retorno claro; Arraia e rotas existentes intactas. | P0/P1 |
| R01 | Reexecutar unitários (baseline 446/447; discrepância Wards isolada), ENTRY, RETURN, LIVING, PARTY, LINES, ALOFT, STONES; reproduzir ou diagnosticar STONES intermitente. Sem regredir casos. | P0 |
| S01 | Campainha/sino/distortion/ascensão, som original autorizado e feedback visual audível; warning combat intacto. Sem som falso/ID quebrado. | P1 antes publicação |
| P01 | HIGH e FAST, cold start e warm: 3 passagens no mesmo hardware/rota S06.1 e nova I→ARRIVAL, p50/p95/p99/pior quadro, memória cliente e servidor separadas, draw calls/tri, carregamento por zona. FAST deve preservar silhueta e jogabilidade. | P1 |
| P02 | Alvo inicial desktop aquecido igual ou melhor que S06.1 (p95 até ~22–25ms), reduzir spikes de cold 36,6ms e atrasos de 15–40s; medir tempo até primeira ação/visual legível, sem ultrapassar picos de memória sem justificativa. FAST medir ganho real, não só sombra. | P1 |
| P03 | Telefone real, ao menos um aparelho modesto e outro médio quando disponíveis; 10 min com FAST, objetivo de 30 FPS estáveis (p95 ≤33,3ms como alvo, registrar p99/stutters), 2+ players; sem thermal crash; medir cenário de horizonte amplo. Emulador não é telefone. | P1 antes publicar |
| P04 | Rede/persistência reais e 3–4 jogadores de verdade quando possível, sem publicação/settings/gastos não autorizados. Se não houver infraestrutura, NOT RUN. | P1 antes publicar |

## Arte e performance não são inimigas
Não diminuir HIGH globalmente só para passar. Medir antes de mudar. Investir nos primeiros 30–200 studs e nos landmarks/skyline; LOD por distância/tamanho projetado, culling e pooling no client, coliders mínimos, textura atlas/paleta, geometria detalhada apenas perto, fade/histerese, nenhum loop por árvore. FAST retém mesma topologia, provas, layout e objetos interativos; simplificar sombra, vento/VFX/decorações, material e vegetação. Preload seletivo da primeira vista, evitar stop 2s enquanto carrega detalhes. Nada de renderers/hacks sem teste. As metas numéricas são alvos de produto, não promessas de desempenho em todo aparelho.

## Entrega para o criador
- Arquivo de build novo `GravityTown-GTM03S062-preview.zip` com .rbxlx + manifest e SHA; scripts fontes, assets originais, mapa/studs, licenças. Não publicar.
- Relatório de QA em `development/qa/GT-M03-S062-QA.md`, fotos numeradas (5 primeiras vistas + C01–C08, foliage, inverted route, HIGH/FAST), vídeo único honesto do trajeto real I→bridge→ARRIVAL→exploração com captura de jogo; trecho de inverter DOWN/UP/lateral no lab sem skip; nenhum frame de arte conceitual vendido como real. Destaque a falha, não repetir infinitas capturas iguais.
- `PROJECT_STATUS.md`, master progression e changelog: S06.2 candidata / WAITING-HUMAN. Se qualquer teste crítico falhou: explicar e não chamar perfeita/terminada. Não abrir S07 nem Ilha 2 até validação explícita.
