name: Benchmark submission
description: Submit a reproducible benchmark result from your hardware.
title: "[Benchmark] "
labels: ["benchmark", "results"]
body:
  - type: input
    id: gpu
    attributes:
      label: GPU
      placeholder: NVIDIA GeForce RTX 4060 8 GB
    validations:
      required: true
  - type: input
    id: vram
    attributes:
      label: VRAM
      placeholder: 8 GB
    validations:
      required: true
  - type: input
    id: cpu
    attributes:
      label: CPU
      placeholder: Intel Core i5-11400F (12 threads)
    validations:
      required: true
  - type: input
    id: ram
    attributes:
      label: RAM
      placeholder: 16 GB
    validations:
      required: true
  - type: input
    id: os
    attributes:
      label: OS
      placeholder: Windows 11
    validations:
      required: true
  - type: input
    id: driver
    attributes:
      label: NVIDIA driver
      placeholder: 610.88
    validations:
      required: true
  - type: input
    id: cuda
    attributes:
      label: CUDA version
      placeholder: 12.4
    validations:
      required: true
  - type: input
    id: runtime
    attributes:
      label: llama.cpp runtime
      placeholder: b12973 CUDA 12.4
    validations:
      required: true
  - type: input
    id: model
    attributes:
      label: Model
      placeholder: Qwen4-35B-A3B-UD-IQ2_S
    validations:
      required: true
  - type: input
    id: quantization
    attributes:
      label: Quantization
      placeholder: IQ2_S
    validations:
      required: true
  - type: input
    id: context
    attributes:
      label: Context (tokens)
      placeholder: 32768
    validations:
      required: true
  - type: input
    id: prefill
    attributes:
      label: Prefill t/s
      placeholder: e.g. 86 (cold) / 412 (warm)
    validations:
      required: true
  - type: input
    id: decode
    attributes:
      label: Decode t/s
      placeholder: e.g. 34
    validations:
      required: true
  - type: input
    id: totalSeconds
    attributes:
      label: Total time (seconds)
      placeholder: optional
    validations:
      required: false
  - type: input
    id: inputTokens
    attributes:
      label: Real input tokens
      placeholder: optional
    validations:
      required: false
  - type: input
    id: outputTokens
    attributes:
      label: Real output tokens
      placeholder: optional
    validations:
      required: false
  - type: dropdown
    id: cacheCondition
    attributes:
      label: Cache condition
      options:
        - cold
        - warm
      default: warm
    validations:
      required: true
  - type: dropdown
    id: worked
    attributes:
      label: Did it run successfully?
      options: ["yes", "no"]
    validations:
      required: true
  - type: textarea
    id: vramPeak
    attributes:
      label: VRAM peak (GB)
      placeholder: e.g. 7.6 of 8
    validations:
      required: false
  - type: textarea
    id: notes
    attributes:
      label: Notes
      description: Observations, warm-up behavior, paging, etc.
    validations:
      required: false
  - type: checkboxes
    id: privacy
    attributes:
      label: Privacy confirmation
      options:
        - label: "I confirm this submission contains no private paths, credentials, tokens, prompts, or personal data."
          required: true
