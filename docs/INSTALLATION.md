# Installation — Qwen4 Turbo Max

## Supported OS
Windows 10 / 11 (64-bit). The installer and launchers are Windows batch + PowerShell.

## What the installer does
`INSTALL.bat` runs `scripts/install.ps1`, which:

1. Detects Windows.
2. Detects an NVIDIA GPU via `nvidia-smi` (reports name, VRAM total/free, driver version).
3. Reports total and free RAM.
4. Verifies free disk space (~40 GB recommended).
5. Loads `config/turbo-max-32k.json` (the single TURBO MAX 32K profile).
6. Checks for the llama.cpp runtime folder (`runtime/`). Skips download if already present; otherwise downloads from the configured official source and verifies SHA-256 when a reference hash is provided.
7. Detects the two-part Qwen4-35B-A3B-UD-IQ2_S GGUF model in `models/`. If missing, prompts you to select a folder containing part `00001` (part `00002` must sit beside it).
8. Writes `install-state.json` with relative paths only (no absolute paths from any development machine).

## What you must provide
- The llama.cpp b12973 CUDA 12.4 runtime (official/authorized source). The installer skips download if `runtime/llama-server.exe` already exists.
- The model: two GGUF files:
  - `Qwen4-35B-A3B-UD-IQ2_S-00001-of-00002.gguf`
  - `Qwen4-35B-A3B-UD-IQ2_S-00002-of-00002.gguf`
  (~25.5 GB combined, IQ2_S quantization). Obtain from the authorized model source and accept any required license. Point the installer to part `00001`.

## Steps
1. Extract the repository anywhere.
2. Run `INSTALL.bat`.
3. When prompted, select the folder containing the model part `00001` (or place both GGUF parts in `models/` beforehand).
4. Run `START.bat`.
5. Use the API at `http://127.0.0.1:8081/v1`.

## What the installer does NOT do
- No absolute paths from a development machine.
- No assumption of a `D:` drive.
- No global dependency installation.
- No administrator rights unless strictly needed.
- No operating-system setting changes.
- No GGUF models, CUDA libraries, or llama.cpp binaries are bundled or committed.

## First run expectations
The first generation is slower (cold start: weights memory-mapped from disk). Later requests reuse the cache and are faster.
