name: Hardware compatibility report
description: Share whether Qwen4 Turbo Max works on your hardware.
title: "[Hardware] "
labels: ["hardware", "compatibility"]
body:
  - type: input
    id: gpu
    attributes:
      label: GPU
      placeholder: NVIDIA GeForce RTX 4060 / RTX 3060 12 GB / etc.
    validations:
      required: true
  - type: input
    id: vram
    attributes:
      label: VRAM
      placeholder: 8 GB / 12 GB / etc.
    validations:
      required: true
  - type: input
    id: cpu
    attributes:
      label: CPU
      placeholder: Intel Core i5-11400F / etc.
    validations:
      required: true
  - type: input
    id: ram
    attributes:
      label: RAM
      placeholder: 16 GB / 32 GB / etc.
    validations:
      required: true
  - type: input
    id: os
    attributes:
      label: OS
      placeholder: Windows 10 / 11
    validations:
      required: true
  - type: input
    id: driver
    attributes:
      label: NVIDIA driver version
      placeholder: 610.88 / etc.
    validations:
      required: true
  - type: input
    id: cuda
    attributes:
      label: CUDA version
      placeholder: 12.4 / etc.
    validations:
      required: true
  - type: input
    id: runtime
    attributes:
      label: llama.cpp runtime
      placeholder: b12973 / etc.
    validations:
      required: true
  - type: input
    id: model
    attributes:
      label: Model
      placeholder: Qwen4-35B-A3B-UD-IQ2_S / etc.
    validations:
      required: true
  - type: input
    id: quantization
    attributes:
      label: Quantization
      placeholder: IQ2_S / etc.
    validations:
      required: true
  - type: input
    id: context
    attributes:
      label: Context tested
      placeholder: 32768 / 16384 / etc.
    validations:
      required: true
  - type: input
    id: result
    attributes:
      label: Result
      description: WORKS / PARTIAL / DOES NOT WORK
      placeholder: WORKS
    validations:
      required: true
  - type: textarea
    id: notes
    attributes:
      label: Notes
      description: Decode t/s, prefill t/s, VRAM peak, any issues, workarounds.
    validations:
      required: false
  - type: checkboxes
    id: privacy
    attributes:
      label: Privacy confirmation
      options:
        - label: "I confirm this report contains no private paths, credentials, tokens, or personal data."
          required: true
