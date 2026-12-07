# ⚡ Qwen4 Turbo Max

### Big models. Small GPUs. Real performance.

Run a powerful Qwen4 MoE model locally on consumer-grade hardware — without requiring an expensive workstation or a massive GPU.

🚀 Optimized for low-VRAM NVIDIA GPUs.

🧠 32K context on our tested 8 GB VRAM / 16 GB RAM system.

💻 Windows-first installation.

🔒 Local inference without cloud API fees.

📊 Transparent, reproducible performance benchmarks.

Built by **Future Diffusion**.

[🇪🇸 Leer en español](README.es.md) · [🤗 Exact model download](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-IQ2_S)

[![Windows](https://img.shields.io/badge/OS-Windows-blue?style=flat-square)](https://www.microsoft.com/windows)
[![NVIDIA CUDA](https://img.shields.io/badge/Backend-NVIDIA%20CUDA%2012.4-76B900?style=flat-square&logo=nvidia)](https://developer.nvidia.com/cuda-toolkit)
[![Tested on 8GB VRAM](https://img.shields.io/badge/Tested%20on-8GB%20VRAM-FF6600?style=flat-square)](https://www.nvidia.com/en-us/geforce/graphics-cards/rtx-4060/)
[![32K context](https://img.shields.io/badge/Context-32K%20tokens-00BFFF?style=flat-square)](https://github.com/ggerganov/llama.cpp)
[![llama.cpp b12973](https://img.shields.io/badge/Runtime-llama.cpp%20b12973-444444?style=flat-square)](https://github.com/ggerganov/llama.cpp/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)

---

## ⚡ Overview

Large language models are powerful, but running them locally usually means buying a GPU with 24 GB of VRAM or renting expensive cloud instances. Most consumer machines — an RTX 4060 with 8 GB of VRAM and 16 GB of RAM — are left out.

**Qwen4 Turbo Max** changes that. It is a curated, Windows-first distribution that runs the Qwen4-35B-A3B-UD-IQ2_S mixture-of-experts model locally through an OpenAI-compatible API, using a single, verified inference profile called **TURBO MAX 32K**. No experimental modes. No menu of abandoned configurations. One configuration, backed by measured results.

## 🔥 Why Turbo Max?

Qwen4-35B-A3B is a Mixture of Experts (MoE) model: its weights are far larger than what fits in 8 GB of VRAM, yet only a subset of experts is active for any given token. Turbo Max exploits this by placing a subset of expert layers on the GPU and keeping the rest in system RAM, then caching expert activations in a dedicated MoE cache.

The result is a hybrid CPU/GPU expert placement that lets a 35B-class MoE model run on an 8 GB card. This is not a guarantee for every computer — it is the configuration we measured and verified on our reference hardware.

## 📊 Performance

All figures below come from our reference hardware (RTX 4060 8 GB, Intel i5-11400F, 16 GB RAM, Windows 11, llama.cpp b12973 CUDA 12.4) running the **TURBO MAX 32K** profile. Cold and warm results are shown separately; warm results reuse the KV/prompt cache (graph reuse).

| Situation | Metric | Value | Condition |
|---|---|---:|---|
| Reference hardware | Decode (sustained, warm) | up to ~34 t/s | llama.cpp b12973 log evidence |
| Reference hardware | Decode (historical, productive) | 34.35 t/s | measured, verified |
| Reference hardware | Decode (historical, warm short ctx) | up to 38 t/s | warm-cache, short context |
| Reference hardware | Decode (historical, long ctx) | 30.15 t/s | long context |
| Reference hardware | Prefill (cold) | ~86 t/s | first request, mmap from disk |
| Reference hardware | Prefill (warm, cache reused) | up to ~412 t/s | graph reuse / warm cache |
| Historical (24,157 in / 512 out) | Prefill | 682.44 t/s | warm cache, b12973 |
| Historical (24,157 in / 512 out) | Decode | 30.15 t/s | Turbo Max |
| Historical (24,157 in / 512 out) | Total time | 52.34 s | Turbo Max |

> "Up to 38 tokens/s observed on our reference hardware under warm-cache conditions."

This is **not** a claim that the model always generates at 38 tokens/s. First-token prefill on a cold start is slower because model weights are memory-mapped from disk. Subsequent requests benefit from cache reuse and are materially faster.

VRAM peak on the reference system was approximately **7.6 GB of 8 GB**, leaving headroom on an 8 GB card. RAM is the tighter constraint: 16 GB is recommended, and closing other applications avoids heavy paging.

## 🖥️ Tested Hardware

This is the configuration we developed and tested against. It is **not** a universal guarantee.

| Component | Specification |
|---|---|
| GPU | NVIDIA GeForce RTX 4060 |
| VRAM | 8 GB |
| CPU | Intel Core i5-11400F |
| Threads | 12 |
| RAM | 16 GB |
| OS | Windows 11 |
| Backend | CUDA 12.4 |
| Runtime | llama.cpp b12973 |
| Model | Qwen4-35B-A3B-UD-IQ2_S |
| Context | 32768 tokens |

Other NVIDIA 8 GB GPUs with similar specifications may benefit, but we do not claim certified compatibility with untested hardware.

## Model & Runtime

**Exact model:** Qwen4-35B-A3B · **Quantization:** Unsloth Dynamic UD-IQ2_S (GGUF) · **Total download:** ~25.5 GB (23.8 GiB).

🤗 **[Download the exact model on Hugging Face](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-IQ2_S)**

| Required file | Approx. size | Download |
|---|---:|---|
| `Qwen4-35B-A3B-UD-IQ2_S-00001-of-00002.gguf` | 14 GB | [Part 1](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ2_S/Qwen4-35B-A3B-UD-IQ2_S-00001-of-00002.gguf) |
| `Qwen4-35B-A3B-UD-IQ2_S-00002-of-00002.gguf` | 11.5 GB | [Part 2](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ2_S/Qwen4-35B-A3B-UD-IQ2_S-00002-of-00002.gguf) |

Download **both parts**, keep them together in the same directory with their original filenames, and select the model location during installation. The server loads the second part automatically. Use this exact quantization to reproduce Turbo Max benchmarks rather than substituting another GGUF variant.

Model weights are not bundled with this repository. The model and quantization belong to their respective authors. Reference runtime: llama.cpp b12973, CUDA 12.4.

## 🚀 Quick Start

1. Download the repository or a GitHub Release and extract it to any folder.
2. Run **`INSTALL.bat`**. It checks Windows, NVIDIA GPU, VRAM, RAM, disk space and driver, then downloads the llama.cpp runtime (or skips it if already present).
3. Download or copy the two-part model **Qwen4-35B-A3B-UD-IQ2_S** (see [Model & Runtime](#model--runtime)) and point the installer to part `00001`. Part `00002` is loaded automatically.
4. Run **`START.bat`**. The console shows resources, loads the model, waits for `/health`, and prints the local API address.
5. Call the API at `http://127.0.0.1:8081/v1` (OpenAI-compatible).

Stop the server anytime with **`STOP.bat`**. Check status with **`STATUS.bat`**. Run a sample benchmark with **`BENCHMARK.bat`**.

## ⚙️ How It Works

Qwen4 Turbo Max combines established techniques — it does not invent them — and configures them for a low-VRAM consumer GPU:

- **Mixture of Experts (MoE).** The model routes each token to a small subset of its expert sub-networks, so full model weights are not needed in VRAM at once.
- **Hybrid expert placement.** 12 expert layers are kept resident on the GPU; the remaining expert layers live in system RAM (`moe-cache-cpu-share 0`).
- **MoE caching.** A 1024 MiB MoE cache stores expert activations to avoid recomputation across tokens.
- **Quantized KV cache.** KV cache uses Q8_0 quantization to reduce memory bandwidth and VRAM pressure.
- **Memory mapping (`mmap`) + lazy loading.** Model weights are memory-mapped and loaded on demand instead of being copied fully into RAM at startup.
- **Single parallel sequence, MTP off.** One request at a time; speculative decoding disabled for predictable, stable behavior.

Full, non-experimental settings live in `config/turbo-max-32k.json` and match the measured production launcher exactly.

## 🔌 API Integration

The server exposes an OpenAI-compatible API at `http://127.0.0.1:8081/v1` (localhost only by default). Examples:

**Python**
```python
import requests
r = requests.post("http://127.0.0.1:8081/v1/chat/completions", json={
    "model": "Qwen4-35B-A3B-turbo-max",
    "messages": [{"role": "user", "content": "Hola, ¿cómo estás?"}],
    "max_tokens": 256,
    "temperature": 0.2
})
print(r.json()["choices"][0]["message"]["content"])
```

**PowerShell**
```powershell
Invoke-RestMethod -Uri "http://127.0.0.1:8081/v1/chat/completions" -Method Post `
  -ContentType "application/json" -Body ('{"model":"Qwen4-35B-A3B-turbo-max","messages":[{"role":"user","content":"Hola"}],"max_tokens":256}' | ConvertTo-Json)
```

**Pi Coding Agent** (recommended local coding harness): point Pi at `http://127.0.0.1:8081/v1` with model alias `Qwen4-35B-A3B-turbo-max`. Pi is presented as the recommended harness for local programming; this repository does not include personal Pi configurations, private skills, or session history.

**OpenCode** and other OpenAI-endpoint-compatible applications can connect the same way. We do not promise compatibility with tools we have not verified.

## 🧪 Benchmarks

`BENCHMARK.bat` runs a reproducible prompt against the local server and reports real input/output tokens, prefill, decode, total time, VRAM, RAM and cache condition. Results are written to `benchmarks/last-benchmark.json` and a timestamped copy in `benchmarks/`.

Reference results from our tested hardware are in `benchmarks/reference-results.json`. We encourage users to submit their own results via the [benchmark submission issue template](.github/ISSUE_TEMPLATE/benchmark_submission.md) so the community can compare configurations on affordable hardware.

No benchmarks were invented for visibility. Any figure we cannot back with server logs is omitted or clearly labeled as historical.

## 📋 Requirements and Limitations

**Requirements**
- Windows 10 / 11
- NVIDIA GPU with CUDA-capable drivers (tested: RTX 4060, 8 GB, driver 610.88)
- ~40 GB free disk (runtime + two model GGUF parts, ~25.5 GB total)
- 16 GB RAM recommended (8 GB floor; 32K context needs free RAM)
- llama.cpp b12973 CUDA 12.4 runtime (downloaded by the installer or placed manually)

**Known limitations**
- **Out of memory:** 16 GB RAM is tight for 32K context. Close browsers and heavy apps; otherwise the system pages to disk and generation slows dramatically.
- **CUDA DLL missing:** ensure NVIDIA drivers and CUDA 12.4 are installed; `nvidia-smi` must work.
- **Model not found:** both GGUF parts (`00001-of-00002`, `00002-of-00002`) must be present together.
- **Port already in use:** only one server instance of this model may run at a time; use `STOP.bat` first.
- **Slow first generation:** cold-start prefill memory-maps weights from disk; later requests are faster.
- **Excessive paging:** occurs when free RAM falls too low; reduce context or close applications.
- **Incorrect quantization:** only the IQ2_S two-part GGUF is supported by this profile.

This is tested hardware, not a universal guarantee. Results vary by system.

## ❓ Troubleshooting

| Problem | Likely cause | What to do |
|---|---|---|
| Server won't start | Missing runtime or model | Run `INSTALL.bat`; confirm both GGUF parts are present |
| `nvidia-smi` not found / CUDA DLL missing | NVIDIA driver or CUDA not installed | Install NVIDIA driver + CUDA 12.4; restart |
| Out of memory / extreme slowness | Insufficient free RAM | Close apps; use 16 KB context floor; avoid other GPU users |
| Port 8081 already in use | Another server instance | Run `STOP.bat` or close the other server |
| Slow first generation | Cold start, weights mmap from disk | Normal; subsequent requests are faster |
| Wrong model / quantization | Non-IQ2_S or single-part file | Use the two-part IQ2_S GGUF files |

## 🤝 Contributing

We welcome results from other hardware. Run `BENCHMARK.bat` on your system and open a [benchmark submission](.github/ISSUE_TEMPLATE/benchmark_submission.md) issue with your GPU, VRAM, CPU, RAM, model, quantization, context, prefill/decode t/s and whether it worked. Reproducible configurations for affordable hardware help the whole community.

Bug reports, hardware compatibility reports and feature requests are also welcome via the issue templates.

## ⭐ Support the Project

If Turbo Max helps you run larger models on the hardware you already own, consider giving this repository a star. It helps other low-VRAM users discover the project.

## 🙏 Credits

- **Qwen / Alibaba Cloud** — Qwen4-35B-A3B base model
- **ggerganov / llama.cpp contributors** — llama.cpp runtime (b12973, CUDA 12.4)
- **[Unsloth](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF)** — UD-IQ2_S GGUF quantization of Qwen4-35B-A3B
- **NVIDIA** — CUDA 12.4

This project is an optimized distribution, configuration set and installer tooling. We are not the creators of the base model nor of llama.cpp.

## 📜 License

The code and tooling in this repository are released under the [MIT License](LICENSE) (subject to maintainer approval before publication).

Third-party components (llama.cpp, CUDA, the Qwen model, the GGUF quantization) are subject to their own licenses and are **not** relicensed here. See `THIRD_PARTY_NOTICES.md`.
