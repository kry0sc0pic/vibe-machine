#!/usr/bin/env bash
# modules/cli/terraform.sh — Terraform via tfenv
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

TFENV_ROOT="$HOME/.tfenv"

if [[ -d "$TFENV_ROOT" ]]; then
  log_success "tfenv already installed — skipping"
else
  log_info "Installing tfenv…"
  git clone --depth=1 https://github.com/tfutils/tfenv.git "$TFENV_ROOT"
fi

# Add to PATH
export PATH="$TFENV_ROOT/bin:$PATH"
add_to_shell "export PATH=\"$TFENV_ROOT/bin:\$PATH\""

log_info "Installing latest stable Terraform via tfenv…"
tfenv install latest
tfenv use latest

log_success "Terraform installed: $(terraform --version | head -1)"
log_info "To install a specific version: tfenv install 1.x.x && tfenv use 1.x.x"
