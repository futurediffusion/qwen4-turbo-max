name: Feature request
description: Suggest a feature for Qwen4 Turbo Max.
title: "[Feature] "
labels: ["enhancement"]
body:
  - type: textarea
    id: problem
    attributes:
      label: Problem
      description: Is your feature request related to a problem? Describe it.
      placeholder: "I'd like to be able to ..."
    validations:
      required: true
  - type: textarea
    id: solution
    attributes:
      label: Proposed solution
      placeholder: A clear description of what you want to happen.
    validations:
      required: false
  - type: textarea
    id: alternatives
    attributes:
      label: Alternatives considered
      placeholder: Describe any alternative solutions or configurations you've considered.
    validations:
      required: false
  - type: checkboxes
    id: scope
    attributes:
      label: Scope reminder
      description: This repository ships ONE verified profile (TURBO MAX 32K). We do not add experimental profiles, bundled models, CUDA binaries, or personal harness configurations (Pi, OpenCode, Aider, etc.).
      options:
        - label: "I understand this is a single-profile, low-VRAM distribution and my request fits that scope."
          required: true
  - type: checkboxes
    id: privacy
    attributes:
      label: Privacy confirmation
      options:
        - label: "I confirm this request contains no private paths, credentials, tokens, or personal data."
          required: true
