# vibe-machine 🎛️

> Modular setup scripts for remote Linux VMs — pick exactly what you need.

Built around **[gum](https://github.com/charmbracelet/gum)** for a beautiful TUI installer. On apt-based systems, gum is installed from Charm's apt repo before first use; other systems fall back to the release binary.

---

## Quick start

```bash
git clone https://github.com/kry0sc0pic/vibe-machine
cd vibe-machine
chmod +x setup.sh
./setup.sh
```

The interactive picker groups everything by category. Space to select, Enter to confirm.

---

## Usage

```bash
# Interactive TUI (default)
./setup.sh

# Use a preset profile
./setup.sh --profile minimal
./setup.sh --profile coding
./setup.sh --profile full

# Specific modules (comma-separated)
./setup.sh --modules docker,node,claude-code,tmux

# Everything
./setup.sh --all

# Pass git config inline (skips the prompt)
./setup.sh --git-name "Ada Lovelace" --git-email "ada@example.com"

# Or via env vars
GIT_USER_NAME="Ada Lovelace" GIT_USER_EMAIL="ada@example.com" ./setup.sh

# List all module IDs
./setup.sh --list

# Skip confirmation
./setup.sh --yes --modules docker,node
```

---

## Modules

| ID | Name | Category | Notes |
|----|------|----------|-------|
| `twingate` | Twingate Connector | Remote Access | Requires Docker |
| `claude-code` | Claude Code | Coding Agents | Requires Node |
| `opencode` | OpenCode | Coding Agents | Requires Node |
| `codex` | Codex CLI | Coding Agents | Requires Node |
| `cursor` | Cursor (server) | Coding Agents | SSH remote workflow |
| `git` | Git + config | CLIs | Sets name/email, `git uncommit` alias |
| `gh` | GitHub CLI | CLIs | |
| `azure-cli` | Azure CLI | CLIs | |
| `aws-cli` | AWS CLI v2 | CLIs | |
| `terraform` | Terraform (tfenv) | CLIs | Version-managed via tfenv |
| `docker` | Docker Engine | Dev Tools | Includes Compose plugin |
| `node` | Node.js (nvm) | Dev Tools | LTS via nvm |
| `python` | Python (pyenv) | Dev Tools | Latest stable via pyenv |
| `bun` | Bun | Dev Tools | |
| `uv` | uv | Dev Tools | Astral Python package manager |
| `homebrew` | Homebrew | Dev Tools | Linux/Linuxbrew |
| `psql` | PostgreSQL client | Dev Tools | Client tools only |
| `playwright` | Playwright + Chrome | Dev Tools | System-wide Chromium |
| `zsh` | Zsh + Oh My Zsh | Terminal | |
| `tmux` | tmux + config | Terminal | TPM + resurrect/continuum |
| `aliases` | Aliases + wrappers | Aliases | Agent tmux wrappers, git shortcuts |
| `mcp-linear` | MCP — Linear | MCPs | Needs `LINEAR_API_KEY` |
| `mcp-sentry` | MCP — Sentry | MCPs | Needs `SENTRY_AUTH_TOKEN`, `SENTRY_ORG` |
| `mcp-playwright` | MCP — Playwright | MCPs | Uses installed Chromium |

---

## Profiles

| Profile | Modules |
|---------|---------|
| `minimal` | git, docker, node, zsh, tmux, claude-code, aliases |
| `coding` | git, gh, docker, node, python, bun, uv, zsh, tmux, claude-code, opencode, codex, aliases, mcp-linear, mcp-playwright |
| `full` | Everything |

Custom profiles are plain text files in `profiles/` — one module ID per line.

```bash
# Create your own
echo -e "git\ndocker\nnode\nclaude-code" > profiles/mysetup.txt
./setup.sh --profile mysetup
```

---

## Dependencies

Modules automatically pull in required deps. For example, selecting `twingate` will auto-add `docker`, and selecting `claude-code` will auto-add `node`. You'll see a warning in the output.

| Module | Requires |
|--------|---------|
| `twingate` | `docker` |
| `claude-code` | `node` |
| `opencode` | `node` |
| `codex` | `node` |
| `mcp-*` | `node` |
| `mcp-playwright` | `node`, `playwright` |

---

## Coding agent wrappers

The `aliases` module creates tmux wrapper scripts in `~/.local/bin/` for each installed agent:

```bash
cc          # Opens claude in a tmux session named "claude"
opencode    # Opens opencode in a tmux session named "opencode"  
codex       # Opens codex in a tmux session named "codex"
```

Pass a session name to use a custom one:
```bash
cc my-project
```

---

## MCP configuration

MCP modules write server configs to all detected agent config files:

| Agent | Config file |
|-------|-------------|
| Claude Code | `~/.claude/settings.json` |
| Cursor | `~/.cursor/mcp.json` |
| OpenCode | `~/.config/opencode/config.json` |
| Codex | `~/.codex/config.json` |

---

## tmux

Config lives in `dotfiles/tmux.conf` → deployed to `~/.tmux.conf`.

Key bindings added:
- `|` — split horizontal
- `-` — split vertical  
- `h/j/k/l` — vim-style pane nav

Mouse mode and 50k history are on. Sessions survive reboots via `tmux-continuum`.

---

## Adding modules

1. Create `modules/<category>/<name>.sh`
2. Add an entry to the `MODULE_REGISTRY` array in `setup.sh`
3. Add any deps to `MODULE_DEPS` in `setup.sh`

Each module script just needs to be idempotent bash — source `lib/utils.sh` for helpers.

```bash
#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

already_installed "My Tool" "mytool" && exit 0

log_info "Installing My Tool…"
# ... install steps ...
log_success "My Tool installed"
```

---

## Supported distros

| Distro | Package manager | Status |
|--------|----------------|--------|
| Ubuntu / Debian | apt | ✅ Primary target |
| Fedora / RHEL | dnf | ✅ Supported |
| CentOS | yum | ✅ Supported |
| Arch | pacman | ⚠️ Best-effort |
