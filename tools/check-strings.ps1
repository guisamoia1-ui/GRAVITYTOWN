# Checks the texts of the town: a key written twice (the second one silently wins; a ward may
# repeat a text word for word), a call for a key that does not exist, and a
# call that leaves a {mark} of its text without a value. Reads the sources only; fails with exit code 1.
param([string]$Root = (Join-Path $PSScriptRoot '..'))
$ErrorActionPreference = 'Stop'
$texts = New-Object 'System.Collections.Generic.Dictionary[string,string]'
$wrong = New-Object 'System.Collections.Generic.List[string]'
$entry = [regex]'(?m)^\s*\["([A-Za-z0-9_.]+)"\]\s*=\s*"((?:[^"\\]|\\.)*)"'
$call = [regex]'UptownStrings\.get\("([^"]+)"(?:\s*,\s*(\{(?:[^{}]|\{[^{}]*\})*\}))?'
$shared = Join-Path $Root 'src/gt002/shared'
foreach ($file in @((Join-Path $shared 'UptownStrings.luau'), (Join-Path $shared 'DowntownStrings.luau'), (Join-Path $shared 'AscensionStrings.luau')) + @(Get-ChildItem (Join-Path $shared 'Wards') -Filter *.luau | ForEach-Object FullName)) {
	foreach ($found in $entry.Matches([IO.File]::ReadAllText($file))) {
		$key = $found.Groups[1].Value
		if ($texts.ContainsKey($key) -and ($texts[$key] -cne $found.Groups[2].Value -or $file -like "*UptownStrings*")) { $wrong.Add("$key is written twice, again in $(Split-Path $file -Leaf)") }
		$texts[$key] = $found.Groups[2].Value
	}
}
$calls = 0
foreach ($file in Get-ChildItem (Join-Path $Root 'src/gt002') -Recurse -Filter *.luau) {
	foreach ($found in $call.Matches([IO.File]::ReadAllText($file.FullName))) {
		$key, $given = $found.Groups[1].Value, $found.Groups[2].Value
		if ($key.Contains('{')) { continue }
		$calls++
		if (-not $texts.ContainsKey($key)) { $wrong.Add("$($file.Name) asks for $key, which does not exist"); continue }
		foreach ($mark in [regex]::Matches($texts[$key], '\{(\w+)\}')) {
			$name = $mark.Groups[1].Value
			if ($given -notmatch "\b$name\s*=") { $wrong.Add("$($file.Name) gives $key no {$name}") }
		}
	}
}
$wrong | ForEach-Object { Write-Output "WRONG $_" }
Write-Output "$($texts.Count) texts, $calls calls, $($wrong.Count) wrong"
if ($wrong.Count) { exit 1 }
