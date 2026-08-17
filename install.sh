#!/usr/bin/env bash

set -euo pipefail

readonly CODEX_INSTALL_URL="https://chatgpt.com/codex/install.sh"
readonly DEFAULT_RAW_BASE="https://raw.githubusercontent.com/hoangduybao10-arch/codex-openrouter/main"

raw_base="${OPENROUTER_CODEX_RAW_BASE:-$DEFAULT_RAW_BASE}"
bin_dir="${OPENROUTER_CODEX_BIN_DIR:-$HOME/.local/bin}"
wrapper_path="$bin_dir/openrouter"
temp_wrapper=""

cleanup() {
    if [[ -n "$temp_wrapper" ]]; then
        rm -f "$temp_wrapper"
    fi
}
trap cleanup EXIT

if command -v codex >/dev/null 2>&1; then
    printf 'Codex found at %s; skipping Codex installation.\n' "$(command -v codex)"
else
    printf 'Codex was not found; installing the official Codex CLI...\n'
    if ! command -v curl >/dev/null 2>&1; then
        printf '%s\n' 'Error: curl is required to install Codex and the wrapper.' >&2
        exit 1
    fi
    curl -fsSL "$CODEX_INSTALL_URL" | CODEX_NON_INTERACTIVE=1 sh
    hash -r 2>/dev/null || true
    if ! command -v codex >/dev/null 2>&1; then
        printf '%s\n' 'Error: Codex installation finished, but codex is not in PATH.' >&2
        printf '%s\n' 'Open a new shell and run this installer again.' >&2
        exit 1
    fi
fi

mkdir -p "$bin_dir"

script_dir=""
if [[ -n "${BASH_SOURCE[0]:-}" ]]; then
    script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" 2>/dev/null && pwd -P || true)"
fi

local_wrapper="${script_dir:+$script_dir/openrouter}"
if [[ -n "$local_wrapper" && -f "$local_wrapper" ]]; then
    install -m 0755 "$local_wrapper" "$wrapper_path"
else
    if ! command -v curl >/dev/null 2>&1; then
        printf '%s\n' 'Error: curl is required to download the wrapper.' >&2
        exit 1
    fi
    temp_wrapper="$(mktemp)"
    curl -fsSL "$raw_base/openrouter" -o "$temp_wrapper"
    install -m 0755 "$temp_wrapper" "$wrapper_path"
fi

printf 'Installed OpenRouter Codex wrapper at %s\n' "$wrapper_path"
if [[ ":$PATH:" != *":$bin_dir:"* ]]; then
    printf 'Add it to PATH if needed:\n'
    printf '  export PATH="%s:$PATH"\n' "$bin_dir"
fi
printf 'Run: openrouter launch codex --yolo\n'
