#!/usr/bin/env bash
# modules/cli/gh.sh — GitHub CLI
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

if already_installed "GitHub CLI" "gh"; then exit 0; fi

log_info "Installing GitHub CLI…"

case "$PKG_MANAGER" in
  apt)
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
    sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] \
      https://cli.github.com/packages stable main" \
      | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt-get update -q
    pkg_install gh
    ;;
  dnf|yum)
    sudo "$PKG_MANAGER" install -y 'dnf-command(config-manager)' 2>/dev/null || true
    sudo "$PKG_MANAGER" config-manager --add-repo https://cli.github.com/packages/rpm/gh-cli.repo
    pkg_install gh
    ;;
  *)
    log_warn "Installing gh via binary release…"
    local GH_VERSION
    GH_VERSION=$(curl -s https://api.github.com/repos/cli/cli/releases/latest | grep '"tag_name"' | cut -d'"' -f4 | tr -d v)
    local arch; arch=$(uname -m); [[ "$arch" == "x86_64" ]] && arch="amd64"
    local url="https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_${arch}.tar.gz"
    local tmp; tmp=$(mktemp -d)
    curl -fsSL "$url" | tar -xz -C "$tmp"
    sudo mv "$tmp/gh_${GH_VERSION}_linux_${arch}/bin/gh" /usr/local/bin/
    rm -rf "$tmp"
    ;;
esac

log_success "GitHub CLI installed: $(gh --version | head -1)"
log_warn "Authenticate with: gh auth login"
