# Próxima etapa de UPtown — proposta (nada foi iniciado)

**2026-12-26 · PROPOSED.** Planejamento pedido na sessão noturna. Nenhum código, asset ou layout desta página está no jogo. Só começa com o aval dos criadores sobre o [GT-U01](qa/GT-U01-QA.md).

## Recomendação
Não aumentar o mapa agora. A próxima entrega deveria ser o **primeiro turno guiado** no quarteirão que já existe (GT-004-U), precedido de um teste no celular. Motivos:
1. A cena dobrou de geometria e nunca rodou em um celular. Se não couber, é melhor saber antes de construir o Upper District.
2. O bairro já tem cinco contratos e dois caminhos, mas ninguém de fora jogou sem instrução.

| Ordem | Trabalho | Pronto quando | Precisa de vocês |
|---|---|---|---|
| 1 | Playtest privado no celular e com internet real | FPS, memória e conforto medidos em um aparelho real | **Autorização** para publicar em modo privado |
| 2 | Ajuste de desempenho, conforme o resultado | 30 FPS no aparelho de teste | — |
| 3 | GT-004-U: primeiro turno guiado | Um jogador novo faz a primeira entrega e a primeira subida sem ajuda | Aprovar o roteiro abaixo |
| 4 | Fechar o GT-U01: som próprio, sino, pequenas histórias | Revisão visual aprovada | Escolher as prioridades |

## 1. Desempenho: o que cortar primeiro
Hoje: até 385 mil triângulos e 450 draw calls por vista ([medidas](qa/GT-U01-QA.md#3-medidas)). Em ordem de menor perda visual:
1. Horizonte com menos casas em telas de toque.
2. Interiores de vitrine só perto da câmera.
3. Pátio e Tinker Row ocultos quando o jogador está em Roof 7.
4. Menos materiais por prédio, o que reduz draw calls.

São hipóteses de corte. O perfil em aparelho real decide.

## 2. Primeiro turno: roteiro candidato
Usa só o que já existe: contratos, placas, pessoas e o caminho coberto. Sem moeda, save, veículo ou combate.

| Passo | Lugar | O jogador aprende | Sinal |
|---|---|---|---|
| 1. Chegada | Portão leste → Dispatch | Andar e falar no balcão | Placa de instrução e o atendente |
| 2. Local | Dispatch → Mara | Pegar, travar, entregar | `LOCKED` na caixa |
| 3. Clock Parts | Rua → torre | Ler o relógio da gravidade | O ponteiro e o sino |
| 4. A primeira virada | Anel da praça | Segurar-se e soltar-se | A rede protege: é seguro errar |
| 5. Fresh Fruit | Mercado → Mara, coberto | Telhado é zona segura | Placas `SAFE ZONE` |
| 6. Upper | Launch → Roof 7 | Subir de propósito | Vista do mirante |

O passo 4 acontece no primeiro UP, quando ele vier: a tarefa se adapta ao relógio, que nunca muda por causa do tutorial.

**Medir:** tempo até a primeira entrega, quantos pedem ajuda, quantos se perdem, tempo parado por fase.

## 3. Onde entrariam as peças
```
 terraço norte ─ Tinker Row ──────────────┐
      │                                   │
   TORRE ═ praça ──── rua ──── Dispatch / Mara ── portão
      │   [C][D]              [B]      [B]        [A]
   jardim ─ mercado [E] ─────── pátio de carga
```
**A** cintos de visitante e placas na chegada · **B** poste com o quadro de entregas e avisos no corrimão · **C** anel com instrução · **D** sinalizador que levanta a bandeira antes da virada · **E** vida no mercado

## 4. Lista curta de assets
Todos da biblioteca UPtown já no repositório. `READY` significa que o modelo está pronto, não que foi testado no jogo.

![Prévias, da esquerda para a direita: VisitorsRack, StationSignsA, DeliverySchedulePost; VisitorAnchorStation, RailSignaler, ClipInRailSign; MarketBasket, Newspaper, June](qa/gtu01/next-shortlist.jpg)

| Ponto | Asset | Estado | Triângulos | Uso | O que vi na prévia |
|---|---|---|---|---|---|
| A | VisitorsRack | READY | 1.512 | Marca o começo do turno | Barra verde com argolas de cobre, da altura do avatar. A placa diz "CLIP IN BEFORE SIX": **trocar o texto**, porque o jogo tem fases de 60 s |
| A | StationSignsA | READY | 1.512 | Instruções sem interface | Placas esmaltadas em vermelho e verde. O texto menor não se lê de longe: usar uma por passo, perto do balcão |
| B | DeliverySchedulePost | READY | 672 | Contratos do dia na rua | Poste verde com quadro creme, um pouco mais alto que o avatar. Mostra horários (17:20, 17:40, 18:00): **trocar o texto** pelos contratos |
| B | ClipInRailSign | READY | 44 | Lembrete no corrimão | Pequena, letras brancas grandes. Boa de perto |
| C | VisitorAnchorStation | READY | 1.548 | Primeira ancoragem | Corrimão de cobre com duas travas penduradas. Combina com os anéis atuais |
| D | RailSignaler | READY | 660 | Aviso mecânico da virada | **Muito pequeno**, menos de 1 stud de altura. Precisa ficar junto ao anel ou ser ampliado |
| E | MarketBasket, Newspaper | READY | 3.012 | Um fica preso, o outro sobe na virada | Cesto com trava vermelha visível; jornal legível só como forma |
| Reserva | June | ADAPT | 15.820 | Visitante do tutorial | Personagem mais baixa que o avatar, de cachecol amarelo. Pesada: precisa de versão leve |
| Reserva | VisitorBelt | ADAPT | 4.192 | Cinto no avatar | Não aberta agora; precisa virar acessório |

Sem a reserva, são cerca de 9 mil triângulos: 2% da vista mais pesada de hoje.

**Referências a abrir antes de construir:** VHS-01B (placas no corrimão), VHS-01C (anel durante UP), VHS-04B (chegada e quadro), VHS-04C (primeira ancoragem), REF-005 e REF-008-Q3.

## 5. Decisões que dependem dos criadores
1. Autorizar um place **privado** para testar no celular e com internet real?
2. O Mk II sai em 51 s no melhor caso. Subir o preço, ou deixar assim até um jogador real testar?
3. Som: criar efeitos próprios nesta etapa ou deixar para o passe de arte (GT-006)?

## Fora desta proposta
Upper District, Downtown, persistência, licenças, veículos, contratos frágeis, cooperação e monetização.
