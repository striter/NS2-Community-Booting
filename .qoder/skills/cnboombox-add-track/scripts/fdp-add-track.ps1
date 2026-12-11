# fdp-add-track.ps1 - register one track in CNBoomBox.fdp (sounddef + soundbank waveform
# + eventgroup simpleevent + sounddef_nextid). Clones an existing block of the target
# category, so the new entry inherits that category's volume / distance / bank settings.
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File fdp-add-track.ps1 `
#       -Event Thriller -Category EN -SoundFile 'sounds/en/Michael Jackson - Thriller.mp3'
# Optional: -Fdp <path>  -DryRun
# After this: rebuild with fmod_designercl, then append soundinfo + FileHooks kTracks.
param(
    [Parameter(Mandatory = $true)][string]$Event,
    [Parameter(Mandatory = $true)][string]$Category,
    [Parameter(Mandatory = $true)][string]$SoundFile,
    [string]$Fdp = 'D:\Collaborate\NS2-Community-Booting\CNBoomBox\CNBoomBox.fdp',
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Fdp)) { throw ('fdp not found: ' + $Fdp) }
if ($Event -notmatch '^[A-Za-z][A-Za-z0-9]*$') { throw ('event name must be alphanumeric: ' + $Event) }
if ($SoundFile -notmatch '^sounds/[a-z0-9]+/.+\.mp3$') { throw ('sound file must look like sounds/<lowercase dir>/<name>.mp3: ' + $SoundFile) }
$dirSeg = $SoundFile.Split('/')[1]
if ($dirSeg -ne $Category.ToLower()) { throw ('sound file dir "' + $dirSeg + '" does not match category "' + $Category + '"') }

$text = [IO.File]::ReadAllText($Fdp)
if ($text.Contains("`r`n")) { $nl = "`r`n" } else { $nl = "`n" }
$lines = $text.Split([string[]]@($nl), [System.StringSplitOptions]::None)

function NewGuid { return [guid]::NewGuid().ToString('B') }

# ---- nextid ----
$idIdx = -1
$nextId = 0
for ($i = 0; $i -lt 64; $i++) {
    if ($lines[$i] -match '^<sounddef_nextid>(\d+)</sounddef_nextid>$') {
        $idIdx = $i
        $nextId = [int]$matches[1]
        break
    }
}
if ($idIdx -lt 0) { throw 'sounddef_nextid not found in the first 64 lines' }
$sd = $Event + '_' + $nextId

# ---- duplicate guard ----
foreach ($l in $lines) {
    if ($l -eq ('<name>' + $Event + '</name>')) { throw ('event already registered: ' + $Event) }
}

# ---- templates ----
$sbIdx = -1
for ($i = 0; $i -lt $lines.Length; $i++) { if ($lines[$i] -eq '<soundbank>') { $sbIdx = $i; break } }
if ($sbIdx -lt 0) { throw 'soundbank not found' }

$sdS = -1; $sdE = -1
for ($i = 0; $i -lt $lines.Length; $i++) {
    if ($sdS -lt 0 -and $lines[$i] -eq '<sounddef>') { $sdS = $i }
    elseif ($sdS -ge 0 -and $sdE -lt 0 -and $lines[$i] -eq '</sounddef>') { $sdE = $i; break }
}
$sdTmpl = $lines[$sdS..$sdE]

$wS = -1; $wE = -1
for ($i = $sbIdx; $i -lt $lines.Length; $i++) {
    if ($wS -lt 0 -and $lines[$i] -eq '<waveform>') { $wS = $i }
    elseif ($wS -ge 0 -and $wE -lt 0 -and $lines[$i] -eq '</waveform>') { $wE = $i; break }
}
$waveTmpl = $lines[$wS..$wE]

$grpIdx = -1
for ($i = 0; $i -lt $lines.Length; $i++) {
    if ($lines[$i] -eq '<eventgroup>' -and ($i + 1) -lt $lines.Length -and $lines[$i + 1] -eq ('<name>' + $Category + '</name>')) { $grpIdx = $i; break }
}
if ($grpIdx -lt 0) { throw ('eventgroup not found: ' + $Category) }
$seS = -1
for ($i = $grpIdx; $i -lt $lines.Length; $i++) { if ($lines[$i] -eq '<simpleevent>') { $seS = $i; break } }
$seE = -1
for ($i = $seS; $i -lt $lines.Length; $i++) { if ($lines[$i] -eq '</simpleevent>') { $seE = $i; break } }
if ($seS -lt 0 -or $seE -lt 0) { throw ('simpleevent block not found in group ' + $Category) }
$seTmpl = $lines[$seS..$seE]

