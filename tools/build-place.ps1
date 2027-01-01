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
    Neutral = 'bool'; Enabled = 'bool'; CharacterAutoLoads = 'bool'; StreamingEnabled = 'bool'; GlobalShadows = 'bool'
    Duration = 'int'; Decoration = 'bool'; GrassLength = 'float'; GlobalWind = 'vector3'
    Range = 'float'; Shadows = 'bool'
    PrioritizeLightingQuality = 'bool'; GeographicLatitude = 'float'; ShadowSoftness = 'float'; Intensity = 'float'; Threshold = 'float'; Saturation = 'float'; Contrast = 'float'; TintColor = 'color3'; Spread = 'float'
    Technology = 'enum'; LightingStyle = 'enum'; TonemapperPreset = 'enum'
    Transparency = 'float'; Gravity = 'float'; FallenPartsDestroyHeight = 'float'; Brightness = 'float'
    ClockTime = 'time'
    CFrame = 'cframe'; Size = 'size'; Color = 'color3uint8'; Ambient = 'color3'; OutdoorAmbient = 'color3'
    ColorShift_Top = 'color3'; EnvironmentDiffuseScale = 'float'; EnvironmentSpecularScale = 'float'
    Decay = 'color3'; Density = 'float'; Haze = 'float'; Glare = 'float'; Offset = 'float'; Cover = 'float'
    Tags = 'tags'
    Value = 'string' # StringValue
    TopSurface = 'enum'; BottomSurface = 'enum'
    Material = 'enum'; Shape = 'enum'; ModelStreamingMode = 'enum'; AuthorityMode = 'enum'; SignalBehavior = 'enum'
    NextGenerationReplication = 'enum'; PlayerScriptsUseInputActionSystem = 'enum'; UseFixedSimulation = 'enum'
}

# The same name can have another type in another class.
$classPropertyTypes = @{ 'Atmosphere.Color' = 'color3'; 'PointLight.Color' = 'color3'; 'Clouds.Color' = 'color3'; 'BloomEffect.Size' = 'float' }

$rollout = @{ Default = 0; Disabled = 1; Enabled = 2 }
$enums = @{
    Material = @{
        SmoothPlastic = 272; Neon = 288; Wood = 512; WoodPlanks = 528; Concrete = 816; Brick = 848
        CorrodedMetal = 1040; Slate = 800; Limestone = 820; Pavement = 836; Cobblestone = 880; DiamondPlate = 1056; Metal = 1088; Glass = 1568
    }
    Technology = @{ ShadowMap = 3; Future = 4; Unified = 5 }
    LightingStyle = @{ Realistic = 0; Soft = 1 }
    TonemapperPreset = @{ Default = 0; Retro = 1 }
    Shape = @{ Ball = 0; Block = 1; Cylinder = 2; Wedge = 3; CornerWedge = 4 }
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
        'vector3' { Add-Line "<Vector3 name=`"$name`"><X>$(Format-Number $value[0])</X><Y>$(Format-Number $value[1])</Y><Z>$(Format-Number $value[2])</Z></Vector3>" }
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

function Open-Item([string]$className, [string]$name, $properties, $attributes, [string]$source, [string]$terrain) {
    $script:referent++
    $script:instanceCount++
    Add-Line "<Item class=`"$className`" referent=`"RBX$($script:referent)`">"
    Add-Line '<Properties>'
    Add-Line "<string name=`"Name`">$([System.Security.SecurityElement]::Escape($name))</string>"
    if ($null -ne $properties) { foreach ($entry in $properties.PSObject.Properties) { Add-Property $className $entry.Name $entry.Value } }
    if ($null -ne $attributes) { Add-Attributes $attributes }
    if ($terrain) { Add-Line $terrain }
    if ($source) {
        $safe = $source.Replace(']]>', ']]]]><![CDATA[>')
        Add-Line "<ProtectedString name=`"Source`"><![CDATA[$safe]]></ProtectedString>"
    }
    Add-Line '</Properties>'
}

function Close-Item { Add-Line '</Item>' }

