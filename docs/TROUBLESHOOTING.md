# Troubleshooting — Qwen4 Turbo Max

## Server does not start
| Cause | Check / fix |
|---|---|
| `runtime/llama-server.exe` missing | Run `INSTALL.bat` to obtain the runtime, or place the llama.cpp b12973 CUDA 12.4 runtime in `runtime/`. |
| Model not found | Both GGUF parts must be present: `Qwen4-35B-A3B-UD-IQ2_S-00001-of-00002.gguf` and `...-00002-of-00002.gguf`. Point `INSTALL.bat` to the folder containing part `00001`. |
| `install-state.json` missing | Run `INSTALL.bat` first. |

## `nvidia-smi` not found / CUDA DLL missing
NVIDIA drivers or CUDA 12.4 are not installed/visible.
- Install the NVIDIA driver and CUDA 12.4 toolkit.
- Confirm `nvidia-smi` runs in a command prompt.
- Restart the terminal after installing drivers.

## Out of memory / extreme slowness
16 GB RAM is tight for a 32K context.
- Close browsers and memory-heavy applications.
- Avoid other GPU users while the server runs.
- If the system pages heavily to disk, generation slows dramatically; free RAM first.

## Port 8081 already in use
Only one instance of this model may run at a time.
- Run `STOP.bat`, or close the other server using port 8081.
- This distribution only stops processes it started; it never touches unrelated processes.

## Slow first generation
Expected on a cold start: model weights are memory-mapped from disk. Subsequent requests reuse the cache and are faster.

## Wrong model / quantization
This profile supports only the two-part IQ2_S GGUF:
- `Qwen4-35B-A3B-UD-IQ2_S-00001-of-00002.gguf`
- `Qwen4-35B-A3B-UD-IQ2_S-00002-of-00002.gguf`
Do not use single-part or differently quantized files.

## Logs
Server logs are written to `logs/`:
- `*-turbo-max-32k.stdout.log`
- `*-turbo-max-32k.stderr.log`

Check `stderr` for `llama.cpp print_timing` lines (prefill/decode t/s) and startup errors.

## Status
`STATUS.bat` shows server up/down, RAM, VRAM, model, PID and log paths. `STOP.bat` stops only servers started by this distribution.
