# Configuration — Qwen4 Turbo Max

## Single profile
The public distribution ships exactly one inference profile: **TURBO MAX 32K**, in `config/turbo-max-32k.json`. No experimental modes, no alternative profiles.

## Profile contents (verified against the production launcher)

| Setting | Value | Meaning |
|---|---|---|
| context | 32768 | Context window in tokens |
| maxOutput | 4096 | Max tokens to generate per request |
| batch | 1024 | Prompt processing batch size |
| ubatch | 512 | Physical micro-batch size |
| gpuExperts | 12 | Expert layers resident on GPU |
| expertCpuLayers | 12–39 | Remaining expert layers on CPU |
| kvCache | q8_0 | KV cache quantization (K and V) |
| flashAttn | true | Flash Attention enabled |
| threads | 12 | CPU threads |
| moeCacheMib | 1024 | MoE cache size (MiB) |
| moeCacheCpuShare | 0 | MoE cache CPU share |
| cacheRam | 2048 | RAM cache (MiB) |
| parallelSequences | 1 | One request at a time |
| loadMode | mmap | Memory-mapped model loading |
| lazyMode | on | Lazy tensor loading |
| fit | off | No GPU memory fit tuning |
| reasoning | off | Reasoning token handling off |
| ngl | 99 | Offload as many layers as possible to GPU |
| noWarmup | true | Warmup disabled (measured setting) |
| tensorOverrides | 2 patterns | `per_layer_token_embd=CPU` and expert FFN layers `=CPU` |
| host | 127.0.0.1 | Localhost only |
| port | 8081 | Local API port |
| alias | Qwen4-35B-A3B-turbo-max | Model alias announced by the API |

## llama.cpp command line (produced by the launcher)
```
llama-server.exe --model <part1> --host 127.0.0.1 --port 8081
  --alias Qwen4-35B-A3B-turbo-max --load-mode mmap --lazy-mode on
  -ngl 99 --fit off -c 32768 -n 4096 -ctk q8_0 -ctv q8_0 -fa on
  -b 1024 -ub 512 -np 1 -t 12 -tb 12 --jinja --reasoning off --no-warmup
  --moe-cache-mib 1024 --moe-cache-cpu-share 0 -cram 2048
  -ot per_layer_token_embd=CPU
  -ot blk.(12|...|39).ffn_.*_exps=CPU
```

## Do not modify
This is the measured winning configuration. Peak VRAM on the reference system was approximately 7.6 GB of 8 GB. Do not raise `moe-cache-mib` above 1024 without re-testing. Do not mix in settings from other (experimental) profiles.
