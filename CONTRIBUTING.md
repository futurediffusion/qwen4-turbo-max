# Contributing — Qwen4 Turbo Max

Thank you for contributing. We are a small, focused distribution: one verified profile (TURBO MAX 32K), Windows-first, reproducible.

## How to contribute
- **Benchmark submissions:** Run `BENCHMARK.bat` on your hardware and open a [benchmark submission issue](.github/ISSUE_TEMPLATE/benchmark_submission.md) with GPU, VRAM, CPU, RAM, model, quantization, context, prefill/decode t/s and whether it worked.
- **Bug reports:** Use the [bug report template](.github/ISSUE_TEMPLATE/bug_report.md).
- **Hardware compatibility reports:** Use the [hardware compatibility template](.github/ISSUE_TEMPLATE/hardware_compatibility.md).
- **Feature requests:** Use the [feature request template](.github/ISSUE_TEMPLATE/feature_request.md).

## What we do NOT accept
- Experimental profiles, alternate runtimes, or bundled GGUF models / CUDA binaries.
- Changes to `config/turbo-max-32k.json` that deviate from the measured winning configuration without new verified evidence.
- Personal configurations, private skills, or session histories (Pi, OpenCode, Aider, etc.).
- Spam, fake stars, or popularity manipulation.

## Pull requests
Keep changes small and well-documented. All new files must pass the privacy audit (no credentials, tokens, local usernames, private paths, logs, or models).
