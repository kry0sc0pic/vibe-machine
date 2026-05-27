#!/usr/bin/env bash
# modules/mcps/linear.sh — Linear MCP server
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

SCRIPT_DIR="$(realpath "$(dirname "${BASH_SOURCE[0]}")/../..")"
source "$SCRIPT_DIR/lib/mcp-inject.sh"

reload_path
require "node"

MCP_ID="linear"
MCP_PACKAGE="@linear/mcp-server"
MCP_COMMAND="npx"
MCP_ARGS='["-y", "@linear/mcp-server"]'
MCP_ENV_VARS='{"LINEAR_API_KEY": "${LINEAR_API_KEY}"}'

log_info "Installing Linear MCP server…"
npm install -g "$MCP_PACKAGE" 2>/dev/null || true

inject_mcp_config "$MCP_ID" "$MCP_COMMAND" "$MCP_ARGS" "$MCP_ENV_VARS"

log_warn "Set LINEAR_API_KEY in your environment."
log_info "Get your API key at: https://linear.app/settings/api"
