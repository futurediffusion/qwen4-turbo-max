# Changelog — Qwen4 Turbo Max

## v1.0.0 — Low VRAM Edition (initial public release)

- Single inference profile: TURBO MAX 32K (`config/turbo-max-32k.json`)
- Windows-first installer: `INSTALL.bat` (GPU/RAM/disk/driver detection, runtime download, SHA-256 when a reference exists, model location selection)
- Launchers: `START.bat`, `STOP.bat`, `STATUS.bat`, `BENCHMARK.bat`
- Local OpenAI-compatible API on `http://127.0.0.1:8081/v1` (localhost only)
- Verified on RTX 4060 8 GB / i5-11400F / 16 GB RAM / Windows 11 / CUDA 12.4 / llama.cpp b12973
- Model: Qwen4-35B-A3B-UD-IQ2_S (two-part IQ2_S GGUF, ~25.5 GB)
- Reproducible benchmarks and reference results in `benchmarks/`
- No models, CUDA libraries, or llama.cpp binaries bundled or committed

## Planned (not in v1.0.0)
- Community benchmark aggregation from issue submissions
