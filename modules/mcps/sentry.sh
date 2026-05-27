#!/usr/bin/env bash
# modules/mcps/sentry.sh — Sentry MCP server
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

SCRIPT_DIR="$(realpath "$(dirname "${BASH_SOURCE[0]}")/../..")"
source "$SCRIPT_DIR/lib/mcp-inject.sh"

reload_path
require "node"

MCP_ID="sentry"
MCP_COMMAND="npx"
MCP_ARGS='["-y", "@sentry/mcp-server@latest"]'
MCP_ENV_VARS='{"SENTRY_AUTH_TOKEN": "${SENTRY_AUTH_TOKEN}", "SENTRY_ORG": "${SENTRY_ORG}"}'

inject_mcp_config "$MCP_ID" "$MCP_COMMAND" "$MCP_ARGS" "$MCP_ENV_VARS"

log_warn "Set SENTRY_AUTH_TOKEN and SENTRY_ORG in your environment."
log_info "Get your auth token at: https://sentry.io/settings/auth-tokens/"
