#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════╗
# ║            vibe-machine — remote VM setup            ║
# ║  Modular installer for dev environments on Linux     ║
# ╚══════════════════════════════════════════════════════╝
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"
source "$SCRIPT_DIR/lib/user-setup.sh"

# ── Usage ─────────────────────────────────────────────────────────────────────
usage() {
  cat <<EOF
${BOLD}vibe-machine${RESET} — modular remote VM setup

${BOLD}Usage:${RESET}
  ./setup.sh                          Interactive TUI picker
  ./setup.sh --profile <name>         Use a preset profile  (full | minimal)
  ./setup.sh --modules <list>         Comma-separated module IDs
  ./setup.sh --list                   Print all module IDs
  ./setup.sh --all                    Install everything

${BOLD}Options:${RESET}
  --new-user  <username>              Create a non-root sudo user & re-run as them
                                      (auto-triggered when run as root; or env: VIBE_USER)
  --git-name  "Your Name"             Git user.name  (or env: GIT_USER_NAME)
  --git-email "you@example.com"       Git user.email (or env: GIT_USER_EMAIL)
  --yes, -y                           Skip confirmation prompts
  --help, -h                          Show this help

${BOLD}Module IDs:${RESET}
$(list_modules)
EOF
}

# ── Module registry ────────────────────────────────────────────────────────────
# Format: "id:label:category:script_path"
declare -a MODULE_REGISTRY=(
  # Remote Access
  "twingate:Twingate Connector:Remote Access:modules/remote-access/twingate.sh"

  # Coding Agents
  "claude-code:Claude Code:Coding Agents:modules/agents/claude-code.sh"
  "opencode:OpenCode:Coding Agents:modules/agents/opencode.sh"
  "codex:Codex (OpenAI):Coding Agents:modules/agents/codex.sh"
  "cursor:Cursor (server):Coding Agents:modules/agents/cursor.sh"

  # CLIs
  "git:Git + config:CLIs:modules/cli/git.sh"
  "gh:GitHub CLI:CLIs:modules/cli/gh.sh"
  "azure-cli:Azure CLI:CLIs:modules/cli/azure-cli.sh"
  "aws-cli:AWS CLI v2:CLIs:modules/cli/aws-cli.sh"
  "terraform:Terraform (tfenv):CLIs:modules/cli/terraform.sh"

  # Dev Tools
  "docker:Docker Engine:Dev Tools:modules/dev/docker.sh"
  "node:Node.js (nvm):Dev Tools:modules/dev/node.sh"
  "python:Python (pyenv):Dev Tools:modules/dev/python.sh"
  "bun:Bun:Dev Tools:modules/dev/bun.sh"
  "uv:uv (Python pkg mgr):Dev Tools:modules/dev/uv.sh"
  "homebrew:Homebrew:Dev Tools:modules/dev/homebrew.sh"
  "psql:PostgreSQL client:Dev Tools:modules/dev/psql.sh"
  "playwright:Playwright + Chrome:Dev Tools:modules/dev/playwright.sh"

  # Terminal
  "zsh:Zsh:Terminal:modules/terminal/zsh.sh"
  "tmux:tmux + config:Terminal:modules/terminal/tmux.sh"

  # Aliases & wrappers
  "aliases:Aliases + agent wrappers:Aliases:modules/aliases/setup.sh"

  # MCPs
  "mcp-linear:MCP — Linear:MCPs:modules/mcps/linear.sh"
  "mcp-sentry:MCP — Sentry:MCPs:modules/mcps/sentry.sh"
  "mcp-playwright:MCP — Playwright:MCPs:modules/mcps/playwright.sh"
)

# Dependency map: "module_id:space-separated deps"
declare -A MODULE_DEPS=(
  [twingate]="docker"
  [claude-code]="node"
  [opencode]="node"
  [codex]="node"
  [aliases]=""
  [mcp-linear]="node"
  [mcp-sentry]="node"
  [mcp-playwright]="node playwright"
)

get_module_field() { echo "${1}" | cut -d: -f"$2"; }

list_modules() {
  local last_cat=""
  for entry in "${MODULE_REGISTRY[@]}"; do
    local id cat
    id=$(get_module_field "$entry" 1)
    cat=$(get_module_field "$entry" 3)
    [[ "$cat" != "$last_cat" ]] && echo "  ${BOLD}${cat}${RESET}" && last_cat="$cat"
    echo "    $id"
  done
}

