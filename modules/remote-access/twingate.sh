#!/usr/bin/env bash
# modules/remote-access/twingate.sh — Twingate Connector
# Requires: docker
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

already_installed "Twingate connector" "twingate-connector" && exit 0

log_info "Installing Twingate Connector…"

# Twingate provides an install script that handles apt/rpm/etc.
curl -s https://binaries.twingate.com/connector/setup.sh | sudo bash

log_info "Twingate connector installed via package manager."
log_warn "To activate, run:  sudo twingate-connector setup"
log_warn "Or use the Docker-based connector (see: https://www.twingate.com/docs/connector)"

# Optional: show Docker-based approach if user prefers
log_info ""
log_info "Docker-based connector example:"
cat <<'DOCKER_EXAMPLE'
  docker run -d \
    --name twingate-connector \
    --restart unless-stopped \
    -e TWINGATE_NETWORK="<your-network-name>" \
    -e TWINGATE_ACCESS_TOKEN="<your-token>" \
    twingate/connector:1
DOCKER_EXAMPLE