# The models of the town are ten thousand parts: the same as Open-Item and Add-Property above, compiled.
Add-Type -ReferencedAssemblies System.Web.Extensions -TypeDefinition @'
using System; using System.Collections; using System.Collections.Generic; using System.Globalization; using System.IO; using System.Text; using System.Web.Script.Serialization;
public class ModelWriter
{
    public StringBuilder Xml; public Hashtable Types, ClassTypes, Enums; public int Referent, Count; static readonly CultureInfo Inv = CultureInfo.InvariantCulture; static readonly UTF8Encoding Utf8 = new UTF8Encoding(false);
    void Line(string s) { Xml.Append(s).Append('\n'); }
    static string N(object v) { return Convert.ToDouble(v, Inv).ToString("R", Inv); }
    static string Safe(object v) { return System.Security.SecurityElement.Escape(Convert.ToString(v, Inv)); }
    void Property(string cls, string name, object value)
    {
        if (!Types.ContainsKey(name)) throw new Exception("Unknown property '" + name + "': add its type to tools/build-place.ps1");
        string type = (string)(ClassTypes.ContainsKey(cls + "." + name) ? ClassTypes[cls + "." + name] : Types[name]); IList a = value as IList;
        switch (type)
        {
            case "bool": Line("<bool name=\"" + name + "\">" + (Convert.ToBoolean(value) ? "true" : "false") + "</bool>"); break;
            case "string": Line("<string name=\"" + name + "\">" + Safe(value) + "</string>"); break;
            case "int": Line("<int name=\"" + name + "\">" + Convert.ToInt32(value, Inv).ToString(Inv) + "</int>"); break;
            case "float": Line("<float name=\"" + name + "\">" + N(value) + "</float>"); break;
            case "enum": { Hashtable items = (Hashtable)Enums[name]; if (!items.ContainsKey((string)value)) throw new Exception("Unknown " + name + " '" + value + "': add it to tools/build-place.ps1"); Line("<token name=\"" + (name == "Shape" ? "shape" : name) + "\">" + items[(string)value] + "</token>"); break; }
            case "size": Line("<Vector3 name=\"size\"><X>" + N(a[0]) + "</X><Y>" + N(a[1]) + "</Y><Z>" + N(a[2]) + "</Z></Vector3>"); break;
            case "cframe": { if (a.Count != 12) throw new Exception("CFrame needs 12 numbers"); string[] t = { "X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22" }; StringBuilder b = new StringBuilder("<CoordinateFrame name=\"CFrame\">"); for (int i = 0; i < 12; i++) b.Append('<').Append(t[i]).Append('>').Append(N(a[i])).Append("</").Append(t[i]).Append('>'); Line(b.Append("</CoordinateFrame>").ToString()); break; }
            case "color3": Line("<Color3 name=\"" + name + "\"><R>" + N(a[0]) + "</R><G>" + N(a[1]) + "</G><B>" + N(a[2]) + "</B></Color3>"); break;
            case "color3uint8": { ulong p = 4278190080UL; for (int i = 0; i < 3; i++) p += (ulong)Math.Round(Convert.ToDouble(a[i], Inv) * 255) << (16 - 8 * i); Line("<Color3uint8 name=\"Color3uint8\">" + p.ToString(Inv) + "</Color3uint8>"); break; }
            case "tags": { List<string> tags = new List<string>(); if (a != null) foreach (object o in a) tags.Add((string)o); else tags.Add((string)value); Line("<BinaryString name=\"Tags\">" + Convert.ToBase64String(Utf8.GetBytes(string.Join("\0", tags.ToArray()))) + "</BinaryString>"); break; }
            default: throw new Exception("No way to write " + type + " here");
        }
    }
    void Attributes(Dictionary<string, object> entries)
    {
        if (entries.Count == 0) return; MemoryStream s = new MemoryStream(); BinaryWriter w = new BinaryWriter(s); w.Write((uint)entries.Count);
        foreach (KeyValuePair<string, object> e in entries)
        {
            byte[] key = Utf8.GetBytes(e.Key); w.Write((uint)key.Length); w.Write(key);
            if (e.Value is bool) { w.Write((byte)3); w.Write((byte)((bool)e.Value ? 1 : 0)); } else if (e.Value is string) { byte[] t = Utf8.GetBytes((string)e.Value); w.Write((byte)2); w.Write((uint)t.Length); w.Write(t); } else if (e.Value is ValueType) { w.Write((byte)6); w.Write(Convert.ToDouble(e.Value, Inv)); } else throw new Exception("Unsupported attribute type for '" + e.Key + "'");
        }
        w.Flush(); Line("<BinaryString name=\"AttributesSerialize\">" + Convert.ToBase64String(s.ToArray()) + "</BinaryString>");
    }
    void Node(Dictionary<string, object> n, string name)
    {
        object v; string cls = (string)n["className"]; Referent++; Count++; Line("<Item class=\"" + cls + "\" referent=\"RBX" + Referent + "\">"); Line("<Properties>"); Line("<string name=\"Name\">" + Safe(name) + "</string>");
        if (n.TryGetValue("properties", out v) && v != null) foreach (KeyValuePair<string, object> e in (Dictionary<string, object>)v) Property(cls, e.Key, e.Value);
        if (n.TryGetValue("attributes", out v) && v != null) Attributes((Dictionary<string, object>)v);
        Line("</Properties>"); if (n.TryGetValue("children", out v) && v != null) foreach (object c in (IEnumerable)v) { Dictionary<string, object> child = (Dictionary<string, object>)c; Node(child, (string)child["name"]); } Line("</Item>");
    }
    public void Write(string json, string name) { JavaScriptSerializer s = new JavaScriptSerializer(); s.MaxJsonLength = int.MaxValue; s.RecursionLimit = 200; Node((Dictionary<string, object>)s.DeserializeObject(json), name); }
}
'@
$models = New-Object ModelWriter
$models.Xml = $xml; $models.Types = $propertyTypes; $models.ClassTypes = $classPropertyTypes; $models.Enums = $enums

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
        $models.Referent = $script:referent; $models.Count = $script:instanceCount
        $models.Write([System.IO.File]::ReadAllText($item.FullName, $utf8), $name)
        $script:referent = $models.Referent; $script:instanceCount = $models.Count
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
        if ($null -ne (Get-Field $node '$attributes')) { throw "'$name': `$attributes are not read together with `$path" }
        Add-Path (Join-Path $root $path) $name { Add-ProjectChildren $node }.GetNewClosure()
        return
    }
    $className = Get-Field $node '$className'
    if ($null -eq $className) { throw "'$name' needs `$className or `$path" }
    # the rock of the islands (tools/art/Rock.cs) and the colours of its materials, in the order of the engine
    $terrain = ''; $grid = Get-Field $node '$smoothGrid'
    if ($null -ne $grid) {
        $order = 'Grass', 'Slate', 'Concrete', 'Brick', 'Sand', 'WoodPlanks', 'Rock', 'Glacier', 'Snow', 'Sandstone', 'Mud', 'Basalt', 'Ground', 'CrackedLava', 'Asphalt', 'Cobblestone', 'Ice', 'LeafyGrass', 'Salt', 'Limestone', 'Pavement'
        $colours = Get-Field $node '$materialColors'; $bytes = New-Object byte[] 69
        for ($i = 0; $i -lt $order.Count; $i++) { $hex = Get-Field $colours $order[$i]; if ($null -eq $hex) { $hex = '#8a8a8a' }; for ($c = 0; $c -lt 3; $c++) { $bytes[6 + $i * 3 + $c] = [Convert]::ToByte($hex.Substring(1 + $c * 2, 2), 16) } }
        $terrain = "<BinaryString name=`"MaterialColors`">$([Convert]::ToBase64String($bytes))</BinaryString>`n<BinaryString name=`"SmoothGrid`">$([IO.File]::ReadAllText((Join-Path $root $grid), $utf8))</BinaryString>"
    }
    Open-Item $className $name (Get-Field $node '$properties') (Get-Field $node '$attributes') '' $terrain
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
