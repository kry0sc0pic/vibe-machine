#!/usr/bin/env bash
# modules/dev/playwright.sh — Playwright + Chromium (system-wide)
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

reload_path
require "node"

log_info "Installing Playwright CLI and Chromium browser…"

# Install Playwright CLI globally
npm install -g playwright

# Install Chromium + its system deps
PLAYWRIGHT_BROWSERS_PATH=/ms-playwright playwright install chromium --with-deps

# Make the browser path available globally
PLAYWRIGHT_SNIPPET='export PLAYWRIGHT_BROWSERS_PATH=/ms-playwright'
for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
  [[ -f "$rc" ]] || continue
  grep -q "PLAYWRIGHT_BROWSERS_PATH" "$rc" || echo "$PLAYWRIGHT_SNIPPET" >> "$rc"
done
export PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

log_success "Playwright installed: $(playwright --version)"
log_success "Chromium installed to /ms-playwright"
