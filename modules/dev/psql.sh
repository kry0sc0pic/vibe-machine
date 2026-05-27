#!/usr/bin/env bash
# modules/dev/psql.sh — PostgreSQL client tools (psql, pg_dump, etc.)
source "$(dirname "${BASH_SOURCE[0]}")/../../lib/utils.sh"

if already_installed "psql" "psql"; then exit 0; fi

log_info "Installing PostgreSQL client…"

case "$PKG_MANAGER" in
  apt)
    # Use PostgreSQL apt repo for latest client
    sudo install -d /usr/share/postgresql-common/pgdg
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc \
      | sudo gpg --dearmor -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.gpg

    . /etc/os-release
    echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.gpg] \
      https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" \
      | sudo tee /etc/apt/sources.list.d/pgdg.list > /dev/null

    sudo apt-get update -q
    pkg_install postgresql-client
    ;;
  dnf|yum)
    pkg_install postgresql
    ;;
  *)
    pkg_install postgresql-client 2>/dev/null || pkg_install postgresql
    ;;
esac

log_success "psql installed: $(psql --version)"
