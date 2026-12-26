<#
.SYNOPSIS
    Checks the plans of the wards without Roblox Studio: closed for whoever flies, and walkable under cover to every address.
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/check-wards.ps1 -Ward roofline
#>
[CmdletBinding()]
param([string]$Ward = '*', [switch]$Routes, [double[]]$Probe)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Add-Type -Path @('GltfArt.cs', 'CityKit.cs', 'OldUptown.cs', 'ClockgateWard.cs', 'ArrivalWard.cs', 'Horizon.cs', 'MeshPacker.cs', 'WardPlan.cs', 'WardCheck.cs', 'WardArt.cs' | ForEach-Object { Join-Path $PSScriptRoot "art/$_" }) -ReferencedAssemblies System.Drawing, System.Web.Extensions
[OldUptown]::LoadKit((Join-Path $root 'src/gt002/art/ward-kit.json'))
$bad = 0
foreach ($file in (Get-ChildItem (Join-Path $root 'src/gt002/art/wards') -Filter "$Ward.json" | Sort-Object Name)) {
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $plan = [WardPlan]::Load($file.FullName)
    $check = New-Object WardCheck $plan, $null
    $check.Closed(); $check.Residents(); $check.Reachable()
    '{0}: {1} pieces, {2} models, {3} addresses reached, {4} problems, {5:N1} s' -f $plan.Id, $plan.Pieces.Count, $plan.Modules.Count, $check.Routes.Count, $check.Problems.Count, $watch.Elapsed.TotalSeconds
    foreach ($problem in $check.Problems) { "  PROBLEM $problem"; $bad++ }
    for ($i = 0; $i + 1 -lt @($Probe).Count; $i += 2) { '  floors at {0}, {1}: {2}' -f $Probe[$i], $Probe[$i + 1], $check.Probe($Probe[$i], $Probe[$i + 1]) }
    if ($Routes) { foreach ($route in $check.Routes) { '  {0}: {1:N0} studs, {2} points' -f $route.To, $route.Length, $route.Points.Count } }
}
if ($bad) { exit 1 }
