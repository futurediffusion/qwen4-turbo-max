# Qwen4 Turbo Max - Start (PowerShell)
# Starts ONLY the TURBO MAX 32K profile. ASCII only. Called by START.bat.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

try { chcp 65001 > $null } catch {}
try { [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false) } catch {}
try { $global:OutputEncoding = [System.Text.UTF8Encoding]::new($false) } catch {}

function Write-Info($m)  { Write-Host "[INFO] $m" -ForegroundColor Cyan }
function Write-Ok($m)    { Write-Host "[ OK ] $m" -ForegroundColor Green }
function Write-Warn($m)  { Write-Host "[WARN] $m" -ForegroundColor Yellow }
function Write-Err($m)   { Write-Host "[FAIL] $m" -ForegroundColor Red }
function Write-Step($m)  { Write-Host ("" + $m) -ForegroundColor DarkCyan }

$script:ThisDir   = Split-Path -Parent $PSCommandPath
$script:Root      = $script:ThisDir
$script:ConfigDir = Join-Path $script:Root 'config'
$script:RuntimeDir= Join-Path $script:Root 'runtime'
$script:ModelDir  = Join-Path $script:Root 'models'
$script:LogDir    = Join-Path $script:Root 'logs'
$script:StateFile = Join-Path $script:Root 'install-state.json'
$script:ServerState = Join-Path $script:Root 'server.state.json'
$script:Profile   = Join-Path $script:ConfigDir 'turbo-max-32k.json'
$script:Port      = 8081
$exitCode = 0

