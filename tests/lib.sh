# lib.sh — shared helpers for tests/<skill>.sh. Source it, run checks, end with `finish`.
#
#   . "$(dirname "$0")/lib.sh"
#   expect     "<name>" <exit> "<exact output>" cmd args...
#   expect_has "<name>" <exit> "<text in output>" cmd args...   ("" checks the exit code only)
#   finish
#
# Provides $root (repo root) and $tmp (a scratch dir removed on exit).
# Commands run with stdout and stderr combined. Offline: gh tokens are unset.

set -eu
unset GH_TOKEN GITHUB_TOKEN GH_ENTERPRISE_TOKEN

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
fails=0
# The trap sets the exit code: under some sh builds an EXIT trap turns a
# `set -u` crash into exit 0. Anything short of `finish` with no failures fails.
result=1
trap 'rm -rf "$tmp"; exit "$result"' EXIT

run_cmd() { set +e; out=$("$@" 2>&1); code=$?; set -e; }

report() {
  printf 'FAIL %s: exit %s (want %s)\n--- got\n%s\n--- want\n%s\n' "$1" "$code" "$2" "$out" "$3"
  fails=$((fails + 1))
}

expect() {
  name=$1 want_code=$2 want=$3; shift 3
  run_cmd "$@"
  if [ "$code" != "$want_code" ] || [ "$out" != "$want" ]; then report "$name" "$want_code" "$want"; fi
}

expect_has() {
  name=$1 want_code=$2 want=$3; shift 3
  run_cmd "$@"
  if [ "$code" != "$want_code" ] || ! printf '%s\n' "$out" | grep -qF -- "$want"; then
    report "$name" "$want_code" "output containing: $want"
  fi
}

finish() { if [ "$fails" -eq 0 ]; then result=0; fi; }
