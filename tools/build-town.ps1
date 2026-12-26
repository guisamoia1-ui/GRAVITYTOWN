<#
.SYNOPSIS
    Builds the town as it is on this branch: the GT-001 lab, the GT-002 layer and the GT-U01 block.
    Needs only Windows PowerShell 5.1.

.DESCRIPTION
    Two steps: tools/build-art.ps1 (original models and drawn architecture -> data) and tools/build-place.ps1
    (town.project.json -> place file).

    The approved and frozen builds are never written by this script:
      build/GravityLab.rbxlx          GT-001, approved
      build/GravityTown-GT002.rbxlx   GT-002.B, checkpoint A. Its sources are the tag gt-002b-checkpoint-a.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-town.ps1
#>
[CmdletBinding()]
param([string]$Output = 'build/GravityTown-GTU01-preview.rbxlx')

$ErrorActionPreference = 'Stop'
if (@('GravityLab.rbxlx', 'GravityTown-GT002.rbxlx') -contains (Split-Path -Leaf $Output)) { throw "$Output is a frozen build: choose another name" }
function Invoke-Step([string]$script, [string[]]$arguments) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $script) @arguments
    if ($LASTEXITCODE -ne 0) { throw "$script failed" }
}
Invoke-Step 'build-art.ps1' @()
Invoke-Step 'build-place.ps1' @('-Project', 'town.project.json', '-Output', $Output)
