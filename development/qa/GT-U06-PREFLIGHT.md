# GT-U06 — preflight local de Uptown integrada

**Data:** 2026-12-27 · **Builds:** J, medida aqui, e K, que veio depois ([QA da J](GT-U05-QA.md) · [QA da K](GT-U06-QA.md) · [manifesto](../../build/BUILD_MANIFEST.md))
**O U-GATE não está aprovado.** Este documento mede o que falta. Só os criadores podem aprovar, e Downtown continua bloqueado.

## 0. O que a build K mudou (27/12/2026)
As seções 1 a 6 são a medida da **build J** e ficam como histórico. Esta seção diz o que mudou com a [build K](GT-U06-QA.md). **O U-GATE continua sem aprovação.**

| Assunto | Build J | Build K |
|---|---|---|
| Licenças | 2 | **5**, por distrito; travam trabalho, nunca ruas |
| Itens à venda | 1, por 300 Cr | **6**, 7.950 Cr ao todo, em seis balcões |
| Tipos de carga | 1 | normal, frágil, pesada e expressa |
| Missões | 12 | 13 e um capítulo de oito páginas |
| Dados de arte na entrada | 57,7 MB para todos | 23,8 MB; o resto por aproximação |
| Tempo até a última licença, por roteiro | não existia | 18,4 min sem comprar nada · 23,2 min comprando |

**O que continua sem teste, igual à J:** celular físico e 30 FPS · Data Store real · internet entre máquinas · jogador novo sem instrução · revisão dos criadores. São esses os itens que decidem o U-GATE; nenhum deles pode ser resolvido por mais código local.

**Ordem sugerida agora:** jogar a K com o [roteiro de 30 a 45 minutos](../GT-U06-RUNBOOK.md) → decidir ajustes → autorizar, ou não, uma publicação privada → celular e dados reais no mesmo dia → avaliar o U-GATE.

## 1. A cidade em números
| | |
|---|---|
| Bairros abertos | **16 de 16**, em cinco distritos |
| Contratos | 56: 5 no quarteirão fundador, 51 nos bairros novos |
| Missões com moradores | 12, uma delas passa pelos cinco distritos |
| Balcões | 35 |
| Ligações entre bairros | 22, todas a pé; 15 bairros com pelo menos duas. Tramshed tem uma só entrada |
| Volta por todos os bairros | 47 de 47 verificações, 511 s, nenhuma recuperação |
| Percurso mais longo | The True Hour, do observatório à torre do relógio: 1 min 57 s na gravação, 131 s no teste |

Nenhum bairro é cenário. O que ainda é fachada: casas sem interior e o horizonte além dos muros.

## 2. Critérios do U-GATE
Os critérios são os do [masterplan, seção 6](../../world/UPTOWN_MASTERPLAN.md).

| Critério | Local | O que falta |
|---|---|---|
| Cinco distritos ligados, com circulação, clientes, objetivo, volta segura e marco visível | **PASS** | Olhar dos criadores |
| Sem portais vazios vendidos como cidade | **PASS** | — |
| Jornada de novato inteira, sem administrador | **PASS** por roteiro (`GT004U`) | Um jogador novo de verdade |
| Progresso salvo, com saída e volta | **PASS** no armazenamento simulado (`GT005`) | Data Store real |
| Nenhuma moeda ou contrato explorável | **PASS** nas tentativas das suítes: longe do balcão, repetido, malformado, sem licença, dois jogadores ao mesmo tempo | Revisão independente antes do público |
| Dois jogadores sem atrapalhar um ao outro | **PASS** (`CROWD`) | Mais de três jogadores na mesma cidade |
| Arte coerente e cenas principais revisadas | Feita, sem aprovação | Revisão dos criadores |
| 30 FPS em celular | **NOT RUN** | Aparelho físico. No PC, 4 de 2.552 vistas passam do orçamento de desenho |
| Experiência privada pela internet, com entrada tardia e carga | **NOT RUN** | Publicar uma build nova, com autorização |
| Build reproduzível e vídeo de jogo real | **PASS** | Rodada de testes dos criadores |

