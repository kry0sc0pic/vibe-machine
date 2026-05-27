#!/usr/bin/env bash
# ~/.aliases — vibe-machine shared aliases
# Sourced by .bashrc / .zshrc

# ── Git ────────────────────────────────────────────────────────────────────────
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gca='git commit --amend'
alias gp='git push'
alias gpl='git pull'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gl='git log --oneline --graph --decorate -20'
alias gd='git diff'
alias gds='git diff --staged'
alias grb='git rebase'
alias grbi='git rebase -i'
# Soft-reset last commit (keeps changes staged)
alias git-uncommit='git reset --soft HEAD~1'

# ── Docker ────────────────────────────────────────────────────────────────────
alias dk='docker'
alias dkc='docker compose'
alias dkps='docker ps'
alias dkpsa='docker ps -a'
alias dklogs='docker logs -f'

# ── Navigation ────────────────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ll='ls -la'
alias la='ls -A'

# ── Misc ──────────────────────────────────────────────────────────────────────
alias reload='exec $SHELL'
alias path='echo $PATH | tr ":" "\n"'
alias pubip='curl -s ifconfig.me'
