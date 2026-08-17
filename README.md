# Codex OpenRouter Wrapper

Run Codex through OpenRouter with a small interactive profile manager.

The normal command is unchanged:

```bash
codex --yolo
```

Use the wrapper when you want an OpenRouter model:

```bash
openrouter launch codex --yolo
```

### Live CLI

The wrapper opens an interactive profile menu before starting Codex:

![OpenRouter Codex wrapper CLI](docs/assets/openrouter-cli.png)

After pressing Enter, it launches the real Codex TUI with the selected
OpenRouter model and provider:

![Codex TUI running through OpenRouter](docs/assets/codex-tui.png)

## Install on another machine

This command performs a preflight first:

- If `codex` is already in `PATH`, Codex installation is skipped.
- If Codex is missing, the official Codex installer is run.
- The wrapper is then installed to `~/.local/bin/openrouter`.

```bash
curl -fsSL https://raw.githubusercontent.com/hoangduybao10-arch/codex-openrouter/main/install.sh | bash
```

The wrapper currently uses macOS Keychain for the OpenRouter API key. Set
`OPENROUTER_API_KEY` instead if you prefer environment-based authentication.

## Commands

```bash
openrouter launch codex [Codex flags...]
openrouter /model add [MODEL] [PROVIDER]
openrouter /model config
openrouter /model list
openrouter /api
openrouter /api status
openrouter /api clear
```

At launch, press Enter to open Codex, or choose:

```text
1  Change Model
2  Add Model
3  Delete Model
4  Swap API Key
```

When adding a model, enter its OpenRouter model ID, for example:

```text
deepseek/deepseek-v4-flash-0731
```

At the provider prompt:

- Press Enter to let OpenRouter auto-route.
- Enter an exact provider endpoint slug to pin it, such as `gmicloud/fp8`.

The wrapper uses strict provider routing for pinned profiles. It sends the
provider as an allow-list and disables fallbacks, so a pinned request will not
silently move to another provider.

All other Codex flags are passed through unchanged. `--yolo` is an alias for
Codex's `--dangerously-bypass-approvals-and-sandbox` flag.

## Local development

Install the local checkout:

```bash
bash install.sh
```

The wrapper stores profiles in:

```text
~/.config/openrouter-codex/state.json
```

It writes the temporary Codex OpenRouter profile to:

```text
~/.codex/openrouter-managed.config.toml
```
