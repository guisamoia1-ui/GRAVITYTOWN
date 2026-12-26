<#
.SYNOPSIS
    Builds build/GravityTown-GT002.rbxlx: the GT-001 lab plus the GT-002 layer. Needs only Windows PowerShell 5.1.

.DESCRIPTION
    Two steps: tools/build-art.ps1 (original GLB models -> data) and tools/build-place.ps1 (project -> place file).
    build/GravityLab.rbxlx, the approved GT-001 build, is never touched.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-gt002.ps1
#>
[CmdletBinding()]
param([string]$Output = 'build/GravityTown-GT002.rbxlx')

$ErrorActionPreference = 'Stop'
function Invoke-Step([string]$script, [string[]]$arguments) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $script) @arguments
    if ($LASTEXITCODE -ne 0) { throw "$script failed" }
}
Invoke-Step 'build-art.ps1' @()
Invoke-Step 'build-place.ps1' @('-Project', 'gt002.project.json', '-Output', $Output)
