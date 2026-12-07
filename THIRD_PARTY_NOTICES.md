# Third-Party Notices — Qwen4 Turbo Max

This project is an optimized distribution, configuration set, and installer tooling. It is NOT the creator of the base model nor of llama.cpp. Third-party components remain subject to their own licenses and are NOT relicensed by this project.

## 1. llama.cpp (runtime)
- Project: https://github.com/ggerganov/llama.cpp
- License: MIT
- Used build: llama.cpp b12973, CUDA 12.4 (Windows x64)
- Files: `llama-server.exe`, `llama.dll`, `ggml*.dll`, etc.
- Note: The runtime is NOT bundled or committed. The installer downloads it from the official/authorized source (or skips download if already present).

## 2. GGML
- Included within llama.cpp.
- License: MIT

## 3. LLVM OpenMP
- File present in runtime package: `LICENSE-LLVM-OpenMP`
- License: Apache License v2.0 with LLVM Exceptions
- Used for OpenMP runtime (`libomp.dll`).

## 4. NVIDIA CUDA (cuBLAS, cuDART, etc.)
- DLLs present in runtime package: `cublas64_12.dll`, `cublasLt64_12.dll`, `cudart64_12.dll`
- License: NVIDIA CUDA Toolkit End User License Agreement (proprietary)
- Note: These CUDA libraries are NOT bundled or redistributed by this project. The installer obtains the runtime (which may include them) from the official/authorized source. Redistribution of CUDA binaries is restricted by NVIDIA's license.

## 5. Qwen4-35B-A3B-UD-IQ2_S (model)
- Base model: Qwen4-35B-A3B by Alibaba Cloud / Qwen team
- Quantization: IQ2_S (two-part split GGUF: `...-00001-of-00002.gguf`, `...-00002-of-00002.gguf`, ~25.5 GB total)
- License: subject to the Qwen / Tongyi Qianwen model license; may require accepting a license or authenticating on Hugging Face before download.
- Note: This project does NOT host, bundle, or redistribute GGUF model files. The user must obtain the model from the authorized source and comply with its license. Quantization author: to be confirmed.

## 6. Original code and tooling (this repository)
- Installer scripts (`*.bat`, `scripts/*.ps1`), configuration (`config/turbo-max-32k.json`), documentation, benchmarks.
- Proposed license: MIT (pending maintainer approval before publication).
- Copyright (c) 2026 Future Diffusion.

## Disclaimer
This repository does not assert that all components are under MIT. Each component above keeps its original license. If you redistribute, comply with every component's license.
