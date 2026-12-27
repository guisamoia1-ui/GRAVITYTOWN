# GT-U06 — QA da build K (Uptown funcionalmente completa, candidata local)

**Estado:** em execução. Nada desta etapa foi publicado. **O U-GATE não está aprovado:** só os criadores podem aprová-lo.
**Especificação:** [prompt](../../prompts/GT-U06-BUILD-K-FUNCTIONAL-COMPLETION.md) · [progressão e equipamentos](../../systems/GT-U06-PROGRESSION-AND-EQUIPMENT.md) · [brief REF-K01](../../references/REF-K01-EQUIPMENT-BRIEF.md)

## K0. Linha de base: a build J, antes de qualquer mudança
**Data:** 2026-12-27 · **Arquivo:** `GravityTown-GTU05-preview.rbxlx`, SHA-256 `d13ff1581d6b5892c8f4962eaf8c9966a55e665a53d58206475d568322c66ed5`, conferido antes dos testes · **Ambiente:** Windows 11, Roblox Studio, RTX 3060, 16 GB, sessões de vários clientes no mesmo computador.

| Verificação | Resultado hoje | Repetida agora? |
|---|---|---|
| Unitários | 165 de 165 (33 + 23 + 16 + 24 + 41 + 28) | sim |
| `GT001` · `GT002LOOP` · `GT002ART` | 46 de 46 · 52 de 52 · 29 de 29 | sim |
| `GT004U` · `GT005` · `GTU01` · `TAPS` | 37 de 37 · 35 de 35 · 26 de 26 · 8 de 8 | sim |
| `CROWD` | 9 de 9 | sim |
| `WARD` Roofline · White Stairs · Bonded Stores · Glasshouse Terraces | 32 de 32 · 68 de 68 · 41 de 41 · 44 de 44 | sim, um bairro por distrito |
| `WARD` dos outros 11 bairros e `TOUR` | 460 de 460 · 47 de 47 | **não**: resultado da [build J](GT-U05-QA.md), no mesmo arquivo e no mesmo dia. Repetidos depois sobre a build K |

A soma das integrações do GT-U05 confere: 645 + 47 + 9 + 233 = 934.

**Dados e dinheiro na J.** Conferido por `GT005` (clientes reais, armazenamento em memória) e pelos unitários de perfil:
- falha de gravação, nova tentativa e aviso honesto ao jogador (`RETRYING`, `GUEST`, `LOST`);
- saída logo depois de um pagamento: o dinheiro fica gravado e a trava é liberada;
- outro servidor assume o perfil: quem perdeu a trava não ganha mais nada e não sobrescreve;
- perfil danificado ou de versão futura: não é tocado, e a pessoa joga como visitante;
- contrato pago uma vez e compra feita uma vez, mesmo com pedidos repetidos.

Nenhum P0 ou P1 local novo. **NOT RUN:** Data Store real, internet entre máquinas, celular físico, jogador novo.

## K1. Licenças
Cinco licenças, dadas só pelo servidor, em ordem, depois de uma entrega, de uma missão ou ao carregar o perfil. Elas abrem **trabalho**, nunca ruas.

| Licença | Pede | Seguindo só o livro, sai depois de |
|---|---|---|
| Rookie Courier | — | início |
| Certified Courier | 7 Rep · Local, Upper e Return | 5 entregas · 620 Cr ganhos |
| Garden Runner | 18 Rep · 3 trabalhos de Old Uptown ou do Upper District | 17 entregas · 1.860 Cr |
| Harbor Courier | 38 Rep · 4 trabalhos dos jardins, um deles frágil | 28 entregas · 3.480 Cr |
| Capital Courier | 65 Rep · 4 trabalhos do porto, um deles pesado | 44 entregas · 6.000 Cr |

- Os unitários percorrem o grafo inteiro: não há ciclo, tudo é alcançável e **nenhuma licença depende de compra**.
- Pular o primeiro turno não tira nenhuma licença e não trava ninguém.
- Uma conta da build J é reconhecida ao entrar: recebe as licenças que já mereceu, mantém o Mk II e não paga de novo.

## K2. Equipamentos
Preços e números são **experimentais**. Tudo se compra só com Credits, no balcão de verdade, e nenhum trabalho exige equipamento.

| Equipamento | Lugar | Cr | Licença e balcão | O que muda | O que custa | Triângulos |
|---|---|---:|---|---|---|---:|
| Gravity Controller Mk II | pulso | 300 | Rookie · Dispatch | controle no ar ×1,15 | não soma com o Mk III | 806 |
| Linekeeper Harness | cintura | 650 | Certified · Halyard & Daughter | alcance da argola 12 → 15 studs, com cabo | recarga 0,35 → 0,65 s | 1.573 |
| Gravity Controller Mk III | pulso | 1.100 | Garden Runner · Quillon's Apothecary | controle no ar ×1,30 | ocupa o lugar do Mk II | 1.194 |
| Fragile Cargo Cradle | costas | 1.300 | Garden Runner · The Seed Store | uma queda forte tira metade | não leva carga pesada | 2.200 |
| Freight Harness | costas | 1.800 | Harbor Courier · Warehouse Nine | controle com carga pesada 0,75 → 0,90 | não protege carga frágil | 1.722 com o fardo |
| Windrunner Core | peito | 2.800 | Capital Courier · The Observatory | sobe a 30 studs/s em UP, em vez de 26 | 18 studs/s para os lados, em vez de 20 | 1.618 com os anéis |

