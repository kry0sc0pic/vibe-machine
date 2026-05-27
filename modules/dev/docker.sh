#!/usr/bin/env bash
# modules/dev/docker.sh — Docker Engine + non-root post-install
source "$(dirname "${BASH_SOURCE[0]}")/../../../lib/utils.sh"

# ── Install ────────────────────────────────────────────────────────────────────
if ! already_installed "Docker" "docker"; then
  log_info "Installing Docker Engine via official convenience script…"
  curl -fsSL https://get.docker.com | sudo sh
  log_success "Docker installed: $(docker --version)"
fi

# ── Ensure Docker service is running ──────────────────────────────────────────
if ! sudo systemctl is-active docker &>/dev/null; then
  sudo systemctl enable --now docker
  log_success "Docker service enabled and started"
fi

# ── Non-root (Docker post-install) ────────────────────────────────────────────
# Determine which user should have docker access.
# After handle_root_user we are always non-root, but $USER is authoritative.
TARGET_USER="${USER:-$(id -un)}"

log_info "Configuring non-root Docker access for '$TARGET_USER'…"

# Create the docker group if it doesn't exist (the installer usually does this)
if ! getent group docker &>/dev/null; then
  sudo groupadd docker
  log_info "Created 'docker' group"
fi

# Add user to docker group
if id -nG "$TARGET_USER" | tr ' ' '\n' | grep -qx docker; then
  log_success "'$TARGET_USER' is already in the docker group"
else
  sudo usermod -aG docker "$TARGET_USER"
  log_success "Added '$TARGET_USER' to docker group"
fi

# ── Docker Compose plugin ──────────────────────────────────────────────────────
if ! docker compose version &>/dev/null 2>&1; then
  log_info "Installing Docker Compose plugin…"

  COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest \
    | grep '"tag_name"' | cut -d'"' -f4)
  COMPOSE_ARCH=$(uname -m)

  sudo mkdir -p /usr/local/lib/docker/cli-plugins
  sudo curl -fsSL \
    "https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}/docker-compose-linux-${COMPOSE_ARCH}" \
    -o /usr/local/lib/docker/cli-plugins/docker-compose
  sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

  log_success "Docker Compose: $(docker compose version)"
fi

# ── Activate group in current session ─────────────────────────────────────────
# The group membership takes full effect on next login.
# For the current shell we can switch the active group with 'newgrp docker',
# but that's interactive-only. Instead we verify via sg so subsequent steps
# in THIS script (e.g. twingate docker run) work without a re-login.
if ! sg docker -c "docker info" &>/dev/null 2>&1; then
  log_warn "Docker group not yet active in this shell session."
  log_warn "  → Run: newgrp docker   (or log out and back in)"
  log_warn "  → Subsequent commands in this session may still need sudo docker."
else
  log_success "Docker group active in current session ✓"
fi

log_success "Docker setup complete."
log_info "  Test with:  docker run --rm hello-world"
