<#
.SYNOPSIS
    Checks ward plans in seconds, without drawing them: tools/check-plan.ps1 MILLRACE,ROOFLINE (none: all of them).
    -Near 'x,y,z,studs' lists what is solid around a point of the city.
#>
param([string[]]$Wards, [string]$Near)
$ErrorActionPreference = 'Stop'; $root = Split-Path -Parent $PSScriptRoot; $Wards = @($Wards | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
Add-Type -Path @(Get-ChildItem (Join-Path $PSScriptRoot 'art') -Filter '*.cs' | ForEach-Object FullName) -ReferencedAssemblies System.Drawing, System.Web.Extensions, System.Core -IgnoreWarnings
[OldUptown]::LoadKit((Join-Path $root 'src/gt002/art/ward-kit.json')); $gates = @{}; $sum = 0; $open = New-Object 'Collections.Generic.List[WardPlan]'
foreach ($file in Get-ChildItem (Join-Path $root 'src/gt002/art/wards') -Filter '*.json') {
    $plan = [WardPlan]::Load($file.FullName); foreach ($gate in $plan.Gates) { $line = "$($gate.From)>$($gate.To) $($gate.A -join ',') $($gate.B -join ',')"; if (-not $gates[$gate.Id]) { $gates[$gate.Id] = @() }; $gates[$gate.Id] += [pscustomobject]@{ Ward = $plan.Id; Line = $line } }
    if ($plan.Open) { $open.Add($plan) }
    if ($Wards.Count -and $Wards -notcontains $plan.Id) { continue }
    if ($Near) { $n = $Near -split ',' | ForEach-Object { [double]$_ }; Write-Output $plan.Around($n[0], $n[1], $n[2], $n[3]) }
    $check = New-Object WardCheck $plan, $null; if (-not $plan.Open) { $check.Closed() }; $check.Residents(); $check.Reachable(); $area = [Math]::Round($plan.Area()); $sum += $area
    Write-Output ("{0,-20} {1,7} sq studs, {2} houses, {3} terminals, {4} people{5}" -f $plan.Id, $area, @($plan.Pieces | Where-Object Kind -eq 'HOUSE').Count, @($plan.Points | Where-Object Kind -eq 'TERMINAL').Count, @($plan.Points | Where-Object Kind -eq 'PERSON').Count, $(if ($plan.Open) { ', open' }))
    foreach ($problem in $check.Problems) { Write-Output "    $problem" }
}
Write-Output "area $sum"
[WardCheck]::Overlaps($open) | Select-Object -First 60
foreach ($id in $gates.Keys | Sort-Object) { $said = @($gates[$id] | ForEach-Object Line | Select-Object -Unique); if ($said.Count -gt 1) { Write-Output "gate $id is told in different ways: $(@($gates[$id] | ForEach-Object { "$($_.Ward) says $($_.Line)" }) -join ' | ')" } }
