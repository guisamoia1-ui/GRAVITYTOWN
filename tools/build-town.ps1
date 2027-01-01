<#
.SYNOPSIS
    Builds the town as it is on this branch: the GT-001 lab, the GT-002 layer, the GT-U01 block, the GT-004-U first shift, the
    GT-005 saved progress, the wards beyond the founding block and the licences, equipment and cargo of GT-U06, hardened in GT-U07, and the lower side of GT-D01 to GT-D04, and The Divide with what couriers do there together (GT-W01 to GT-W03).
    Needs only Windows PowerShell 5.1.

.DESCRIPTION
    Checks the texts (tools/check-strings.ps1), then two steps: tools/build-art.ps1 (original models and drawn architecture -> data) and tools/build-place.ps1
    (town.project.json -> place file).

    The approved and frozen builds are never written by this script:
      build/GravityLab.rbxlx                  GT-001, approved
      build/GravityTown-GT002.rbxlx           GT-002.B, build A. Its sources are the tag gt-002b-checkpoint-a.
      build/GravityTown-GTU01-preview.rbxlx   GT-U01, build B. Its sources are the commit 7af8c14.
      build/GravityTown-GT004U-preview.rbxlx  GT-004-U, build C. Its sources are the commit 054eac8.
      build/GravityTown-GT005-preview.rbxlx   GT-005, build D. Its sources are the commit aa7bd86.
      build/GravityTown-GTU02A-preview.rbxlx  GT-U02.A, build E. Its sources are the commit d635b66.
      build/GravityTown-GTU02B-preview.rbxlx  GT-U02.B, build F. Its sources are the commit 5ac392d.
      build/GravityTown-GTU02C-preview.rbxlx  GT-U02.C, build G. Its sources are the commit f1520f2.
      build/GravityTown-GTU03-preview.rbxlx   GT-U03, build H. Its sources are the commit 4031b4c.
      build/GravityTown-GTU04-preview.rbxlx   GT-U04, build I. Its sources are the commit 583d581.
      build/GravityTown-GTU05-preview.rbxlx   GT-U05, build J. Its sources are the commit c4dfa43.
      build/GravityTown-GTU06-preview.rbxlx   GT-U06, build K. Its sources are the commit db39ad6.
      build/GravityTown-GTU07-preview.rbxlx   GT-U07, build L. Its sources are the commit 07199fb.
      build/GravityTown-GTD04-preview.rbxlx   GT-D04, build P. Its sources are the commit 7619c12.

    From build S on only the ZIP is kept (build/BUILD_MANIFEST.md has every commit). The default output is MASTER HANDOFF 03 stage S03, the
    first island alone.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/build-town.ps1
#>
[CmdletBinding()]
param([string]$Output = 'build/GravityTown-GTM03S061-preview.rbxlx')

$ErrorActionPreference = 'Stop'
if (@('GravityLab.rbxlx', 'GravityTown-GT002.rbxlx', 'GravityTown-GTU01-preview.rbxlx', 'GravityTown-GT004U-preview.rbxlx', 'GravityTown-GT005-preview.rbxlx', 'GravityTown-GTU02A-preview.rbxlx', 'GravityTown-GTU02B-preview.rbxlx', 'GravityTown-GTU02C-preview.rbxlx', 'GravityTown-GTU03-preview.rbxlx', 'GravityTown-GTU04-preview.rbxlx', 'GravityTown-GTU05-preview.rbxlx', 'GravityTown-GTU06-preview.rbxlx', 'GravityTown-GTU07-preview.rbxlx', 'GravityTown-GTD04-preview.rbxlx', 'GravityTown-GTW03-preview.rbxlx', 'GravityTown-GTB01-T1-preview.rbxlx', 'GravityTown-GTB01-T15-preview.rbxlx', 'GravityTown-GTB02-T2AX-preview.rbxlx', 'GravityTown-GTB02-T2AX1-preview.rbxlx', 'GravityTown-GTRESET01-preview.rbxlx', 'GravityTown-GTRESET02-preview.rbxlx', 'GravityTown-GTRESET03-preview.rbxlx', 'GravityTown-GTM03S00-preview.rbxlx', 'GravityTown-GTM03S01-preview.rbxlx', 'GravityTown-GTM03S02-preview.rbxlx', 'GravityTown-GTM03S03-preview.rbxlx', 'GravityTown-GTM03S04-preview.rbxlx', 'GravityTown-GTM03S05-preview.rbxlx', 'GravityTown-GTM03S06-preview.rbxlx') -contains (Split-Path -Leaf $Output)) { throw "$Output is a frozen build: choose another name" }
function Invoke-Step([string]$script, [string[]]$arguments) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot $script) @arguments
    if ($LASTEXITCODE -ne 0) { throw "$script failed" }
}
Invoke-Step 'check-strings.ps1' @()
Invoke-Step 'build-art.ps1' @()
Invoke-Step 'build-place.ps1' @('-Project', 'town.project.json', '-Output', $Output)
