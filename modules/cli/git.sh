#!/usr/bin/env bash
# modules/cli/git.sh — Git + global config
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

log_info "Ensuring git is installed…"
if ! has git; then
  pkg_install git
fi

log_success "Git $(git --version | awk '{print $3}')"

# Configure git globals
if [[ -n "${GIT_USER_NAME:-}" ]]; then
  git config --global user.name "$GIT_USER_NAME"
  log_success "git user.name = $GIT_USER_NAME"
fi

if [[ -n "${GIT_USER_EMAIL:-}" ]]; then
  git config --global user.email "$GIT_USER_EMAIL"
  log_success "git user.email = $GIT_USER_EMAIL"
fi

# Sensible global defaults
git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global core.autocrlf input
git config --global core.editor "vim"
git config --global color.ui auto
git config --global push.autoSetupRemote true

# git uncommit alias (soft reset — keeps changes staged)
git config --global alias.uncommit 'reset --soft HEAD~1'

log_success "Git configured. Alias added: git uncommit"
