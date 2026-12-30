<#
.SYNOPSIS
    Draws the ground plan of Uptown seen from above, from the ward plans: tools/draw-map.ps1 -To map.png
    -Plans is a folder with `wards` and `districts` of another version, to compare two of them at the same scale.
#>
param([Parameter(Mandatory)][string]$To, [string]$Plans, [string]$Title = '', [double[]]$Box = @(-1450, -930, 360, 560), [double]$Scale = 1.0)
$ErrorActionPreference = 'Stop'; $root = Split-Path -Parent $PSScriptRoot
Add-Type -Path @(Get-ChildItem (Join-Path $PSScriptRoot 'art') -Filter '*.cs' | ForEach-Object FullName) -ReferencedAssemblies System.Drawing, System.Web.Extensions, System.Core -IgnoreWarnings
[OldUptown]::LoadKit((Join-Path $root 'src/gt002/art/ward-kit.json'))
if (-not $Plans) { $Plans = Join-Path $root 'src/gt002/art' }
$map = (Get-Content (Join-Path $root 'src/gt002/shared/CityMap.luau') -Raw)
$wards = @(Get-ChildItem (Join-Path $Plans 'wards') -Filter '*.json' | Where-Object { $id = $_.BaseName.ToUpper().Replace('-', '_'); $map -match "(?m)^\s*$id = \{[^\r\n]*(OLD_UPTOWN|UPPER_DISTRICT|HANGING_GARDENS|CLOUD_HARBOR|SKY_CAPITAL)" } | ForEach-Object FullName)
$text = [MapPlan]::CityStreets($wards, @(Get-ChildItem (Join-Path $Plans 'districts') -Filter '*.json' | ForEach-Object FullName))
$pieces = New-Object 'Collections.Generic.List[object]'; $middle = @{}
foreach ($line in $text -split "`n") {
    if ($line -notmatch '^\t([A-Z_]+) = \{ (.*) \},') { continue }
    $id = $Matches[1]; $n = @($Matches[2] -split ', ' | ForEach-Object { [double]::Parse($_, [Globalization.CultureInfo]::InvariantCulture) }); $sx = 0; $sz = 0; $all = 0
    for ($i = 0; $i -lt $n.Count; $i += 8) { $pieces.Add([pscustomobject]@{ Kind = $n[$i]; Y = $n[$i + 1]; X = $n[$i + 3]; Z = $n[$i + 4]; HX = $n[$i + 5]; HZ = $n[$i + 6]; Turn = $n[$i + 7] }); $a = $n[$i + 5] * $n[$i + 6]; $sx += $a * $n[$i + 3]; $sz += $a * $n[$i + 4]; $all += $a }
    if ($all) { $middle[$id] = @(($sx / $all), ($sz / $all)) }
}
$w = [int](($Box[2] - $Box[0]) * $Scale); $h = [int](($Box[3] - $Box[1]) * $Scale)
$bitmap = New-Object Drawing.Bitmap $w, $h; $g = [Drawing.Graphics]::FromImage($bitmap); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'; $g.Clear([Drawing.ColorTranslator]::FromHtml('#2c5a70'))
$colours = @{ 1 = '#e6d5ae'; 2 = '#ac6048'; 3 = '#c9a878'; 4 = '#8d8a72'; 5 = '#a98450'; 6 = '#6f9a68'; 7 = '#7fd0e0'; 8 = '#6aa79a'; 9 = '#d8c296' }; $pen = New-Object Drawing.Pen ([Drawing.Color]::FromArgb(150, 24, 34, 40)), 0.8
foreach ($p in $pieces | Sort-Object { if ($_.Kind -eq 2) { $_.Y + 3 } else { $_.Y } }, Kind) { # a house stands a little under its street
    $state = $g.Save(); $g.TranslateTransform(($p.X - $Box[0]) * $Scale, ($p.Z - $Box[1]) * $Scale); $g.RotateTransform($p.Turn); $r = New-Object Drawing.RectangleF (-$p.HX * $Scale), (-$p.HZ * $Scale), (2 * $p.HX * $Scale), (2 * $p.HZ * $Scale)
    $brush = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($colours[[int]$p.Kind])); $g.FillRectangle($brush, $r); if ($p.Kind -ne 7) { $g.DrawRectangle($pen, $r.X, $r.Y, $r.Width, $r.Height) }; $brush.Dispose(); $g.Restore($state)
}
$font = New-Object Drawing.Font 'Georgia', (13 * $Scale), ([Drawing.FontStyle]::Bold), 'Pixel'; $centre = New-Object Drawing.StringFormat; $centre.Alignment = 'Center'; $dark = [Drawing.Brushes]::Black; $cream = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#fff4d8'))
foreach ($id in $middle.Keys) { $x = ($middle[$id][0] - $Box[0]) * $Scale; $y = ($middle[$id][1] - $Box[1]) * $Scale - 7; $name = $id.Replace('_', ' '); foreach ($d in @(@(-1, 0), @(1, 0), @(0, -1), @(0, 1), @(1, 1), @(-1, -1))) { $g.DrawString($name, $font, $dark, ($x + $d[0]), ($y + $d[1]), $centre) }; $g.DrawString($name, $font, $cream, $x, $y, $centre) }
$big = New-Object Drawing.Font 'Georgia', 30, ([Drawing.FontStyle]::Bold), 'Pixel'; $g.DrawString($Title, $big, $cream, 18, 14); $bar = New-Object Drawing.Pen $cream, 4; $g.DrawLine($bar, 20, ($h - 24), (20 + 200 * $Scale), ($h - 24)); $g.DrawString('200 studs', $font, $cream, 20, ($h - 46))
$g.Dispose(); $bitmap.Save($(if ([IO.Path]::IsPathRooted($To)) { $To } else { Join-Path (Get-Location) $To }), [Drawing.Imaging.ImageFormat]::Png); Write-Output "$($middle.Count) wards, $($pieces.Count) pieces, $To"
