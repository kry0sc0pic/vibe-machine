#!/usr/bin/env bash
# modules/terminal/zsh.sh — Zsh + Oh My Zsh
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

log_info "Installing Zsh…"
if ! has zsh; then
  pkg_install zsh
fi

log_success "Zsh: $(zsh --version)"

# Set as default shell
if [[ "$SHELL" != "$(which zsh)" ]]; then
  log_info "Setting zsh as default shell…"
  sudo chsh -s "$(which zsh)" "$USER" 2>/dev/null || \
    log_warn "Could not set default shell. Run: chsh -s \$(which zsh)"
fi

# Install Oh My Zsh if not present
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  log_info "Installing Oh My Zsh…"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  log_success "Oh My Zsh installed"
else
  log_success "Oh My Zsh already installed — skipping"
fi

# Create a minimal .zshrc if it doesn't have OMZ config already
if [[ -f "$HOME/.zshrc" ]] && grep -q "oh-my-zsh" "$HOME/.zshrc"; then
  log_success ".zshrc already configured"
else
  log_info "Writing base .zshrc…"
  cat > "$HOME/.zshrc" <<'ZSHRC'
# ── Oh My Zsh ──────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git z sudo colored-man-pages command-not-found)
source $ZSH/oh-my-zsh.sh

# ── User config ────────────────────────────────────────
export EDITOR=vim
export PATH="$HOME/.local/bin:$PATH"
ZSHRC
fi

log_success "Zsh setup complete"
log_warn "Open a new shell or run: exec zsh"
