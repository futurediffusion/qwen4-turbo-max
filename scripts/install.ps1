# Qwen4 Turbo Max - Installer (PowerShell)
# ASCII only. Called by INSTALL.bat. No absolute paths to the development machine.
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
$script:Profile   = Join-Path $script:ConfigDir 'turbo-max-32k.json'
$script:Port      = 8081
$script:MinDiskGb = 40   # runtime + two model parts (~25.5 GB) + headroom
$script:MinRamGb  = 10   # safe floor for 32K context on this profile
$script:MinVramGb = 6    # comfortable floor for this profile on 8 GB card

$exitCode = 0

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
    $line = (& $smi.Source --query-gpu=name,memory.total,memory.free,driver_version --format=csv,noheader 2>$null)
    if (!$line) { return $null }
    $p = ($line -split ',') | ForEach-Object { $_.Trim() }
    return [ordered]@{ name = $p[0]; totalMiB = $p[1]; freeMiB = $p[2]; driver = $p[3] }
}
function Test-PortOpen([int]$Port = $script:Port) {
    $c = New-Object Net.Sockets.TcpClient
    try { $c.Connect('127.0.0.1', $Port); return $true }
    catch { return $false }
    finally { $c.Dispose() }
}
function Get-DriveFreeGb([string]$Path) {
    $root = Split-Path -Parent (Resolve-Path -LiteralPath $Path -ErrorAction SilentlyContinue)
    if (!$root) { $root = Split-Path $script:ThisDir }
    $drive = Split-Path -Root $root
    $d = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='$drive'" -ErrorAction SilentlyContinue
    if (!$d) { return 0 }
    return [math]::Round($d.FreeSpace / 1GB, 2)
}
function Get-FileSha256([string]$Path) {
    if (!(Test-Path -LiteralPath $Path)) { return $null }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $stream = [System.IO.File]::OpenRead($Path)
        $bytes = $sha.ComputeHash($stream)
        return ($bytes | ForEach-Object { $_.ToString("x2") }) -join ''
    } finally { $stream.Dispose(); $sha.Dispose() }
}

Write-Step '===================================================='
Write-Step '  FUTURE DIFFUSION'
Write-Step '  QWEN4 TURBO MAX - LOW VRAM EDITION'
Write-Step '  INSTALADOR / INSTALLER'
Write-Step '===================================================='
Write-Host ''

# 1. Detect Windows
$isWin = ([Environment]::OSVersion.Platform -eq 'Win32NT') -or ($PSVersionTable.OS -like '*Windows*')
if (-not $isWin) {
    Write-Err 'Este instalador esta disenado para Windows.'
    exit 1
}
Write-Ok 'Sistema operativo: Windows detectado.'

# 2. Detect NVIDIA GPU + VRAM + driver
$gpu = Get-GpuInfo
if (-not $gpu) {
    Write-Err 'No se detecto una GPU NVIDIA ni nvidia-smi. Instale los controladores NVIDIA y CUDA.'
    exit 1
}
$vramTotalGb = [math]::Round([int64]$gpu.totalMiB / 1024, 2)
$vramFreeGb  = [math]::Round([int64]$gpu.freeMiB / 1024, 2)
Write-Ok "GPU detectada: $($gpu.name)"
Write-Ok "VRAM total: ${vramTotalGb} GB (libre ${vramFreeGb} GB)"
Write-Ok "Controlador NVIDIA: $($gpu.driver)"
if ([int64]$gpu.totalMiB -lt 6144) {
    Write-Warn 'La VRAM total es inferior a 6 GB. Este perfil esta optimizado para tarjetas de 8 GB.'
}
if ([int64]$gpu.freeMiB -lt 4096) {
    Write-Warn 'Menos de 4 GB de VRAM libres. Cierre otras aplicaciones que usen la GPU.'
}

# 3. Detect RAM
$ramTotal = Get-TotalRamGB
$ramFree  = Get-FreeRamGB
Write-Ok "RAM total: ${ramTotal} GB (libre ${ramFree} GB)"
if ($ramTotal -lt $script:MinRamGb) {
    Write-Warn "Se recomiendan al menos ${script:MinRamGb} GB de RAM para el contexto 32K."
}

# 4. Disk space
$diskFree = Get-DriveFreeGb $script:Root
Write-Ok "Espacio libre en la unidad de instalacion: ${diskFree} GB"
if ($diskFree -lt $script:MinDiskGb) {
    Write-Err "Espacio insuficiente. Se necesitan unos ${script:MinDiskGb} GB libres (runtime + dos partes del modelo GGUF)."
    exit 1
}

# 5. Load profile
if (!(Test-Path -LiteralPath $script:Profile)) {
    Write-Err "No se encontro el perfil: $($script:Profile)"
    exit 1
}
$profile = Get-Content -LiteralPath $script:Profile -Raw -Encoding UTF8 | ConvertFrom-Json
Write-Ok "Perfil cargado: $($profile.displayName) (ctx $($profile.context), batch $($profile.batch)/$($profile.ubatch), KV $($profile.kvCache))"

