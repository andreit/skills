#!/usr/bin/env sh
# coverage.sh — list changed files that an explanation plan never mentions.
#
# Usage: coverage.sh <gather-output-file> <plan-file>
#
# Reads the `files` section of gather.sh output and checks that each path
# appears somewhere in the plan (a step, "Also in this PR", or "Skipped").
# Prints each missing path and exits 1, or prints `status=all_covered`
# and exits 0. If the `files` section holds a `status=` line instead of
# rows, prints it and exits 1: there is nothing to check against.
# Bad usage exits 2.

set -eu

[ $# -eq 2 ] && [ -r "$1" ] && [ -r "$2" ] || {
  echo "Usage: $0 <gather-output-file> <plan-file>" >&2
  exit 2
}

# ponytail: plain substring match, so `a.ts` counts as covered by `src/a.ts`.
missing=$(awk -F'\t' '
  /^=== / { in_files = ($0 == "=== files ===") ; next }
  in_files && /^status=/ { print; next }
  in_files && NF == 4 && $1 ~ /^([0-9]+|-)$/ { print $4 }
' "$1" | while IFS= read -r path; do
  case "$path" in (status=*) echo "$path"; continue ;; esac
  grep -qF -- "$path" "$2" || echo "$path"
done)

if [ -n "$missing" ]; then
  printf '%s\n' "$missing"
  exit 1
fi
echo "status=all_covered"
