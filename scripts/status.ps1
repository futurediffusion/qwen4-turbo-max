# Qwen4 Turbo Max - Status (PowerShell)
# Shows current server status, RAM, VRAM and available metrics. ASCII only. Called by STATUS.bat.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { chcp 65001 > $null } catch {}

$script:ThisDir   = Split-Path -Parent $PSCommandPath
$script:Root      = $script:ThisDir
$script:LogDir    = Join-Path $script:Root 'logs'
$script:ServerState = Join-Path $script:Root 'server.state.json'
$script:Port      = 8081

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
function Get-ServerModels([int]$Port = $script:Port) {
    try {
        $r = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/v1/models" -TimeoutSec 4
        return @($r.data)
    } catch { return @() }
}
function Get-Health([int]$Port = $script:Port) {
    try {
        return Invoke-RestMethod -Uri "http://127.0.0.1:$Port/health" -TimeoutSec 4
    } catch { return $null }
}

Write-Host ''
Write-Host '===================================================='
Write-Host '  FUTURE DIFFUSION - QWEN4 TURBO MAX - STATUS'
Write-Host '===================================================='
Write-Host ''

$gpu = Get-GpuInfo
$ramTotal = Get-TotalRamGB
$ramFree  = Get-FreeRamGB
if ($gpu) {
    Write-Host "  GPU          : $($gpu.name)"
    Write-Host "  VRAM         : $([math]::Round([int64]$gpu.totalMiB/1024,2)) GB total | usada $([math]::Round([int64]$gpu.usedMiB/1024,2)) GB | libre $([math]::Round([int64]$gpu.freeMiB/1024,2)) GB | uso $($gpu.util)%"
} else {
    Write-Host '  GPU          : no detectada (nvidia-smi no disponible)'
}
Write-Host "  RAM          : ${ramTotal} GB total | libre ${ramFree} GB"
Write-Host ""

$portOpen = Test-PortOpen
if (-not $portOpen) {
    Write-Host '  Servidor     : DETENIDO (puerto libre)'
    if (Test-Path -LiteralPath $script:ServerState) {
        Write-Warn 'Existe un archivo de estado previo, pero el servidor no responde.'
    }
    Write-Host ''
    Write-Host '  Inicie el servidor con: START.bat'
    exit 0
}

Write-Host '  Servidor     : EN LINEA (puerto abierto)'
$owned = $null
if (Test-Path -LiteralPath $script:ServerState) {
    $s = Get-Content -LiteralPath $script:ServerState -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($s) {
        $proc = Get-Process -Id $s.pid -ErrorAction SilentlyContinue
        if ($proc -and $proc.Path -eq $s.exe) {
            $owned = $s
            Write-Host "  PID          : $($s.pid)"
            Write-Host "  Perfil       : $($s.profile)"
            Write-Host "  Modelo       : $($s.alias)"
            Write-Host "  Contexto     : $($s.context) tokens"
            Write-Host "  Iniciado     : $($s.started)"
            Write-Host "  Log stderr   : $($s.stderr)"
            Write-Host "  Log stdout   : $($s.stdout)"
        }
    }
}
if (-not $owned) {
    Write-Host '  PID          : gestionado por otro proceso (no es de esta distribucion)'
}

$health = Get-Health
if ($health) {
    Write-Host "  /health      : $($health.status)"
} else {
    Write-Warn '  /health      : no responde'
}

$models = Get-ServerModels
if ($models.Count -gt 0) {
    Write-Host "  Modelos API  : $(($models | ForEach-Object { $_.id }) -join ', ')"
} else {
    Write-Host '  Modelos API  : (ninguno anunciado)'
}

Write-Host ''
Write-Host '  Detener      : STOP.bat   |   Reiniciar: START.bat'
