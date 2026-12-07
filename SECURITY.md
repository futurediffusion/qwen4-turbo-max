# Security — Qwen4 Turbo Max

## Scope
This is a local inference distribution. The server listens on `127.0.0.1` only (localhost) by default and exposes an OpenAI-compatible API. No cloud API keys are required and none are stored.

## Reporting
If you find a security issue, please open a [bug report issue](.github/ISSUE_TEMPLATE/bug_report.md) or contact the maintainer. Do not publish credentials, tokens, or private model weights in public issues.

## Guidance for users
- Never paste API keys, GitHub tokens, or Hugging Face tokens into issue templates or logs.
- Server logs in `logs/` may contain prompts; review them before sharing.
- The installer only downloads the llama.cpp runtime from the configured official source. Verify the source and any SHA-256 reference.
- Model weights (GGUF) must be obtained from the authorized model source; this project does not host or redistribute them.
