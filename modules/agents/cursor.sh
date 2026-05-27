#!/usr/bin/env bash
# modules/agents/cursor.sh — Cursor IDE CLI / server mode
# On headless remote VMs, Cursor is used via SSH remote extension from a local Cursor client.
# This installs the `cursor` CLI and sets up server-side components.
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

reload_path

log_info "Setting up Cursor for remote SSH access…"

# Cursor CLI (provides `cursor` command for project-level ops)
if ! already_installed "Cursor CLI" "cursor"; then
  # Cursor provides an AppImage for Linux + a CLI installer
  CURSOR_APPIMAGE_URL="https://downloader.cursor.sh/linux/appImage/x64"
  INSTALL_DIR="$HOME/.local/bin"
  mkdir -p "$INSTALL_DIR"

  log_info "Downloading Cursor AppImage…"
  curl -fsSL "$CURSOR_APPIMAGE_URL" -o "$INSTALL_DIR/cursor-ide.AppImage"
  chmod +x "$INSTALL_DIR/cursor-ide.AppImage"

  # Create a thin wrapper that runs the AppImage with --no-sandbox (needed in containers)
  cat > "$INSTALL_DIR/cursor" <<'EOF'
#!/usr/bin/env bash
exec "$HOME/.local/bin/cursor-ide.AppImage" --no-sandbox "$@"
EOF
  chmod +x "$INSTALL_DIR/cursor"
  add_to_shell 'export PATH="$HOME/.local/bin:$PATH"'
fi

log_success "Cursor ready."
log_warn "For full SSH remote development, open Cursor locally and connect via Remote-SSH extension."
log_warn "Ensure port 22 is open on this VM and your SSH key is authorized."
