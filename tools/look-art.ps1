<#
.SYNOPSIS
    Draws the town, or parts of it, into a picture without Studio: a quick sketch for whoever designs it, never evidence.
.EXAMPLE
    tools/look-art.ps1 -Out x.jpg -Modules Tree,HouseTA            a sheet of models
    tools/look-art.ps1 -Out x.jpg -Wards MILLRACE -Eye 0,80,300 -To -150,0,100
#>
[CmdletBinding()]
param([string]$Out, [string[]]$Modules, [string[]]$Wards, [string[]]$Compositions, [switch]$Districts, [switch]$Far, [switch]$Rock, [double[]]$Eye, [double[]]$To, [double]$Field = 60, [int]$Wide = 1500, [int]$High = 900, [double]$Shade = 260, [double]$Cell = 26, [int]$Columns = 8, [string]$Shots)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot; $utf8 = New-Object System.Text.UTF8Encoding($false)
$Wards = @($Wards | ForEach-Object { $_ -split ',' } | Where-Object { $_ }); $Modules = @($Modules | ForEach-Object { $_ -split ',' } | Where-Object { $_ }); $Compositions = @($Compositions | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
Add-Type -Path @(Get-ChildItem (Join-Path $PSScriptRoot 'art') -Filter '*.cs' | ForEach-Object FullName) -ReferencedAssemblies System.Drawing, System.Web.Extensions, System.Core -IgnoreWarnings
$catalog = [IO.File]::ReadAllText((Join-Path $root 'src/gt002/art/catalog.json'), $utf8) | ConvertFrom-Json
function Rgb([string]$hex) { [double[]]@(1, 3, 5 | ForEach-Object { [Convert]::ToInt32($hex.Substring($_, 2), 16) }) }
$looks = New-Object 'Collections.Generic.Dictionary[string,RasterLook]'
foreach ($item in $catalog.kit.materials.PSObject.Properties) {
    $v = $item.Value; $l = New-Object RasterLook; $texture = $v.texture; $see = $v.transparency; if ($null -ne $see) { $l.See = 1 - $see }; $l.Glow = $v.material -eq 'Neon'
    foreach ($family in $catalog.kit.families.PSObject.Properties) { if ($family.Value.of -contains $item.Name -and $family.Value.grain -and -not $texture) { $texture = $family.Value.grain } }
    $tint = if ($v.tint) { Rgb $v.tint } elseif ($v.color) { Rgb $v.color } else { $null }
    if ($item.Name -like '*Boughs*') { $l.Texture([IO.File]::ReadAllBytes((Join-Path $root 'assets/gravity-town/sheets/boughs.png')), $null); $l.R = 255; $l.G = 255; $l.B = 255; $l.Both = $true } elseif ($texture) { $l.Texture([IO.File]::ReadAllBytes((Join-Path $root "assets/uptown/materials/$texture/${texture}_Color.jpg")), $tint) } elseif ($tint) { $l.R = $tint[0]; $l.G = $tint[1]; $l.B = $tint[2] } else { $l.R = 255; $l.G = 255; $l.B = 255 }
    $looks[$item.Name] = $l
    if ($v.tile) { [CityKit]::StudsPerTile[$item.Name] = [double]$v.tile } elseif ($v.texture) { $j = [IO.File]::ReadAllText((Join-Path $root "assets/uptown/materials/$($v.texture)/$($v.texture).json")) | ConvertFrom-Json; if ($j.studsPerTile) { [CityKit]::StudsPerTile[$item.Name] = [double]$j.studsPerTile } else { [CityKit]::StudsPerTile[$item.Name] = 4 } }
    [CityKit]::Colours[$item.Name] = [byte[]]@([byte]$l.R, [byte]$l.G, [byte]$l.B, 255)
}
[OldUptown]::LoadKit((Join-Path $root 'src/gt002/art/ward-kit.json'))
[Preview]::Run($root, $looks, $Out, $Modules, $Wards, $Compositions, [bool]$Districts, [bool]$Far, [bool]$Rock, $Eye, $To, $Field, $Wide, $High, $Shade, $Cell, $Columns, $Shots)
