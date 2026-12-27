# GT-U05 — QA de Sky Capital e a integração local de Uptown (build J, candidata local)

**Data:** 2026-12-27 · **Código testado:** `c4dfa43` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW, candidata local. **Não publicada.** Com ela, os 16 bairros de Uptown existem, se ligam a pé e pagam trabalho. **O U-GATE não está aprovado:** só os criadores podem aprová-lo.

| Build | SHA-256 |
|---|---|
| **J** `build/GravityTown-GTU05-preview.rbxlx` | `d13ff1581d6b5892c8f4962eaf8c9966a55e665a53d58206475d568322c66ed5` |
| as anteriores e `GravityLab` (intocadas) | [manifesto](../../build/BUILD_MANIFEST.md) |

**NOT RUN, e sem aprovação:** celular físico · Data Store real · gamepad · experiência publicada · jogador novo sem instrução.

## 1. O que dá para fazer agora
| Bairro | Entradas | Trabalho | Missão | Atalho da gravidade |
|---|---|---|---|---|
| White Stairs | de Apothecary Walk, pelo Capital Lift; de Riggers' Rest, pelo White Lift | Calming Salts, Banner Rope, Petition, Morning Letters, Sky Letter, Duty Returns, Sealed Summons | Three Seals | Capital Lift, White Lift |
| Archive Hill | de White Stairs; de Observatory Quay | Closed Files, Catalogue Cards, Copied Charts | The Old Hours | Page Lift |
| Observatory Quay | de White Stairs; de Archive Hill | Lens Case, Night Log, Star Tables, The True Hour | The Whole City | Meridian Lift |

- **Duas rotas para a capital:** pelos jardins e pelo porto. Cada distrito tem agora pelo menos duas ligações.
- **O circuito final** é The Whole City: começa no observatório, passa por Roofline, Millrace, os jardins, o porto e a praça do relógio, e volta.
- **The Old Hours** responde ao pacote sem endereço que o Tramshed guarda desde a build G.

## 2. Testes automáticos
| Verificação | Resultado |
|---|---|
| Unitários | 165 de 165 |
| `WARD WHITE_STAIRS` · `WARD ARCHIVE_HILL` · `WARD OBSERVATORY_QUAY` | 68 de 68 · 43 de 43 · 50 de 50 |
| Os outros 12 bairros com suíte `WARD`, repetidos no arquivo final | Roofline 32 de 32 · Tanner's Steps 33 de 33 · Chimney Row 32 de 32 · Kite Green 32 de 32 · Tramshed 59 de 59 · Millrace 43 de 43 · Glasshouse Terraces 44 de 44 · Apothecary Walk 36 de 36 · Waterstair 42 de 42 · Long Pier 49 de 49 · Riggers' Rest 41 de 41 · Bonded Stores 41 de 41 |
| `CROWD`, dois jogadores no mesmo lugar | 9 de 9 |
| `TOUR`, todos os bairros abertos a pé | 47 de 47: os 16 bairros visitados em 511 s, sem recuperação |
| `GT005` · `GT004U` · `GTU01` | 35 de 35 · 37 de 37 · 26 de 26 |
| `GT002LOOP` · `GT002ART` · `GT001` · `TAPS` | 52 de 52 · 29 de 29 · 46 de 46 · 8 de 8 |

A suíte `WARD` usa dois clientes e um terceiro que entra tarde. Ela cobre recusa sem licença ou de longe, pagamento único com pedidos repetidos, mensagens malformadas, missões passo a passo, caminhada de ponta a ponta sem recuperação, pontos de borda com a gravidade virando no meio e retorno ao checkpoint do bairro a partir do ponto mais distante. A suíte `TOUR` leva um entregador a pé a cada bairro aberto e de volta ao começo.

