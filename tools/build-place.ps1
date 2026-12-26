<#
.SYNOPSIS
    Builds a Roblox place file (.rbxlx) from default.project.json. Needs only Windows PowerShell 5.1.

.DESCRIPTION
    Reads the subset of the Rojo project format this repository uses: $className, $path, $properties,
    $attributes, *.luau / *.server.luau / *.client.luau, init scripts, *.txt (a StringValue) and *.model.json.
    It stops with an error on anything it does not know, so a build never drops something silently.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-place.ps1
#>
[CmdletBinding()]
param(
    [string]$Project = 'default.project.json',
    [string]$Output = 'build/GravityLab.rbxlx'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2

$root = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$invariant = [System.Globalization.CultureInfo]::InvariantCulture

# Property name -> XML type (and serialized name, when it differs).
$propertyTypes = @{
    Anchored = 'bool'; CanCollide = 'bool'; CanQuery = 'bool'; CanTouch = 'bool'; CastShadow = 'bool'
    Neutral = 'bool'; StreamingEnabled = 'bool'; GlobalShadows = 'bool'
    Duration = 'int'
    Range = 'float'; Shadows = 'bool'
    PrioritizeLightingQuality = 'bool'; GeographicLatitude = 'float'; ShadowSoftness = 'float'; Intensity = 'float'; Threshold = 'float'
    Technology = 'enum'; LightingStyle = 'enum'; TonemapperPreset = 'enum'
    Transparency = 'float'; Gravity = 'float'; FallenPartsDestroyHeight = 'float'; Brightness = 'float'
    ClockTime = 'time'
    CFrame = 'cframe'; Size = 'size'; Color = 'color3uint8'; Ambient = 'color3'; OutdoorAmbient = 'color3'
    ColorShift_Top = 'color3'; EnvironmentDiffuseScale = 'float'; EnvironmentSpecularScale = 'float'
    Decay = 'color3'; Density = 'float'; Haze = 'float'; Glare = 'float'; Offset = 'float'
    Tags = 'tags'
    Value = 'string' # StringValue
    TopSurface = 'enum'; BottomSurface = 'enum'
    Material = 'enum'; Shape = 'enum'; ModelStreamingMode = 'enum'; AuthorityMode = 'enum'; SignalBehavior = 'enum'
    NextGenerationReplication = 'enum'; PlayerScriptsUseInputActionSystem = 'enum'; UseFixedSimulation = 'enum'
}

# The same name can have another type in another class.
$classPropertyTypes = @{ 'Atmosphere.Color' = 'color3'; 'PointLight.Color' = 'color3'; 'BloomEffect.Size' = 'float' }

$rollout = @{ Default = 0; Disabled = 1; Enabled = 2 }
$enums = @{
    Material = @{
        SmoothPlastic = 272; Neon = 288; Wood = 512; WoodPlanks = 528; Concrete = 816; Brick = 848
        CorrodedMetal = 1040; Slate = 800; Limestone = 820; Pavement = 836; Cobblestone = 880; DiamondPlate = 1056; Metal = 1088; Glass = 1568
    }
    Technology = @{ ShadowMap = 3; Future = 4; Unified = 5 }
    LightingStyle = @{ Realistic = 0; Soft = 1 }
    TonemapperPreset = @{ Default = 0; Retro = 1 }
    Shape = @{ Ball = 0; Block = 1; Cylinder = 2 }
    ModelStreamingMode = @{ Default = 0; Atomic = 1; Persistent = 2; PersistentPerPlayer = 3; Nonatomic = 4 }
    # Always given for parts: a file without them loads as Studs/Inlet, and the engine then joins touching parts.
    TopSurface = @{ Smooth = 0 }
    BottomSurface = @{ Smooth = 0 }
    AuthorityMode = @{ Server = 0; Automatic = 1 }
    SignalBehavior = @{ Default = 0; Immediate = 1; Deferred = 2 }
    NextGenerationReplication = $rollout
    PlayerScriptsUseInputActionSystem = $rollout
    UseFixedSimulation = $rollout
}

$xml = New-Object System.Text.StringBuilder
$script:referent = 0
$script:instanceCount = 0

function Format-Number($value) { return ([double]$value).ToString('R', $invariant) }

function Get-Field($object, [string]$name) {
    if ($null -eq $object) { return $null }
    $property = $object.PSObject.Properties[$name]
    if ($null -eq $property) { return $null }
    return , $property.Value
}

function Add-Line([string]$text) { [void]$xml.Append($text).Append("`n") }

function Add-Property([string]$className, [string]$name, $value) {
    if (-not $propertyTypes.ContainsKey($name)) { throw "Unknown property '$name': add its type to tools/build-place.ps1" }
    $type = if ($classPropertyTypes.ContainsKey("$className.$name")) { $classPropertyTypes["$className.$name"] } else { $propertyTypes[$name] }
    switch ($type) {
        'bool' { Add-Line "<bool name=`"$name`">$(([bool]$value).ToString().ToLowerInvariant())</bool>" }
        'string' { Add-Line "<string name=`"$name`">$([System.Security.SecurityElement]::Escape([string]$value))</string>" }
        'int' { Add-Line "<int name=`"$name`">$([int]$value)</int>" }
        'float' { Add-Line "<float name=`"$name`">$(Format-Number $value)</float>" }
        'time' {
            $time = [TimeSpan]::FromHours([double]$value)
            Add-Line "<string name=`"TimeOfDay`">$($time.ToString('hh\:mm\:ss'))</string>"
        }
        'enum' {
            $items = $enums[$name]
            if (-not $items.ContainsKey([string]$value)) { throw "Unknown $name '$value': add it to tools/build-place.ps1" }
            $xmlName = if ($name -eq 'Shape') { 'shape' } else { $name }
            Add-Line "<token name=`"$xmlName`">$($items[[string]$value])</token>"
        }
        'size' {
            Add-Line "<Vector3 name=`"size`"><X>$(Format-Number $value[0])</X><Y>$(Format-Number $value[1])</Y><Z>$(Format-Number $value[2])</Z></Vector3>"
        }
        'cframe' {
            if ($value.Count -ne 12) { throw 'CFrame needs 12 numbers' }
            $tags = 'X', 'Y', 'Z', 'R00', 'R01', 'R02', 'R10', 'R11', 'R12', 'R20', 'R21', 'R22'
            $body = for ($i = 0; $i -lt 12; $i++) { "<$($tags[$i])>$(Format-Number $value[$i])</$($tags[$i])>" }
            Add-Line "<CoordinateFrame name=`"CFrame`">$($body -join '')</CoordinateFrame>"
        }
        'color3' {
            Add-Line "<Color3 name=`"$name`"><R>$(Format-Number $value[0])</R><G>$(Format-Number $value[1])</G><B>$(Format-Number $value[2])</B></Color3>"
        }
        'color3uint8' {
            $channel = foreach ($part in $value) { [uint32][Math]::Round([double]$part * 255) }
            $packed = [uint64]4278190080 + $channel[0] * 65536 + $channel[1] * 256 + $channel[2]
            Add-Line "<Color3uint8 name=`"Color3uint8`">$packed</Color3uint8>"
        }
        'tags' {
            $bytes = $utf8.GetBytes((@($value) -join [string][char]0))
            Add-Line "<BinaryString name=`"Tags`">$([Convert]::ToBase64String($bytes))</BinaryString>"
        }
    }
}

function Add-Attributes($attributes) {
    $entries = @($attributes.PSObject.Properties)
    if ($entries.Count -eq 0) { return }
    $stream = New-Object System.IO.MemoryStream
    $writer = New-Object System.IO.BinaryWriter($stream)
    $writer.Write([uint32]$entries.Count)
    foreach ($entry in $entries) {
        $key = $utf8.GetBytes($entry.Name)
        $writer.Write([uint32]$key.Length)
        $writer.Write($key)
        if ($entry.Value -is [bool]) {
            $writer.Write([byte]3)
            $writer.Write([byte][int]$entry.Value)
        } elseif ($entry.Value -is [string]) {
            $text = $utf8.GetBytes($entry.Value)
            $writer.Write([byte]2)
            $writer.Write([uint32]$text.Length)
            $writer.Write($text)
        } elseif ($entry.Value -is [ValueType]) {
            $writer.Write([byte]6)
            $writer.Write([double]$entry.Value)
        } else {
            throw "Unsupported attribute type for '$($entry.Name)'"
        }
    }
    $writer.Flush()
    Add-Line "<BinaryString name=`"AttributesSerialize`">$([Convert]::ToBase64String($stream.ToArray()))</BinaryString>"
}

function Open-Item([string]$className, [string]$name, $properties, $attributes, [string]$source) {
    $script:referent++
    $script:instanceCount++
    Add-Line "<Item class=`"$className`" referent=`"RBX$($script:referent)`">"
    Add-Line '<Properties>'
    Add-Line "<string name=`"Name`">$([System.Security.SecurityElement]::Escape($name))</string>"
    if ($null -ne $properties) { foreach ($entry in $properties.PSObject.Properties) { Add-Property $className $entry.Name $entry.Value } }
    if ($null -ne $attributes) { Add-Attributes $attributes }
    if ($source) {
        $safe = $source.Replace(']]>', ']]]]><![CDATA[>')
        Add-Line "<ProtectedString name=`"Source`"><![CDATA[$safe]]></ProtectedString>"
    }
    Add-Line '</Properties>'
}

function Close-Item { Add-Line '</Item>' }

function Add-ModelNode($node, [string]$name) {
    Open-Item (Get-Field $node 'className') $name (Get-Field $node 'properties') (Get-Field $node 'attributes') ''
    $children = Get-Field $node 'children'
    if ($null -ne $children) { foreach ($child in $children) { Add-ModelNode $child $child.name } }
    Close-Item
}

function Get-ScriptKind([string]$fileName) {
    if ($fileName -match '^(.+)\.server\.luau$') { return @{ Name = $Matches[1]; Class = 'Script' } }
    if ($fileName -match '^(.+)\.client\.luau$') { return @{ Name = $Matches[1]; Class = 'LocalScript' } }
    if ($fileName -match '^(.+)\.luau$') { return @{ Name = $Matches[1]; Class = 'ModuleScript' } }
    return $null
}

# Adds the instance for a file or folder. $children adds project nodes declared under the same key.
function Add-Path([string]$path, [string]$name, [scriptblock]$children) {
    $item = Get-Item -LiteralPath $path
    if ($item.PSIsContainer) {
        $class, $source, $initName = 'Folder', '', ''
        foreach ($candidate in 'init.luau', 'init.server.luau', 'init.client.luau') {
            $file = Join-Path $path $candidate
            if (Test-Path -LiteralPath $file) {
                $class = (Get-ScriptKind $candidate).Class
                $source = [System.IO.File]::ReadAllText($file, $utf8)
                $initName = $candidate
                break
            }
        }
        Open-Item $class $name $null $null $source
        foreach ($entry in (Get-ChildItem -LiteralPath $path | Sort-Object Name)) {
            if ($entry.Name -eq $initName) { continue }
            if ($entry.PSIsContainer) { Add-Path $entry.FullName $entry.Name $null; continue }
            $kind = Get-ScriptKind $entry.Name
            if ($null -ne $kind) { Add-Path $entry.FullName $kind.Name $null }
            elseif ($entry.Name -match '^(.+)\.model\.json$') { Add-Path $entry.FullName $Matches[1] $null }
            elseif ($entry.Extension -eq '.txt') { Add-Path $entry.FullName $entry.BaseName $null }
            elseif ($entry.Extension -ne '.md') { throw "Do not know how to build '$($entry.FullName)'" }
        }
        if ($null -ne $children) { & $children }
        Close-Item
        return
    }
    if ($item.Name -match '\.model\.json$') {
        Add-ModelNode ([System.IO.File]::ReadAllText($item.FullName, $utf8) | ConvertFrom-Json) $name
        return
    }
    if ($item.Extension -eq '.txt') {
        Open-Item 'StringValue' $name ([pscustomobject]@{ Value = [System.IO.File]::ReadAllText($item.FullName, $utf8) }) $null ''
        Close-Item
        return
    }
    $kind = Get-ScriptKind $item.Name
    if ($null -eq $kind) { throw "Do not know how to build '$path'" }
    Open-Item $kind.Class $name $null $null ([System.IO.File]::ReadAllText($item.FullName, $utf8))
    if ($null -ne $children) { & $children }
    Close-Item
}

function Add-ProjectChildren($node) {
    foreach ($entry in $node.PSObject.Properties) {
        if (-not $entry.Name.StartsWith('$')) { Add-ProjectNode $entry.Value $entry.Name }
    }
}

function Add-ProjectNode($node, [string]$name) {
    $path = Get-Field $node '$path'
    if ($null -ne $path) {
        Add-Path (Join-Path $root $path) $name { Add-ProjectChildren $node }.GetNewClosure()
        return
    }
    $className = Get-Field $node '$className'
    if ($null -eq $className) { throw "'$name' needs `$className or `$path" }
    Open-Item $className $name (Get-Field $node '$properties') (Get-Field $node '$attributes') ''
    Add-ProjectChildren $node
    Close-Item
}

$definition = [System.IO.File]::ReadAllText((Join-Path $root $Project), $utf8) | ConvertFrom-Json
Add-Line '<roblox version="4">'
Add-ProjectChildren $definition.tree
Add-Line '</roblox>'

$text = $xml.ToString()
[void][xml]$text # fails here if the result is not well-formed

$target = Join-Path $root $Output
New-Item -ItemType Directory -Force (Split-Path -Parent $target) | Out-Null
[System.IO.File]::WriteAllText($target, $text, $utf8)
Write-Output "Built $Output ($($script:instanceCount) instances)"