# 6. Runtime directory (llama.cpp b12973 CUDA 12.4)
$runtimeExe = Join-Path $script:RuntimeDir 'llama-server.exe'
$runtimePresent = Test-Path -LiteralPath $runtimeExe
if ($runtimePresent) {
    Write-Ok "Runtime ya presente: $($script:RuntimeDir) (se omite la descarga)."
} else {
    Write-Info "Runtime no encontrado en $($script:RuntimeDir)."
    $runtimeUrl = if ($profile.runtime -and $profile.runtime.downloadUrl) { [string]$profile.runtime.downloadUrl } else { $null }
    if ($runtimeUrl) {
        Write-Info "Descargando runtime desde: $runtimeUrl"
        try {
            if (!(Test-Path -LiteralPath $script:RuntimeDir)) { New-Item -ItemType Directory -Force -Path $script:RuntimeDir | Out-Null }
            $zipPath = Join-Path $script:Root 'llama-runtime.zip'
            Invoke-WebRequest -Uri $runtimeUrl -OutFile $zipPath -TimeoutSec 120
            # SHA-256 verification when a reference hash is provided
            $refHash = if ($profile.runtime -and $profile.runtime.sha256) { [string]$profile.runtime.sha256 } else { $null }
            if ($refHash) {
                $actual = Get-FileSha256 $zipPath
                if ($actual -eq $refHash) { Write-Ok 'SHA-256 verificada.' }
                else {
                    Write-Err "SHA-256 no coincide. Esperado: $refHash Obtenido: $actual"
                    exit 1
                }
            } else {
                Write-Warn 'No hay referencia SHA-256 configurada; se omite la verificacion de integridad del paquete.'
            }
            Expand-Archive -LiteralPath $zipPath -DestinationPath $script:RuntimeDir -Force
            Remove-Item -LiteralPath $zipPath -Force -ErrorAction SilentlyContinue
            if (!(Test-Path -LiteralPath $runtimeExe)) {
                Write-Err 'El runtime se descargó pero no se encontro llama-server.exe en el paquete.'
                exit 1
            }
            Write-Ok 'Runtime instalado.'
        } catch {
            Write-Err "No se pudo descargar/instalar el runtime: $($_.Exception.Message)"
            Write-Info "Obtenga el runtime oficial (llama.cpp b12973 CUDA 12.4) desde: $($profile.runtime.source)"
            Write-Info "Coloque la carpeta del runtime en: $($script:RuntimeDir)"
            exit 1
        }
    } else {
        Write-Err 'No se encuentra el runtime y no hay URL de descarga configurada.'
        Write-Info "Descargue el runtime oficial (llama.cpp b12973 CUDA 12.4) desde: $($profile.runtime.source)"
        Write-Info "Coloque la carpeta en: $($script:RuntimeDir)"
        exit 1
    }
}

# 7. Model detection (both GGUF parts)
$modelFiles = $profile.model.files
$modelPart1 = Join-Path $script:ModelDir $modelFiles[0]
$modelPart2 = Join-Path $script:ModelDir $modelFiles[1]
$part1Exists = Test-Path -LiteralPath $modelPart1
$part2Exists = Test-Path -LiteralPath $modelPart2

Write-Host ''
Write-Step 'MODELO Qwen4-35B-A3B-UD-IQ2_S (dos partes GGUF)'
if ($part1Exists -and $part2Exists) {
    Write-Ok "Ambas partes del modelo detectadas en $($script:ModelDir)"
    $modelPath = $modelPart1
} elseif ($part1Exists) {
    Write-Warn "Falta la parte 2 ($($modelFiles[1])). El servidor no cargara el modelo completo."
    $modelPath = $modelPart1
} else {
    Write-Warn 'No se encontraron archivos GGUF del modelo en la carpeta modelos.'
    Write-Info "Descargue o copie ambas partes del modelo desde su fuente autorizada:"
    foreach ($f in $modelFiles) { Write-Host "  - $f" }
    Write-Host ''
    $ans = (Read-Host '¿Desea especificar otra ruta para el modelo (parte 00001)? [Enter para omitir]').Trim()
    if ($ans) {
        $candidate = Join-Path $ans $modelFiles[0]
        if (Test-Path -LiteralPath $candidate) {
            $modelDirCandidate = Split-Path -Parent $candidate
            $p2 = Join-Path $modelDirCandidate $modelFiles[1]
            if (Test-Path -LiteralPath $p2) {
                $script:ModelDir = $modelDirCandidate
                $modelPath = $candidate
                $part1Exists = $true
                $part2Exists = $true
                Write-Ok "Modelo configurado en: $($script:ModelDir)"
            } else {
                Write-Warn 'La parte 2 no se encontro junto a la parte 1.'
            }
        } else {
            Write-Err "No se encontro el archivo: $candidate"
        }
    }
}

# 8. Persist install state (relative paths only)
$state = [ordered]@{
    installed = (Get-Date).ToString('o')
    root = $script:Root
    config = $script:Profile
    runtimeDir = $script:RuntimeDir
    modelDir = $script:ModelDir
    modelPart1 = $modelFiles[0]
    modelPart2 = $modelFiles[1]
    modelPart1Exists = $part1Exists
    modelPart2Exists = $part2Exists
    port = $script:Port
    alias = $profile.alias
    gpuName = $gpu.name
    vramTotalMiB = $gpu.totalMiB
    vramFreeMiB = $gpu.freeMiB
    driver = $gpu.driver
    ramTotalGb = $ramTotal
    ramFreeGb = $ramFree
    profile = $profile.name
}
$utf8 = New-Object System.Text.UTF8Encoding($false)
$dir = Split-Path -Parent $script:StateFile
if (!(Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
[IO.File]::WriteAllText($script:StateFile, ($state | ConvertTo-Json -Depth 20), $utf8)

# 9. Logs dir
if (!(Test-Path -LiteralPath $script:LogDir)) { New-Item -ItemType Directory -Force -Path $script:LogDir | Out-Null }

Write-Host ''
if ($part1Exists -and $part2Exists -and $runtimePresent) {
    Write-Ok 'Instalacion completa. Ejecute START.bat para iniciar TURBO MAX 32K.'
} else {
    Write-Warn 'Instalacion incompleta. Falta el runtime o el modelo. Revise los mensajes anteriores.'
    $exitCode = 1
}
exit $exitCode
