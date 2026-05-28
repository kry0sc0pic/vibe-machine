#!/usr/bin/env bash
# lib/utils.sh — shared utilities for vibe-machine

# ── Colours ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'; YELLOW='\033[1;33m'; GREEN='\033[0;32m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

log_info()    { echo -e "${CYAN}[•]${RESET} $*"; }
log_success() { echo -e "${GREEN}[✓]${RESET} $*"; }
log_warn()    { echo -e "${YELLOW}[!]${RESET} $*"; }
log_error()   { echo -e "${RED}[✗]${RESET} $*" >&2; }
log_section() { echo -e "\n${BOLD}${CYAN}━━ $* ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"; }

# ── OS / Package manager ──────────────────────────────────────────────────────
detect_pkg_manager() {
  if command -v apt-get &>/dev/null; then echo "apt"
  elif command -v dnf &>/dev/null;   then echo "dnf"
  elif command -v yum &>/dev/null;   then echo "yum"
  elif command -v pacman &>/dev/null; then echo "pacman"
  else echo "unknown"; fi
}

PKG_MANAGER="${PKG_MANAGER:-$(detect_pkg_manager)}"

pkg_install() {
  case "$PKG_MANAGER" in
    apt)    sudo apt-get install -y "$@" ;;
    dnf)    sudo dnf install -y "$@" ;;
    yum)    sudo yum install -y "$@" ;;
    pacman) sudo pacman -S --noconfirm "$@" ;;
    *)      log_error "Unsupported package manager"; return 1 ;;
  esac
}

pkg_update() {
  case "$PKG_MANAGER" in
    apt)    sudo apt-get update -q ;;
    dnf|yum) sudo "$PKG_MANAGER" makecache -q ;;
    pacman) sudo pacman -Sy ;;
  esac
}

# ── Helpers ───────────────────────────────────────────────────────────────────
has() { command -v "$1" &>/dev/null; }

require() {
  local cmd="$1"
  if ! has "$cmd"; then
    log_error "Required command '$cmd' not found. Install it first."
    exit 1
  fi
}

already_installed() {
  local name="$1"; local cmd="${2:-$1}"
  if has "$cmd"; then
    log_success "$name is already installed — skipping"
    return 0
  fi
  return 1
}

add_to_shell() {
  # Append a line to both .bashrc and .zshrc if not already present
  local line="$1"
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [[ -f "$rc" ]] || continue
    grep -qF "$line" "$rc" || echo "$line" >> "$rc"
  done
}

source_file_in_shell() {
  local file="$1"
  add_to_shell "[[ -f \"$file\" ]] && source \"$file\""
}

# Reload shell env (useful after nvm/pyenv installs within the same script)
reload_path() {
  export PATH="$HOME/.local/bin:$HOME/bin:/usr/local/bin:$PATH"
  [[ -f "$HOME/.nvm/nvm.sh" ]] && source "$HOME/.nvm/nvm.sh"
  [[ -d "$HOME/.pyenv/bin" ]] && export PATH="$HOME/.pyenv/bin:$PATH" && eval "$(pyenv init -)"
  [[ -d "$HOME/.cargo/bin" ]] && export PATH="$HOME/.cargo/bin:$PATH"
}

# ── Gum bootstrap ─────────────────────────────────────────────────────────────
ensure_gum() {
  has gum && return 0

  log_info "Installing gum (TUI toolkit)…"

  if [[ "$PKG_MANAGER" == "apt" ]] && has curl && has gpg; then
    if sudo mkdir -p /etc/apt/keyrings \
      && curl -fsSL https://repo.charm.sh/apt/gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/charm.gpg \
      && echo "deb [signed-by=/etc/apt/keyrings/charm.gpg] https://repo.charm.sh/apt/ * *" | sudo tee /etc/apt/sources.list.d/charm.list >/dev/null \
      && sudo apt-get update -q \
      && sudo apt-get install -y gum; then
      log_success "gum installed"
      return 0
    fi
    log_warn "Apt install for gum failed, trying direct binary release"
  fi

  local GUM_VERSION="0.14.5"
  local arch
  arch=$(uname -m)
  case "$arch" in
    x86_64)  arch="x86_64" ;;
    aarch64) arch="arm64"  ;;
    armv7l)  arch="armv7"  ;;
    *)       log_warn "Unknown arch $arch — trying x86_64"; arch="x86_64" ;;
  esac

  local url="https://github.com/charmbracelet/gum/releases/download/v${GUM_VERSION}/gum_${GUM_VERSION}_Linux_${arch}.tar.gz"
  local tmp; tmp=$(mktemp -d)

  if curl -fsSL "$url" | tar -xz -C "$tmp"; then
    sudo mv "$tmp/gum" /usr/local/bin/gum
    sudo chmod +x /usr/local/bin/gum
    rm -rf "$tmp"
    log_success "gum installed"
  else
    log_error "Failed to install gum. Falling back to plain prompts."
    return 1
  fi
}
