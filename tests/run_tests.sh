#!/usr/bin/env bash
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UP="$ROOT/bin/tmux-up"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

pass=0
fail=0

ok() { pass=$((pass + 1)); printf 'ok   %s\n' "$1"; }
no() { fail=$((fail + 1)); printf 'FAIL %s\n' "$1"; }

expect_contains() {
  # expect_contains <label> <haystack> <needle>
  case "$2" in
    *"$3"*) ok "$1" ;;
    *) no "$1" ;;
  esac
}

expect_status() {
  # expect_status <label> <expected> <command...>
  local label="$1" want="$2" got
  shift 2
  "$@" >/dev/null 2>&1
  got=$?
  if [ "$got" -eq "$want" ]; then ok "$label"; else no "$label (got $got)"; fi
}

out="$("$UP" --dry-run)"
expect_contains "default session name" "$out" "tmux new-session -d -s work"
expect_contains "first window renamed" "$out" "tmux rename-window -t work:0 editor"
expect_contains "second window created" "$out" "tmux new-window -t work -n tests"

out="$("$UP" --file "$ROOT/sessions/ssh.yaml" --session lab --dry-run)"
expect_contains "override wins" "$out" "tmux new-session -d -s lab"
expect_contains "ssh window present" "$out" "ssh bastion"

out="$("$UP" --list)"
expect_contains "lists default layout" "$out" "layouts"
expect_contains "lists ssh sessions" "$out" "sessions"

expect_status "missing file exits 2" 2 "$UP" --file "$TMP/nope.yaml" --dry-run
expect_status "unknown flag exits 2" 2 "$UP" --nope

printf '# note\nsession: mini\nroot: /tmp\nwindows:\n  - one: echo hi\n' > "$TMP/mini.yaml"
out="$("$UP" --file "$TMP/mini.yaml" --dry-run)"
expect_contains "custom session" "$out" "tmux new-session -d -s mini"
expect_contains "custom command" "$out" "echo hi"

for script in "$UP" "$ROOT"/lib/*.sh; do
  if bash -n "$script"; then ok "syntax $script"; else no "syntax $script"; fi
done

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
