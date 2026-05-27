#!/usr/bin/env bash
# modules/terminal/tmux.sh — tmux + config
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

DOTFILES_DIR="$(dirname "${BASH_SOURCE[0]}")/../../dotfiles"
TMUX_CONF_SRC="$(realpath "$DOTFILES_DIR/tmux.conf")"
TMUX_CONF_DEST="$HOME/.tmux.conf"

log_info "Installing tmux…"
if ! has tmux; then
  pkg_install tmux
fi
log_success "tmux: $(tmux -V)"

# Install TPM (Tmux Plugin Manager) for tmux-resurrect/continuum
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [[ ! -d "$TPM_DIR" ]]; then
  log_info "Installing TPM (Tmux Plugin Manager)…"
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

# Install continuum + resurrect plugins
for plugin in tmux-resurrect tmux-continuum; do
  plugin_dir="$HOME/.tmux/plugins/$plugin"
  if [[ ! -d "$plugin_dir" ]]; then
    log_info "Installing $plugin…"
    git clone "https://github.com/tmux-plugins/$plugin" "$plugin_dir"
  fi
done

# Deploy tmux.conf
if [[ -f "$TMUX_CONF_SRC" ]]; then
  cp "$TMUX_CONF_SRC" "$TMUX_CONF_DEST"
  log_success "~/.tmux.conf written"
else
  log_warn "dotfiles/tmux.conf not found — writing inline config"
  cat > "$TMUX_CONF_DEST" <<'CONF'
set -g default-terminal "screen-256color"
set -g history-limit 50000
set -g mouse on
set -g status-right "%H:%M %d-%b"

# Plugin: keep sessions alive
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @continuum-restore 'on'

# Prefix: Ctrl+a (easier than Ctrl+b on remote)
#unbind C-b
#set-option -g prefix C-a
#bind-key C-a send-prefix

# Split panes with | and -
bind | split-window -h
bind - split-window -v
set -g focus-events on

# Initialize TPM (keep at bottom)
run '~/.tmux/plugins/tpm/tpm'
CONF
fi

log_success "tmux configured"
log_info "Reload config in a running tmux: Prefix + I  (to install plugins)"
