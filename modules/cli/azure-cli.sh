#!/usr/bin/env bash
# modules/cli/azure-cli.sh — Azure CLI
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

if already_installed "Azure CLI" "az"; then exit 0; fi

log_info "Installing Azure CLI…"
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

log_success "Azure CLI installed: $(az --version | head -1)"
log_warn "Authenticate with: az login"
