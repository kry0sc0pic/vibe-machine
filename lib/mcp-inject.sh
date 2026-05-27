#!/usr/bin/env bash
# lib/mcp-inject.sh — inject MCP server config into all installed agent configs
# Source this file after utils.sh

# inject_mcp_config <id> <command> <args_json> <env_json>
inject_mcp_config() {
  local id="$1"
  local command="$2"
  local args_json="$3"
  local env_json="$4"

  log_info "Injecting MCP '$id' into agent configs…"

  # Build the MCP entry JSON fragment
  local entry
  entry=$(python3 - <<PYEOF
import json, sys

entry = {
    "command": "$command",
    "args": json.loads('$args_json'),
    "env": json.loads('$env_json'),
}
print(json.dumps(entry, indent=2))
PYEOF
)

  # ── Claude Code: ~/.claude/settings.json ─────────────────────────────────
  if has claude; then
    local cc_config="$HOME/.claude/settings.json"
    mkdir -p "$(dirname "$cc_config")"
    _upsert_mcp_json "$cc_config" "$id" "$entry" "mcpServers"
    log_success "  → Claude Code  ($cc_config)"
  fi

  # ── Cursor: ~/.cursor/mcp.json ─────────────────────────────────────────
  if has cursor || [[ -d "$HOME/.cursor" ]]; then
    local cursor_config="$HOME/.cursor/mcp.json"
    mkdir -p "$(dirname "$cursor_config")"
    _upsert_mcp_json "$cursor_config" "$id" "$entry" "mcpServers"
    log_success "  → Cursor       ($cursor_config)"
  fi

  # ── OpenCode: ~/.config/opencode/config.json ──────────────────────────
  if has opencode; then
    local oc_config="$HOME/.config/opencode/config.json"
    mkdir -p "$(dirname "$oc_config")"
    _upsert_mcp_json "$oc_config" "$id" "$entry" "mcp"
    log_success "  → OpenCode     ($oc_config)"
  fi

  # ── Codex: ~/.codex/config.json ───────────────────────────────────────
  if has codex; then
    local codex_config="$HOME/.codex/config.json"
    mkdir -p "$(dirname "$codex_config")"
    _upsert_mcp_json "$codex_config" "$id" "$entry" "mcpServers"
    log_success "  → Codex        ($codex_config)"
  fi
}

# _upsert_mcp_json <file> <server_id> <entry_json> <key>
# Merges {key: {server_id: entry}} into the JSON file (creates if absent)
_upsert_mcp_json() {
  local file="$1"
  local server_id="$2"
  local entry_json="$3"
  local key="$4"

  # Ensure file exists with valid JSON
  [[ -f "$file" ]] || echo '{}' > "$file"

  python3 - "$file" "$server_id" "$key" <<PYEOF
import json, sys

file_path, server_id, key = sys.argv[1], sys.argv[2], sys.argv[3]
entry = $entry_json

with open(file_path, 'r') as f:
    try:
        config = json.load(f)
    except json.JSONDecodeError:
        config = {}

if key not in config:
    config[key] = {}

config[key][server_id] = entry

with open(file_path, 'w') as f:
    json.dump(config, f, indent=2)
    f.write('\n')
PYEOF
}