find_module() {
  local target="$1"
  for entry in "${MODULE_REGISTRY[@]}"; do
    [[ $(get_module_field "$entry" 1) == "$target" ]] && echo "$entry" && return 0
  done
  return 1
}

# ── Dependency resolver ────────────────────────────────────────────────────────
resolve_deps() {
  local -a requested=("$@")
  local -a resolved=()
  local -A seen=()

  _resolve_one() {
    local id="$1"
    [[ -n "${seen[$id]+x}" ]] && return
    seen[$id]=1

    local deps="${MODULE_DEPS[$id]:-}"
    for dep in $deps; do
      # Only auto-add if not already in requested list
      local found=0
      for r in "${requested[@]}"; do [[ "$r" == "$dep" ]] && found=1 && break; done
      if [[ $found -eq 0 ]]; then
        log_warn "Auto-adding '$dep' (required by '$id')"
        requested+=("$dep")
      fi
      _resolve_one "$dep"
    done
    resolved+=("$id")
  }

  for id in "${requested[@]}"; do _resolve_one "$id"; done

  # Deduplicate while preserving order
  local -a final=()
  local -A dedup=()
  for id in "${resolved[@]}"; do
    [[ -z "${dedup[$id]+x}" ]] && final+=("$id") && dedup[$id]=1
  done
  echo "${final[@]}"
}

# ── Interactive TUI picker ────────────────────────────────────────────────────
pick_modules_interactive() {
  ensure_gum || { pick_modules_plain; return; }

  log_section "Module Selection"
  echo "  Use ${BOLD}SPACE${RESET} to select, ${BOLD}ENTER${RESET} to confirm, ${BOLD}↑↓${RESET} to move\n"

  # Build the items list with category headers as unselectable separators
  local -a items=()
  local last_cat=""
  for entry in "${MODULE_REGISTRY[@]}"; do
    local id label cat
    id=$(get_module_field "$entry" 1)
    label=$(get_module_field "$entry" 2)
    cat=$(get_module_field "$entry" 3)
    if [[ "$cat" != "$last_cat" ]]; then
      items+=("── ${cat} ──")
      last_cat="$cat"
    fi
    items+=("$id  $label")
  done

  local selected
  selected=$(printf '%s\n' "${items[@]}" | \
    gum choose --no-limit \
      --header "Select components to install:" \
      --selected.foreground="212" \
      --cursor.foreground="212" \
    | grep -v '^──' | awk '{print $1}' || true)

  [[ -z "$selected" ]] && { log_warn "Nothing selected — exiting."; exit 0; }
  echo "$selected"
}

pick_modules_plain() {
  # Plain bash fallback when gum isn't available
  log_section "Module Selection (plain mode)"
  local -a all_ids=()
  for entry in "${MODULE_REGISTRY[@]}"; do
    all_ids+=("$(get_module_field "$entry" 1)")
  done

  echo "Available modules:"
  local i=1
  for id in "${all_ids[@]}"; do echo "  $i) $id"; ((i++)); done

  echo ""
  read -rp "Enter numbers separated by spaces (or 'all'): " choices

  if [[ "$choices" == "all" ]]; then
    echo "${all_ids[*]}"
    return
  fi

  local -a selected=()
  for n in $choices; do
    local idx=$((n - 1))
    selected+=("${all_ids[$idx]}")
  done
  echo "${selected[*]}"
}

# ── Git config prompt ─────────────────────────────────────────────────────────
prompt_git_config() {
  GIT_USER_NAME="${GIT_USER_NAME:-}"
  GIT_USER_EMAIL="${GIT_USER_EMAIL:-}"

  if [[ -z "$GIT_USER_NAME" || -z "$GIT_USER_EMAIL" ]]; then
    if has gum; then
      [[ -z "$GIT_USER_NAME" ]]  && GIT_USER_NAME=$(gum input --placeholder "Your Name" --prompt "  Git name  → ")
      [[ -z "$GIT_USER_EMAIL" ]] && GIT_USER_EMAIL=$(gum input --placeholder "you@example.com" --prompt "  Git email → ")
    else
      [[ -z "$GIT_USER_NAME" ]]  && read -rp "Git name:  " GIT_USER_NAME
      [[ -z "$GIT_USER_EMAIL" ]] && read -rp "Git email: " GIT_USER_EMAIL
    fi
  fi

  export GIT_USER_NAME GIT_USER_EMAIL
}

