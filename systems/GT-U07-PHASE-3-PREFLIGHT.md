# GT-U07 — preflight da fase 3: como Downtown entra sem duplicar código

> **Atualização 29/12 D-NIGHT-02:** este preflight é especificação técnica para execução local M agora; [despacho](../prompts/GT-D-AUTONOMOUS-M-P-OVERNIGHT.md) e [QA proporcional](../development/PRODUCTION_EFFICIENCY_STANDARD.md) prevalecem sobre repetir todas as suites após cada pequena alteração. Manter testes fortes de schema/faction/clock, proteção e migração, **não tocar DataStore real**. Os critérios de ligar v3 em ambiente publicado NÃO foram liberados. U-GATE real pendente.

> **Só documento.** Nenhum bairro, licença, facção ou perfil de Downtown existe no jogo. O que está escrito aqui como *provado* roda em testes, com peças fictícias que nunca saem deles ([`tests/gtu07/unit`](../tests/gtu07/unit/)).
> Plano de conteúdo: [topologia](../world/DOWNTOWN_TOPOLOGY.md) · [progressão e trabalho](GT-D-PROGRESSION-PLAN.md).

## 1. O que já é dado e o que ainda sabe que só existe Uptown

| Parte | Hoje | Para Downtown |
|---|---|---|
| Contratos, balcões, missões, falas, placas | Dados: `Wards/<ID>.luau`. **Provado:** um bairro de outro distrito entra com um módulo e uma planta | Nada a mudar |
| Ruas, guia, limites do mundo | Dados: a planta vira `WardAtlas` na montagem. **Provado** com um bairro a −520 studs | Baixar `FallenPartsDestroyHeight` (seção 5) |
| Licenças | `Licenses.earned`, `current` e `progress` aceitam um catálogo. **Provado:** uma segunda escada não interfere na primeira | Quem chama passa o catálogo da facção |
| Reputação | O arquivo salvo já guarda por facção, desde a versão 1. A conta em memória tem **um número** | `Ledger.Account.reputation` continua sendo a da facção atual; o perfil escolhe qual |
| Facção | `ProfileSchema.FACTION = "UPTOWN"`, constante | `factionId` por perfil (seção 3) |
| Bairro inicial | O nome `CLOCKGATE` aparece em `CityPlan`, `Courier`, `CourierHud`, `GearPanel`, `Chapter`, `LookControl`, `HomeWard` e `FirstShift` | Trocar por `Regions.homeOf(factionId)` |
| Primeiro contrato | `DeliveryConfig.FirstTerminal = "DISPATCH_GROUND"` | Um por região |
| Lista de distritos | `CityMap` recusa um bairro que não esteja na lista | Mais quatro distritos e doze linhas, com `region` |
| Primeiro turno | `FirstShift` é escrito para a praça | Roteiro como dado: passos com fala, alvo e condição. Dropgate usa a mesma máquina |
| Capítulo | `Chapter.Pages` é uma lista | Uma lista por facção |
| Equipamento | `Gear.List`, quatro lugares no corpo, limites em `GearStats` | Mais seis linhas, com `faction` |
| Textos | `UptownStrings` é o único módulo; bairros somam os seus | Separar o comum do que é da região; o nome do arquivo pode esperar |
| Arte na entrada | 23,8 MB vão a todos; uns 15 MB são só da praça de Clockgate | Praça vira pacote de região (seção 4) |
| Ponto de nascimento | Um `SpawnLocation` na praça | Um por região; o servidor escolhe pelo perfil |

**Não fazer:** renomear pastas em massa, copiar `CourierService`, criar um segundo guia, um segundo relógio ou uma segunda gravidade.

## 2. Interfaces que faltam
Três peças pequenas, a escrever no começo da GT-D01 e testadas **antes** do primeiro bairro:

