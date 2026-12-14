#!/usr/bin/env sh
# Script tests for explain-pr. Run by scripts/lint.sh from the repo root.
# Uses fixture files and a throwaway git repo, never the network.
set -eu

# Offline: no gh credentials, fixed git identity.
unset GH_TOKEN GITHUB_TOKEN GH_ENTERPRISE_TOKEN
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com

scripts="$(cd "$(dirname "$0")/.." && pwd)/skills/explain-pr/scripts"
tmp=$(mktemp -d)
# The trap sets the exit code: under some sh builds an EXIT trap turns a
# `set -u` crash into exit 0. Anything short of reaching the end fails.
result=1
trap 'rm -rf "$tmp"; exit "$result"' EXIT
fails=0

# expect <name> <expected-exit> <expected-output> <cmd...>
expect() {
  name=$1 want_code=$2 want_out=$3; shift 3
  set +e; out=$("$@" 2>&1); code=$?; set -e
  if [ "$code" != "$want_code" ] || [ "$out" != "$want_out" ]; then
    printf 'FAIL %s: exit %s (want %s)\n--- got\n%s\n--- want\n%s\n' "$name" "$code" "$want_code" "$out" "$want_out"
    fails=$((fails + 1))
  fi
}

tab=$(printf '\t')
printf '=== files ===\n1\t0\tcore\tsrc/a.ts\n2\t1\ttests\tsrc/a.test.ts\n=== diff ===\n' > "$tmp/g.txt"
printf '=== files ===\nstatus=gh_error\n=== diff ===\n' > "$tmp/err.txt"
printf '=== files ===\n1\t0\tcore\tsrc/a.ts\n  x\ty\tz\tfake/injected\n=== diff ===\n' > "$tmp/inj.txt"
printf 'Step 1: src/a.ts\n' > "$tmp/partial.txt"
printf 'Step 1: src/a.ts\nAlso: src/a.test.ts\n' > "$tmp/full.txt"

# coverage.sh
expect "coverage: all covered" 0 "status=all_covered" "$scripts/coverage.sh" "$tmp/g.txt" "$tmp/full.txt"
expect "coverage: lists missing file" 1 "src/a.test.ts" "$scripts/coverage.sh" "$tmp/g.txt" "$tmp/partial.txt"
expect "coverage: failed fetch is not a pass" 1 "status=gh_error" "$scripts/coverage.sh" "$tmp/err.txt" "$tmp/full.txt"
expect "coverage: indented author text is not a file" 0 "status=all_covered" "$scripts/coverage.sh" "$tmp/inj.txt" "$tmp/partial.txt"

# gather.sh, local mode: roles, renames as delete + add, raw non-ASCII paths
repo="$tmp/repo"
git init -q -b main "$repo"
(
  cd "$repo"
  git commit -q --allow-empty -m init
  echo a > old.txt
  git add . && git commit -q -m base
  git update-ref refs/remotes/origin/main HEAD
  git checkout -q -b feat
  git mv old.txt new.txt
  mkdir -p docs db/migrations src
  echo b > "docs/café.md"; echo c > db/migrations/001.sql; echo d > src/app.py; echo e > package-lock.json
  git add . && git commit -q -m change
)
files=$(cd "$repo" && GH_CONFIG_DIR="$tmp/nogh" "$scripts/gather.sh" --no-diff \
  | sed -n '/^=== files ===$/,/^=== diff ===$/p' | grep -v '^===' | cut -f3,4 | sort)
want=$(printf 'database%sdb/migrations/001.sql\ndocs%sdocs/café.md\ndocs%snew.txt\ndocs%sold.txt\ngenerated%spackage-lock.json\ncore%ssrc/app.py\n' \
  "$tab" "$tab" "$tab" "$tab" "$tab" "$tab" | sort)
expect "gather: local files rows" 0 "$want" printf '%s\n' "$files"

[ "$fails" -eq 0 ] && result=0
