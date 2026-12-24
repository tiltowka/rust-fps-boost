# Патчит cfg/client.cfg игры Rust: убирает/ужимает тяжёлые эффекты ради FPS.
# Создаёт бэкап client.cfg.bak_fps рядом с оригиналом.
param(
    [string]$RustCfg = ""
)

$ErrorActionPreference = 'Stop'

function Find-RustCfg {
    $cands = @()
    $steamRoots = @(
        "${env:ProgramFiles(x86)}\Steam",
        "$env:ProgramFiles\Steam",
        "D:\SteamLibrary",
        "D:\Steam",
        "E:\SteamLibrary"
    )
    foreach ($r in $steamRoots) {
        if (Test-Path (Join-Path $r "steamapps\libraryfolders.vdf")) {
            $vdf = Get-Content (Join-Path $r "steamapps\libraryfolders.vdf") -Raw
            foreach ($m in [regex]::Matches($vdf, '"path"\s+"([^"]+)"')) {
                $steamRoots += ($m.Groups[1].Value -replace '\\\\', '\')
            }
        }
    }
    foreach ($r in ($steamRoots | Select-Object -Unique)) {
        $cfg = Join-Path $r "steamapps\common\Rust\cfg\client.cfg"
        if (Test-Path -LiteralPath $cfg) { return $cfg }
        $cfg2 = Join-Path $r "Rust\cfg\client.cfg"
        if (Test-Path -LiteralPath $cfg2) { return $cfg2 }
    }
    return $null
}

if (-not $RustCfg) { $RustCfg = Find-RustCfg }
if (-not $RustCfg -or -not (Test-Path -LiteralPath $RustCfg)) {
    Write-Host "Не нашёл client.cfg. Укажи путь:  .\apply-client-cfg.ps1 -RustCfg 'D:\SteamLibrary\steamapps\common\Rust\cfg\client.cfg'"
    exit 1
}

$changes = [ordered]@{
    "graphics.drawdistance"             = "1000"
    "graphics.af"                       = "4"
    "graphics.parallax"                 = "0"
    "effects.ao"                        = "False"
    "graphics.contactshadows"           = "False"
    "graphics.volumetric_clouds"        = "0"
    "reflection.planarreflections"      = "False"
    "effects.lensdirt"                  = "False"
    "effects.otherplayerslightflares"   = "False"
    "sss.enabled"                       = "False"
    "graphics.aggressiveshadowlod"      = "False"
    "graphics.aggressiveshadowlodwearable" = "False"
    "graphics.shadowlights"             = "0"
}

$bak = "$RustCfg.bak_fps"
if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $RustCfg -Destination $bak }

$lines = Get-Content -LiteralPath $RustCfg -Encoding UTF8
$changed = 0
$out = foreach ($line in $lines) {
    $parts = $line -split ' ', 2
    if ($parts.Count -eq 2 -and $changes.Contains($parts[0])) {
        $key = $parts[0]
        $new = "$key `"$($changes[$key])`""
        if ($line -ne $new) { $changed++; Write-Host "  $line  ->  $new" }
        $new
    } else {
        $line
    }
}
Set-Content -LiteralPath $RustCfg -Value $out -Encoding UTF8
Write-Host "Готово: изменено настроек: $changed. Бэкап: $bak"