## 3. Entregas medidas, a pé e seguindo o guia
| Contrato | Tempo | Paga |
|---|---:|---:|
| Calming Salts, de Apothecary Walk a White Stairs | 40 s | 230 Cr |
| Banner Rope, de Riggers' Rest a White Stairs | 35 s | 200 Cr |
| Petition | 11 s | 100 Cr |
| Morning Letters | 28 s | 130 Cr |
| Sky Letter, de White Stairs ao observatório | 41 s | 210 Cr |
| Duty Returns, de White Stairs a Bonded Stores | 56 s | 280 Cr |
| Sealed Summons, de White Stairs ao Dispatch | 79 s | 360 Cr |
| Closed Files, de White Stairs a Archive Hill | 19 s | 140 Cr |
| Catalogue Cards | 20 s | 100 Cr |
| Copied Charts, do arquivo ao observatório | 25 s | 150 Cr |
| Lens Case, de Long Pier ao observatório | 74 s | 340 Cr |
| Night Log | 8 s | 80 Cr |
| Star Tables, do observatório a Archive Hill | 23 s | 150 Cr |
| The True Hour, do observatório à torre do relógio | 131 s | 420 Cr |

Nenhuma precisou de recuperação. O marcador se afastou no máximo 3 studs do caminho mais curto.

## 4. Custo de desenho
2.552 vistas ao nível dos olhos nos 16 bairros, qualidade HIGH, limite de 300 desenhos e 400 mil triângulos.

| Bairro | Vistas | Média de desenhos | Pior vista |
|---|---:|---:|---|
| White Stairs | 344 | 95 | 268 desenhos · 399,4 mil triângulos |
| Archive Hill | 160 | 86 | 249 desenhos · 352,8 mil triângulos |
| Observatory Quay | 152 | 63 | 260 desenhos · 359,0 mil triângulos |

Nenhuma vista dos três bairros novos passou do limite; a praça de White Stairs fica rente a ele. Quatro vistas da cidade passaram, todas dentro do quarteirão fundador (GT-U02A-C1): a mais cara em desenhos tem 315, e a mais cara em triângulos, 428,9 mil. Na build I eram cinco, até 446,7 mil.

**Dados na entrada:** a arte da cidade ocupa 58,6 MB dentro do arquivo, uns 20 MB comprimidos. Cada jogador recebe tudo ao entrar, mesmo que só visite um bairro (GT-U06-N1).

## 5. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| Quatro contratos não tinham fala de quem recebe: Star Tables, The True Hour, Sealed Summons e Duty Returns | Falas escritas. O teste unitário que os acusou já existia |
| O checkpoint da escada das estrelas encostava na rua do guia | Recuado |
| **Janelas duplicadas:** a parede acima de cada loja era desenhada com duas fileiras de janelas desencontradas. Existe nas builds F a I (GT-U05-V1) | O gerador desenha uma só. Vale para todos os bairros |
| Duas vistas da praça da capital passavam do limite de triângulos (412 e 427 mil) | Jardineiras com menos plantas e mais cheias, na cidade toda, e janelas retas em um tipo de casa branca. A pior vista caiu para 398,9 mil |

## 6. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-001-T1 · GT-005-T1 · GT-004U-T1 | P1 | Celular físico, Data Store real e jogador novo sem instrução: NOT RUN |
| GT-U02A-C1 | P2 | Vistas do quarteirão fundador acima do limite de triângulos |
| GT-U02A-C2 | P2 | Tempo de montagem da cidade em celular: desconhecido |
| GT-U02B-Q1 | P3 | Falha rara no teste do convidado, sem causa provada |

## 7. Vídeo
[Registro](../PROGRESS_VIDEO_LOG.md): tomada única, sem cortes, conduzida por roteiro. Não é um playtest manual.

| | |
|---|---|
| ![Capital Lift](gtu05/capital-lift.jpg) | ![A praça de White Stairs](gtu05/white-square.jpg) |
| ![O arquivo](gtu05/archive.jpg) | ![A escada das estrelas](gtu05/star-steps.jpg) |
| ![O observatório](gtu05/observatory.jpg) | ![A volta para casa, em DOWN](gtu05/falling-home.jpg) |

## 8. A cidade inteira
O [preflight da GT-U06](GT-U06-PREFLIGHT.md) compara Uptown com cada critério do U-GATE, que **não está aprovado**.
