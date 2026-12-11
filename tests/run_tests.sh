#!/usr/bin/env bash
# Exercises the scope helpers, the renderer, and the installer dry run.

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/scopes.sh
. "$ROOT/lib/scopes.sh"
set +e

PASS=0
FAIL=0

ok() { PASS=$((PASS + 1)); printf 'ok   %s\n' "$1"; }
no() { FAIL=$((FAIL + 1)); printf 'fail %s\n' "$1"; }

expect_success() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then ok "$label"; else no "$label"; fi
}

expect_failure() {
  local label="$1"
  shift
  if "$@" >/dev/null 2>&1; then no "$label"; else ok "$label"; fi
}

expect_contains() {
  local label="$1"
  local needle="$2"
  local haystack="$3"
  case "$haystack" in
    *"$needle"*) ok "$label" ;;
    *) no "$label" ;;
  esac
}

TEMPLATE="$ROOT/lib/template.sh"
INSTALL="$ROOT/install.sh"
LONG_SUBJECT="feat(cli): $(printf 'x%.0s' {1..80})"

expect_success "scope list has entries" scope_names
expect_contains "cli scope is listed" "cli" "$(scope_names)"
expect_success "known scope validates" validate_scope template
expect_failure "unknown scope is rejected" validate_scope nonsense

expect_contains "scope summary is readable" "template" "$(scope_field template 2)"
expect_contains "scope example is readable" "prefill" "$(scope_field template 3)"

expect_success "subject check passes" "$TEMPLATE" -m "feat(cli): add dry run"
expect_failure "period in subject is rejected" "$TEMPLATE" -m "feat(cli): add dry run."
expect_failure "long subject is rejected" "$TEMPLATE" -m "$LONG_SUBJECT"
expect_failure "unknown type is rejected" "$TEMPLATE" -m "nonsense(cli): add dry run"
expect_failure "empty subject is rejected" "$TEMPLATE" -m ""

expect_contains "render fills the scope" "docs" "$("$TEMPLATE" -s docs)"
expect_failure "render rejects unknown scope" "$TEMPLATE" -s nonsense
expect_failure "render rejects missing template" "$TEMPLATE" -t /nonexistent/file

expect_contains "dry run prints the command" "commit.template" "$("$INSTALL" --dry-run)"
expect_failure "bad flag is reported" "$INSTALL" --nope

printf '\n%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
