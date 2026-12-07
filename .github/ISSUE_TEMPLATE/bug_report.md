name: Bug report
description: Report a bug in Qwen4 Turbo Max installer, launchers, or server integration.
title: "[Bug] "
labels: ["bug"]
body:
  - type: markdown
    attributes:
      value: "## Before you open\n\nSearch existing issues first. This repository ships ONE profile (TURBO MAX 32K). No experimental profiles.\n\nDo **not** paste API keys, GitHub tokens, Hugging Face tokens, or private prompts.\n"
  - type: input
    id: version
    attributes:
      label: Version
      placeholder: v1.0.0
    validations:
      required: true
  - type: input
    id: os
    attributes:
      label: Windows version
      placeholder: Windows 11 24H2
    validations:
      required: true
  - type: input
    id: gpu
    attributes:
      label: GPU
      placeholder: NVIDIA GeForce RTX 4060 8 GB
    validations:
      required: true
  - type: input
    id: ram
    attributes:
      label: RAM
      placeholder: 16 GB
    validations:
      required: true
  - type: textarea
    id: what-happened
    attributes:
      label: What happened?
      description: Clear, concise description of the bug. Include steps to reproduce and the exact error message.
      placeholder: >
        1. Run INSTALL.bat ...
        2. Run START.bat ...
        3. Error: ...
    validations:
      required: true
  - type: textarea
    id: expected
    attributes:
      label: Expected behavior
      placeholder: What should happen?
    validations:
      required: true
  - type: textarea
    id: logs
    attributes:
      label: Relevant logs
      description: Paste `logs/*-turbo-max-32k.stderr.log` (remove any private data first). Do not include credentials.
      render: shell
  - type: checkboxes
    id: privacy
    attributes:
      label: Privacy confirmation
      options:
        - label: "I confirm this report contains no API keys, tokens, credentials, or private prompts."
          required: true
