<#
.SYNOPSIS
    Draws the tiling surfaces of Uptown (tools/art/Surfaces.cs) into assets/uptown/materials. Needed only when that file changes.
#>
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Add-Type -Path (Join-Path $PSScriptRoot 'art/Surfaces.cs') -ReferencedAssemblies System.Drawing, System.Core
[Surfaces]::All((Join-Path $root 'assets/uptown/materials'))
