# Benchmarks — Qwen4 Turbo Max

`BENCHMARK.bat` runs a public test prompt against the local TURBO MAX 32K server and reports:
- model, runtime, hardware
- real input / output tokens
- prefill, decode, total time
- VRAM, RAM
- cache condition (cold / warm)

Results are written to `benchmarks/last-benchmark.json` and a timestamped copy in `benchmarks/`.

## Methodology
- Run `START.bat`, wait for `/health`.
- Run `BENCHMARK.bat`.
- Prefill / decode t/s are read from the llama.cpp server log (`print_timing` lines). Overall decode t/s = completion tokens / total seconds.
- First run in a session is "cold" (weights memory-mapped from disk); subsequent runs are "warm" (cache / graph reuse).
- The benchmark does not modify the productive configuration.

## Reference results (verified hardware)

Hardware: NVIDIA GeForce RTX 4060 (8 GB VRAM), Intel Core i5-11400F (12 threads), 16 GB RAM, Windows 11, CUDA 12.4, llama.cpp b12973.

Model: Qwen4-35B-A3B-UD-IQ2_S (two-part IQ2_S GGUF, ~25.5 GB).

Profile: TURBO MAX 32K (`config/turbo-max-32k.json`).

| Situation | Metric | Value | Condition | Source |
|---|---|---:|---|---|
| Reference | Decode (sustained, warm) | up to ~34 t/s | warm cache | server log (`print_timing`) |
| Reference | Decode (productive, verified) | 34.35 t/s | measured | historical measurement |
| Reference | Decode (warm, short context) | up to 38 t/s | warm cache, short context | historical measurement |
| Reference | Decode (long context) | 30.15 t/s | long context | historical measurement |
| Reference | Prefill (cold) | ~86 t/s | first request, mmap from disk | server log |
| Reference | Prefill (warm, cache reused) | up to ~412 t/s | graph reuse / warm cache | server log |
| Historical (24,157 in / 512 out) | Prefill | 682.44 t/s | warm cache | historical measurement |
| Historical (24,157 in / 512 out) | Decode | 30.15 t/s | Turbo Max | historical measurement |
| Historical (24,157 in / 512 out) | Total time | 52.34 s | Turbo Max | historical measurement |
| Reference | VRAM peak | ~7.6 GB | of 8 GB | measured |
| Reference | Context verified | 32768 tokens | needle test PASS | verified |

> "Up to 38 tokens/s observed on our reference hardware under warm-cache conditions."

This is not a guarantee that the model always generates at 38 tokens/s. Cold-start prefill is slower; results vary by hardware. Only llama.cpp b12973 results are reported; no b13024 or experimental results are mixed in.

## Submit your results
Run `BENCHMARK.bat` on your system and open a [benchmark submission](https://github.com/future-diffusion/qwen4-turbo-max/issues/new?template=benchmark_submission.md) issue with your GPU, VRAM, CPU, RAM, model, quantization, context, prefill/decode t/s and whether it worked.