```lua
-- shared/Regions.luau: o que muda de um lado para o outro. Nada além disto sabe o nome de uma região.
export type Region = {
	id: string,             -- "UPTOWN" | "DOWNTOWN"
	faction: string,        -- quem começa ali
	home: string,           -- wardId do hub
	firstTerminal: string,
	spawn: string,          -- nome do SpawnLocation
	ladder: Licenses.Catalog,
	pages: { Chapter.Page },
	shift: FirstShift.Script,
	sky: string,            -- luz e horizonte
}
Regions.of(factionId): Region
Regions.ofWard(wardId): Region

-- CityMap.Ward ganha `region`. Gear.Item ganha `faction` (nil = os dois lados).
-- Ledger e CourierService não mudam de assinatura: recebem o catálogo da região do perfil.
```

Regra de quem decide: **só o servidor** lê a facção do perfil. O cliente recebe o resultado no retrato que já recebe hoje. Nenhum pedido de cliente leva preço, licença, pagamento, posição ou facção; a escolha inicial leva só um de dois nomes, uma vez.

## 3. Perfil versão 3 e migração

| Conta | O que acontece |
|---|---|
| Nova, antes de escolher | `factionId` ausente: só a tela de escolha funciona; nada é ganho |
| Nova, depois de escolher | `factionId = "UPTOWN"` ou `"DOWNTOWN"`, gravado e confirmado **antes** de nascer |
| Da build K ou L (versão 2) | Vira `UPTOWN` sozinha. Mantém Credits, Reputação, licenças, equipamento, missões e entregas. **Nada é perguntado, cobrado ou zerado** |
| Da versão 0 ou 1 | Passa por 1 → 2 → 3, na ordem |
| Versão 3 aberta por uma build antiga | A build antiga **recusa e não grava** (já é assim, com teste) |

Provado em teste, com o passo 2 → 3 escrito só ali: uma conta completa da K atravessa e volta igual, byte a byte, fora o campo novo; reputação de Downtown e campos desconhecidos atravessam a build L sem se perder.

**Critério para ligar a versão 3:** cópia de segurança do armazém de teste, 100% de contas de amostra lidas nas duas direções, e a build L já fora do ar. Uma versão 3 gravada não abre mais na L.

**Continua aberto, é dos criadores (D-016):** trocar de lado depois. O plano não promete troca. A forma guardada já serve às duas respostas, porque reputação, licenças e páginas têm nomes que não se repetem.

## 4. Arte: orçamento para duas regiões

Medido nesta build, tamanho dos dados no arquivo:

| Pacote | Hoje | Com Downtown |
|---|---:|---:|
| Comum: materiais, pessoas, cargas, equipamento, bancadas | uns 7 MB, a todos | até 8 MB, a todos |
| Praça de Clockgate | uns 15 MB, a todos | só para quem nasce ou chega em Uptown |
| Dropgate, o hub de baixo | — | até 12 MB, só para quem nasce ou chega em Downtown |
| Silhuetas ao longe | 1,6 MB, a todos | até 1,5 MB por região, só a da própria |
| Cada bairro | 2,5 a 5,9 MB, por aproximação | até 4 MB, por aproximação |
| **Entrada de um jogador** | **23,8 MB** | **até 24 MB** de cada lado |

- `ArtShelf` já escolhe pela posição que o **servidor** conhece, com cota por conta e limite global. Falta dizer a região: Clockgate e Dropgate ficam a uns 420 studs, dentro do alcance de 560, e sem o filtro as duas praças viriam juntas.
- Nunca desenhar as duas regiões ao mesmo tempo em detalhe. Da borda, vê-se a silhueta da outra.
- **Texturas não são devolvidas** pelo motor na mesma sessão. Por isso Downtown reaproveita madeira, metal, pedra e lona de Uptown, com cor própria, e ganha no máximo 8 materiais novos de 512 px.
- Limite de trabalho por quadro: o mesmo da build L, uma fila só para montar e colocar.

