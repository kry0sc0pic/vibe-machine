#!/usr/bin/env bash
# modules/dev/uv.sh — uv (Astral Python package manager)
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

reload_path

if already_installed "uv" "uv"; then exit 0; fi

log_info "Installing uv…"
curl -LsSf https://astral.sh/uv/install.sh | sh

UV_SNIPPET='export PATH="$HOME/.local/bin:$PATH"'
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [[ -f "$rc" ]] || continue
  grep -qF '.local/bin' "$rc" || echo "$UV_SNIPPET" >> "$rc"
done

export PATH="$HOME/.local/bin:$PATH"

log_success "uv installed: $(uv --version)"
