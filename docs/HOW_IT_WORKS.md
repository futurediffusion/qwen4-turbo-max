# How It Works — Qwen4 Turbo Max

Qwen4 Turbo Max combines established inference techniques — it does not invent them — and configures them for a low-VRAM consumer GPU (RTX 4060, 8 GB VRAM, 16 GB RAM, Windows 11, llama.cpp b12973 CUDA 12.4).

## Mixture of Experts (MoE)
Qwen4-35B-A3B is an MoE model. Its total parameter count is large, but for any given token only a small subset of expert sub-networks is active. This means the full set of weights does not need to reside in GPU memory at once.

## Hybrid expert placement (CPU / GPU)
Turbo Max keeps 12 expert layers resident on the GPU and places the remaining expert layers (12–39) in system RAM. The MoE cache CPU share is 0, so expert data is managed to fit the 8 GB card. GPU offload is set high (`-ngl 99`) so as many layers as possible run on the GPU.

## MoE caching
A 1024 MiB MoE cache stores expert activations so they are not recomputed across tokens, reducing repeated computation and memory pressure.

## Quantized KV cache
The key/value cache uses Q8_0 quantization for both K and V, reducing memory bandwidth and VRAM usage during generation.

## Memory mapping and lazy loading
Model weights are loaded with `--load-mode mmap` and `--lazy-mode on`. They are memory-mapped and brought in on demand instead of being copied fully into RAM at startup. The first request is therefore slower (cold start); later requests benefit from pages already resident.

## Single sequence, MTP off
Only one request runs at a time (`-np 1`). Speculative decoding (MTP) is disabled for stable, predictable behavior. There are no experimental modes in the public distribution.

## Threads and batching
- 12 CPU threads (`-t 12`, `-tb 12`)
- Prompt batch 1024, micro-batch 512 (`-b 1024`, `-ub 512`)

## Tensor overrides
Weights are explicitly pinned to CPU where the measured configuration requires it:
- `per_layer_token_embd=CPU`
- Expert FFN layers 12–39: `blk.(12|...|39).ffn_.*_exps=CPU`

All settings are fixed in `config/turbo-max-32k.json` and match the measured production launcher. Nothing in the public distribution is experimental.
