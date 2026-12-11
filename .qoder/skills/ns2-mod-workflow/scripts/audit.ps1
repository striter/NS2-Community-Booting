<#
audit.ps1 - READ-ONLY audit for NS2 mod work. Writes nothing, deletes nothing.

Mode 1 - byte / EOL / encoding audit
  .\audit.ps1 -Path <file-or-dir> [...] [-Expect CRLF|LF|None] [-Recurse] [-Filter *.md]
  EOL classes (do not mix them up):
    .qoder\skills\**\*.md          -> -Expect LF     (CR count must be 0)
    .qoder\docs\*.md, *.lua        -> -Expect CRLF   (CR count == LF count)
    skills\**\scripts\*.ps1         -> unconstrained (some are CRLF; do not audit them as LF)

Mode 2 - publish repo vs test library (295) read-only compare
  .\audit.ps1 -Pair <path-rel-to-output> [...] -Repo <repo root> -TestLib <295 root>
  Both sides are hashed only; nothing is copied.

Columns: FILE BYTES CR LF BOM U+FFFD VERDICT MD5
Exit: 0 clean, 1 any violation, 2 usage error.
#>
param(
    [string[]]$Path,
    [ValidateSet('CRLF', 'LF', 'None')][string]$Expect = 'None',
    [switch]$Recurse,
    [string]$Filter = '*',
    [string[]]$Pair,
    [string]$Repo,
    [string]$TestLib
)

$ErrorActionPreference = 'Stop'
$script:fail = 0

# -File mode does not split comma separated arguments, so accept both forms.
function Split-List([string[]]$v) {
    $o = New-Object System.Collections.ArrayList
    foreach ($s in $v) {
        foreach ($p in ($s -split ',')) {
            $t = $p.Trim()
            if ($t -ne '') { [void]$o.Add($t) }
        }
    }
    return $o.ToArray()
}
if ($Path) { $Path = Split-List $Path }
if ($Pair) { $Pair = Split-List $Pair }

function Get-Bom([byte[]]$b) {
    return ($b.Length -ge 3 -and $b[0] -eq 239 -and $b[1] -eq 187 -and $b[2] -eq 191)
}

function Get-FffdCount([byte[]]$b) {
    $t = [Text.Encoding]::UTF8.GetString($b)
    $n = 0
    for ($i = 0; $i -lt $t.Length; $i++) {
        if ([int]$t[$i] -eq 0xFFFD) { $n++ }
    }
    return $n
}

function Get-Audit([string]$File) {
    $b = [IO.File]::ReadAllBytes($File)
    $cr = 0
    $lf = 0
    for ($i = 0; $i -lt $b.Length; $i++) {
        if ($b[$i] -eq 13) { $cr++ }
        elseif ($b[$i] -eq 10) { $lf++ }
    }
    $o = New-Object psobject
    $o | Add-Member NoteProperty Bytes $b.Length
    $o | Add-Member NoteProperty CR $cr
    $o | Add-Member NoteProperty LF $lf
    $o | Add-Member NoteProperty BOM (Get-Bom $b)
    $o | Add-Member NoteProperty FFFD (Get-FffdCount $b)
    $o | Add-Member NoteProperty MD5 (Get-FileHash -LiteralPath $File -Algorithm MD5).Hash
    return $o
}

function Get-Verdict($r, [string]$expect) {
    $v = @()
    if ($r.BOM) { $v += 'BOM' }
    if ($r.FFFD -gt 0) { $v += 'U+FFFD' }
    if ($expect -eq 'LF' -and $r.CR -ne 0) { $v += 'HAS-CR' }
    if ($expect -eq 'CRLF' -and ($r.CR -ne $r.LF -or $r.CR -eq 0)) { $v += 'EOL-MIXED' }
    if ($v.Count -eq 0) { return 'OK' }
    return ($v -join ',')
}

$hdr = '{0,-34} {1,9} {2,5} {3,5} {4,-5} {5,7} {6,-12} {7}'
$fmt = '{0,-34} {1,9} {2,5} {3,5} {4,-5} {5,7} {6,-12} {7}'

if ($Path) {
    Write-Output ($hdr -f 'FILE', 'BYTES', 'CR', 'LF', 'BOM', 'U+FFFD', 'VERDICT', 'MD5')
    $files = @()
    foreach ($p in $Path) {
        if (-not (Test-Path -LiteralPath $p)) {
            Write-Output ('MISSING ' + $p)
            $script:fail = 1
            continue
        }
        $item = Get-Item -LiteralPath $p
        if ($item.PSIsContainer) {
            $files += Get-ChildItem -LiteralPath $p -File -Filter $Filter -Recurse:$Recurse | Select-Object -ExpandProperty FullName
        }
        else {
            $files += $item.FullName
        }
    }
    foreach ($f in $files) {
        $r = Get-Audit $f
        $v = Get-Verdict $r $Expect
        if ($v -ne 'OK') { $script:fail = 1 }
        Write-Output ($fmt -f (Split-Path $f -Leaf), $r.Bytes, $r.CR, $r.LF, $r.BOM, $r.FFFD, $v, $r.MD5)
    }
}

if ($Pair) {
    if (-not $Repo) { Write-Output 'usage: -Pair requires -Repo (repo root)'; exit 2 }
    if (-not $TestLib) { Write-Output 'usage: -Pair requires -TestLib (2950556522 root)'; exit 2 }
    Write-Output ('{0,-58} {1,10} {2,10} {3}' -f 'REL-PATH', 'REPO-BYTES', '295-BYTES', 'VERDICT')
    foreach ($rel in $Pair) {
        $r2 = $rel.Replace('/', '\')
        $a = Join-Path (Join-Path $Repo 'output') $r2
        $b = Join-Path $TestLib $r2
        $ea = Test-Path -LiteralPath $a
        $eb = Test-Path -LiteralPath $b
        if (-not $ea -or -not $eb) {
            $miss = @()
            if (-not $ea) { $miss += 'repo' }
            if (-not $eb) { $miss += '295' }
            Write-Output ('{0,-58} {1}' -f $rel, ('MISSING:' + ($miss -join '+')))
            $script:fail = 1
            continue
        }
        $ra = Get-Audit $a
        $rb = Get-Audit $b
        $v = @()
        if ($ra.MD5 -ne $rb.MD5) { $v += 'DIFF' }
        if ($Expect -ne 'None') {
            $ev = Get-Verdict $ra $Expect
            if ($ev -ne 'OK') { $v += ('repo:' + $ev) }
        }
        if ($v.Count -eq 0) { $v = @('SAME') }
        if ($v -notcontains 'SAME') { $script:fail = 1 }
        Write-Output ('{0,-58} {1,10} {2,10} {3}' -f $rel, $ra.Bytes, $rb.Bytes, ($v -join ','))
    }
}

if (-not $Path -and -not $Pair) {
    Write-Output 'usage: audit.ps1 -Path <file|dir> [...] [-Expect CRLF|LF|None] [-Recurse] [-Filter *.md]'
    Write-Output '       audit.ps1 -Pair <rel> [...] -Repo <repo root> -TestLib <295 root>'
    exit 2
}

if ($script:fail -ne 0) { exit 1 }
exit 0
