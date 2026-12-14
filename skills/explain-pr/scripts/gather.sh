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
# A section that cannot be filled holds one `status=<reason>` line:
# gh_error (a gh call failed), omitted (--no-diff), or in local mode
# local_branch_no_pr / gh_not_installed / gh_not_authenticated.
# If nothing can be gathered, the only output is `status=<reason>`:
# not_a_git_repo, gh_not_installed, gh_not_authenticated, pr_not_found,
# gh_error, no_base_branch, or no_changes (HEAD has nothing beyond base).
# Either way the script exits 0; bad usage exits 2.
#
# Text the PR author controls (description, comments, check names) is
# indented by two spaces. Commit lines start with a SHA, file rows with a
# number, and diff lines with a diff marker, so none can fake a header.
# `files` rows are `<added>\t<removed>\t<role>\t<path>`, where role is a
# path-based guess: core, supporting, database, tests, docs, or generated.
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
# Guess a file's role from its path. Most specific first.
role() {
  case "$1" in
    *package-lock.json|*yarn.lock|*pnpm-lock.yaml|*.lock|*.lockb|*go.sum|*.min.js|*.min.css|*.map|*.snap|*.pb.go|*_pb2.py|*.g.dart|*.generated.*|dist/*|*/dist/*|build/*|vendor/*|*/vendor/*|*generated/*) echo generated ;;
    test/*|*/test/*|tests/*|*/tests/*|*__tests__/*|spec/*|*/spec/*|e2e/*|*/e2e/*|*fixtures/*|*testdata/*|*.test.*|*.spec.*|*_test.*|test_*.py|*/test_*.py) echo tests ;;
    *migrations/*|*migrate/*|*alembic/*|*.sql|*.prisma|*schema.rb|*schema.graphql) echo database ;;
    *requirements*.txt|*CMakeLists.txt) echo supporting ;;
    *.md|*.mdx|*.rst|*.adoc|*.txt|docs/*|*/docs/*|LICENSE*|CHANGELOG*|CODEOWNERS|*/CODEOWNERS) echo docs ;;
    *.json|*.yml|*.yaml|*.toml|*.ini|*.cfg|*.xml|*.d.ts|*Dockerfile|*Makefile|.github/*|*/.github/*|*.config.*|config/*|*/config/*|types/*|*/types/*|utils/*|*/utils/*|helpers/*|*/helpers/*|*constants.*) echo supporting ;;
    *) echo core ;;
  esac
}
# Add the role column to `<added>\t<removed>\t<path>` rows; pass status= lines.
add_roles() {
  tab=$(printf '\t')
  while IFS="$tab" read -r added removed path; do
    case "$added" in status=*) echo "$added"; continue ;; esac
    printf '%s\t%s\t%s\t%s\n' "$added" "$removed" "$(role "$path")" "$path"
  done
}
# Run a gh/git command. On failure print `status=gh_error` instead of
# aborting, so one bad call never hides the remaining sections.
try() { if out=$("$@" 2>/dev/null); then printf '%s\n' "$out"; else echo "status=gh_error"; fi; }
# Same, for author-controlled text: indent output, but not the status line.
try_indent() { if out=$("$@" 2>/dev/null); then printf '%s\n' "$out" | indent; else echo "status=gh_error"; fi; }

# Inline review-thread comments live in the REST API, not `gh pr view`.
# Build the API path from the PR URL so it works for any repo and host.
inline_comments() {
  u=$(gh pr view ${ref:+"$ref"} --json url --jq .url) || return 1
  p=${u#https://}; host=${p%%/*}; p=${p#*/}
  owner=${p%%/*}; p=${p#*/}; repo=${p%%/*}; num=${p##*/}
  gh api --hostname "$host" --paginate "repos/$owner/$repo/pulls/$num/comments" --jq \
    '.[] | "[inline] \(.user.login) on \(.path):\(.line // .original_line // "?"): \(.body)"'
}

pr_mode() {
  ref="$1"
  section meta
  try gh pr view ${ref:+"$ref"} --json number,title,url,author,state,isDraft,baseRefName,headRefName \
    --template '#{{.number}} {{.title}}
url: {{.url}}
author: {{.author.login}}
state: {{.state}}{{if .isDraft}} (draft){{end}}
base: {{.baseRefName}} <- head: {{.headRefName}}
'
  section description
  try_indent gh pr view ${ref:+"$ref"} --json body --jq '.body'
  section comments
  try_indent gh pr view ${ref:+"$ref"} --json comments,reviews --jq \
    '(.comments[] | "[comment] \(.author.login): \(.body)"), (.reviews[] | select(.body != "") | "[review \(.state)] \(.author.login): \(.body)")'
  try_indent inline_comments
  section commits
  try gh pr view ${ref:+"$ref"} --json commits --jq '.commits[] | .oid[0:7] + " " + .messageHeadline'
  section checks
  # gh pr checks exits non-zero for failing/pending/no checks; keep going.
  { gh pr checks ${ref:+"$ref"} 2>&1 || true; } | indent
  section files
  try gh pr view ${ref:+"$ref"} --json files --jq '.files[] | "\(.additions)\t\(.deletions)\t\(.path)"' | add_roles
  section diff
  if [ "$NO_DIFF" -eq 1 ]; then echo "status=omitted"; else try gh pr diff ${ref:+"$ref"}; fi
}

local_mode() {
  base=""
  head_ref=$(git symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null || true)
  for b in $head_ref origin/main origin/master main master; do
    if git rev-parse -q --verify "$b^{commit}" >/dev/null 2>&1; then base="$b"; break; fi
  done
  [ -n "$base" ] || fatal no_base_branch
  [ -n "$(git rev-list -n 1 "$base..HEAD")" ] || fatal no_changes
  section meta
  echo "branch: $(git rev-parse --abbrev-ref HEAD)"
  echo "base: $base"
  for s in description comments; do section "$s"; echo "status=$NO_PR"; done
  section commits
  git log --oneline "$base..HEAD"
  section checks
  echo "status=$NO_PR"
  section files
  # Renames as delete + add, and raw paths, so each row is one real path.
  try git -c core.quotePath=false diff --no-renames --numstat "$base...HEAD" | add_roles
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
  if ! err=$(gh pr view "$TARGET" --json number 2>&1 >/dev/null); then
    case "$err" in
      *"Could not resolve"*|*"no pull requests found"*) fatal pr_not_found ;;
      *) fatal gh_error ;;
    esac
  fi
  pr_mode "$TARGET"
  exit 0
fi

git rev-parse --git-dir >/dev/null 2>&1 || fatal not_a_git_repo
# No PR data in local mode: say why, so a gh problem isn't read as "no PR".
if ! has gh; then NO_PR=gh_not_installed
elif ! gh auth status >/dev/null 2>&1; then NO_PR=gh_not_authenticated
elif gh pr view --json number >/dev/null 2>&1; then pr_mode ""; exit 0
else NO_PR=local_branch_no_pr
fi
local_mode
