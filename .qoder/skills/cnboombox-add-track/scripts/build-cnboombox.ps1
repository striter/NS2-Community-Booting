# build-cnboombox.ps1 - rebuild CNBoomBox.fev / CNBoomBox_bank.fsb, copy both into
# output\sound, restore the build-noise file undo-log.txt, and print sizes + MD5.
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File build-cnboombox.ps1
# Optional: -Designer <fmod_designercl.exe> -Project <CNBoomBox dir> -NoCopy
param(
    [string]$Designer = 'D:\FMOD Designer\fmod_designercl.exe',
    [string]$Project = 'D:\Collaborate\NS2-Community-Booting\CNBoomBox',
    [switch]$NoCopy
)
$ErrorActionPreference = 'Stop'

$git = 'C:\Users\letsb\AppData\Local\GitHubDesktop\app-3.5.12\resources\app\git\cmd\git.exe'
$repo = 'D:\Collaborate\NS2-Community-Booting'
$fdp = Join-Path $Project 'CNBoomBox.fdp'
$fev = Join-Path $Project 'CNBoomBox.fev'
$fsb = Join-Path $Project 'CNBoomBox_bank.fsb'

if (-not (Test-Path -LiteralPath $Designer)) { throw ('designer not found: ' + $Designer) }
if (-not (Test-Path -LiteralPath $fdp)) { throw ('fdp not found: ' + $fdp) }

foreach ($p in @($fev, $fsb)) {
    if (Test-Path -LiteralPath $p) { 'BEFORE ' + (Split-Path $p -Leaf) + ' ' + (Get-Item -LiteralPath $p).Length }
}

$sw = [Diagnostics.Stopwatch]::StartNew()
Push-Location $Project
try {
    & $Designer -pc $fdp 2>&1 | Where-Object { $_ -match 'SUCCESS|FAILED|Error|error|Encoded|cannot|Couldn' } | Out-String
}
finally {
    Pop-Location
}
$code = $LASTEXITCODE
'exit=' + $code
'elapsed=' + [math]::Round($sw.Elapsed.TotalSeconds, 1) + 's'
if ($code -ne 0) { throw ('build failed, exit ' + $code) }

foreach ($p in @($fev, $fsb)) {
    'AFTER  ' + (Split-Path $p -Leaf) + ' ' + (Get-Item -LiteralPath $p).Length
}

if (-not $NoCopy) {
    $dst = Join-Path $repo 'output\sound'
    foreach ($p in @($fev, $fsb)) {
        Copy-Item -LiteralPath $p -Destination (Join-Path $dst (Split-Path $p -Leaf)) -Force
    }
    Get-FileHash -LiteralPath $fev, (Join-Path $dst 'CNBoomBox.fev'), $fsb, (Join-Path $dst 'CNBoomBox_bank.fsb') -Algorithm MD5 |
        Format-Table Hash, Path -AutoSize | Out-String
}

if (Test-Path -LiteralPath $git) {
    & $git -C $repo checkout -- CNBoomBox/undo-log.txt 2>&1 | Out-Null
    'undo-log restored'
}