## 3. Progressão
| O que o jogador tem | Hoje |
|---|---|
| Licenças | 2: a inicial e Certified Courier, que chega no fim do primeiro turno, em uns 3 minutos |
| Itens à venda | 1: Mk II, 300 Credits |
| Fazer cada contrato uma vez | cerca de 38 min só de caminhada, 8.730 Credits |
| Fazer cada missão uma vez | 2.120 Credits |
| Ganho típico, andando pelo caminho coberto | cerca de 265 Credits por minuto, entre 198 e 335 em oito de cada dez contratos |

**O que isso quer dizer.** O trabalho está equilibrado: nenhum contrato novo paga muito mais por minuto do que os outros, e as rotas longas não são punidas demais. Mas quem termina o primeiro turno já abriu tudo e, minutos depois, já comprou tudo. Falta para onde ir.

**Proposta, para os criadores decidirem** (nada disso foi feito):
1. Duas ou três licenças a mais, por distrito: jardins, porto e capital. Travam o *trabalho*, nunca as ruas, como já é regra. O sistema aceita novas licenças só com dados.
2. Itens que mudem o jeito de se mover ou de carregar, com preços entre 600 e 3.000 Credits.
3. Algo para mostrar aos outros: uniforme, caixa, placa com o nome do bairro preferido. Sem Robux nesta fase.

## 4. Riscos, do maior para o menor
| ID | Nível | Risco | Proposta |
|---|---|---|---|
| GT-001-T1, GT-U01-T1 | P1 | Celular físico nunca foi testado, e a cidade cresceu de 1 para 16 bairros | Primeiro teste a fazer. Medir FPS, memória e tempo de entrada em Clockgate, White Stairs e Roofline |
| GT-005-T1 | P1 | Dados reais nunca foram gravados | Roteiro pronto no [runbook](../GT-005-RUNBOOK.md) |
| GT-004U-P1 | P1 | Em uma experiência publicada, as malhas só aparecem com "Enable Mesh / Image APIs". Sem isso o jogador vê a versão simples | Decisão dos criadores: ativar, ou enviar os modelos como assets |
| GT-004U-T1 | P1 | Ninguém jogou sem conhecer o jogo | Três a cinco pessoas, sem explicação, gravando a tela |
| GT-U06-N1 | P1 para publicar | Cada jogador recebe a arte dos 16 bairros ao entrar: 58,6 MB, uns 20 MB comprimidos. O arquivo da build J tem 65 MB, contra 24,5 MB da C. O tempo de entrada em rede móvel é desconhecido | Medir no celular. Se for lento, enviar os modelos como assets, o que também resolve GT-004U-P1, ou entregar cada bairro quando o jogador se aproxima |
| GT-U06-E1 | P2 | O dinheiro não tem destino depois do primeiro item | Ver a seção 3 |
| GT-U06-L1 | P2 | Só existe uma licença além da inicial; todo o trabalho abre junto | Ver a seção 3 |
| GT-U02A-C1 | P2 | Poucas vistas do quarteirão fundador passam do orçamento de desenho | Reduzir a malha antiga do quarteirão |
| GT-U06-W1 | P3 | Tramshed tem uma entrada só | A High Line pode ser a segunda, quando for aprovada |
| GT-U01-S1 | P3 | A cidade não tem som | Produzir e enviar exige autorização |

## 5. Sistemas que ainda não existem
Previstos no [roadmap](../../PROJECT_ROADMAP.md) e **não** iniciados: veículos e carga pesada (GT-008), trabalho em equipe (GT-009), cargas especiais e recuperação (GT-007), capítulos da história (GT-012), facções e Downtown (GT-003, bloqueados pelo U-GATE), monetização.

## 6. Ordem sugerida
1. Os criadores jogam a build J no Studio, uns 30 minutos, com o [guia](../UPTOWN-ALPHA-RUNBOOK.md).
2. Autorizam, ou não, publicar uma build nova no place privado.
3. Teste em celular e com dados reais, no mesmo dia.
4. Decidem a economia e as licenças da seção 3.
5. Só então avaliam o U-GATE.
