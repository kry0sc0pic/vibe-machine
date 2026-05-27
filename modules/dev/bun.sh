#!/usr/bin/env bash
# modules/dev/bun.sh — Bun JavaScript runtime
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

reload_path

if already_installed "Bun" "bun"; then exit 0; fi

log_info "Installing Bun…"
curl -fsSL https://bun.sh/install | bash

BUN_SNIPPET='export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"'

for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [[ -f "$rc" ]] || continue
  grep -q "BUN_INSTALL" "$rc" || echo "$BUN_SNIPPET" >> "$rc"
done

export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

log_success "Bun installed: $(bun --version)"
