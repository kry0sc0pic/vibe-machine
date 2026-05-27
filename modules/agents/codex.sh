#!/usr/bin/env bash
# modules/agents/codex.sh — OpenAI Codex CLI
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

reload_path

if already_installed "Codex" "codex"; then exit 0; fi

require "node"

log_info "Installing Codex CLI…"
npm install -g @openai/codex

log_success "Codex installed: $(codex --version 2>/dev/null || echo 'ok')"
log_warn "Set OPENAI_API_KEY in your environment before using codex."
