param(
    [ValidateSet('CoachToClip', 'ClipToCoach', 'Check')]
    [string]$Direction = 'Check',

    [ValidateSet('Prototype', 'Live')]
    [string]$Mode = 'Prototype',

    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = 'Stop'

$sharedFiles = @(
    'Demos\CoachingModels.cs',
    'Demos\CoachingTelemetry.cs',
    'Demos\CoachingEngine.cs',
    'Demos\DemoAnalyzer.cs',
    'Demos\DemoModels.cs',
    'Data\MatchLedgerStore.cs',
    'Steam\Cs2GsiListener.cs',
    'Suite\SuiteProtocol.cs',
    'Win32\SteamEnvironment.cs'
)

$coachDir = Join-Path $Root "CoachSharp $Mode\src\CoachSharp.Core"
$clipDir = Join-Path $Root "ClipSharp $Mode\src\ClipSharp.Core"

if (-not (Test-Path -LiteralPath $coachDir)) {
    Write-Error "CoachSharp.Core directory not found: $coachDir"
    exit 1
}
if (-not (Test-Path -LiteralPath $clipDir)) {
    Write-Error "ClipSharp.Core directory not found: $clipDir"
    exit 1
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Read-Normalized([string]$path, [string]$fromNs, [string]$toNs) {
    $text = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) {
        $text = $text.Substring(1)
    }
    $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
    if ($fromNs -ne $toNs) {
        $text = $text.Replace($fromNs, $toNs)
    }
    return $text
}

if ($Direction -eq 'Check') {
    $drifted = @()
    foreach ($rel in $sharedFiles) {
        $coachPath = Join-Path $coachDir $rel
        $clipPath = Join-Path $clipDir $rel
        if (-not (Test-Path -LiteralPath $coachPath)) {
            $drifted += "MISSING_IN_COACH: $rel"
            continue
        }
        if (-not (Test-Path -LiteralPath $clipPath)) {
            $drifted += "MISSING_IN_CLIP: $rel"
            continue
        }
        $coachNorm = Read-Normalized $coachPath 'CoachSharp.Core' 'ClipSharp.Core'
        $clipNorm = Read-Normalized $clipPath 'ClipSharp.Core' 'ClipSharp.Core'
        if ($coachNorm -cne $clipNorm) {
            $drifted += "DRIFT: $rel"
        }
    }

    if ($drifted.Count -gt 0) {
        Write-Host "CORE_SYNC_DRIFT ($($drifted.Count) of $($sharedFiles.Count) files in $Mode):"
        foreach ($d in $drifted) {
            Write-Host "  $d"
        }
        exit 1
    }

    Write-Host "CORE_SYNC_OK ($($sharedFiles.Count) files identical)"
    exit 0
}

if ($Direction -eq 'CoachToClip') {
    $srcDir = $coachDir
    $dstDir = $clipDir
    $fromNs = 'CoachSharp.Core'
    $toNs = 'ClipSharp.Core'
} else {
    $srcDir = $clipDir
    $dstDir = $coachDir
    $fromNs = 'ClipSharp.Core'
    $toNs = 'CoachSharp.Core'
}

foreach ($rel in $sharedFiles) {
    $srcPath = Join-Path $srcDir $rel
    $dstPath = Join-Path $dstDir $rel
    if (-not (Test-Path -LiteralPath $srcPath)) {
        Write-Error "Source file missing: $srcPath"
        exit 1
    }
    $text = [System.IO.File]::ReadAllText($srcPath, [System.Text.Encoding]::UTF8)
    if ($text.Length -gt 0 -and $text[0] -eq [char]0xFEFF) {
        $text = $text.Substring(1)
    }
    $rewritten = $text.Replace($fromNs, $toNs)
    $parent = Split-Path -Parent $dstPath
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($dstPath, $rewritten, $utf8NoBom)
}

Write-Host "CORE_SYNC_APPLIED $Direction ($($sharedFiles.Count) files, $Mode)"
exit 0
