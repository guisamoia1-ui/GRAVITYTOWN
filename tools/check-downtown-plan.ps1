<#
.SYNOPSIS
    Checks the plan of Downtown (world/plans/downtown-plan.json) and draws its map. Planning only: the game reads none of it.
.DESCRIPTION
    Every ward must have two ways out, every contract a way there and back, and no rank may ask for work that it opens itself.
    Lengths and times are estimates by the measures of Uptown: 16 studs a second on foot, a covered stair of three studs for each
    stud of height, UP 26 and DOWN 60 studs a second.
.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File tools/check-downtown-plan.ps1 -Map world/maps/downtown-topology.png
#>
[CmdletBinding()]
param([string]$Map, [string]$Blueprint, [switch]$Tables)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$plan = Get-Content (Join-Path $root 'world/plans/downtown-plan.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$Walk, $Rise, $Fall, $Stair, $Handling = 16, 26, 60, 3, 6
$bad = New-Object Collections.Generic.List[string]
$wards = @{}; foreach ($w in $plan.wards) { $wards[$w.id] = $w }
$ranks = @{}; $i = 0; foreach ($r in $plan.ranks) { $ranks[$r.id] = $i; $i++ }

# The ways: covered and always open, and the shaft that only one phase of gravity makes
$edges = New-Object Collections.Generic.List[object]
foreach ($l in $plan.links) {
    $a, $b = $wards[$l.a], $wards[$l.b]
    if (-not $a -or -not $b) { $bad.Add("$($l.id) joins a ward that is not in the plan"); continue }
    $flat = [Math]::Sqrt([Math]::Pow($a.at[0] - $b.at[0], 2) + [Math]::Pow($a.at[2] - $b.at[2], 2)); $height = [Math]::Abs($a.at[1] - $b.at[1])
    $covered = [Math]::Max($flat, $height * $Stair) + 20
    $l | Add-Member covered ([Math]::Round($covered)); $l | Add-Member height $height
    $upper, $lower = $(if ($a.at[1] -ge $b.at[1]) { $l.a, $l.b } else { $l.b, $l.a })
    foreach ($phase in 'DOWN', 'UP') { $edges.Add(@($phase, $l.a, $l.b, ($covered / $Walk))); $edges.Add(@($phase, $l.b, $l.a, ($covered / $Walk))) }
    if ($l.shaft) {
        $edges.Add(@('DOWN', $upper, $lower, (($flat * 0.6) / $Walk + $height / $Fall + 3)))
        $edges.Add(@('UP', $lower, $upper, (($flat * 0.6) / $Walk + $height / $Rise + 3)))
        if ($height / $Rise -gt 20) { $bad.Add("$($l.id): $height studs are more than a third of a phase of UP") }
        if ($height -lt 30) { $bad.Add("$($l.id): a shaft of $height studs is not worth a jump") }
    } elseif ($height -gt 60) { $bad.Add("$($l.id): $height studs of stairs without a shaft") }
}
function Get-Seconds([string]$phase, [string]$from, [string]$to) {
    $far = @{}; foreach ($id in $wards.Keys) { $far[$id] = [double]::PositiveInfinity }; $far[$from] = 0
    for ($n = 0; $n -lt $wards.Count; $n++) { foreach ($e in $edges) { if ($e[0] -eq $phase -and $far[$e[1]] + $e[3] -lt $far[$e[2]]) { $far[$e[2]] = $far[$e[1]] + $e[3] } } }
    $far[$to]
}
foreach ($w in $plan.wards) {
    $exits = @($plan.links | Where-Object { $_.a -eq $w.id -or $_.b -eq $w.id })
    if ($exits.Count -lt 2) { $bad.Add("$($w.id) has only one way out") }
    foreach ($other in $plan.wards) { if ($other.id -gt $w.id -and [Math]::Abs($other.at[1] - $w.at[1]) -lt 30 -and [Math]::Abs($other.at[0] - $w.at[0]) -lt ($other.size[0] + $w.size[0]) / 2 -and [Math]::Abs($other.at[2] - $w.at[2]) -lt ($other.size[1] + $w.size[1]) / 2) { $bad.Add("$($w.id) and $($other.id) stand in one another") } }
}
$order = 'M', 'N', 'O', 'P' # a build must be complete with what came before it
foreach ($c in $plan.contracts) {
    if (-not $wards[$c.from] -or -not $wards[$c.to]) { $bad.Add("$($c.id) goes nowhere"); continue }
    $seconds = foreach ($phase in 'DOWN', 'UP') { if ($c.from -eq $c.to) { 8 } else { Get-Seconds $phase $c.from $c.to } }
    $mean = ($seconds[0] + $seconds[1]) / 2; $studs = $mean * $Walk
    $rep = $(if ($c.rep) { $c.rep } elseif ($studs -lt 330) { 1 } elseif ($studs -lt 900) { 2 } else { 3 })
    $c | Add-Member down ([Math]::Round($seconds[0])); $c | Add-Member up ([Math]::Round($seconds[1]))
    $c | Add-Member credits ([int]([Math]::Round((55 + 0.25 * $studs) / 10) * 10)); $c | Add-Member reputation $rep
    $c | Add-Member build ($(if ([Array]::IndexOf($order, $wards[$c.from].build) -gt [Array]::IndexOf($order, $wards[$c.to].build)) { $wards[$c.from].build } else { $wards[$c.to].build }))
    if (-not $c.kind) { $c | Add-Member kind 'NORMAL' }
}
# Quests: whoever asks lives in the plan, and what they ask for is open to who hears it
foreach ($q in $plan.quests) {
    if (-not $wards[$q.at]) { $bad.Add("$($q.id): nobody lives in $($q.at)") }
    foreach ($step in $q.steps) { if ($step -match '^deliver (\w+)') { $c = $plan.contracts | Where-Object id -eq $Matches[1]; if (-not $c) { $bad.Add("$($q.id) asks for $step, which does not exist") } elseif ($ranks[$c.rank] -gt $ranks[$q.rank]) { $bad.Add("$($q.id) asks for $step before its rank") } elseif ([Array]::IndexOf($order, $c.build) -gt [Array]::IndexOf($order, $q.build)) { $bad.Add("$($q.id) asks for $step before its build") } } }
}
# The ladder: with only the work of the ranks below, each rank must be within reach, without doing anything twice more than needed
for ($n = 1; $n -lt $plan.ranks.Count; $n++) {
    $r = $plan.ranks[$n]
    $open = @($plan.contracts | Where-Object { $ranks[$_.rank] -lt $n })
    $told = @($plan.quests | Where-Object { $ranks[$_.rank] -lt $n })
    $have = ($open | Measure-Object reputation -Sum).Sum + ($told | Measure-Object rep -Sum).Sum
    foreach ($id in @($r.all)) { if ($id -and -not ($open | Where-Object id -eq $id)) { $bad.Add("$($r.id) asks for $id, which it opens itself") } }
    if ($r.count) {
        $of = @($open | Where-Object { $_.rank -eq $r.atRank -and ($r.ofDistricts -contains $wards[$_.from].district -or $r.ofDistricts -contains $wards[$_.to].district) })
        if ($of.Count -lt $r.count * 2) { $bad.Add("$($r.id): only $($of.Count) contracts to choose $($r.count) from") }
        if ($r.including -and -not ($of | Where-Object kind -eq $r.including)) { $bad.Add("$($r.id): no $($r.including) work within reach before it") }
    }
    '{0}: {1} Rep asked, {2} contracts and {3} quests open before it, worth {4} Rep once each' -f $r.name, $r.rep, $open.Count, $told.Count, $have
    if ($have -lt $r.rep * 0.8) { $bad.Add("$($r.id): all open work done once gives $have of $($r.rep) Rep") }
}
'{0} wards, {1} links ({2} with a shaft), {3} contracts: {4}' -f $plan.wards.Count, $plan.links.Count, @($plan.links | Where-Object shaft).Count, $plan.contracts.Count, ((@($plan.contracts | Group-Object kind | ForEach-Object { "$($_.Count) $($_.Name)" })) -join ', ')
$rate = $plan.contracts | Where-Object { $_.from -ne $_.to } | ForEach-Object { 60 * $_.credits / (($_.down + $_.up) / 2 + $Handling) } | Sort-Object
'Credits a minute by the estimate: median {0:N0}, from {1:N0} to {2:N0}' -f $rate[[int]($rate.Count / 2)], $rate[0], $rate[-1]
if ($Tables) {
    '| Ligação | De → para | Coberto | Poço | Altura | DOWN / UP |'; '|---|---|---:|---|---:|---|'
    foreach ($l in $plan.links) { "| $($l.name) | $($wards[$l.a].name) → $($wards[$l.b].name) | $($l.covered) studs, $([Math]::Round($l.covered / $Walk)) s | $(if ($l.shaft) { $l.shaft } else { 'nenhum' }) | $($l.height) | $(if ($l.shaft) { "$([Math]::Round($l.height / $Fall, 1)) s / $([Math]::Round($l.height / $Rise, 1)) s" } else { 'a pé' }) |" }
    ''; '| Contrato | Build | De → para | Licença | Carga | Paga | DOWN / UP |'; '|---|---|---|---|---|---:|---|'
    foreach ($c in $plan.contracts) { "| ``$($c.id)`` | $($c.build) | $($wards[$c.from].name) → $($wards[$c.to].name) | $(($plan.ranks | Where-Object id -eq $c.rank).name) | $($c.kind.ToLower())$(if ($c.once) { ', uma por fase' }) | $($c.credits) Cr, $($c.reputation) Rep | $($c.down) s / $($c.up) s |" }
}
if ($Map) {
    Add-Type -AssemblyName System.Drawing
    $wide, $tall = 1800, 1500
    $image = New-Object Drawing.Bitmap $wide, $tall; $g = [Drawing.Graphics]::FromImage($image); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear([Drawing.Color]::FromArgb(24, 22, 26))
    $ink = @{ SCRAPMARKET = '#B5533C'; RUST_DISTRICT = '#C98A3A'; BLACK_RAIL = '#6F87A6'; THE_HOLLOWS = '#8C6BB1' }
    $brush = { param($hex, $alpha = 255) $c = [Drawing.ColorTranslator]::FromHtml($hex); New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb($alpha, $c)) }
    $title, $big, $small = (New-Object Drawing.Font 'Segoe UI Semibold', 20), (New-Object Drawing.Font 'Segoe UI Semibold', 13), (New-Object Drawing.Font 'Segoe UI', 10.5)
    $white, $grey = (& $brush '#F1E9DC'), (& $brush '#A79F95')
    $scale = 1.95
    $px = { param($x) [single](90 + ($x - 200) * $scale) }; $pz = { param($z) [single](195 + (180 - $z + 30) * 1.55) }; $py = { param($y) [single](880 + (-230 - $y) * 0.98) }
    $g.DrawString('DOWNTOWN: planta (vista de cima, norte para cima)', $title, $white, 60, 28)
    $g.DrawString('Planejamento da fase 3. Nada disto existe no jogo. 200 studs = 12,5 s a pe.', $small, $grey, 62, 66)
    $covered = New-Object Drawing.Pen ([Drawing.ColorTranslator]::FromHtml('#CFC4B2')), 3
    $shaft = New-Object Drawing.Pen ([Drawing.ColorTranslator]::FromHtml('#F2B33D')), 3; $shaft.DashStyle = 'Dash'
    foreach ($view in 'plan', 'section') {
        if ($view -eq 'section') {
            $g.DrawString('Corte (de oeste para leste, alturas em studs)', $title, $white, 60, 808)
            foreach ($y in -300, -400, -500, -600, -700, -800) { $at = & $py $y; $g.DrawLine((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(50, 255, 255, 255)), 1), 90, $at, $wide - 40, $at); $g.DrawString("$y", $small, $grey, 44, $at - 10) }
        }
        foreach ($l in $plan.links) {
            $a, $b = $wards[$l.a], $wards[$l.b]
            $x1, $x2 = (& $px $a.at[0]), (& $px $b.at[0])
            if ($view -eq 'plan') { $y1, $y2 = (& $pz $a.at[2]), (& $pz $b.at[2]) } else { $y1, $y2 = (& $py $a.at[1]), (& $py $b.at[1]) }
            $g.DrawLine($covered, $x1, $y1, $x2, $y2); if ($l.shaft) { $g.DrawLine($shaft, $x1 + 7, $y1 + 7, $x2 + 7, $y2 + 7) }
        }
        foreach ($w in $plan.wards) {
            $x, $width = (& $px ($w.at[0] - $w.size[0] / 2)), [single]($w.size[0] * $scale)
            if ($view -eq 'plan') { $y, $height = (& $pz ($w.at[2] + $w.size[1] / 2)), [single]($w.size[1] * 1.55) } else { $y, $height = ((& $py $w.at[1]) - 38), [single]42 }
            $g.FillRectangle((& $brush $ink[$w.district] 225), $x, $y, $width, $height)
            $g.DrawString($w.name, $big, $white, $x + 6, $y + 4)
            if ($view -eq 'plan') { $g.DrawString("$($w.build) · piso $($w.at[1])", $small, $white, $x + 7, $y + 28) } else { $g.DrawString("$($w.at[1])", $small, $white, $x + 7, $y + 22) }
        }
    }
    $x = 760; foreach ($d in 'SCRAPMARKET', 'RUST_DISTRICT', 'BLACK_RAIL', 'THE_HOLLOWS') { $g.FillRectangle((& $brush $ink[$d]), $x, 40, 22, 22); $g.DrawString($d.Replace('_', ' '), $small, $white, $x + 28, 41); $x += 165 }
    $g.DrawLine($covered, 1430, 46, 1480, 46); $g.DrawString('caminho coberto, sempre', $small, $white, 1490, 36); $g.DrawLine($shaft, 1430, 70, 1480, 70); $g.DrawString('poço: cai em DOWN, sobe em UP', $small, $white, 1490, 60)
    $image.Save((Join-Path $root $Map)); $g.Dispose(); $image.Dispose(); "map: $Map"
}
if ($Blueprint) {
    # The first build of Downtown in blocks: each ward from above and cut from west to east, at one scale
    Add-Type -AssemblyName System.Drawing
    $scale = 6.2; $wide = 1840
    $kinds = @{ street = '#5A524B'; safe = '#3F7D5A'; house = '#6E3B34'; room = '#A5533F'; roof = '#C9A46A'; net = '#D8CDB8'; shaft = '#F2B33D'; stair = '#CFC4B2'; counter = '#E9743A'; open = '#6B6B78' }
    $names = @{ street = 'rua'; safe = 'lugar seguro e checkpoint'; house = 'casa'; room = 'sala com trabalho'; roof = 'cobertura'; net = 'rede'; shaft = 'poço da gravidade'; stair = 'escada coberta'; counter = 'balcão ou pessoa'; open = 'abre em outra build' }
    $tall = 90 + 3 * 900; $image = New-Object Drawing.Bitmap $wide, $tall; $g = [Drawing.Graphics]::FromImage($image); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'; $g.Clear([Drawing.Color]::FromArgb(24, 22, 26))
    $title, $big, $small = (New-Object Drawing.Font 'Segoe UI Semibold', 19), (New-Object Drawing.Font 'Segoe UI Semibold', 11), (New-Object Drawing.Font 'Segoe UI', 10)
    $white = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#F1E9DC')); $grey = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#A79F95'))
    $x = 40; foreach ($kind in 'street', 'roof', 'room', 'house', 'counter', 'safe', 'shaft', 'stair', 'net', 'open') { $g.FillRectangle((New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($kinds[$kind]))), $x, 26, 18, 18); $g.DrawString($names[$kind], $small, $white, $x + 22, 25); $x += 44 + $g.MeasureString($names[$kind], $small).Width }
    $top = 80
    foreach ($id in 'DROPGATE', 'TIN_BAZAAR', 'RIVET_YARD') {
        $w = $wards[$id]; $parts = $plan.blueprints.$id
        $g.DrawString("$($w.name): $($w.size[0]) x $($w.size[1]) studs, piso em $($w.at[1]). Planta, norte para cima", $title, $white, 36, $top)
        $g.DrawString('Corte de oeste para leste', $title, $white, 980, $top)
        $cx, $cz = 470, ($top + 340); $sx, $sy = 1400, ($top + 470)
        $g.DrawRectangle((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(90, 255, 255, 255)), 1), [single]($cx - $w.size[0] / 2 * $scale), [single]($cz - $w.size[1] / 2 * $scale), [single]($w.size[0] * $scale), [single]($w.size[1] * $scale))
        $g.DrawLine((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(110, 255, 255, 255)), 1), 980, $sy, $wide - 30, $sy); $g.DrawString('piso 0', $small, $grey, 980, $sy + 2)
        foreach ($pass in 'fill', 'text') { foreach ($kind in 'street', 'safe', 'house', 'room', 'net', 'shaft', 'stair', 'open', 'roof', 'counter') { foreach ($p in $parts | Where-Object { $_[0] -eq $kind }) {
            $see = $(if ($kind -in 'roof', 'net') { 70 } else { 220 }); $color = [Drawing.ColorTranslator]::FromHtml($kinds[$kind]); $brush = New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb($see, $color)); $pen = New-Object Drawing.Pen $color, 2; if ($kind -in 'roof', 'net', 'open') { $pen.DashStyle = 'Dash' }
            $box = New-Object Drawing.RectangleF ([single]($cx + $p[2] * $scale)), ([single]($cz - $p[5] * $scale)), ([single](($p[3] - $p[2]) * $scale)), ([single](($p[5] - $p[4]) * $scale))
            $cut = New-Object Drawing.RectangleF ([single]($sx + $p[2] * $scale)), ([single]($sy - $p[7] * 4.4)), ([single](($p[3] - $p[2]) * $scale)), ([single]([Math]::Max(3, ($p[7] - $p[6]) * 4.4)))
            if ($pass -eq 'fill') { $g.FillRectangle($brush, $box); $g.DrawRectangle($pen, $box.X, $box.Y, $box.Width, $box.Height); if ($kind -notin 'house') { $g.FillRectangle($brush, $cut) }; $g.DrawRectangle($pen, $cut.X, $cut.Y, $cut.Width, $cut.Height) }
            else { $text = $(if ($kind -in 'counter') { $small } else { $big }); $at = $(if ($kind -eq 'roof') { $box.Y + $box.Height - 20 } elseif ($kind -eq 'counter') { $box.Y + $box.Height } else { $box.Y + 3 }); $left = $(if ($kind -eq "roof") { $box.X + $box.Width - 118 } else { $box.X + 3 }); if ($kind -eq "open") { $at = $box.Y + $box.Height }; $g.DrawString($p[1], $text, $white, (New-Object Drawing.RectangleF $left, $at, ([Math]::Max(110, $box.Width)), 60)); if ($kind -in 'shaft', 'stair') { $g.DrawString("$($p[1])", $small, $white, $cut.X, $(if ($p[7] -gt 20) { $cut.Y - 18 } else { $cut.Y + $cut.Height + 1 })) } }
        } } }
        $top += 900
    }
    $image.Save((Join-Path $root $Blueprint)); $g.Dispose(); $image.Dispose(); "blueprint: $Blueprint"
    foreach ($id in 'DROPGATE', 'TIN_BAZAAR', 'RIVET_YARD') { $w = $wards[$id]; foreach ($p in $plan.blueprints.$id) { if ([Math]::Abs($p[2]) -gt $w.size[0] / 2 -or [Math]::Abs($p[3]) -gt $w.size[0] / 2 -or [Math]::Abs($p[4]) -gt $w.size[1] / 2 -or [Math]::Abs($p[5]) -gt $w.size[1] / 2) { $bad.Add("$($id): $($p[1]) leaves the ward") } } }
}
foreach ($problem in $bad) { "  PROBLEM $problem" }
"$($bad.Count) problems"
if ($bad.Count) { exit 1 }
