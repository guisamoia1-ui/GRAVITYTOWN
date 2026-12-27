# Builds congeladas de GRAVITYTOWN

Nenhuma destas é apagada, renomeada ou refeita. Uma correção gera outra build. Só a **C** está publicada, em um place privado.

| Build | Arquivo | Tarefa | Código | SHA-256 | Estado |
|---|---|---|---|---|---|
| — | `GravityLab.rbxlx` | GT-001 | `ce93fd0` | `742e16f21eda6091bf090949b2e67fc8693d95693d1ce338aa07de79ebf29054` | aprovada visualmente |
| A | `GravityTown-GT002.rbxlx` | GT-002.B | tag `gt-002b-checkpoint-a` | `9cd8954ab87056f075a967c1e6154d263c074824e83ec3065cc556aa4a37bb26` | em revisão |
| B | `GravityTown-GTU01-preview.rbxlx` | GT-U01 | `89699bc` | `621f3602a0595168d734b0a6a6f340ce8de5fc469ee32ca84c45e3a607cd83a8` | em revisão |
| C | `GravityTown-GT004U-preview.rbxlx` | GT-004-U | `054eac8` | `04995e45d94d51c68f97f6a5eba239a1ce7593accd9d784aef979d6e0b544044` | em revisão, publicada em privado |
| D | `GravityTown-GT005-preview.rbxlx` | GT-005 | `aa7bd86` | `6c6a7dba934a67a3b64a4eb19dfae959823588d82f5f5800aed1b64a36b07672` | em revisão |
| E | `GravityTown-GTU02A-preview.rbxlx` | GT-U02.A | `d635b66` | `1a39bb7402adf3cec6f025a00d81c51ffd3553f300f3f42ae6adf8b5c8e22cc9` | candidata local |
| F | `GravityTown-GTU02B-preview.rbxlx` | GT-U02.B | `5ac392d` | `f00fcd6c21ee7b9709ab6264b778e7f2ff35a4bd0a65b72853b3c7bd367fb1be` | candidata local |
| G | `GravityTown-GTU02C-preview.rbxlx` | GT-U02.C | `f1520f2` | `98382bfdc2c9c724d90497b2869c206dc9640c5b56d3fbae0fb1ca9b15c0dcca` | candidata local |
| H | `GravityTown-GTU03-preview.rbxlx` | GT-U03 | `4031b4c` | `0f64deae6ba1933ac8180a642a33ee4b958db76a951e3f78722adf9da4f63954` | candidata local |
| I | `GravityTown-GTU04-preview.rbxlx` | GT-U04 | `583d581` | `cb78cbab89706d2a46e2c8afe14d3b30d99eaeb86fc15953e3b9c4abfc058d4a` | candidata local |
| **J** | `GravityTown-GTU05-preview.rbxlx` | GT-U05 | `c4dfa43` | `d13ff1581d6b5892c8f4962eaf8c9966a55e665a53d58206475d568322c66ed5` | candidata local |

## Refazer uma build
O resultado é idêntico, byte a byte, a partir do mesmo commit. Só precisa do Windows; não usa Rojo, Node ou Python.

```powershell
git checkout <commit da tabela>
powershell -ExecutionPolicy Bypass -File tools/build-town.ps1 -Output build/_check.rbxlx
Get-FileHash build/_check.rbxlx
```

`tools/build-town.ps1` se recusa a escrever por cima de uma build anterior.

## Voltar a uma versão
Abra o arquivo da tabela no Studio, ou crie uma branch nova a partir do commit dela. Nunca é preciso reescrever o histórico.
