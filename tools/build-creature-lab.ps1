<#
.SYNOPSIS
    Builds the isolated place of the Creature Forge lab: test/creature-forge/build/CreatureForgeLab.rbxlx.

.DESCRIPTION
    Cuts the packages in assets/creature-forge (made by tools/blender/creature_forge) into StringValues below the limit of
    200,000 characters and hands test/creature-forge/lab.project.json to tools/build-place.ps1. The place of the game is
    not touched.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-creature-lab.ps1
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-creature-lab.ps1 -Only B01,M01
#>
[CmdletBinding()]
param([string[]]$Only = @(), [string]$Name = 'CreatureForgeLab')

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$data = Join-Path $root 'test/creature-forge/build/data'
if (Test-Path $data) { Remove-Item -Recurse -Force $data }
$pieceLength = 196000 # a multiple of four, below the limit

function Write-Pieces([string]$folder, [string]$name, [string]$text) {
    $n = 0
    for ($i = 0; $i -lt $text.Length; $i += $pieceLength) {
        $n++
        [IO.File]::WriteAllText((Join-Path $folder "$name.$n.txt"), $text.Substring($i, [Math]::Min($pieceLength, $text.Length - $i)), $utf8)
    }
}

$textures = Join-Path $data 'Textures'
[void](New-Item -ItemType Directory -Force $textures)
$used = @{}
foreach ($file in Get-ChildItem (Join-Path $root 'assets/creature-forge') -Recurse -Filter 'GT_*.json' | Where-Object { $_.Name -notlike '*.hashes.json' }) {
    $id = $file.BaseName
    if ($Only.Count -and -not ($Only | Where-Object { $id -like "GT_$_*" })) { continue }
    $folder = Join-Path $data $id
    [void](New-Item -ItemType Directory -Force $folder)
    $json = [IO.File]::ReadAllText($file.FullName, $utf8)
    Write-Pieces $folder 'info' $json
    foreach ($kind in 'lod0', 'lod1', 'lod2', 'anim') {
        Write-Pieces $folder $kind ([Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $file.DirectoryName "$id.$kind.cfz"))))
    }
    foreach ($m in [regex]::Matches($json, '"texture":"(\w+)"')) { $used[$m.Groups[1].Value] = $true }
}
$source = Join-Path $root 'assets/creature-forge/textures'
Write-Pieces $textures 'index' ([IO.File]::ReadAllText((Join-Path $source 'index.json'), $utf8))
foreach ($t in $used.Keys) { Write-Pieces $textures $t ([Convert]::ToBase64String([IO.File]::ReadAllBytes((Join-Path $source "$t.cfz")))) }

# its own process: the builder keeps functions in closures that only see a top-level script
powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "build-place.ps1") -Project "test/creature-forge/lab.project.json" -Output "test/creature-forge/build/$Name.rbxlx"
if ($LASTEXITCODE -ne 0) { throw "the place was not built" }
