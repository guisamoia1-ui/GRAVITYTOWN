<#
.SYNOPSIS
    The net of ways of the townspeople (tools/art/Walks.cs) of one ward or more, without drawing anything:
    tools/check-walks.ps1 MILLRACE,CLOCKGATE. Needs the files of the last build for Clockgate.
#>
param([string[]]$Wards)
$ErrorActionPreference = 'Stop'; $root = Split-Path -Parent $PSScriptRoot; $Wards = @($Wards | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
Add-Type -Path @(Get-ChildItem (Join-Path $PSScriptRoot 'art') -Filter '*.cs' | ForEach-Object FullName) -ReferencedAssemblies System.Drawing, System.Web.Extensions, System.Core -IgnoreWarnings
[OldUptown]::LoadKit((Join-Path $root 'src/gt002/art/ward-kit.json'))
$gateways = New-Object 'Collections.Generic.List[WardGate]'
function Show($check, [string]$id, $clock) { $text = $check.WalksText(); Write-Output ("{0,-20} {1,5} points, {2,5} open, {3,5} links, {4} gates, {5:N0} characters, {6:N1} s" -f $id, $check.WalkCount, [regex]::Matches($text, 'o').Count, [regex]::Matches($text, '\d-\d').Count, [regex]::Matches($text, '[co][A-Z_]+[A-Z0-9_]*;').Count, $text.Length, $clock.Elapsed.TotalSeconds) }
foreach ($file in Get-ChildItem (Join-Path $root 'src/gt002/art/wards') -Filter '*.json') {
    $id = [regex]::Match([IO.File]::ReadAllText($file.FullName), '"id":\s*"(\w+)"').Groups[1].Value; if ($Wards.Count -and $Wards -notcontains $id) { continue }
    $clock = [Diagnostics.Stopwatch]::StartNew(); $plan = [WardPlan]::Load($file.FullName); $check = New-Object WardCheck $plan, $null; $check.Reachable(); $check.Walks(); foreach ($gate in $plan.Gates) { $gateways.Add($gate) }; Show $check $id $clock
}
# The first island alone stands without the founding block (since GT-RESET-01): then there is nothing of Clockgate to walk on.
$founding = Select-String -Path (Join-Path $root 'build/art/play.model.json') -Pattern 'StableZone' -Quiet
if (-not $founding -and $Wards -contains 'CLOCKGATE') { Write-Output 'CLOCKGATE: the founding block is not in this build' }
if ($founding -and (-not $Wards.Count -or $Wards -contains 'CLOCKGATE')) { $clock = [Diagnostics.Stopwatch]::StartNew(); $check = [WardCheck]::OfClockgate((Join-Path $root 'build/art'), $gateways); $check.Walks(); Show $check 'CLOCKGATE' $clock }
