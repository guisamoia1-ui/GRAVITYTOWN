# ORIGINALS — originais dos filmes

Nenhum original foi alterado ou apagado nesta extração. As cenas do Blender **não estão neste repositório**: passam de 50 MB cada uma, contêm o corpo do avatar pessoal usado como protagonista e o repositório é público. Elas ficam no computador do estúdio, em `VHS-STUDIO/producoes/UPTOWN/`. O hash permite provar que a cópia é a mesma.

| Arquivo | O que é | Conteúdo | Tamanho | SHA-256 |
|---|---|---|---|---|
| `render/fita1.blend` | Fita 01, cena congelada do render | 1.241 objetos, 552.666 triângulos | 65.6 MB | `006ae947aa0cd260a9b44627971b241198815e2807f2da06891d0c515cf7da14` |
| `render/fita2.blend` | Fita 02, cena congelada do render | 1.176 objetos, 603.010 triângulos | 67.6 MB | `de8264f761ea758756781def380e927dc633927a9bedb9380c78c08e0472a580` |
| `render/fita3.blend` | Fita 03, cena congelada do render | 2.570 objetos, 896.818 triângulos | 96.9 MB | `ace46295167cf6988a7f61fa44dcb6d228f04f6590d387bc5956b06cc7546e1e` |
| `render/fita4.blend` | Fita 04, cena congelada do render | 2.176 objetos, 860.412 triângulos | 130.6 MB | `2709e7655db000a5c63cc1eb3127c6b2d724a02238b962eb959a5c22f72dc273` |
| `render/filme_final.blend` | primeira versão do filme (V1) |  | 56.2 MB | `b1c678518d3bb71c02dfa35346e6e16e5f43f655f413697ffce920b835dd9f64` |
| `render/filme_v2.blend` | segunda versão do filme (V2) |  | 68.6 MB | `f0d0f3b9ea7755e83d6186be2470639c3120484baff57cc0b23dda490043824e` |
| `cena4/base.py` | código da Fita 04, versão mais completa |  | 25 KB | `4a22a3df72b3799031ef900868a538caf794c14494323609298de8d785979b9e` |
| `cena4/mapa.py` | código da Fita 04, versão mais completa |  | 13 KB | `07e3a95f567a0359df0fc06318c92b6fbfaee55dc58b4c4da4d203cceb602f35` |
| `cena4/cenario.py` | código da Fita 04, versão mais completa |  | 54 KB | `b978433dd376ba5a9ed9df7e3fe03175027eeffba1d51ba6f7d965714818ced5` |
| `cena4/chegada.py` | código da Fita 04, versão mais completa |  | 25 KB | `56c4b622c78a37dc70690abcebba63108b3102f2180c85baa09bafa6b1b357ca` |
| `cena4/adereco.py` | código da Fita 04, versão mais completa |  | 29 KB | `4d0741562af2f5e8047ed15c6e7d5f06f43a6e5df17dd244b714e2ddde7ae2bd` |
| `cena4/estacao2.py` | código da Fita 04, versão mais completa |  | 42 KB | `7c9538ad993eefbfafbbd0db2a937f738ba14c0c5dcc59d6e691d98b9a4d95b6` |
| `cena4/alto3.py` | código da Fita 04, versão mais completa |  | 46 KB | `ab02f8427bbdb1073cf04c6c9c6883e4f34a349f6b7dfb39fadea7527ed81f50` |
| `cena4/praca4.py` | código da Fita 04, versão mais completa |  | 23 KB | `1ee399292005bf5603641f4717edf5fcfa6bb64a4ce865c4f7411f665582dedd` |
| `cena4/personagens.py` | código da Fita 04, versão mais completa |  | 42 KB | `72e32333a8d8338e48ab8360dfc82d680c5968122dbebab9a7fc0530264aceb8` |
| `cena4/elenco3.py` | código da Fita 04, versão mais completa |  | 15 KB | `1b4ab8409221e9a1e4dc9cc34de1dcf07d5a6f5bf5a2ec56bdad4e8cddf1c25f` |
| `cena4/elenco4.py` | código da Fita 04, versão mais completa |  | 13 KB | `5b8749bbed196406d2a103cb7deb6edfc50181b0459d6a7dcf0580760991b465` |
| `cena4/movimento.py` | código da Fita 04, versão mais completa |  | 7 KB | `9e346d54aaa283044d5636c921ca386c06ed12f9589e80bb845783e040aff6cc` |
| `cena4/coreografia.py` | código da Fita 04, versão mais completa |  | 82 KB | `6cb3a632b600b1777e3c3618cc851d1e5d87082a6308450eb35d53209d335077` |
| `cena4/montar.py` | código da Fita 04, versão mais completa |  | 15 KB | `e12c0c1a5611fb80bea5cb8f9f28af364af15abd53bb291e7bb7762bdb396183` |

## Código

`source-generators/film/` traz os geradores da Fita 04, que contêm tudo das fitas anteriores. Diferenças para o original: o corpo de avatar em `personagens.py` virou um manequim neutro, a parte do protagonista saiu e `movimento.py` ficou só com o que os cenários usam. Os outros são idênticos, salvo uma linha em `estacao2.py`. `coreografia.py` (atuação e câmera) e `montar.py` (montagem da cena) ficaram fora por tratarem do protagonista e do filme, não de modelos. As poucas peças desenhadas dentro de `montar.py` foram transcritas nas receitas de `source-generators/export/`.

## Cópia de segurança

Hoje os `.blend` existem em um só computador. Para guardar fora dele, o indicado é um lugar privado (Google Drive do estúdio ou um repositório privado com Git LFS), não este repositório.
