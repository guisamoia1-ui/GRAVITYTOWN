# GT-U02.A — QA da Roofline (build E, candidata local)

**Data:** 2026-12-26 · **Código testado:** `d635b66` · **Ambiente:** Windows 11, Roblox Studio 0.751, RTX 3060, 16 GB
**Estado:** IN_REVIEW, candidata local. **Não publicada.** O Upper District **não** está pronto: dos três bairros, só a Roofline existe nesta build.

| Build | SHA-256 |
|---|---|
| **E** `build/GravityTown-GTU02A-preview.rbxlx` | `1a39bb7402adf3cec6f025a00d81c51ffd3553f300f3f42ae6adf8b5c8e22cc9` |
| D `build/GravityTown-GT005-preview.rbxlx` (intocada) | `6c6a7dba934a67a3b64a4eb19dfae959823588d82f5f5800aed1b64a36b07672` |
| C `build/GravityTown-GT004U-preview.rbxlx` (intocada, é a publicada em privado) | `04995e45d94d51c68f97f6a5eba239a1ce7593accd9d784aef979d6e0b544044` |
| B `build/GravityTown-GTU01-preview.rbxlx` (intocada) | `621f3602a0595168d734b0a6a6f340ce8de5fc469ee32ca84c45e3a607cd83a8` |
| A `build/GravityTown-GT002.rbxlx` (intocada) | `9cd8954ab87056f075a967c1e6154d263c074824e83ec3065cc556aa4a37bb26` |

**NOT RUN, e sem aprovação:** celular físico · Data Store real · gamepad · experiência publicada · jogador novo sem instrução.

## 1. Fundação da build D, antes de ampliar
Refiz a bateria da D (136 unitários e 233 verificações com dois clientes, todos aprovados) e reli o salvamento procurando perda ou duplicação de dinheiro.

- **Nenhum P0.** O pagamento é único por contrato, e o cliente não declara dinheiro, licença nem melhoria.
- **Limite conhecido:** se o servidor cair, o que foi pago nos últimos segundos (até cerca de 6 s) pode se perder. Nunca é pago duas vezes.
- **Limite conhecido:** quem entra com o armazém fora do ar joga como convidado até sair. A tela avisa.
- Um cliente que some com a rede ruim só libera a sessão depois de uns 59 s (GT-005-Q1, P3). Continua aberto.

## 2. Testes automáticos na build E
| Verificação | Resultado |
|---|---|
| Unitários | **155/155** (33 · 22 · 16 · 24 · 41 · 19) |
| `WARD ROOFLINE`, dois clientes e um que entra tarde (nova) | **30/30** com meia fase de 25 s e **30/30** com 17 s |
| `GT005` · `GT004U` · `GTU01` | **35/35 · 37/37 · 26/26** |
| `GT002LOOP` · `GT002ART` · `GT001` · `TAPS` | **52/52 · 29/29 · 46/46 · 8/8** |

O último ajuste (`d635b66`) só mudou a distância em que a Roofline é desenhada. Depois dele repeti os unitários, `WARD` de 25 s, `GT002ART` e `GT004U`; as outras suítes são do commit anterior, `9eb1e3e`.

**O que a suíte de bairro prova**, sem conhecer o nome do bairro:
- cada contrato é recusado de longe e sem a licença, aceito no balcão certo e pago uma única vez, mesmo com quatro pedidos seguidos;
- contrato que não existe e mensagens malformadas não fazem nada;
- um entregador percorre as ruas de ponta a ponta com o controle de um jogador, seguindo o guia, **sem recuperação**;
- outro anda empurrando para fora em 26 pontos, com a gravidade virando no meio, e nunca sai das redes;
- quem entra tarde vê o mesmo bairro, volta ao ponto de controle certo e trabalha.

