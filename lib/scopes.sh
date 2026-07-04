#!/usr/bin/env bash
# Scope lookup helpers shared by the renderer and the installer.

set -euo pipefail

SCOPES_FILE="${SCOPES_FILE:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/scopes.txt}"

require_file() {
  if [ ! -f "$SCOPES_FILE" ]; then
    printf 'missing scopes file: %s\n' "$SCOPES_FILE" >&2
    return 1
  fi
}

scope_names() {
  require_file
  awk -F'|' '$1 !~ /^#/ && NF >= 3 { print $1 }' "$SCOPES_FILE"
}

scope_field() {
  local name="$1"
  local index="$2"
  require_file
  awk -F'|' -v want="$name" -v idx="$index" '
    $1 !~ /^#/ && NF >= 3 && $1 == want { print $idx; found = 1 }
    END { exit(found ? 0 : 1) }
  ' "$SCOPES_FILE"
}

validate_scope() {
  local name="$1"
  require_file
  awk -F'|' -v want="$name" '
    $1 !~ /^#/ && NF >= 3 && $1 == want { found = 1 }
    END { exit(found ? 0 : 1) }
  ' "$SCOPES_FILE"
}

scope_hint() {
  require_file
  printf 'Known scopes:\n'
  awk -F'|' '$1 !~ /^#/ && NF >= 3 { printf "  %-12s %s\n", $1, $2 }' "$SCOPES_FILE"
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  case "${1:-list}" in
    list) scope_hint ;;
    names) scope_names ;;
    check) shift; validate_scope "${1:-}" && printf 'known scope: %s\n' "$1" ;;
    *) printf 'usage: scopes.sh [list|names|check NAME]\n' >&2; exit 2 ;;
  esac
fi
