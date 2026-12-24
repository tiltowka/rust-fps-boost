# Устанавливает watcher в автозагрузку: при старте RustClient поднимает приоритет и сажает на P-ядра.
# Запускать из папки репозитория:  .\install.ps1
# Параметры:  .\install.ps1 -AffinityMask 0x0FFF
param(
    [long]$AffinityMask = 0x0FFF
)

$ErrorActionPreference = 'Stop'
$dst = Join-Path $env:LOCALAPPDATA 'rust-fps-boost'
New-Item -ItemType Directory -Force -Path $dst | Out-Null
$scriptDst = Join-Path $dst 'rust-fps-boost.ps1'
$src = Join-Path $PSScriptRoot 'rust-fps-boost.ps1'

$body = Get-Content -LiteralPath $src -Raw -Encoding UTF8
# фиксируем маску в копии
$body = $body -replace '(?m)^param\([\s\S]*?\)\s*', ''
$header = @"
param([long]`$AffinityMask = $AffinityMask, [string]`$Priority = 'High')
"@
Set-Content -LiteralPath $scriptDst -Value ($header + "`r`n" + $body) -Encoding UTF8

$startup = [Environment]::GetFolderPath('Startup')
$vbsPath = Join-Path $startup 'Rust FPS Boost.vbs'
$vbs = "Set sh = CreateObject(""WScript.Shell"")`r`nsh.Run ""powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """"$scriptDst"""""", 0, False`r`n"
Set-Content -LiteralPath $vbsPath -Value $vbs -Encoding ASCII

# запускаем прямо сейчас, если ещё не крутится
$already = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | Where-Object { $_.CommandLine -match 'rust-fps-boost\.ps1' }
if (-not $already) {
    Start-Process -WindowStyle Hidden -FilePath "powershell.exe" -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',"`"$scriptDst`"")
}

Write-Host "Установлено: $scriptDst"
Write-Host "Автозагрузка: $vbsPath"
