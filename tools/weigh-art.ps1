<#
.SYNOPSIS
    Which pieces of the open wards cost the most triangles, near and far.
#>
[CmdletBinding()]
param([switch]$Far)
$ErrorActionPreference = 'Stop'; $root = Split-Path -Parent $PSScriptRoot
& (Join-Path $PSScriptRoot 'look-art.ps1') -Out (Join-Path $env:TEMP 'weigh.jpg') -Wards @(Get-ChildItem (Join-Path $root 'src/gt002/art/wards') -Filter '*.json' | ForEach-Object { $_.BaseName.ToUpper().Replace('-', '_') } | Where-Object { [IO.File]::ReadAllText((Join-Path $root "src/gt002/art/wards/$($_.ToLower().Replace('_','-')).json")).Contains('"ground"') }) -Districts -Far:$Far -Wide 60 -High 40 -Eye 0,400,400 -To 0,0,0 | Out-Null
$sum = 0; [OldUptown]::Weight.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 45 | ForEach-Object { '{0,9:n0}  {1}' -f $_.Value, $_.Key }
