<#
.SYNOPSIS
    Turns the original GLB models into data a place file can carry. Needs only Windows PowerShell 5.1.

.DESCRIPTION
    Reads src/gt002/art/catalog.json (which pieces of which models) and src/gt002/art/layout.json (where they stand) and
    writes to build/art, which is generated and not versioned:
      data/*.txt        meshes and colour textures, Base64, in pieces below Roblox's 200,000-character limit
      world.model.json  origins, simple collision boxes, blocks, sign and display parts
    The sources in assets/uptown are only read. Nothing is uploaded and no asset id is used or invented.
    The same sources always give the same output. Run tools/build-gt002.ps1 for the whole place.
#>
[CmdletBinding()]
param([string]$OutputDirectory = 'build/art')

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pieceLength = 180000
Add-Type -Path (Join-Path $PSScriptRoot 'art/GltfArt.cs') -ReferencedAssemblies System.Drawing, System.Web.Extensions

$catalog = [IO.File]::ReadAllText((Join-Path $root 'src/gt002/art/catalog.json'), $utf8) | ConvertFrom-Json
$layout = [IO.File]::ReadAllText((Join-Path $root 'src/gt002/art/layout.json'), $utf8) | ConvertFrom-Json
$target = Join-Path $root $OutputDirectory
$data = Join-Path $target 'data'
if (Test-Path -LiteralPath $data) { Remove-Item -LiteralPath $data -Recurse -Force }
New-Item -ItemType Directory -Force $data | Out-Null

function Get-Field($object, [string]$name, $fallback = $null) {
    $property = $object.PSObject.Properties[$name]
    if ($null -eq $property) { return $fallback }
    return , $property.Value
}
function Get-SourcePath([string]$relative) { Join-Path $root ($relative -replace '/', '\') }
function ConvertTo-Rgb([string]$hex) { 1, 3, 5 | ForEach-Object { [Convert]::ToInt32($hex.Substring($_, 2), 16) } }

$script:totalBytes = 0
function Write-Blob([string]$name, [byte[]]$bytes) {
    $text = [Convert]::ToBase64String($bytes)
    $script:totalBytes += $bytes.Length
    $count = [int][Math]::Ceiling($text.Length / $pieceLength)
    for ($i = 0; $i -lt $count; $i++) {
        $piece = $text.Substring($i * $pieceLength, [Math]::Min($pieceLength, $text.Length - $i * $pieceLength))
        [IO.File]::WriteAllText((Join-Path $data "$name.$($i + 1).txt"), $piece, $utf8)
    }
    return $count
}

$textures = [ordered]@{}
function Add-Texture([string]$name, [byte[]]$file, [int]$size) {
    if (-not $textures.Contains($name)) { $textures[$name] = Write-Blob "t.$name" ([Bc1]::Encode($file, $size)) }
}

$assets = [ordered]@{}
$report = New-Object System.Collections.ArrayList
foreach ($entry in $catalog.assets.PSObject.Properties) {
    $asset = $entry.Value
    $file = New-Object GltfFile (Get-SourcePath $asset.glb)
    $groups = [ordered]@{}
    $triangles = 0
    foreach ($item in $asset.groups.PSObject.Properties) {
        $group = $item.Value
        $nodes = @($group.nodes)
        $colors = Get-Field $group 'nodeColors'
        $origin = if (Get-Field $group 'centered') { $file.Translation($nodes[0]) } else { [double[]](Get-Field $asset 'origin' @(0, 0, 0)) }
        $mesh = New-Object GltfMesh
        for ($i = 0; $i -lt $nodes.Count; $i++) {
            $color = $null
            if ($null -ne $colors) { $color = [byte[]](@(ConvertTo-Rgb $colors[$i]) + 255) }
            $file.AddNode($mesh, $nodes[$i], [double[]]$origin, $color)
        }
        $keep = Get-Field $asset 'keep'
        $drop = Get-Field $group 'drop'
        if ($null -ne $keep) {
            [double[][]]$boxes = @(foreach ($box in $drop) { , [double[]]$box })
            $mesh.Filter([double[]]$keep, $boxes)
        }
        $blob = $mesh.ToBlob()
        $info = [ordered]@{
            pieces = Write-Blob "m.$($entry.Name).$($item.Name)" $blob
            center = @($mesh.Center | ForEach-Object { [Math]::Round($_, 5) })
            material = $group.material
        }
        $texture = Get-Field $group 'texture'
        if ($texture -eq 'atlas') {
            $info.texture = $entry.Name
            Add-Texture $entry.Name ($file.Image('_Color')) $asset.atlasSize
        } elseif ($null -ne $texture) {
            $info.texture = $texture
            Add-Texture $texture ([GltfFile]::ReadFile((Get-SourcePath "assets/uptown/materials/$texture/${texture}_Color.jpg"))) (Get-Field $catalog.tileSize $texture $catalog.tileSize.default)
        }
        $flat = Get-Field $group 'color'
        if ($null -ne $flat) { $info.color = @(ConvertTo-Rgb $flat) }
        $pivot = Get-Field $group 'pivot'
        if ($null -ne $pivot) { $info.pivot = $pivot }
        $groups[$item.Name] = $info
        $triangles += $mesh.Triangles.Count
    }
    $assets[$entry.Name] = [ordered]@{ groups = $groups; attachments = Get-Field $asset 'attachments' ([ordered]@{}) }
    [void]$report.Add("  $($entry.Name): $($groups.Count) meshes, $triangles triangles")
}
$index = [ordered]@{ version = 1; assets = $assets; textures = $textures }
[IO.File]::WriteAllText((Join-Path $data 'Index.txt'), ($index | ConvertTo-Json -Depth 8 -Compress), $utf8)

# --- world: one folder per placement, with its origin and its collision boxes
function Get-Matrix([double]$yaw) {
    $a = $yaw * [Math]::PI / 180
    $c = [Math]::Round([Math]::Cos($a), 6); $s = [Math]::Round([Math]::Sin($a), 6)
    return , @($c, 0, $s, 0, 1, 0, (0 - $s), 0, $c)
}
function Get-CFrame($position, [double]$yaw, $offset = @(0, 0, 0)) {
    $m = Get-Matrix $yaw
    $p = for ($r = 0; $r -lt 3; $r++) { [Math]::Round($position[$r] + $m[$r * 3] * $offset[0] + $m[$r * 3 + 1] * $offset[1] + $m[$r * 3 + 2] * $offset[2], 5) }
    return , (@($p) + $m)
}
function New-Part([string]$name, $cframe, $size, [string]$color, [string]$material, $extra = @{}, $attributes = $null) {
    $rgb = @(ConvertTo-Rgb $color | ForEach-Object { [Math]::Round($_ / 255, 4) })
    $properties = [ordered]@{ Anchored = $true; TopSurface = 'Smooth'; BottomSurface = 'Smooth'; CFrame = $cframe; Size = $size; Color = $rgb; Material = $material }
    foreach ($key in ($extra.Keys | Sort-Object)) { $properties[$key] = $extra[$key] }
    $part = [ordered]@{ name = $name; className = 'Part'; properties = $properties }
    if ($null -ne $attributes) { $part.attributes = $attributes }
    return $part
}
$ghost = @{ CanCollide = $false; CanQuery = $false; CanTouch = $false; CastShadow = $false }
$hidden = $ghost + @{ Transparency = 1 }

$children = New-Object System.Collections.ArrayList
foreach ($place in $layout.placements) {
    if (-not $assets.Contains($place.asset)) { throw "layout.json: '$($place.name)' uses unknown asset '$($place.asset)'" }
    $attributes = [ordered]@{ Asset = $place.asset }
    $only = Get-Field $place 'groups'
    if ($null -ne $only) {
        foreach ($name in $only) { if (-not $assets[$place.asset].groups.Contains($name)) { throw "layout.json: '$($place.name)' uses unknown group '$name'" } }
        $attributes.Groups = $only -join ','
    }
    $parts = New-Object System.Collections.ArrayList
    [void]$parts.Add((New-Part 'Origin' (Get-CFrame $place.position $place.yaw) @(0.2, 0.2, 0.2) '#ffffff' 'SmoothPlastic' ($hidden + @{ Tags = @('UptownArtOrigin') }) $attributes))
    foreach ($box in $place.colliders) {
        [void]$parts.Add((New-Part 'Collider' (Get-CFrame $place.position $place.yaw $box[0..2]) $box[3..5] '#ffffff' 'SmoothPlastic' @{ Transparency = 1; CastShadow = $false }))
    }
    $display = Get-Field $place 'display'
    if ($null -ne $display) {
        [void]$parts.Add((New-Part 'Display' (Get-CFrame $place.position $place.yaw $display[0..2]) $display[3..5] '#1d2025' 'SmoothPlastic' ($ghost + @{ Tags = @('GravityBoard') })))
    }
    [void]$children.Add([ordered]@{ name = $place.name; className = 'Folder'; children = $parts.ToArray() })
}
$blocks = foreach ($block in $layout.blocks) {
    New-Part $block.name (Get-CFrame $block.position 0) $block.size $block.color $block.material $(if ($block.collide) { @{} } else { $ghost })
}
$signs = foreach ($sign in $layout.signs) {
    New-Part $sign.name (Get-CFrame $sign.position $sign.yaw) $sign.size '#1f5f63' 'SmoothPlastic' ($ghost + @{ Tags = @('UptownSign') }) ([ordered]@{ TextKey = $sign.key })
}
[void]$children.Add([ordered]@{ name = 'Blocks'; className = 'Folder'; children = @($blocks) })
[void]$children.Add([ordered]@{ name = 'Signs'; className = 'Folder'; children = @($signs) })
$world = [ordered]@{ className = 'Model'; properties = [ordered]@{ ModelStreamingMode = 'Persistent' }; children = $children.ToArray() }
[IO.File]::WriteAllText((Join-Path $target 'world.model.json'), ($world | ConvertTo-Json -Depth 10), $utf8)

$report | ForEach-Object { Write-Output $_ }
Write-Output ("Built $OutputDirectory ({0} textures, {1:N2} MB of mesh and texture data)" -f $textures.Count, ($script:totalBytes / 1MB))
