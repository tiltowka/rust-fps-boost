# Rust FPS boost: высокий приоритет + только P-ядра (без E-ядер)
# По умолчанию affinity 0x0FFF = 12 потоков (6 P-ядер с HT, CPU 0..11) — для i5-13450HX.
# Для другого CPU поменяй -AffinityMask (например 0xFFFF = все потоки).
param(
    [long]$AffinityMask = 0x0FFF,
    [string]$Priority = 'High'
)
$ErrorActionPreference = 'SilentlyContinue'
$seen = @{}
$log = Join-Path $PSScriptRoot 'rust-fps-boost.log'
while ($true) {
    $procs = Get-Process -Name 'RustClient' -ErrorAction SilentlyContinue
    foreach ($p in $procs) {
        if (-not $seen.ContainsKey($p.Id)) {
            try {
                $p.PriorityClass = $Priority
                $p.ProcessorAffinity = [IntPtr]$AffinityMask
                $seen[$p.Id] = $true
                $line = "{0} RustClient pid={1} priority={2} affinity=0x{3:X}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $p.Id, $Priority, $AffinityMask
                Add-Content -Path $log -Value $line -Encoding UTF8
            } catch {
                $seen[$p.Id] = $true
            }
        }
    }
    if ($seen.Count -gt 20) {
        $alive = @($procs | ForEach-Object { $_.Id })
        $seen = @{}
        foreach ($id in $alive) { $seen[$id] = $true }
    }
    Start-Sleep -Seconds 3
}
