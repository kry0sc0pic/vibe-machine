#!/usr/bin/env bash
# modules/agents/opencode.sh — OpenCode AI coding agent
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

reload_path

if already_installed "OpenCode" "opencode"; then exit 0; fi

log_info "Installing OpenCode…"
curl -fsSL https://opencode.ai/install | bash

log_success "OpenCode installed: $(opencode --version 2>/dev/null || echo 'ok')"
log_warn "Run 'opencode' and set your API key on first use."