## 5. Mundo
- **`FallenPartsDestroyHeight` é −500.** O piso mais fundo do plano está a −760: sem mudar esse número, o motor apagaria quem descesse a Black Rail. Passa a −1.200 na GT-D01, com a suíte `GT001` inteira repetida.
- Coordenadas até uns 1.000 studs do centro: sem risco de precisão.
- Um servidor, um relógio, 60 s + 60 s, queda limitada a 60 studs/s e subida a 26. Downtown usa a mesma coluna de gravidade. O poço mais alto do plano tem 230 studs: 3,8 s caindo e 8,8 s subindo.

## 6. Ordem segura dentro da GT-D01
1. `Regions` com **só** Uptown dentro. Todas as suítes de Uptown têm de dar o mesmo resultado de antes.
2. Perfil versão 3, com migração e testes.
3. Filtro de região em `ArtShelf` e a praça de Clockgate como pacote.
4. Dropgate em blocos cinza: rua, poço, rede, balcão, volta.
5. Escolha inicial e nascimento.
6. Tin Bazaar e Rivet Yard, um de cada vez, cada um com a suíte `WARD`.

**Para voltar atrás:** cada passo é um commit que monta uma build jogável. Até o passo 5, a cidade de baixo não tem entrada.

## 7. O GDD e o que existe hoje
O [GDD](../GAME_DESIGN_DOCUMENT.md) descreve o jogo final. Ele não está errado, mas quem lê os dois precisa saber onde diferem. O texto do GDD não foi mudado: cada linha abaixo que pede uma escolha é dos criadores. O prompt cita também uma FAQ; **não existe FAQ no repositório**, então nada foi reconciliado com ela.

| O GDD diz | O que existe na build L | O que a fase 3 faz |
|---|---|---|
| Escolher a facção na entrada (§3) | Todo mundo começa em Uptown, sem escolha falsa | A escolha aparece só quando Dropgate abrir, no passo 5 da seção 6. Quem já joga continua em Uptown, sem comprar nem perder nada |
| Trocar de lado depois | Não descrito; D-016 aberta | O perfil 3 guarda uma reputação por facção, então serve a qualquer resposta |
| Altitudes positivas em cima, negativas embaixo (§4) | Uptown vai de −34 studs, no canal de Millrace, a 480, no observatório | Downtown fica de −260 a −760, na mesma coordenada de mundo |
| A gravidade muda "todo dia, por um minuto" (§1) | O ciclo é contínuo: 60 s para baixo, 60 s para cima | Um relógio só para as duas cidades. A história pode continuar falando do dia da primeira virada |
| Credits, Reputation e Gravity Parts (§7) | Credits e Reputation | Gravity Parts continua fora. Uma terceira moeda precisa de uma razão que ainda não apareceu |
| Gravity Core, Boots, Hook, Controller, Pack, Shield, Parachute (§7) | Seis peças em quatro lugares do corpo | Seis peças próprias de Downtown nos mesmos quatro lugares, sem somar com as de cima. Boots e Parachute ficam no backlog |
| Primeira melhoria em 5 a 10 min (§11) | 0,6 min pelo roteiro automático, que não lê nem erra | Medir com gente no playtest do U-GATE antes de mexer no preço |
| Mesma taxa de ganho nos dois lados (§5) | Uptown: 238 a 377 Cr/min pelo roteiro | Plano de Downtown: 259 a 357 Cr/min, **estimado** por distância. Medir quando as ruas existirem |
| PvP em zonas opcionais, guerras, comboios (§8) | Nada disso | Fases 4 e 5. Nenhuma estrutura da fase 3 depende deles |
| Vantagens pagas moderadas (§9) | Nenhuma compra com dinheiro real | Nada muda sem autorização específica |

## 8. O que este documento não resolve
- Se dois jogadores de lados diferentes podem dividir uma entrega (fase 4).
- Economia real entre regiões: os valores do plano são estimativas de distância.
- Memória de um celular com as duas regiões no mesmo servidor: **não medida**.
