#!/usr/bin/env bash
# modules/dev/python.sh — Python via pyenv
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"

# Build dependencies
log_info "Installing Python build dependencies…"
pkg_install make build-essential libssl-dev zlib1g-dev \
  libbz2-dev libreadline-dev libsqlite3-dev wget curl llvm \
  libncursesw5-dev xz-utils tk-dev libxml2-dev libxmlsec1-dev \
  libffi-dev liblzma-dev 2>/dev/null || true

if [[ -d "$PYENV_ROOT" ]]; then
  log_success "pyenv already installed"
  export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init -)"
else
  log_info "Installing pyenv…"
  curl -fsSL https://pyenv.run | bash

  export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init -)"
fi

# Add pyenv to shell rcs
PYENV_SNIPPET='export PYENV_ROOT="$HOME/.pyenv"
command -v pyenv >/dev/null || export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"'

for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
  [[ -f "$rc" ]] || continue
  grep -q "PYENV_ROOT" "$rc" || echo "$PYENV_SNIPPET" >> "$rc"
done

# Install latest stable Python
LATEST_PY=$(pyenv install --list | grep -E '^\s+3\.[0-9]+\.[0-9]+$' | tail -1 | tr -d ' ')
if ! pyenv versions | grep -q "$LATEST_PY"; then
  log_info "Installing Python $LATEST_PY…"
  pyenv install "$LATEST_PY"
fi

pyenv global "$LATEST_PY"

log_success "Python: $(python --version)  pip: $(pip --version | awk '{print $2}')"
