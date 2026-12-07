# Qwen4 Turbo Max - Stop (PowerShell)
# Stops ONLY servers belonging to this distribution. ASCII only. Called by STOP.bat.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { chcp 65001 > $null } catch {}

$script:ThisDir   = Split-Path -Parent $PSCommandPath
$script:Root      = $script:ThisDir
$script:ServerState = Join-Path $script:Root 'server.state.json'
$script:Port      = 8081

function Test-PortOpen([int]$Port = $script:Port) {
    $c = New-Object Net.Sockets.TcpClient
    try { $c.Connect('127.0.0.1', $Port); return $true }
    catch { return $false }
    finally { $c.Dispose() }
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

Write-Host ''
Write-Host '===================================================='
Write-Host '  FUTURE DIFFUSION - QWEN4 TURBO MAX - STOP'
Write-Host '===================================================='
Write-Host ''

$p = Get-OwnedServer
if (-not $p) {
    Write-Info 'No hay servidor propio de esta distribucion en ejecucion.'
    # Still report port state
    if (Test-PortOpen) { Write-Warn "El puerto $($script:Port) esta ocupado por otro proceso (no se toca)." }
    else { Write-Ok 'Puerto libre.' }
    exit 0
}

Write-Info "Deteniendo servidor propio PID $($p.pid) ..."
try {
    Stop-Process -Id $p.pid -Force -ErrorAction Stop
    $proc = Get-Process -Id $p.pid -ErrorAction SilentlyContinue
    if ($proc) { $proc.WaitForExit(20000) | Out-Null }
} catch {
    Write-Warn "No se pudo detener el proceso $($p.pid): $($_.Exception.Message)"
}
Start-Sleep -Seconds 2

if (Test-PortOpen) {
    $still = Get-OwnedServer
    if ($still) { Write-Warn 'El servidor PID sigue presente.'; exit 1 }
    Write-Warn "El puerto $($script:Port) sigue ocupado por otro proceso (no se toca)."
    exit 0
} else {
    Write-Ok 'Servidor detenido y puerto libre.'
}

# Clear state file only if it referred to this server
if (Test-Path -LiteralPath $script:ServerState) {
    try { Remove-Item -LiteralPath $script:ServerState -Force -ErrorAction SilentlyContinue } catch {}
}
exit 0
