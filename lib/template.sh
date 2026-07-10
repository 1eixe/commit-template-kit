#!/usr/bin/env bash
# Renders the commit template and checks a subject line.

set -euo pipefail

LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scopes.sh
. "$LIB_DIR/scopes.sh"

MAX_SUBJECT=72
ALLOWED_TYPES="feat fix docs test refactor chore perf"
DEFAULT_TEMPLATE="$(cd "$LIB_DIR/.." && pwd)/.gitmessage"

usage() {
  cat <<'USAGE'
usage: template.sh [options]

  -t, --template FILE   template to render (default: ./.gitmessage)
  -s, --scope NAME      prefill a scope from config/scopes.txt
  -m, --subject TEXT    check a subject line instead of rendering
  -l, --list            print known scopes with summaries
  -h, --help            show this message
USAGE
}

check_subject() {
  local subject="$1"
  local kind

  if [ -z "$subject" ]; then
    printf 'subject is empty\n' >&2
    return 1
  fi

  if [ "${#subject}" -gt "$MAX_SUBJECT" ]; then
    printf 'subject is %d chars, limit is %d\n' "${#subject}" "$MAX_SUBJECT" >&2
    return 1
  fi

  case "$subject" in
    *.)
      printf 'subject ends with a period\n' >&2
      return 1
      ;;
  esac

  kind="${subject%%:*}"
  kind="${kind%%(*}"
  case " $ALLOWED_TYPES " in
    *" $kind "*) return 0 ;;
    *)
      printf 'unknown type: %s\n' "$kind" >&2
      return 1
      ;;
  esac
}

render_template() {
  local template="$1"
  local scope="$2"
  local hint

  if [ ! -f "$template" ]; then
    printf 'template not found: %s\n' "$template" >&2
    return 1
  fi

  if [ -n "$scope" ]; then
    if ! validate_scope "$scope"; then
      printf 'unknown scope: %s\n' "$scope" >&2
      return 1
    fi
    hint="$(scope_field "$scope" 2)"
  else
    hint="$(scope_hint)"
  fi

  awk -v scope="$scope" -v hint="$hint" '
    {
      line = $0
      gsub(/@SCOPE@/, scope, line)
      if (line ~ /@HINT@/) {
        sub(/@HINT@/, "", line)
        print line
        print hint
      } else {
        print line
      }
    }
  ' "$template"
}

main() {
  local template="$DEFAULT_TEMPLATE"
  local scope=""
  local subject=""
  local mode="render"

  while [ "$#" -gt 0 ]; do
    case "$1" in
      -t|--template)
        shift
        template="${1:-}"
        if [ -z "$template" ]; then
          usage >&2
          return 2
        fi
        ;;
      -s|--scope)
        shift
        scope="${1:-}"
        ;;
      -m|--subject)
        shift
        subject="${1:-}"
        mode="check"
        ;;
      -l|--list)
        scope_hint
        return 0
        ;;
      -h|--help)
        usage
        return 0
        ;;
      *)
        usage >&2
        return 2
        ;;
    esac
    shift
  done

  if [ "$mode" = "check" ]; then
    check_subject "$subject" || return 1
    printf 'ok: %s\n' "$subject"
    return 0
  fi

  render_template "$template" "$scope"
}

main "$@"
