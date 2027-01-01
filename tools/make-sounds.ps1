# make-sounds.ps1 [-Out folder] [-Version v01]: computes the sound candidates of GT-M03 / S01 (tools/audio/Candidates.cs) as WAV.
# Nothing is downloaded, uploaded or bought; the game does not use these files until the creators approve and upload them.
param([string]$Out = (Join-Path $PSScriptRoot "..\assets\audio\candidates"), [string]$Version = "v01")
$ErrorActionPreference = "Stop"
if (-not (Test-Path $Out)) { New-Item -ItemType Directory -Force $Out | Out-Null }
Add-Type -Path (Join-Path $PSScriptRoot "audio\Candidates.cs")
[Candidates]::Write((Resolve-Path $Out).Path, $Version)