function Test-PortOpen([int]$Port = $script:Port) {
    $c = New-Object Net.Sockets.TcpClient
    try { $c.Connect('127.0.0.1', $Port); return $true }
    catch { return $false }
    finally { $c.Dispose() }
}
function Get-FreeRamGB {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    if (!$os) { return 0 }
    return [math]::Round($os.FreePhysicalMemory / 1MB, 2)
}
function Get-TotalRamGB {
    $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
    if (!$os) { return 0 }
    return [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
}
function Get-GpuInfo {
    $smi = Get-Command nvidia-smi -ErrorAction SilentlyContinue
    if (!$smi) { return $null }
    $line = (& $smi.Source --query-gpu=name,memory.total,memory.used,memory.free,utilization.gpu --format=csv,noheader 2>$null)
    if (!$line) { return $null }
    $p = ($line -split ',') | ForEach-Object { $_.Trim() }
    return [ordered]@{ name = $p[0]; total = $p[1]; used = $p[2]; free = $p[3]; util = $p[4] }
}
function Get-OwnedServer {
    if (!(Test-Path -LiteralPath $script:ServerState)) { return $null }
    $s = Get-Content -LiteralPath $script:ServerState -Raw -Encoding UTF8 | ConvertFrom-Json
    if (!$s) { return $null }
    $p = Get-Process -Id $s.pid -ErrorAction SilentlyContinue
    if (!$p) { return $null }
    if ($p.Path -ne $s.exe) { return $null }
    return [ordered]@{ pid = [int]$p.Id; path = $s.exe; port = [int]$s.port }
}
function Get-ServerModels([int]$Port = $script:Port) {
    try {
        $r = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/v1/models" -TimeoutSec 4
        return @($r.data)
    } catch { return @() }
}

# ---- Banner ----
Write-Host ''
Write-Step '===================================================='
Write-Step '  FUTURE DIFFUSION'
Write-Step '  QWEN4 TURBO MAX - LOW VRAM EDITION'
Write-Step '===================================================='
Write-Host ''

# Load profile
if (!(Test-Path -LiteralPath $script:Profile)) {
    Write-Err "No se encontro el perfil: $($script:Profile)"
    exit 1
}
$profile = Get-Content -LiteralPath $script:Profile -Raw -Encoding UTF8 | ConvertFrom-Json
if ($profile.port) { $script:Port = [int]$profile.port }

# Resources
$gpu = Get-GpuInfo
$ramTotal = Get-TotalRamGB
$ramFree  = Get-FreeRamGB
Write-Host "  GPU          : $($gpu.name)"
Write-Host "  VRAM         : $([math]::Round([int64]$gpu.totalMiB/1024,2)) GB"
Write-Host "  RAM          : ${ramTotal} GB (libre ${ramFree} GB)"
Write-Host "  Context      : $($profile.context) tokens"
Write-Host "  MoE Cache    : $($profile.moeCacheMib) MiB"
Write-Host "  Runtime      : llama.cpp $($profile.runtime.id) ($($profile.runtime.backend))"
Write-Host "  Modelo       : $($profile.model.name) ($($profile.model.quantization))"
Write-Host "  Puerto       : $($script:Port) (localhost solo)"
Write-Host ''

# Runtime check
$exe = Join-Path $script:RuntimeDir 'llama-server.exe'
if (!(Test-Path -LiteralPath $exe)) {
    Write-Err "No se encontro $exe. Ejecute primero INSTALL.bat."
    exit 1
}
Write-Ok "Runtime: $exe"

# Install state / model
$modelPath = $null
if (Test-Path -LiteralPath $script:StateFile) {
    $st = Get-Content -LiteralPath $script:StateFile -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($st) {
        $script:ModelDir = $st.modelDir
        $modelPath = Join-Path $script:ModelDir $profile.model.files[0]
        $p2 = Join-Path $script:ModelDir $profile.model.files[1]
        if (!(Test-Path -LiteralPath $modelPath)) { Write-Err "Falta el modelo: $modelPath"; exit 1 }
        if (!(Test-Path -LiteralPath $p2)) { Write-Warn "Falta la parte 2 del modelo: $p2" }
        Write-Ok "Modelo: $modelPath"
    }
} else {
    Write-Err 'No se encontro install-state.json. Ejecute primero INSTALL.bat.'
    exit 1
}

# Port / single instance
if (Test-PortOpen) {
    $owned = Get-OwnedServer
    if ($owned) {
        Write-Info 'Ya existe un servidor propio de esta distribucion en ejecucion. No se inicia otro.'
        Write-Ok "API: http://127.0.0.1:$($owned.port)/v1  (PID $($owned.pid))"
        exit 0
    }
    Write-Err "El puerto $($script:Port) esta ocupado por un servidor no gestionado. Cierre el otro servidor primero."
    exit 1
}
# Avoid two instances of the same model anywhere on the machine
$same = @()
foreach ($p in @(Get-CimInstance Win32_Process -Filter "Name = 'llama-server.exe'" -ErrorAction SilentlyContinue)) {
    if ($p.CommandLine -and $p.CommandLine -match 'Qwen4-35B-A3B') {
        $same += [ordered]@{ pid = [int]$p.ProcessId; cmd = [string]$p.CommandLine }
    }
}
if ($same.Count -gt 0) {
    foreach ($s in $same) { Write-Err "Servidor del mismo modelo ya activo: PID $($s.pid)" }
    Write-Err 'No se permite ejecutar varios servidores del mismo modelo a la vez.'
    exit 1
}

# Build args (exact winning profile, no assumptions)
$fa = if ($profile.flashAttn) { 'on' } else { 'off' }
$a = @(
    '--model', $modelPath,
    '--host', $profile.host,
    '--port', [string]$script:Port,
    '--alias', $profile.alias,
    '--load-mode', $profile.loadMode,
    '--lazy-mode', $profile.lazyMode,
    '-ngl', [string]$profile.ngl,
    '--fit', $profile.fit,
    '-c', [string]$profile.context,
    '-n', [string]$profile.maxOutput,
    '-ctk', $profile.kvCache,
    '-ctv', $profile.kvCache,
    '-fa', $fa,
    '-b', [string]$profile.batch,
    '-ub', [string]$profile.ubatch,
    '-np', [string]$profile.parallelSequences,
    '-t', [string]$profile.threads,
    '-tb', [string]$profile.threads,
    '--jinja',
    '--reasoning', $profile.reasoning,
    '--no-warmup'
)
if ($profile.moeCacheMib -and [int]$profile.moeCacheMib -gt 0) {
    $a += @('--moe-cache-mib', [string][int]$profile.moeCacheMib)
    $share = if ($null -ne $profile.moeCacheCpuShare) { [string][double]$profile.moeCacheCpuShare } else { '0' }
    $a += @('--moe-cache-cpu-share', $share)
}
if ($null -ne $profile.cacheRam -and [int]$profile.cacheRam -ge 0) {
    $a += @('-cram', [string][int]$profile.cacheRam)
}
foreach ($ot in $profile.tensorOverrides) { $a += @('-ot', $ot) }

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$outLog = Join-Path $script:LogDir "$($stamp)-turbo-max-32k.stdout.log"
$errLog = Join-Path $script:LogDir "$($stamp)-turbo-max-32k.stderr.log"
if (!(Test-Path -LiteralPath $script:LogDir)) { New-Item -ItemType Directory -Force -Path $script:LogDir | Out-Null }

Write-Info 'Iniciando servidor TURBO MAX 32K...'
Write-Info "Log: $errLog"

$p = Start-Process -FilePath $exe -ArgumentList $a -WorkingDirectory (Split-Path -Parent $exe) `
    -RedirectStandardOutput $outLog -RedirectStandardError $errLog -PassThru -WindowStyle Hidden

$serverState = [ordered]@{
    started = (Get-Date).ToString('o'); pid = $p.Id; exe = $exe; model = $modelPath
    profile = $profile.name; context = [int]$profile.context; alias = $profile.alias; port = $script:Port
    stdout = $outLog; stderr = $errLog
}
[IO.File]::WriteAllText($script:ServerState, ($serverState | ConvertTo-Json -Depth 20), (New-Object System.Text.UTF8Encoding($false)))

Write-Info 'Esperando /health (maximo 180 s)...'
$deadline = (Get-Date).AddSeconds(180)
$healthy = $false
while ((Get-Date) -lt $deadline) {
    if ($p.HasExited) { Write-Err "El servidor termino con codigo $($p.ExitCode). Revisa $errLog"; $exitCode = 1; break }
    try {
        $h = Invoke-RestMethod -Uri "http://127.0.0.1:$script:Port/health" -TimeoutSec 3
        if ($h.status -eq 'ok') { $healthy = $true; break }
    } catch {}
    Start-Sleep -Seconds 3
}
if (-not $healthy) {
    Write-Err 'El servidor no responde en /health. Revisa el log de errores.'
    $exitCode = 1
    exit $exitCode
}

$models = Get-ServerModels
$found = @($models | Where-Object { $_.id -eq $profile.alias })
if ($found.Count -ne 1) {
    Write-Err "La API no anuncia $($profile.alias). Revisa $errLog"
    $exitCode = 1
    exit $exitCode
}

Write-Host ''
Write-Ok "Servidor listo: http://127.0.0.1:$script:Port/v1  modelo=$($profile.alias)  PID=$($p.Id)"
Write-Host "  API direccion : http://127.0.0.1:$script:Port/v1"
Write-Host "  Modelo        : $($profile.alias)"
Write-Host "  Contexto      : $($profile.context) tokens"
Write-Host "  Log de errores: $errLog"
Write-Host ''
Write-Ok 'TURBO MAX 32K operativo. Use Ctrl+C o ejecute STOP.bat para detenerlo.'
exit $exitCode
