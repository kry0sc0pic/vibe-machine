#!/usr/bin/env bash
# modules/cli/aws-cli.sh — AWS CLI v2
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

if already_installed "AWS CLI" "aws"; then exit 0; fi

log_info "Installing AWS CLI v2…"

local arch; arch=$(uname -m)
case "$arch" in
  x86_64)  arch="x86_64" ;;
  aarch64) arch="aarch64" ;;
  *)       log_error "Unsupported architecture: $arch"; exit 1 ;;
esac

local tmp; tmp=$(mktemp -d)
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${arch}.zip" -o "$tmp/awscliv2.zip"
pkg_install unzip 2>/dev/null || true
unzip -q "$tmp/awscliv2.zip" -d "$tmp"
sudo "$tmp/aws/install"
rm -rf "$tmp"

log_success "AWS CLI installed: $(aws --version)"
log_warn "Configure with: aws configure"
