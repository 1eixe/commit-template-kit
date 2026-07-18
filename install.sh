#!/usr/bin/env bash
# Installs .gitmessage as the commit template for a repository or the user.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_PATH="$SCRIPT_DIR/.gitmessage"
BACKUP_PATH="$SCRIPT_DIR/.gitmessage.bak"
CONFIG_SCOPE="--local"
DRY_RUN=0
ACTION="install"

log() { printf '%s\n' "$*"; }
fail() { printf 'error: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'USAGE'
usage: install.sh [options]

  --local           set commit.template for this repository (default)
  --global          set commit.template for the current user
  --template PATH   template file to install (default: ./.gitmessage)
  --dry-run         print git commands without running them
  --uninstall       remove the commit.template setting
  -h, --help        show this message
USAGE
}

run_git() {
  if [ "$DRY_RUN" -eq 1 ]; then
    log "git $*"
    return 0
  fi
  git "$@"
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --local) CONFIG_SCOPE="--local" ;;
    --global) CONFIG_SCOPE="--global" ;;
    --template)
      shift
      [ "$#" -gt 0 ] || fail "--template needs a path"
      TEMPLATE_PATH="$1"
      ;;
    --dry-run) DRY_RUN=1 ;;
    --uninstall) ACTION="uninstall" ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
  esac
  shift
done

if [ "$CONFIG_SCOPE" = "--local" ]; then
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 \
    || fail "not inside a git work tree; use --global or run from a repository"
fi

current="$(git config "$CONFIG_SCOPE" --get commit.template || true)"

if [ "$ACTION" = "uninstall" ]; then
  if [ -z "$current" ]; then
    log "no commit.template set for $CONFIG_SCOPE"
    exit 0
  fi
  run_git config "$CONFIG_SCOPE" --unset commit.template
  log "removed commit.template ($current)"
  exit 0
fi

[ -f "$TEMPLATE_PATH" ] || fail "template not found: $TEMPLATE_PATH"

if [ -n "$current" ] && [ "$current" != "$TEMPLATE_PATH" ]; then
  printf '%s\n' "$current" > "$BACKUP_PATH"
  log "saved previous value to $BACKUP_PATH"
fi

run_git config "$CONFIG_SCOPE" commit.template "$TEMPLATE_PATH"
log "commit.template -> $TEMPLATE_PATH ($CONFIG_SCOPE)"
