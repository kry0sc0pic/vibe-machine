#!/usr/bin/env bash
# modules/mcps/playwright.sh — Playwright MCP server
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

SCRIPT_DIR="$(realpath "$(dirname "${BASH_SOURCE[0]}")/../..")"
source "$SCRIPT_DIR/lib/mcp-inject.sh"

reload_path
require "node"

MCP_ID="playwright"
MCP_COMMAND="npx"
MCP_ARGS='["-y", "@playwright/mcp@latest", "--browser", "chromium"]'
MCP_ENV_VARS='{}'

inject_mcp_config "$MCP_ID" "$MCP_COMMAND" "$MCP_ARGS" "$MCP_ENV_VARS"

log_success "Playwright MCP configured."
log_info "Requires Chromium — run the playwright module if not installed."
