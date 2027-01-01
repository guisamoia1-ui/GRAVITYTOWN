<#
.SYNOPSIS
    Turns the original GLB models into data a place file can carry. Needs only Windows PowerShell 5.1.

.DESCRIPTION
    Reads src/gt002/art/catalog.json (which pieces of which models) and src/gt002/art/districts/*.json (where they
    stand, one file per district) and
    writes to build/art, which is generated and not versioned:
      data/*.txt        meshes and colour textures, Base64, in pieces below Roblox's 200,000-character limit
      world.model.json  origins, simple collision boxes, blocks, sign and display parts
      play.model.json   what the districts add to the rules' world: stable zones, checkpoints and anchors
    The sources in assets/uptown are only read. Nothing is uploaded and no asset id is used or invented.
    The same sources always give the same output. Run tools/build-town.ps1 for the whole place.
#>
[CmdletBinding()]
param([string]$OutputDirectory = 'build/art')

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pieceLength = 180000
Add-Type -Path @('GltfArt.cs', 'CityKit.cs', 'Greens.cs', 'Crafts.cs', 'Relief.cs', 'OldUptown.cs', 'ClockgateWard.cs', 'RoofWalk.cs', 'ArrivalWard.cs', 'Horizon.cs', 'MeshPacker.cs', 'WardPlan.cs', 'OpenTown.cs', 'WardCheck.cs', 'WardArt.cs', 'OpenArt.cs', 'Landmarks.cs', 'Monuments.cs', 'FarArt.cs', 'Rock.cs', 'Isle.cs', 'IslePlan.cs', 'SkyPlan.cs', 'IsleArt.cs', 'Ivory.cs', 'Orbit.cs', 'Institute.cs', 'LowerCity.cs', 'DivideKit.cs', 'GuildKit.cs', 'GrandTerminal.cs', 'MapPlan.cs', 'EquipmentKit.cs', 'HookKit.cs', 'HarnessKit.cs', 'AdventureKit.cs', 'Walks.cs', 'Citizens.cs', 'Blend.cs', 'Coarse.cs', 'IsleRim.cs', 'IsleTerrace.cs' | ForEach-Object { Join-Path $PSScriptRoot "art/$_" }) -ReferencedAssemblies System.Drawing, System.Web.Extensions, System.Core -IgnoreWarnings

[Blend]::Folder = Join-Path $root 'assets/gravity-town/models'
$catalog = [IO.File]::ReadAllText((Join-Path $root 'src/gt002/art/catalog.json'), $utf8) | ConvertFrom-Json
$districtFiles = @(Get-ChildItem -LiteralPath (Join-Path $root 'src/gt002/art/districts') -Filter '*.json' | Sort-Object Name)
$target = Join-Path $root $OutputDirectory
$data = Join-Path $target 'data'
$shelf = Join-Path $target "shelf" # what a client asks for only when it comes near (ArtShelf.luau)
if (Test-Path -LiteralPath $shelf) { Remove-Item -LiteralPath $shelf -Recurse -Force }
New-Item -ItemType Directory -Force $shelf | Out-Null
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
function Write-Blob([string]$name, [byte[]]$bytes, [string]$folder = $data) {
    $text = [Convert]::ToBase64String($bytes)
    $script:totalBytes += $bytes.Length
    $count = [int][Math]::Ceiling($text.Length / $pieceLength)
    for ($i = 0; $i -lt $count; $i++) {
        $piece = $text.Substring($i * $pieceLength, [Math]::Min($pieceLength, $text.Length - $i * $pieceLength))
        [IO.File]::WriteAllText((Join-Path $folder "$name.$($i + 1).txt"), $piece, $utf8)
    }
    return $count
}

# What only the founding block of Uptown is drawn with. Nobody of the other side downloads it: it is on the shelf too, and the
# client asks for it when it knows which side its courier is on (UptownArt.luau).
$below = @('Chasm') # the walls of rock around Downtown: only its own couriers see them
$hasBelow = Test-Path (Join-Path $PSScriptRoot "../src/gt002/art/wards/dropgate.json") # no lower city in this build: nobody ever asks for it
$left = @(if (-not $hasBelow) { $below }); if (-not $hasBelow) { $below = @() }
$inWards = New-Object 'Collections.Generic.HashSet[string]'
foreach ($file in Get-ChildItem -LiteralPath (Join-Path $root 'src/gt002/art/wards') -Filter '*.json') {
    foreach ($section in ([IO.File]::ReadAllText($file.FullName, $utf8) | ConvertFrom-Json).sections) {
        foreach ($command in $section.do) { if ($command[0] -eq 'person' -or $command[0] -eq 'asset') { [void]$inWards.Add([string]$command[2]) } }
    }
}
foreach ($match in [regex]::Matches([IO.File]::ReadAllText((Join-Path $root 'src/gt002/art/isle.json'), $utf8), '"(CafeRegular|Greengrocer|Mara|Nico|TownsfolkSimple|DockBell|DispatchConveyor|GravityFlipBoard|RailSignaler)"')) { [void]$inWards.Add($match.Groups[1].Value) } # who lives on the island (Isle.cs)
$homePack = New-Object 'Collections.Generic.SortedSet[string]'
foreach ($districtFile in $districtFiles) {
    foreach ($place in ([IO.File]::ReadAllText($districtFile.FullName, $utf8) | ConvertFrom-Json).placements) { if (-not $inWards.Contains($place.asset)) { [void]$homePack.Add($place.asset) } }
}
function Get-Folder([string]$name) { if ($homePack.Contains($name) -or $below -contains $name) { $shelf } else { $data } }

$textures = [ordered]@{}
function Add-Texture([string]$name, [byte[]]$file, [int]$size) {
    if (-not $textures.Contains($name)) { # the maps of the town have no smaller copies of themselves: dark joints turn into dots far away, so they are drawn paler
        $calm = Get-Field $catalog.calm $name; if ($null -ne $calm) { $file = [ReliefArt]::Calm($file, $calm) }
        $textures[$name] = Write-Blob "t.$name" ([Bc1]::Encode($file, $size))
    }
}


$textures['Boughs'] = Write-Blob 't.Boughs' ([LeafArt]::Encode([IO.File]::ReadAllBytes((Join-Path $root 'assets/gravity-town/sheets/boughs.png')))) # real leaves, blades and petals (tools/blender/boughs.py)

$sky = [ordered]@{} # the painted sky and its clouds, as tools/blender/sky.py left them (SkyCodec.luau)
foreach ($file in @(Get-ChildItem -LiteralPath (Join-Path $root 'assets/gravity-town') -Directory -Filter 'sky' | Get-ChildItem -File -Filter '*.bin' | Sort-Object Name)) { $sky[$file.BaseName] = Write-Blob "s.$($file.BaseName)" ([IO.File]::ReadAllBytes($file.FullName)) }

$grains = @{} # how light the grain of each family is
# The middle colour of each material, and the families: materials that differ only in colour become one mesh, with one
# grey texture and the colours in the vertices (MeshPacker.cs).
$averages = @{}
foreach ($item in $catalog.kit.materials.PSObject.Properties) {
    $texture = Get-Field $item.Value 'texture'
    $flat = Get-Field $item.Value 'color'
    if ($null -ne $texture) { $averages[$item.Name] = [MeshPacker]::Average([GltfFile]::ReadFile((Get-SourcePath "assets/uptown/materials/$texture/${texture}_Color.jpg"))) }
    $worn = Get-Field $item.Value 'tint'; if ($null -ne $worn) { $averages[$item.Name] = [double[]]@(ConvertTo-Rgb $worn) } # the colour of the canon over the grain of the texture
    if ($null -eq $texture -and $null -ne $flat) { $averages[$item.Name] = [double[]]@(ConvertTo-Rgb $flat) }
    if ($averages.ContainsKey($item.Name)) { [CityKit]::Colours[$item.Name] = [MeshPacker]::Tint($averages[$item.Name], 1) }
}
$joins = New-Object System.Collections.ArrayList
$familyLook = @{}
$familyTint = @{}
foreach ($entry in $catalog.kit.families.PSObject.Properties) {
    $family = $entry.Value
    $look = [ordered]@{ material = $family.material }
    $members = @($family.of)
    $grain = Get-Field $family 'grain'
    $sheet = @(Get-Field $family 'sheet' | ForEach-Object { $_ } | Where-Object { $_ })
    $level = 1.0
    if ($null -ne $grain) {
        [double[][]]$colours = @(foreach ($member in $members) { , $averages[$member] })
        $level = [MeshPacker]::Level($colours)
        $size = Get-Field $catalog.tileSize $grain $catalog.tileSize.default
        $look.texture = $entry.Name
        $grains[$entry.Name] = $level
        Add-Texture $entry.Name ([MeshPacker]::Grain([GltfFile]::ReadFile((Get-SourcePath "assets/uptown/materials/$grain/${grain}_Color.jpg")), $size, $level)) $size
    } elseif ($sheet.Count -gt 0) {
        [byte[][]]$files = @(foreach ($texture in $sheet) { , [GltfFile]::ReadFile((Get-SourcePath "assets/uptown/materials/$texture/${texture}_Color.jpg")) })
        $look.texture = $entry.Name
        Add-Texture $entry.Name ([MeshPacker]::Sheet($files, 512)) 512
    }
    $see = Get-Field $family 'transparency'
    if ($null -ne $see) { $look.transparency = $see }
    $deep = Get-Field $family 'relief'; if ($null -ne $deep) { $look.relief = $deep }
    $familyLook[$entry.Name] = [pscustomobject]$look
    foreach ($member in $members) {
        $cell = if ($null -ne $grain) { -1 } elseif ($sheet -contains $member) { [Array]::IndexOf($sheet, $member) } else { 3 }
        [byte[]]$tint = if ($cell -ge 0 -and $cell -lt 3) { 255, 255, 255, 255 } else { [MeshPacker]::Tint($averages[$member], $level) }
        $familyTint[$member] = $tint
        [void]$joins.Add(@{ material = $member; family = $entry.Name; tint = $tint; cell = $cell })
    }
}

$assets = [ordered]@{}
$report = New-Object System.Collections.ArrayList
foreach ($entry in $catalog.assets.PSObject.Properties) {
    if (-not $inWards.Contains($entry.Name) -and -not $homePack.Contains($entry.Name) -and $catalog.always -notcontains $entry.Name) { continue } # nobody would see it: it is not downloaded
    $asset = $entry.Value
    $file = New-Object GltfFile (Get-SourcePath $asset.glb)
    $groups = [ordered]@{}
    $triangles = 0
    foreach ($item in $asset.groups.PSObject.Properties) {
        $group = $item.Value
        $nodes = @($group.nodes)
        $colors = Get-Field $group 'nodeColors'
        $members = Get-Field $group 'members' # the materials of its nodes, when they are drawn as a family
        $origin = if (Get-Field $group 'centered') { $file.Translation($nodes[0]) } else { [double[]](Get-Field $asset 'origin' @(0, 0, 0)) }
        $mesh = New-Object GltfMesh
        for ($i = 0; $i -lt $nodes.Count; $i++) {
            $color = $null
            if ($null -ne $colors) { $color = [byte[]](@(ConvertTo-Rgb $colors[$i]) + 255) }
            if ($null -ne $members) { $color = [byte[]]$familyTint[$members[$i]] }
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
            pieces = Write-Blob "m.$($entry.Name).$($item.Name)" $blob (Get-Folder $entry.Name)
            center = @($mesh.Center | ForEach-Object { [Math]::Round($_, 5) })
            material = $group.material
        }
        $texture = Get-Field $group 'texture'
        if ($texture -eq 'atlas') {
            $info.texture = $entry.Name
            Add-Texture $entry.Name ($file.Image('_Color')) $asset.atlasSize
        } elseif ($null -ne $texture) {
            $info.texture = $texture
            if (-not $textures.Contains($texture)) { Add-Texture $texture ([GltfFile]::ReadFile((Get-SourcePath "assets/uptown/materials/$texture/${texture}_Color.jpg"))) (Get-Field $catalog.tileSize $texture $catalog.tileSize.default) }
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
# --- architecture drawn by code: one mesh per material for each composition
foreach ($item in $catalog.kit.materials.PSObject.Properties) {
    $texture = Get-Field $item.Value 'texture'
    $tile = Get-Field $item.Value 'tile' # of a material that only has a colour and gets its grain from a family
    if ($null -ne $tile) { [CityKit]::StudsPerTile[$item.Name] = [double]$tile }
    $source = if ($null -ne $texture) { Get-SourcePath "assets/uptown/materials/$texture/$texture.json" }
    if ($null -ne $source) {
        $manifest = $utf8.GetString([GltfFile]::ReadFile($source)) | ConvertFrom-Json
        [CityKit]::StudsPerTile[$item.Name] = [double](Get-Field $manifest 'studsPerTile' 4)
    }
}
function Add-Drawing([string]$name, $kit, [bool]$far, [string]$folder = $data) {
    foreach ($join in $joins) { [MeshPacker]::Join($kit, $join.material, $join.family, $join.tint, $join.cell) }
    [MeshPacker]::Split($kit)
    $groups = [ordered]@{}
    $triangles = 0
    foreach ($material in @($kit.Meshes.Keys)) {
        $plain = $material -replace '\d+$', ''
        $look = if ($familyLook.ContainsKey($plain)) { $familyLook[$plain] } elseif ($plain -like 'Detail*') { $catalog.kit.materials.Detail } else { Get-Field $catalog.kit.materials $plain }
        if ($null -eq $look) { throw "$name uses '$material', which has no look in catalog.json" }
        $mesh = $kit.Meshes[$material]
        $blob = $mesh.ToBlob()
        $info = [ordered]@{
            pieces = Write-Blob "m.$name.$material" $blob $folder
            center = @($mesh.Center | ForEach-Object { [Math]::Round($_, 5) })
            material = $look.material
        }
        $texture = Get-Field $look 'texture'
        $sheet = Get-Field $look 'sheet'; if ($null -ne $sheet) { $info.texture = $sheet; $info.cut = $true }
        if ($null -ne $texture) {
            $info.texture = $texture
            if (-not $textures.Contains($texture)) { Add-Texture $texture ([GltfFile]::ReadFile((Get-SourcePath "assets/uptown/materials/$texture/${texture}_Color.jpg"))) (Get-Field $catalog.tileSize $texture $catalog.tileSize.default) }
        }
        $relief = Get-Field $look 'relief'; if ($null -ne $relief) { $info.relief = $relief }
        $flat = Get-Field $look 'color'
        if ($null -ne $flat) { $info.color = @(ConvertTo-Rgb $flat) }
        $see = Get-Field $look 'transparency'
        if ($null -ne $see) { $info.transparency = $see }
        if ($far) { $info.far = $true }
        if ($plain -like 'Detail*') { $info.near = $true }
        $groups[$material] = $info
        $triangles += $mesh.Triangles.Count
    }
    $assets[$name] = [ordered]@{ groups = $groups; attachments = [ordered]@{} }
    [void]$report.Add("  ${name}: $($groups.Count) meshes, $triangles triangles")
}
# --- the people with a trade (tools/blender/agents.py): six limbs with their joints, for those who stand and for those who walk
$cast = @(Get-ChildItem -LiteralPath ([Blend]::Folder) -Filter '*.LegR.gtb' | Sort-Object Name | ForEach-Object { $_.Name -replace '\.LegR\.gtb$', '' })
foreach ($name in $cast) {
    $groups = [ordered]@{}; $triangles = 0
    foreach ($limb in [OldUptown]::CitizenLimbs) {
        $kit = New-Object CityKit; [Blend]::Into($kit, "$name.$limb"); $mesh = $kit.Meshes['Paint']; $triangles += $mesh.Triangles.Count
        $groups[$limb] = [ordered]@{ pieces = Write-Blob "m.$name.$limb" ($mesh.ToBlob()) $shelf; center = @($mesh.Center | ForEach-Object { [Math]::Round($_, 5) }); material = 'SmoothPlastic'; pivot = [OldUptown]::CitizenPivot($limb) }
    }
    $assets[$name] = [ordered]@{ groups = $groups; attachments = [ordered]@{} }
    [void]$report.Add("  ${name}: 6 limbs, $triangles triangles")
}
# --- what a session, a route or an event shows to those who take part and puts away again (ArtRig): in no ward's drawing
$stage = @('InstituteRing', 'SessionArrow', 'SessionPlate', 'PulseOrb', 'RoofMark')
$planFiles = @(Get-ChildItem -LiteralPath (Join-Path $root 'src/gt002/art/wards') -Filter '*.json' | Sort-Object Name)
foreach ($file in $planFiles) { [void][OldUptown]::Built.Add([string]([IO.File]::ReadAllText($file.FullName, $utf8) | ConvertFrom-Json).id) } # their silhouettes leave the horizon
foreach ($name in $catalog.kit.compositions) { if ($left -contains $name) { continue } Add-Drawing $name ([OldUptown]::Build($name)) ($name -like 'Skyline*' -or $name -like 'Heart*' -or $name -eq 'Chasm') (Get-Folder $name) }

# --- the wards: one plan each (src/gt002/art/wards), checked before anything is drawn from it
[OldUptown]::LoadKit((Join-Path $root 'src/gt002/art/ward-kit.json'))
$wardWorld = Join-Path $target 'wards'; $wardRules = Join-Path $target 'ward-rules'
foreach ($folder in $wardWorld, $wardRules) { if (Test-Path -LiteralPath $folder) { Remove-Item -LiteralPath $folder -Recurse -Force }; New-Item -ItemType Directory -Force $folder | Out-Null }
$open = New-Object "Collections.Generic.List[WardPlan]"; $others = New-Object "Collections.Generic.List[WardPlan]"; $atlas = New-Object Text.StringBuilder; $routes = New-Object Text.StringBuilder; $library = New-Object Collections.Generic.SortedSet[string]; $wards = [ordered]@{}; $gateways = New-Object 'Collections.Generic.List[WardGate]'
foreach ($file in $planFiles) {
    $plan = [WardPlan]::Load($file.FullName)
    $check = New-Object WardCheck $plan, $null
    if (-not $plan.Open) { $check.Closed() } # an open ward has no nets: its rails, covers and rock keep people safe
    $check.Residents(); $check.Reachable(); if ($plan.Open) { $open.Add($plan) } elseif ($plan.District -eq "THE_DIVIDE" -or $plan.Below) { $others.Add($plan) }
    if ($check.Problems.Count) { throw "$($file.Name): $($check.Problems -join '; ')" }
    Add-Drawing "Shell$($plan.Id)" ([OldUptown]::Shell($plan)) $false $shelf
    Add-Drawing "Far$($plan.Id)" ([OldUptown]::Silhouette($plan)) $true $shelf
    foreach ($module in $plan.Modules) { [void]$library.Add($module.Name); foreach ($shape in [WardPlan]::ShapesOf($module.Name)) { [void]$library.Add($shape) } }
    foreach ($point in $plan.Points) { if (('PERSON', 'ASSET') -contains $point.Kind -and -not $assets.Contains($point.Look)) { throw "$($file.Name): '$($point.Id)' uses unknown asset '$($point.Look)'" } }
    [IO.File]::WriteAllText((Join-Path $wardWorld "$($plan.Id).model.json"), $plan.WorldJson(), $utf8)
    [IO.File]::WriteAllText((Join-Path $wardRules "$($plan.Id).model.json"), $plan.RulesJson(), $utf8)
    [IO.File]::WriteAllText((Join-Path $data "Ward.$($plan.Id).txt"), $plan.PackJson($null), $utf8)
    [void]$atlas.Append($plan.AtlasLuau($check.GraphLuau())); [void]$routes.Append($check.RoutesLuau()); $wards[$plan.Id] = 1
    if (-not $plan.Below) { $check.Walks(); [IO.File]::WriteAllText((Join-Path $data "Walk.$($plan.Id).txt"), $check.WalksText(), $utf8); foreach ($gate in $plan.Gates) { $gateways.Add($gate) } }
}
# --- the rock of the islands: Terrain in the place, and a coarse mesh inside it for whoever is too far away to be sent it
$rock = [Rock]::Grow($root, $open, $others)
[IO.File]::WriteAllText((Join-Path $target "terrain.txt"), [Convert]::ToBase64String($rock.SmoothGrid()), $utf8)
$mass = New-Object CityKit; $rock.DrawFar($mass); Add-Drawing "IslandRock" $mass $true $shelf; [void]$homePack.Add("IslandRock")
[void]$report.Add(("  rock: {0} x {1} x {2} cubes, {3} solid" -f $rock.NX, $rock.NY, $rock.NZ, $rock.Solid))
foreach ($name in $stage) { [void]$library.Add($name) }
foreach ($name in $library) { Add-Drawing $name ([OldUptown]::Module($name)) $false $shelf }
foreach ($name in [OldUptown]::Equipment) { Add-Drawing $name ([OldUptown]::DrawEquipment($name)) $false }
# --- the people who walk through the town: a mesh for every limb, with the joint it turns around (Citizens.luau)
$people = @(0..([OldUptown]::CitizenKinds - 1) | ForEach-Object { "Citizen$_" }) + 'CitizenLoad'
foreach ($name in $people) {
    $groups = [ordered]@{}; $kind = if ($name -eq 'CitizenLoad') { 0 } else { [int]$name.Substring(7) }
    foreach ($limb in $(if ($name -eq 'CitizenLoad') { 'Crate', 'Parcel' } else { [OldUptown]::CitizenLimbs })) {
        $kit = [OldUptown]::Citizen($kind, $limb); $mesh = $kit.Meshes['Detail']; $blob = $mesh.ToBlob()
        $groups[$limb] = [ordered]@{ pieces = Write-Blob "m.$name.$limb" $blob $shelf; center = @($mesh.Center | ForEach-Object { [Math]::Round($_, 5) }); material = 'SmoothPlastic' }
        if ($name -ne 'CitizenLoad') { $groups[$limb].pivot = [OldUptown]::CitizenPivot($limb) }
    }
    $assets[$name] = [ordered]@{ groups = $groups; attachments = [ordered]@{} }
}
$people += $cast
foreach ($picture in Get-ChildItem -LiteralPath (Join-Path $root 'src/gt002/art/pictures') -Filter '*.jpg' | Sort-Object Name) { Add-Texture $picture.BaseName ([IO.File]::ReadAllBytes($picture.FullName)) 512 } # real views of the game, for the screen where a side is chosen
$later = @($wards.Keys | ForEach-Object { "Shell$_"; "Far$_" }) + @($library) + @([OldUptown]::Equipment) + $people + $below # built by the client only when somebody comes near
$generated = "--!strict`n-- Generated by tools/build-art.ps1 from src/gt002/art/wards. Change the plans, not this file.`n"
[IO.File]::WriteAllText((Join-Path $target 'WardAtlas.luau'), "$($generated)return {`n$($atlas)}`n", $utf8)
[IO.File]::WriteAllText((Join-Path $target 'WardRoutes.luau'), "$($generated)return {`n$($routes)}`n", $utf8)
[IO.File]::WriteAllText((Join-Path $target 'SkyLines.luau'), [SkyPlan]::Lua([Isle]::Of((Join-Path $root 'src/gt002/art'))), $utf8) # the cables between its terraces
[IO.File]::WriteAllText((Join-Path $target 'CityStreets.luau'), [MapPlan]::CityStreets(@($planFiles.FullName), @($districtFiles.FullName)), $utf8) # what the map draws
# --- how the surfaces stand out: on the shelf, for clients that draw it (Relief.luau)
$reliefs = [ordered]@{}
foreach ($entry in $catalog.kit.reliefs.PSObject.Properties) {
    $r = $entry.Value
    $blob = [ReliefArt]::Encode((Join-Path $root "assets/uptown/materials/$($r.from)"), $r.size, (Get-Field $r 'depth' 1), [bool](Get-Field $r 'own' $false), (Get-Field $r 'rough' 0))
    $reliefs[$entry.Name] = [ordered]@{ pieces = Write-Blob "m.Relief$($entry.Name).Map" $blob $shelf; metal = Get-Field $r 'metal' 0 }
    # A part with relief takes its colour either from a picture or from its vertices, not from both: a family with a grain keeps its vertices.
    if ($grains.Contains($entry.Name)) { $reliefs[$entry.Name].shade = [Math]::Round($grains[$entry.Name], 3) } else { $reliefs[$entry.Name].texture = $r.from; if (-not $textures.Contains($r.from)) { $reliefs.Remove($entry.Name); continue } } # nothing here is made of it
}
if ($env:GT_WEIGH) { [OldUptown]::Weight.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 70 | ForEach-Object { "WEIGH {0,8:n0}  {1}" -f $_.Value, $_.Key } }
$index = [ordered]@{ version = 1; assets = $assets; textures = $textures; sky = $sky; reliefs = $reliefs; wards = $wards; later = $later; shelf = @($wards.Keys | ForEach-Object { "Shell$_"; "Far$_" }) + @($library) + @($homePack) + $people + $below; home = @($homePack); below = $below; people = @($people) + $stage }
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
# the look of an invisible part that gameplay finds by its tag; same properties as in the lab
$zoneLook = @{ CanCollide = $false; CanQuery = $false; CanTouch = $false; CastShadow = $false; Transparency = 1; Tags = @('StableZone') }
$play = New-Object System.Collections.ArrayList
$ghost = @{ CanCollide = $false; CanQuery = $false; CanTouch = $false; CastShadow = $false }
$hidden = $ghost + @{ Transparency = 1 }

$districts = foreach ($districtFile in $districtFiles) {
$layout = [IO.File]::ReadAllText($districtFile.FullName, $utf8) | ConvertFrom-Json
$children = New-Object System.Collections.ArrayList
foreach ($place in $layout.placements) {
    if (-not $assets.Contains($place.asset)) { throw "$($districtFile.Name): '$($place.name)' uses unknown asset '$($place.asset)'" }
    $attributes = [ordered]@{ Asset = $place.asset }
    $only = Get-Field $place 'groups'
    if ($null -ne $only) {
        foreach ($name in $only) { if (-not $assets[$place.asset].groups.Contains($name)) { throw "$($districtFile.Name): '$($place.name)' uses unknown group '$name'" } }
        $attributes.Groups = $only -join ','
    }
    $holder = Get-Field $place 'holder'
    if ($null -ne $holder) { $attributes.Holder = $holder }
    $scale = Get-Field $place 'scale'
    if ($null -ne $scale) { $attributes.Scale = $scale }
    $tags = @('UptownArtOrigin') + @(Get-Field $place 'tag' @())
    $parts = New-Object System.Collections.ArrayList
    [void]$parts.Add((New-Part 'Origin' (Get-CFrame $place.position $place.yaw) @(0.2, 0.2, 0.2) '#ffffff' 'SmoothPlastic' ($hidden + @{ Tags = $tags }) $attributes))
    $number = -1
    foreach ($box in $place.colliders) {
        $solid = @{ Transparency = 1; CastShadow = $false }
        # a volume as big as a house also stops the camera (CameraWalls); rails, lamps and planters do not
        if ($box[3] -ge 4 -and $box[4] -ge 7 -and $box[5] -ge 4) { $solid.Tags = @('UptownWall') }
        if (Get-Field $place 'vault') { $solid.Tags = @('GravityVault') } # a low rail that a running courier goes over (VaultRules.luau)
        # the Gravity Hook takes the top edge of these (HookRules.luau): all boxes of a placement, or the ones with these numbers
        $hook = Get-Field $place 'hook'; $number++
        if ($hook -is [bool] -or ($null -ne $hook -and $hook -contains $number)) { $solid.Tags = @($solid["Tags"] | Where-Object { $_ }) + @('GravityHook') }
        [void]$parts.Add((New-Part 'Collider' (Get-CFrame $place.position $place.yaw $box[0..2]) $box[3..5] '#ffffff' 'SmoothPlastic' $solid))
    }
    $display = Get-Field $place 'display'
    if ($null -ne $display) {
        [void]$parts.Add((New-Part 'Display' (Get-CFrame $place.position $place.yaw $display[0..2]) $display[3..5] '#1d2025' 'SmoothPlastic' ($ghost + @{ Tags = @('GravityBoard') })))
    }
    [void]$children.Add([ordered]@{ name = $place.name; className = 'Folder'; children = $parts.ToArray() })
}
$blocks = foreach ($block in $layout.blocks) {
    # `tilt` leans a block around the z axis, for stairs; a hidden block is only solid
    $frame = Get-CFrame $block.position 0; $tilt = Get-Field $block 'tilt'
    if ($null -ne $tilt) { $a = $tilt * [Math]::PI / 180; $c = [Math]::Round([Math]::Cos($a), 6); $s = [Math]::Round([Math]::Sin($a), 6); $frame = @($block.position) + @($c, (0 - $s), 0, $s, $c, 0, 0, 0, 1) }
    $lean = Get-Field $block 'lean' # the same around the x axis
    if ($null -ne $lean) { $a = $lean * [Math]::PI / 180; $c = [Math]::Round([Math]::Cos($a), 6); $s = [Math]::Round([Math]::Sin($a), 6); $frame = @($block.position) + @(1, 0, 0, 0, $c, (0 - $s), 0, $s, $c) }
    $kind = if (Get-Field $block 'hidden') { @{ Transparency = 1; CastShadow = $false } } elseif ($block.collide) { @{} } else { @{} + $ghost }
    if (Get-Field $block 'hook') { $kind.Tags = @('GravityHook') }
    New-Part $block.name $frame $block.size $block.color $block.material $kind
}
# what stops the camera without being solid: awnings and pillars (CameraWalls)
$cameraWalls = foreach ($box in $layout.cameraWalls) { New-Part 'CameraWall' (Get-CFrame $box[0..2] 0) $box[3..5] '#ffffff' 'SmoothPlastic' ($hidden + @{ Tags = @('UptownWall') }) }
[void]$children.Add([ordered]@{ name = 'CameraWalls'; className = 'Folder'; children = @($cameraWalls) })
$signs = foreach ($sign in $layout.signs) {
    # a sign with a style writes on a board that is already drawn: its own plate is not seen (UptownSigns.luau)
    $style = Get-Field $sign 'style'; $about = [ordered]@{ TextKey = $sign.key }; if ($null -ne $style) { $about.Style = $style }
    New-Part $sign.name (Get-CFrame $sign.position $sign.yaw) $sign.size '#2c5750' 'SmoothPlastic' ($ghost + @{ Tags = @('UptownSign') } + $(if ($null -ne $style) { @{ Transparency = 1 } } else { @{} })) $about
}
[void]$children.Add([ordered]@{ name = 'Blocks'; className = 'Folder'; children = @($blocks) })
$terminals = foreach ($terminal in $layout.terminals) {
    New-Part $terminal.id (Get-CFrame $terminal.position 0) @(1, 0.2, 1) '#ffffff' 'SmoothPlastic' ($hidden + @{ Tags = @('DeliveryTerminal') }) ([ordered]@{ Id = $terminal.id })
}
[void]$children.Add([ordered]@{ name = 'Signs'; className = 'Folder'; children = @($signs) })
[void]$children.Add([ordered]@{ name = 'Terminals'; className = 'Folder'; children = @($terminals) })
$lights = foreach ($light in $layout.lights) {
    $lamp = New-Part 'Light' (Get-CFrame $light.position 0) @(0.2, 0.2, 0.2) '#ffffff' 'SmoothPlastic' $hidden
    $lamp.children = @([ordered]@{ name = 'PointLight'; className = 'PointLight'; properties = [ordered]@{ Color = @(1, 0.698, 0.369); Range = $light.range; Brightness = $light.brightness; Shadows = $false } })
    $lamp
}
[void]$children.Add([ordered]@{ name = 'Lights'; className = 'Folder'; children = @($lights) })
$steam = foreach ($vent in $layout.steam) { New-Part 'Vent' (Get-CFrame $vent.position 0) @(0.2, 0.2, 0.2) '#ffffff' 'SmoothPlastic' ($hidden + @{ Tags = @('UptownVent') }) ([ordered]@{ Scale = $vent.size }) }
[void]$children.Add([ordered]@{ name = 'Vents'; className = 'Folder'; children = @($steam) })
$clocks = foreach ($clock in (Get-Field $layout 'clocks' @())) { New-Part 'Dial' (Get-CFrame $clock.position $clock.yaw) @(($clock.radius * 2), ($clock.radius * 2), 0.1) '#ffffff' 'SmoothPlastic' ($hidden + @{ Tags = @('UptownClock') }) }
if ($null -ne $clocks) { [void]$children.Add([ordered]@{ name = 'Clocks'; className = 'Folder'; children = @($clocks) }) }
foreach ($zone in (Get-Field $layout 'stableZones' @())) { [void]$play.Add((New-Part $zone.id (Get-CFrame $zone.position 0) $zone.size '#6fc3a2' 'SmoothPlastic' $zoneLook ([ordered]@{ Id = $zone.id }))) }
foreach ($pad in (Get-Field $layout 'checkpoints' @())) { [void]$play.Add((New-Part $pad.id (Get-CFrame $pad.position 0) $pad.size '#cbb795' 'Limestone' @{ Transparency = 1; CastShadow = $false; Tags = @('GravityCheckpoint') } ([ordered]@{ Id = $pad.id }))) }
foreach ($anchor in (Get-Field $layout 'anchors' @())) { [void]$play.Add((New-Part $anchor.id (Get-CFrame $anchor.position 0) @(2, 2, 2) '#d08a45' 'Metal' @{ Shape = 'Ball'; Transparency = 1; CastShadow = $false; Tags = @('GravityAnchor') } ([ordered]@{ Id = $anchor.id }))) }
[ordered]@{ name = $layout.name; className = 'Folder'; children = $children.ToArray() }
}
$world = [ordered]@{ className = 'Model'; properties = [ordered]@{ ModelStreamingMode = 'Persistent' }; children = @($districts) }
[IO.File]::WriteAllText((Join-Path $target 'world.model.json'), ($world | ConvertTo-Json -Depth 10), $utf8)

$rules = [ordered]@{ className = 'Model'; properties = [ordered]@{ ModelStreamingMode = 'Persistent' }; children = $play.ToArray() }
[IO.File]::WriteAllText((Join-Path $target 'play.model.json'), ($rules | ConvertTo-Json -Depth 10), $utf8)

# The lab (src/world/GravityLab.model.json) is a place of its own since GT-RESET-01 (default.project.json): the first island has no
# founding block any more. Its old plans and look are in src/gt002/art/legacy/home and in the history.

$report | ForEach-Object { Write-Output $_ }
Write-Output ("Built $OutputDirectory ({0} textures, {1:N2} MB of mesh and texture data)" -f $textures.Count, ($script:totalBytes / 1MB))
