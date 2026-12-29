<#
.SYNOPSIS
    Draws the terminal's own tiling stones (tools/art/HallTextures.cs) into assets/uptown/materials. Needed only when that file changes.
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Add-Type -Path (Join-Path $PSScriptRoot 'art/HallTextures.cs') -ReferencedAssemblies System.Drawing
$folder = Join-Path $root 'assets/uptown/materials'
[HallTextures]::Ashlar($folder); [HallTextures]::Slab($folder)
foreach ($item in @{ name = 'AshlarStone'; base = 'Limestone'; about = 'dressed blocks of the Grand Dispatch Terminal' }, @{ name = 'TerminalSlab'; base = 'Marble'; about = 'polished floor slabs of the Grand Dispatch Terminal' }) {
    $n = $item.name
    $text = "{`n `"name`": `"UPT_$n`",`n `"kind`": `"tile`",`n `"about`": `"$($item.about), GT-B01-WORLD-01 A`",`n `"generator`": `"tools/art/HallTextures.cs`",`n `"studsPerTile`": 8.0,`n `"resolution`": 1024,`n `"baseMaterial`": `"$($item.base)`",`n `"maps`": [`n  `"${n}_Color.jpg`",`n  `"${n}_Normal.jpg`",`n  `"${n}_Roughness.jpg`"`n ]`n}`n"
    [IO.File]::WriteAllText((Join-Path $folder "$n/$n.json"), $text, (New-Object Text.UTF8Encoding($false)))
}
