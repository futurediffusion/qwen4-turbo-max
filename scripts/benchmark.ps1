# Qwen4 Turbo Max - Benchmark (PowerShell)
# Runs a simple, reproducible benchmark against the running TURBO MAX 32K server.
# ASCII only. Called by BENCHMARK.bat. Does not modify the productive configuration.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { chcp 65001 > $null } catch {}

$script:ThisDir   = Split-Path -Parent $PSCommandPath
$script:Root      = $script:ThisDir
$script:LogDir    = Join-Path $script:Root 'logs'
$script:BenchDir  = Join-Path $script:Root 'benchmarks'
$script:ServerState = Join-Path $script:Root 'server.state.json'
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
    $line = (& $smi.Source --query-gpu=name,memory.total,memory.used,memory.free --format=csv,noheader 2>$null)
    if (!$line) { return $null }
    $p = ($line -split ',') | ForEach-Object { $_.Trim() }
    return [ordered]@{ name = $p[0]; totalMiB = [int64]$p[1]; usedMiB = [int64]$p[2]; freeMiB = [int64]$p[3] }
}
function Get-ServerModels([int]$Port = $script:Port) {
    try { $r = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/v1/models" -TimeoutSec 4; return @($r.data) } catch { return @() }
}
function Get-LatestStderrLog {
    $files = @(Get-ChildItem -LiteralPath $script:LogDir -File -Filter '*.stderr.log' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    if ($files.Count -eq 0) { return $null }
    return $files[0].FullName
}
function Parse-TimingFromLog([string]$LogPath) {
    if (!(Test-Path -LiteralPath $LogPath)) { return $null }
    $content = Get-Content -LiteralPath $LogPath -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $content) { return $null }
    # Last "eval time" line contains prefill and decode timing for the most recent request
    $lines = ($content -split "`n") | Where-Object { $_ -match 'eval time\s*=' }
    if ($lines.Count -eq 0) { return $null }
    $last = $lines[-1].Trim()
    # Examples:
    # prompt eval time =  67856.62 ms /  5857 tokens ( 11.59 ms per token, 86.31 tokens per second)
    #        eval time =    9376.36 ms /   172 tokens ( 54.83 ms per token, 18.24 tokens per second)
    $prefill = $null; $decode = $null
    if ($last -match 'prompt eval time\s*=\s*([\d\.]+)\s*ms\s*/\s*(\d+)\s*tokens\s*\([\d\.]+\s*ms per token,\s*([\d\.]+)\s*tokens per second\)') {
        $prefill = [ordered]@{ ms = [double]$Matches[1]; tokens = [int]$Matches[2]; tps = [double]$Matches[3] }
    }
    # decode line: "        eval time = ... ms / N tokens ( ... t/s)"
    if ($last -match '^\s*eval time\s*=\s*([\d\.]+)\s*ms\s*/\s*(\d+)\s*tokens\s*\([\d\.]+\s*ms per token,\s*([\d\.]+)\s*tokens per second\)') {
        $decode = [ordered]@{ ms = [double]$Matches[1]; tokens = [int]$Matches[2]; tps = [double]$Matches[3] }
    }
    $graphsReused = $null
    if ($content -match 'graphs reused\s*=\s*(\d+)') { $graphsReused = [int]$Matches[1] }
    return [ordered]@{ lastLine = $last; prefill = $prefill; decode = $decode; graphsReused = $graphsReused }
}

Write-Host ''
Write-Host '===================================================='
Write-Host '  FUTURE DIFFUSION - QWEN4 TURBO MAX - BENCHMARK'
Write-Host '===================================================='
Write-Host ''

if (-not (Test-PortOpen)) {
    Write-Err 'El servidor no esta en ejecucion. Inicie con START.bat y espere a que /health responda.'
    exit 1
}
$models = Get-ServerModels
if ($models.Count -eq 0) {
    Write-Err 'La API no anuncia modelos. Verifique que el servidor este listo.'
    exit 1
}
$modelId = $models[0].id
Write-Ok "Servidor en linea. Modelo: $modelId"

# Public test prompt (no private/proprietary content)
$prompt = "La inteligencia artificial local permite ejecutar modelos en el propio hardware, sin depender de servicios en la nube. Explique en dos parrafos por qué esto resulta útil para desarrolladores y usuarios con GPU limitada."
$maxTokens = 256

# Memory before
$gpuBefore = Get-GpuInfo
$ramBefore = Get-FreeRamGB

# Determine cache condition marker (cold vs warm) based on prior benchmark runs
$marker = Join-Path $script:BenchDir '.bench-marker'
$cacheCondition = 'cold'
if (Test-Path -LiteralPath $marker) { $cacheCondition = 'warm' }

$t0 = Get-Date
$body = @{
    model = $modelId
    messages = @(@{ role = 'user'; content = $prompt })
    max_tokens = $maxTokens
    temperature = 0.2
    stream = $false
} | ConvertTo-Json -Depth 10
$req = [System.Net.WebRequest]::Create("http://127.0.0.1:$script:Port/v1/chat/completions")
$req.Method = 'POST'
$req.ContentType = 'application/json; charset=utf-8'
$req.Timeout = 300000
$bytes = [System.Text.Encoding]::UTF8.GetBytes($body)
$req.ContentLength = $bytes.Length
$stream = $req.GetRequestStream()
$stream.Write($bytes, 0, $bytes.Length)
$stream.Close()
try {
    $resp = $req.GetResponse()
    $reader = New-Object System.IO.StreamReader($resp.GetResponseStream(), [System.Text.Encoding]::UTF8)
    $json = $reader.ReadToEnd()
    $reader.Close(); $resp.Close()
} catch {
    Write-Err "Error al llamar a la API: $($_.Exception.Message)"
    exit 1
}
$t1 = Get-Date
$totalSecs = ($t1 - $t0).TotalSeconds

$data = $json | ConvertFrom-Json -Depth 10
$choice = $data.choices[0]
$usage = $data.usage
$pt = [int]$usage.prompt_tokens
$ct = [int]$usage.completion_tokens
$decodeTps = if ($totalSecs -gt 0) { [math]::Round($ct / $totalSecs, 2) } else { 0 }

# Parse timing from latest server log
$logPath = Get-LatestStderrLog
$timing = Parse-TimingFromLog $logPath
$prefillTps = if ($timing -and $timing.prefill) { [math]::Round($timing.prefill.tps, 2) } else { 'n/d' }
$decodeLogTps = if ($timing -and $timing.decode) { [math]::Round($timing.decode.tps, 2) } else { 'n/d' }
$graphsReused = if ($timing) { $timing.graphsReused } else { $null }
if ($graphsReused -gt 0) { $cacheCondition = 'warm' }

# Memory after
$gpuAfter = Get-GpuInfo
$ramAfter = Get-FreeRamGB

# Mark as warm for subsequent runs
if (!(Test-Path -LiteralPath $script:BenchDir)) { New-Item -ItemType Directory -Force -Path $script:BenchDir | Out-Null }
Set-Content -LiteralPath $marker -Value (Get-Date).ToString('o') -Encoding UTF8 -ErrorAction SilentlyContinue

$result = [ordered]@{
    timestamp = (Get-Date).ToString('o')
    profile = 'turbo-max-32k'
    runtime = 'llama.cpp b12973 CUDA 12.4'
    model = $modelId
    host = '127.0.0.1'
    port = $script:Port
    gpu = $gpuBefore.name
    vramTotalGb = [math]::Round($gpuBefore.totalMiB / 1024, 2)
    vramUsedBeforeGb = [math]::Round($gpuBefore.usedMiB / 1024, 2)
    vramUsedAfterGb = [math]::Round($gpuAfter.usedMiB / 1024, 2)
    ramTotalGb = (Get-TotalRamGB)
    ramFreeBeforeGb = $ramBefore
    ramFreeAfterGb = $ramAfter
    promptTokens = $pt
    completionTokens = $ct
    totalTokens = $pt + $ct
    totalSeconds = [math]::Round($totalSecs, 3)
    decodeTpsOverall = $decodeTps
    prefillTpsFromLog = $prefillTps
    decodeTpsFromLog = $decodeLogTps
    cacheCondition = $cacheCondition
    graphsReused = $graphsReused
    finishReason = $choice.finish_reason
    serverLog = $logPath
    note = 'Prefill/decode t/s leidos del log del servidor (llama.cpp print_timing). Overall decode t/s = completion_tokens / tiempo total.'
}

$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$outPath = Join-Path $script:BenchDir "benchmark-$ts.json"
$latestPath = Join-Path $script:BenchDir 'last-benchmark.json'
$utf8 = New-Object System.Text.UTF8Encoding($false)
[IO.File]::WriteAllText($outPath, ($result | ConvertTo-Json -Depth 20), $utf8)
[IO.File]::WriteAllText($latestPath, ($result | ConvertTo-Json -Depth 20), $utf8)

Write-Host ''
Write-Host '=== RESULTADO DEL BENCHMARK ==='
Write-Host "  Modelo           : $modelId"
Write-Host "  Prompt tokens    : $pt"
Write-Host "  Completion tokens: $ct"
Write-Host "  Tiempo total     : $([math]::Round($totalSecs,3)) s"
Write-Host "  Decode t/s (overall): $decodeTps"
Write-Host "  Prefill t/s (log)   : $prefillTps"
Write-Host "  Decode t/s (log)    : $decodeLogTps"
Write-Host "  Condicion de cache  : $cacheCondition"
Write-Host "  VRAM usada antes    : $([math]::Round($gpuBefore.usedMiB/1024,2)) GB"
Write-Host "  VRAM usada despues  : $([math]::Round($gpuAfter.usedMiB/1024,2)) GB"
Write-Host "  RAM libre antes     : $ramBefore GB"
Write-Host "  RAM libre despues   : $ramAfter GB"
Write-Host "  Resultado           : $($choice.finish_reason)"
Write-Host ''
Write-Ok "Resultados guardados en: $outPath"
Write-Ok "Ultimo resultado       : $latestPath"
exit $exitCode
