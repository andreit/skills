#!/usr/bin/env sh
# gather.sh — collect everything needed to explain a pull request.
#
# Usage: gather.sh [--no-diff] [<number>|<url>]
#
#   <number>|<url>  A GitHub PR. Read with the gh CLI.
#   (none)          The current branch. Uses its open PR if gh finds one,
#                   otherwise compares the branch against its base with git.
#   --no-diff       Skip the diff (overview first for large PRs).
#
# Output: sections in this order, each headed by `=== <name> ===`:
#   meta, description, comments, commits, checks, files, diff
# A section that cannot be filled holds one `status=<reason>` line.
# If nothing can be gathered, the only output is `status=<reason>`.
# Either way the script exits 0; bad usage exits 2.
#
# Text the PR author controls (description, comments, check names) is
# indented by two spaces. Commit lines start with a SHA, file rows with a
# number, and diff lines with a diff marker, so none can fake a header.
# `files` rows are `<added>\t<removed>\t<path>`.
# Read-only: runs only gh/git read commands and never prints tokens.

set -eu

usage() {
  echo "Usage: $0 [--no-diff] [<number>|<url>]" >&2
  exit 2
}

NO_DIFF=0
TARGET=""
for arg in "$@"; do
  case "$arg" in
    --no-diff) NO_DIFF=1 ;;
    -h|--help|-*) usage ;;
    *) [ -z "$TARGET" ] || usage; TARGET="$arg" ;;
  esac
done

section() { printf '=== %s ===\n' "$1"; }
fatal() { printf 'status=%s\n' "$1"; exit 0; }
has() { command -v "$1" >/dev/null 2>&1; }
# Author-controlled text is indented so it can never look like a
# `=== section ===` header or a `status=` line.
indent() { sed 's/^/  /'; }

pr_mode() {
  ref="$1"
  section meta
  gh pr view ${ref:+"$ref"} --json number,title,url,author,state,isDraft,baseRefName,headRefName \
    --template '#{{.number}} {{.title}}
url: {{.url}}
author: {{.author.login}}
state: {{.state}}{{if .isDraft}} (draft){{end}}
base: {{.baseRefName}} <- head: {{.headRefName}}
'
  section description
  gh pr view ${ref:+"$ref"} --json body --jq '.body' | indent
  section comments
  gh pr view ${ref:+"$ref"} --json comments,reviews --jq \
    '(.comments[] | "[comment] \(.author.login): \(.body)"), (.reviews[] | select(.body != "") | "[review \(.state)] \(.author.login): \(.body)")' | indent
  section commits
  gh pr view ${ref:+"$ref"} --json commits --jq '.commits[] | .oid[0:7] + " " + .messageHeadline'
  section checks
  # gh pr checks exits non-zero for failing/pending/no checks; keep going.
  { gh pr checks ${ref:+"$ref"} 2>&1 || true; } | indent
  section files
  gh pr view ${ref:+"$ref"} --json files --jq '.files[] | "\(.additions)\t\(.deletions)\t\(.path)"'
  section diff
  if [ "$NO_DIFF" -eq 1 ]; then echo "status=omitted"; else gh pr diff ${ref:+"$ref"}; fi
}

local_mode() {
  base=""
  head_ref=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)
  for b in $head_ref main master; do
    if git rev-parse -q --verify "$b^{commit}" >/dev/null 2>&1; then base="$b"; break; fi
  done
  [ -n "$base" ] || fatal no_base_branch
  section meta
  echo "branch: $(git rev-parse --abbrev-ref HEAD)"
  echo "base: $base"
  for s in description comments; do section "$s"; echo "status=local_branch_no_pr"; done
  section commits
  git log --oneline "$base..HEAD"
  section checks
  echo "status=local_branch_no_pr"
  section files
  git diff --numstat "$base...HEAD"
  section diff
  if [ "$NO_DIFF" -eq 1 ]; then echo "status=omitted"; else git diff "$base...HEAD"; fi
}

if [ -n "$TARGET" ]; then
  # A URL names its repo, so it works anywhere; a bare number needs a repo.
  case "$TARGET" in
    http*) ;;
    *) git rev-parse --git-dir >/dev/null 2>&1 || fatal not_a_git_repo ;;
  esac
  has gh || fatal gh_not_installed
  gh auth status >/dev/null 2>&1 || fatal gh_not_authenticated
  gh pr view "$TARGET" --json number >/dev/null 2>&1 || fatal pr_not_found
  pr_mode "$TARGET"
  exit 0
fi

git rev-parse --git-dir >/dev/null 2>&1 || fatal not_a_git_repo
if has gh && gh auth status >/dev/null 2>&1 &&
   gh pr view --json number >/dev/null 2>&1; then
  pr_mode ""
else
  local_mode
fi
