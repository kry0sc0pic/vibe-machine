#!/usr/bin/env bash
# lib/user-setup.sh — root detection + non-root user bootstrap
# Sourced by setup.sh; called once at startup before module selection.
#
# Flow:
#   1. If EUID != 0  → return immediately, proceed as-is
#   2. If EUID == 0  → prompt for / accept a username, create it,
#                      wire up sudo + SSH, copy the repo, then
#                      exec sudo -u <user> to re-run setup as them.
#                      (exec replaces this process — nothing below it runs)

handle_root_user() {
  local username="$1"   # may be empty; we'll prompt
  shift
  local orig_args=("$@")  # original argv of setup.sh, forwarded on re-exec

  # ── Not root: nothing to do ────────────────────────────────────────────────
  [[ $EUID -ne 0 ]] && return 0

  log_warn "Detected root session."
  log_info "A non-root user should own the dev environment."

  # ── Resolve username ───────────────────────────────────────────────────────
  if [[ -z "$username" ]]; then
    if has gum; then
      username=$(gum input \
        --placeholder "devuser" \
        --value "devuser" \
        --prompt "  New username → ")
    else
      read -rp "  Create non-root user [devuser]: " username
      username="${username:-devuser}"
    fi
  fi

  [[ -z "$username" ]] && { log_error "Username cannot be empty."; exit 1; }

  log_section "Bootstrapping user: $username"

  # ── Create the OS account ──────────────────────────────────────────────────
  if id "$username" &>/dev/null; then
    log_success "User '$username' already exists — skipping creation"
  else
    useradd -m -s /bin/bash "$username"
    log_success "Created '$username'  (home: $(getent passwd "$username" | cut -d: -f6))"
  fi

  local user_home
  user_home=$(getent passwd "$username" | cut -d: -f6)

  # ── Sudo group membership ──────────────────────────────────────────────────
  # Debian/Ubuntu use 'sudo'; RHEL/Fedora/Arch use 'wheel'
  for grp in sudo wheel; do
    if getent group "$grp" &>/dev/null; then
      usermod -aG "$grp" "$username"
      log_success "Added '$username' → group '$grp'"
    fi
  done

  # Temporary NOPASSWD rule so the rest of setup can sudo without a password.
  # You can tighten or remove this file after setup completes.
  local sudoers_file="/etc/sudoers.d/99-vibe-machine-${username}"
  echo "$username ALL=(ALL) NOPASSWD:ALL" > "$sudoers_file"
  chmod 440 "$sudoers_file"
  log_success "Passwordless sudo rule → $sudoers_file"
  log_warn "  Remove or restrict this file once setup is complete."

  # ── SSH access ─────────────────────────────────────────────────────────────
  mkdir -p "$user_home/.ssh"
  chmod 700 "$user_home/.ssh"

  local auth_keys="$user_home/.ssh/authorized_keys"
  local keys_found=0

  # Copy root's authorized_keys (the key(s) you used to SSH in)
  if [[ -f /root/.ssh/authorized_keys && -s /root/.ssh/authorized_keys ]]; then
    cp /root/.ssh/authorized_keys "$auth_keys"
    keys_found=1
    log_success "Copied /root/.ssh/authorized_keys → $auth_keys"
  fi

  # Also append any id_*.pub files present in root's .ssh
  for pubkey in /root/.ssh/id_*.pub; do
    [[ -f "$pubkey" ]] || continue
    cat "$pubkey" >> "$auth_keys"
    keys_found=1
    log_info "  Appended $(basename "$pubkey")"
  done

  if [[ $keys_found -eq 0 ]]; then
    touch "$auth_keys"
    log_warn "No SSH public keys found under /root/.ssh/"
    log_warn "  → Add your public key to: $auth_keys"
  fi

  chmod 600 "$auth_keys"
  chown -R "$username:$username" "$user_home/.ssh"

  # If sshd_config has an explicit AllowUsers directive, add our user to it.
  # Most default configs do NOT have this, so this is a no-op in the common case.
  local sshd_conf="/etc/ssh/sshd_config"
  if [[ -f "$sshd_conf" ]] && grep -qE "^AllowUsers " "$sshd_conf"; then
    if ! grep -qE "^AllowUsers.*\b${username}\b" "$sshd_conf"; then
      sed -i "s/^AllowUsers /AllowUsers ${username} /" "$sshd_conf"
      log_info "Added '$username' to AllowUsers in $sshd_conf"
    fi
  fi

  # Reload sshd so any config change takes effect
  systemctl reload sshd 2>/dev/null || \
  systemctl reload ssh  2>/dev/null || \
  service   sshd reload 2>/dev/null || \
  service   ssh  reload 2>/dev/null || \
  true

  log_success "SSH access preserved for '$username'"

  # ── Copy vibe-machine repo into the new user's home ────────────────────────
  local repo_dest="$user_home/vibe-machine"
  if [[ ! -d "$repo_dest" ]]; then
    cp -r "$SCRIPT_DIR" "$repo_dest"
  fi
  chown -R "$username:$username" "$repo_dest"
  log_success "Repo copied → $repo_dest"

  # ── Hand-off summary ───────────────────────────────────────────────────────
  echo ""
  log_success "User '$username' is ready."
  log_info "  SSH in as: ssh ${username}@<this-host>"
  log_info "  Home dir:  $user_home"
  echo ""
  log_section "Re-running setup as '$username'…"
  echo ""
  sleep 1   # brief pause so the operator can read the above

  # ── Re-exec as the new user ────────────────────────────────────────────────
  # Strip --new-user <value> from the forwarded args so it doesn't loop.
  local filtered=()
  local skip=0
  for arg in "${orig_args[@]}"; do
    if [[ $skip -eq 1 ]]; then skip=0; continue; fi
    if [[ "$arg" == "--new-user" ]]; then skip=1; continue; fi
    filtered+=("$arg")
  done

  exec sudo -u "$username" bash "$repo_dest/setup.sh" "${filtered[@]}"
  # exec replaces this process; anything after this line never runs.
}