O conjunto mais pesado tem uns 6.600 triângulos, para um limite de 8.000. Possuir e vestir são coisas separadas, e só se troca de equipamento no chão, sem encomenda e em lugar seguro.

**Medido no jogo:** subida de 31,2 studs/s com o Windrunner e 27,2 sem ele. Partindo do repouso, 15 studs/s para o lado em 0,217 s com o Mk III e em 0,267 s sem nada. Os valores de subida ficam pouco acima dos limites porque o avatar ainda está freando até eles.

## K3. Cargas
| Tipo | Onde | Regra, decidida no servidor |
|---|---|---|
| Normal | os outros 50 contratos | igual à build J |
| Frágil | Seedlings, Potted Herbs | condição 100; −15 por batida a 28 studs/s ou mais, −8 com o Cradle (metade, em pontos inteiros). O pagamento cai até 30%; a reputação não |
| Pesada | Harbor Flour, Sealed Crate | controle no ar ×0,75, ou ×0,90 com o Freight Harness |
| Expressa | Sky Letter, The True Hour | +20% de Credits dentro do prazo, contado da retirada; fora dele, paga o normal. Nenhuma licença depende disso |

### Rotas das cargas especiais
Suíte `ROUTES`: dois clientes, um sem comprar nada e outro com todos os equipamentos, com a gravidade parada em cada fase. Segundos com a carga nas costas, seguindo o guia.

| Contrato | Só pelo caminho coberto | Fase que tem atalho, sem nada | Com equipamento |
|---|---:|---:|---:|
| Seedlings | 31,8 s (DOWN) | 19,2 s (UP), condição 85 | 18,7 s, condição 92 |
| Potted Herbs | 17,3 s | não há atalho | 17,2 s |
| Flour for the Fleet (`HARBOR_FLOUR`) | 1.447 studs, uns 90 s, calculado | 37,5 s (UP) | 36,4 s |
| Sealed Crate | 8,0 s | não há atalho | 8,0 s |
| Sky Letter | 41,1 s (DOWN) | 28,2 s (UP) | 27,8 s |
| The True Hour | 142,0 s (UP) | 100,0 s (DOWN) | 100,2 s |

- **Prazos expressos** fixados depois da medida: Sky Letter 50 s e The True Hour 150 s. O caminho coberto cabe nos dois, sem folga para erros; o atalho dá folga. Quem perde o prazo recebe o normal.
- **O equipamento quase não muda o tempo destas rotas**, porque o guia já escolhe o melhor caminho e as subidas são curtas. Ele muda o controle, o alcance e o que se perde numa queda. Os criadores precisam sentir se isso basta.
- Duas linhas da suíte ficaram sem número: em DOWN parado para sempre, o guia manda esperar a virada no pé do Grain Hoist, porque a espera é mais curta do que a volta coberta. No jogo a virada vem em até 60 s. A volta coberta existe e foi medida no mapa.

## K4. História, interface e entrega da arte
**The Courier's Ledger.** O capítulo junta o que a cidade já tinha: oito páginas, do primeiro turno a The Last Page. Cada página cheia ganha uma frase; no fim vem o título gratuito **Uptown Courier**. A única missão nova passa por Elspeth, Cordelia e Mara. Ela deixa uma pista original: três recibos da noite anterior à primeira virada, carimbados UP ONLY, e um pacote para uma rua que não existe.

**Interface.** O menu ganhou EQUIPMENT e LEDGER. Os dois painéis têm um desenho próprio para celular em pé. O quadro de contratos mostra o tipo de carga, o bônus expresso e o prazo **antes** de aceitar. O cartão mostra a condição da carga e o tempo que resta.

**Arte por aproximação (GT-U06-N1).** Tamanho dos dados dentro do arquivo, não tráfego de rede:

| | Build J | Build K |
|---|---:|---:|
| Enviado a todos na entrada | 57,7 MB (uns 20,6 MB comprimidos) | **23,8 MB** (uns 8,7 MB) |
| Enviado só a quem se aproxima | — | 35,3 MB no total, de 2,5 a 5,9 MB por bairro |

- O servidor só entrega nomes de uma lista fixa, um de cada vez, com cota por pessoa. Pedidos inventados, repetidos ou malformados não recebem nada.
- Pisos, paredes, redes, argolas, balcões e checkpoints **não** dependem disso: estão sempre no lugar.
- **Defeito encontrado e corrigido:** na primeira versão, tudo ia de uma vez, e depois de um salto pela cidade as mensagens do jogo esperavam atrás de 12 MB de desenhos; uma resposta passou de 2,5 s. Agora as peças saem em ritmo constante, o bairro mais próximo primeiro. Medido: no pior caso, a resposta leva 51 ms durante a mesma entrega.
- O preço: quem é **teleportado** para outro distrito vê a silhueta por uns 6 s. Andando ou voando, o bairro chega antes da pessoa.
- Tudo isso foi medido neste PC. **Nada aqui prova** tempo de entrada em rede móvel nem 30 FPS em celular.