## 3. Travessia medida
| Entrega | A pé, no guia | Paga |
|---|---:|---:|
| Rope for the Loft: Dispatch → Net Loft | 36 a 43 s | 180 Cr, 2 Rep |
| Number Three: Halyard → Cooper's Cut | 11 s | 130 Cr, 1 Rep, uma vez por fase |
| Empty Spools: Rooflight → Dispatch | 36 a 42 s | 180 Cr, 2 Rep |

- **Duas rotas:** a coberta (torre, doca, ponte, arcadas) funciona nas duas fases; a coluna The Drop é o atalho da gravidade, para cima em UP e para baixo em DOWN.
- Sem teleporte: tudo é colisão e física. `Back to Safety` leva ao ponto de controle do bairro.
- **Ganho por minuto** no caminho coberto: 217 a 219 Cr, menos que o Fresh Fruit de Clockgate (381). A Roofline não invalida o trabalho antigo.

## 4. Custo de desenho
Varredura de 264 vistas nas ruas de Clockgate e da Roofline, em 8 direções, qualidade alta.

| Medida | Limite do prompt | Medido |
|---|---:|---:|
| Vistas dentro do limite | todas | **261 de 264** |
| Pior vista, desenhos | 300 | **305** (de Cooper's Cut para a praça) |
| Pior vista, triângulos | 400 mil | **402,6 mil** (do mercado para a praça) |
| Texturas novas | 30 MB | **nenhuma**: a Roofline usa as 41 que já existiam |
| Texturas em memória, total | — | 78 a 105 MB, conforme o que já foi visto; a build C tinha 72 MB |
| FPS neste PC | — | 61 a 62 |
| Desenhos só de sombra | sem limite no prompt | até 1.007, na qualidade alta; na baixa as sombras saem |

**O orçamento foi ultrapassado por pouco em três vistas** (1,7% em desenhos, 0,7% em triângulos). Registrado como GT-U02A-C1, P2.

**Tamanho do arquivo:** a build tem 31,3 MB e passa do aviso interno de 25 MB da [política](../REPOSITORY_ASSET_POLICY.md). Continua um arquivo comum, longe do limite de 100 MB do GitHub.

## 5. Defeitos encontrados e corrigidos
| Defeito | Correção |
|---|---|
| Moradores, colunas e um poste de anel ficavam no meio das ruas do guia; o entregador da suíte travava neles | O verificador conta pessoas e objetos como sólidos; um teste percorre todas as ruas |
| O guia mandava voltar para uma rua atrás das casas por estar perto em linha reta | Sair da rua custa caro; um teste prova isso em cada trecho |
| O pé da coluna estava ligado ao nó errado, do outro lado de uma rede | O atalho se liga à rua mais próxima de qualquer bairro |
| A Roofline continuava desenhada quando o jogador já estava no Dispatch: 330 desenhos | Sai de cena a 90 studs, e não a 110 |

## 6. Riscos abertos
| ID | Prioridade | Risco |
|---|---|---|
| GT-001-T1 | P1 | Celular físico: NOT RUN |
| GT-005-T1 | P1 | Data Store real: NOT RUN |
| GT-004U-T1 | P1 | Jogador novo sem instrução: NOT RUN |
| GT-U02A-C1 | P2 | Três vistas passam do orçamento por até 1,7% |
| GT-U02A-C2 | P2 | A cidade leva 6 a 7 s para ser desenhada neste PC; em celular, desconhecido |
| GT-005-Q1 | P3 | Saída lenta com rede ruim |

## 7. Comparação com a build D
As mesmas câmeras nas duas builds. O mirante da Roof 7 ganhou a galeria que leva ao bairro; a torre entra na frente da capital vista desse ponto exato.

![Roof 7 antes e depois](gtu02a/roof7-before-after.jpg)

![Vista aérea com o que é jogável e o que é horizonte](gtu02a/aerial-before-after.jpg)

## 8. Vídeo
[Registro](../PROGRESS_VIDEO_LOG.md): tomada única, sem cortes, conduzida por roteiro. Não é um playtest manual.
