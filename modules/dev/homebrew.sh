#!/usr/bin/env bash
# modules/dev/homebrew.sh — Homebrew on Linux
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

if already_installed "Homebrew" "brew"; then exit 0; fi

log_info "Installing Homebrew dependencies…"
pkg_install build-essential procps curl file git 2>/dev/null || true

log_info "Installing Homebrew…"
NONINTERACTIVE=1 /bin/bash -c \
  "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Determine prefix
if [[ -d /home/linuxbrew/.linuxbrew ]]; then
  BREW_PREFIX="/home/linuxbrew/.linuxbrew"
elif [[ -d "$HOME/.linuxbrew" ]]; then
  BREW_PREFIX="$HOME/.linuxbrew"
else
  BREW_PREFIX="/usr/local"
fi

BREW_SNIPPET="eval \"\$(${BREW_PREFIX}/bin/brew shellenv)\""
for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
  [[ -f "$rc" ]] || continue
  grep -q "brew shellenv" "$rc" || echo "$BREW_SNIPPET" >> "$rc"
done

eval "$($BREW_PREFIX/bin/brew shellenv)"

log_success "Homebrew installed: $(brew --version | head -1)"