# ── Run a single module ───────────────────────────────────────────────────────
run_module() {
  local id="$1"
  local entry
  entry=$(find_module "$id") || { log_error "Unknown module: $id"; return 1; }

  local script="$SCRIPT_DIR/$(get_module_field "$entry" 4)"
  if [[ ! -f "$script" ]]; then
    log_warn "Module script not found: $script — skipping"
    return 0
  fi

  log_section "Installing: $(get_module_field "$entry" 2)"
  bash "$script"
  log_success "$(get_module_field "$entry" 2) done"
}

# ── Main ──────────────────────────────────────────────────────────────────────
main() {
  local orig_args=("$@")   # preserved for re-exec inside handle_root_user
  local mode="interactive"
  local profile=""
  local modules_arg=""
  local yes_flag=0
  local new_user="${VIBE_USER:-}"

  # Parse args
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --new-user)  new_user="$2"; shift 2 ;;
      --profile)   mode="profile"; profile="$2"; shift 2 ;;
      --modules)   mode="modules"; modules_arg="$2"; shift 2 ;;
      --all)       mode="all"; shift ;;
      --list)      list_modules; exit 0 ;;
      --git-name)  GIT_USER_NAME="$2"; shift 2 ;;
      --git-email) GIT_USER_EMAIL="$2"; shift 2 ;;
      -y|--yes)    yes_flag=1; shift ;;
      -h|--help)   usage; exit 0 ;;
      *) log_error "Unknown option: $1"; usage; exit 1 ;;
    esac
  done

  # Banner
  if has gum; then
    gum style \
      --foreground 212 --border-foreground 212 --border double \
      --align center --width 54 --margin "1 2" \
      "✦  vibe-machine  ✦" "remote VM setup"
  else
    echo -e "\n${BOLD}${CYAN}✦  vibe-machine — remote VM setup  ✦${RESET}\n"
  fi

  # ── Root check ─────────────────────────────────────────────────────────────
  # If we're root, handle_root_user creates a non-root sudo user and
  # exec's this script as them. It never returns when EUID==0.
  handle_root_user "$new_user" "${orig_args[@]}"
  # ── We are now guaranteed to be non-root beyond this point ─────────────────

  # Resolve selected modules
  local -a selected_ids=()

  case "$mode" in
    interactive)
      mapfile -t selected_ids < <(pick_modules_interactive | tr ' ' '\n')
      ;;
    profile)
      local profile_file="$SCRIPT_DIR/profiles/${profile}.txt"
      [[ -f "$profile_file" ]] || { log_error "Profile not found: $profile"; exit 1; }
      mapfile -t selected_ids < "$profile_file"
      ;;
    modules)
      IFS=',' read -ra selected_ids <<< "$modules_arg"
      ;;
    all)
      for entry in "${MODULE_REGISTRY[@]}"; do
        selected_ids+=("$(get_module_field "$entry" 1)")
      done
      ;;
  esac

  [[ ${#selected_ids[@]} -eq 0 ]] && { log_warn "Nothing selected."; exit 0; }

  # Resolve dependencies
  mapfile -t selected_ids < <(resolve_deps "${selected_ids[@]}" | tr ' ' '\n')

  # Show plan
  log_section "Installation Plan"
  for id in "${selected_ids[@]}"; do
    local entry; entry=$(find_module "$id") 2>/dev/null || continue
    echo "  • $(get_module_field "$entry" 2)  ${CYAN}(${id})${RESET}"
  done
  echo ""

  if [[ $yes_flag -eq 0 ]]; then
    if has gum; then
      gum confirm "Proceed with installation?" || { log_warn "Aborted."; exit 0; }
    else
      read -rp "Proceed? [y/N] " ans
      [[ "$ans" =~ ^[Yy] ]] || { log_warn "Aborted."; exit 0; }
    fi
  fi

  # Collect git config if git module selected
  for id in "${selected_ids[@]}"; do
    [[ "$id" == "git" ]] && { prompt_git_config; break; }
  done

  # Update package lists once
  log_info "Updating package lists…"
  pkg_update

  # Run modules
  local failed=()
  for id in "${selected_ids[@]}"; do
    run_module "$id" || failed+=("$id")
  done

  # Summary
  log_section "Complete"
  if [[ ${#failed[@]} -gt 0 ]]; then
    log_error "The following modules failed: ${failed[*]}"
    log_warn "You can retry: ./setup.sh --modules $(IFS=','; echo "${failed[*]}")"
    exit 1
  else
    log_success "All modules installed successfully!"
    echo -e "\n  ${CYAN}Tip:${RESET} Restart your shell (or run ${BOLD}exec \$SHELL${RESET}) to pick up new PATH entries."
  fi
}

main "$@"
