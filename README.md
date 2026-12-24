# Rust FPS Boost (Windows)

Поднял FPS в Rust с ~80 до 200+ на ноуте (Lenovo 83JH: i5-13450HX + RTX 5050 Laptop 8 GB + 32 GB RAM, 1080p).

Что делает:
- `apply-client-cfg.ps1` — правит `Rust/cfg/client.cfg` (с бэкапом `client.cfg.bak_fps`): вырубает/ужимает тяжёлые эффекты (облака, параллакс, контактные тени, отражения на воде, AO, лишние блики, тени от фонарей), дальность прорисовки 1600 → 1000, анизотропка 16 → 4.
- `rust-fps-boost.ps1` — фоновый watcher: как только запускается `RustClient.exe`, ставит процессу приоритет `High` и сажает его на P-ядра (`0x0FFF` = 12 потоков, без тормозных E-ядер). Rust в основном упирается в одно ядро, поэтому «дать больше ядер» не выйдет, а вот убрать E-ядра и поднять приоритет — рабочий вариант.
- `install.ps1` — кладёт watcher в `%LOCALAPPDATA%\rust-fps-boost` и добавляет `.vbs` в автозагрузку Windows (стартует скрыто).

## Установка

```powershell
# 1. Покрутить настройки Rust (игра должна быть закрыта!)
powershell -NoProfile -ExecutionPolicy Bypass -File .\apply-client-cfg.ps1

# 2. Поставить watcher в автозагрузку
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Если Rust стоит не в стандартной папке Steam:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\apply-client-cfg.ps1 -RustCfg 'D:\SteamLibrary\steamapps\common\Rust\cfg\client.cfg'
```

Для другого CPU (не i5-13450HX) поправь маску:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -AffinityMask 0xFFFF   # все потоки
```

## Удаление

```powershell
Remove-Item "$env:LOCALAPPDATA\rust-fps-boost" -Recurse -Force
Remove-Item "$([Environment]::GetFolderPath('Startup'))\Rust FPS Boost.vbs" -Force
Get-Process powershell | Where-Object { $_.CommandLine -match 'rust-fps-boost' } | Stop-Process
# вернуть настройки Rust:
Copy-Item 'D:\SteamLibrary\steamapps\common\Rust\cfg\client.cfg.bak_fps' 'D:\SteamLibrary\steamapps\common\Rust\cfg\client.cfg'
```

## Примечания

- Rust пишет `client.cfg` при выходе из игры — правь конфиг, пока игра закрыта. Если запустить игру после патча, она подхватит изменения.
- У RTX 5050 Laptop (и других GPU) смотри ещё render scale в игре: 0.78 → 0.65 даёт ещё прирост, но картинка мыльнее.
