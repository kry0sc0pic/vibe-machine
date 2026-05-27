#!/usr/bin/env bash
# modules/agents/claude-code.sh — Claude Code CLI
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

reload_path

if already_installed "Claude Code" "claude"; then exit 0; fi

require "node"

log_info "Installing Claude Code…"
npm install -g @anthropic-ai/claude-code

log_success "Claude Code installed: $(claude --version 2>/dev/null || echo 'ok')"
log_warn "Run 'claude' to authenticate via browser on first use."
