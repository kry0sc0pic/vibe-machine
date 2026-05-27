#!/usr/bin/env bash
# modules/dev/node.sh — Node.js via nvm
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

if [[ -d "$NVM_DIR" ]]; then
  log_success "nvm already installed"
  source "$NVM_DIR/nvm.sh"
else
  log_info "Installing nvm…"
  NVM_VERSION=$(curl -s https://api.github.com/repos/nvm-sh/nvm/releases/latest \
    | grep '"tag_name"' | cut -d'"' -f4)
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash

  export NVM_DIR="$HOME/.nvm"
  source "$NVM_DIR/nvm.sh"
fi

# Ensure nvm is in shell rc files
NVM_SNIPPET='export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"'

for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [[ -f "$rc" ]] || continue
  grep -q "NVM_DIR" "$rc" || echo "$NVM_SNIPPET" >> "$rc"
done

# Install LTS
if ! nvm ls lts/* &>/dev/null 2>&1; then
  log_info "Installing Node.js LTS…"
  nvm install --lts
fi

nvm use --lts
nvm alias default lts/*

log_success "Node.js: $(node --version)  npm: $(npm --version)"