if ($sdTmpl[0] -ne '<sounddef>' -or $sdTmpl[$sdTmpl.Count - 1] -ne '</sounddef>') { throw 'sounddef template mismatch' }
if ($waveTmpl[0] -ne '<waveform>' -or $waveTmpl[$waveTmpl.Count - 1] -ne '</waveform>') { throw 'waveform template mismatch' }
if ($seTmpl[0] -ne '<simpleevent>' -or $seTmpl[$seTmpl.Count - 1] -ne '</simpleevent>') { throw 'simpleevent template mismatch' }
if (-not $seTmpl[2].StartsWith('<name>')) { throw ('unexpected simpleevent name line: ' + $seTmpl[2]) }
'Templates: sounddef={0}L waveform={1}L simpleevent={2}L (group {3} at line {4}, first event {5})' -f `
    $sdTmpl.Count, $waveTmpl.Count, $seTmpl.Count, $Category, ($grpIdx + 1), $seTmpl[2]

# ---- build new blocks ----
$sdNew = New-Object System.Collections.ArrayList
foreach ($l in $sdTmpl) {
    $x = $l
    if ($x.StartsWith('<name>/__simpleevent_sounddef__/')) { $x = '<name>/__simpleevent_sounddef__/' + $sd + '</name>' }
    elseif ($x.StartsWith('<filename>')) { $x = '<filename>' + $SoundFile + '</filename>' }
    elseif ($x.StartsWith('<guid>')) { $x = '<guid>' + (NewGuid) + '</guid>' }
    [void]$sdNew.Add($x)
}

$wNew = New-Object System.Collections.ArrayList
foreach ($l in $waveTmpl) {
    $x = $l
    if ($x.StartsWith('<filename>')) { $x = '<filename>' + $SoundFile + '</filename>' }
    elseif ($x.StartsWith('<guid>')) { $x = '<guid>' + (NewGuid) + '</guid>' }
    [void]$wNew.Add($x)
}

$seNew = New-Object System.Collections.ArrayList
for ($i = 0; $i -lt $seTmpl.Count; $i++) {
    $x = $seTmpl[$i]
    if ($i -eq 2) { $x = '<name>' + $Event + '</name>' }
    elseif ($x.StartsWith('<name>/__simpleevent_sounddef__/')) { $x = '<name>/__simpleevent_sounddef__/' + $sd + '</name>' }
    elseif ($x.StartsWith('<guid>')) { $x = '<guid>' + (NewGuid) + '</guid>' }
    [void]$seNew.Add($x)
}

$lastWave = -1
for ($i = $lines.Length - 1; $i -ge 0; $i--) { if ($lines[$i] -eq '</waveform>') { $lastWave = $i; break } }

# ---- assemble ----
$out = New-Object System.Collections.ArrayList
$sdDone = $false
$seDone = $false
$idDone = $false
$outId = '<sounddef_nextid>' + ($nextId + 1) + '</sounddef_nextid>'

for ($i = 0; $i -lt $lines.Length; $i++) {
    $l = $lines[$i]

    if (-not $idDone -and $i -eq $idIdx) {
        [void]$out.Add($outId)
        $idDone = $true
        continue
    }

    if (-not $seDone -and $i -eq $seS) {
        foreach ($x in $seNew) { [void]$out.Add($x) }
        $seDone = $true
    }

    [void]$out.Add($l)

    if ($i -eq $lastWave) { foreach ($x in $wNew) { [void]$out.Add($x) } }

    if (-not $sdDone -and $l -eq '</sounddef>' -and ($i + 2) -lt $lines.Length -and $lines[$i + 1] -eq '</sounddeffolder>' -and $lines[$i + 2] -eq '</sounddeffolder>') {
        foreach ($x in $sdNew) { [void]$out.Add($x) }
        $sdDone = $true
    }
}

if (-not $idDone) { throw 'nextid replacement missed' }
if (-not $sdDone) { throw 'sounddef insertion missed' }
if (-not $seDone) { throw 'simpleevent insertion missed' }

'Planned: sounddef {0} ({1} lines), waveform {2} lines, simpleevent {3} lines, nextid {4} -> {5}' -f `
    $sd, $sdNew.Count, $wNew.Count, $seNew.Count, $nextId, ($nextId + 1)
'Lines: {0} -> {1}' -f $lines.Count, $out.Count

if ($DryRun) {
    'DRY RUN: nothing written.'
    'soundinfo line: /{0}/{1}' -f $Category, $Event
    'lua line: {{ asset = PrecacheAsset("sound/CNBoomBox.fev/{0}/{1}"), name = "<song name>", artist = "<artist>" }},' -f $Category, $Event
    return
}

[IO.File]::WriteAllText($Fdp, ($out -join $nl), (New-Object System.Text.ASCIIEncoding))

$chk = [IO.File]::ReadAllBytes($Fdp)
$chkText = [IO.File]::ReadAllText($Fdp)
'Written: bytes={0} CR={1} LF={2} nonAscii={3} BOM={4}' -f `
    $chk.Length, ([regex]::Matches($chkText, [char]13).Count), ([regex]::Matches($chkText, [char]10).Count), `
    ([regex]::Matches($chkText, '[^\x00-\x7F]')).Count, ($chk[0] -eq 239)
'Next: rebuild, copy fev/fsb to output\sound, append soundinfo, insert kTracks entry.'
