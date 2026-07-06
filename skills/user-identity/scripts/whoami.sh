#!/usr/bin/env sh
# whoami.sh — resolve the current user across cheap, read-only sources.
#
# Subcommands:
#   os      OS user, home directory, uid
#   git     git author name + email (global scope, then falls back to repo scope)
#   github  GitHub login + host (via gh; may perform a network call)
#   all     everything above, in that order (default)
#
# Output format: one `key=value` line per fact. Missing tool or missing
# authentication is reported as `<source>.status=<reason>` and the script
# still exits 0 — the caller is expected to parse the status lines rather
# than rely on exit codes for individual dimensions.
#
# This script never prints secret values (tokens, passwords, keys). It only
# prints identifiers the user would recognize as their own name / login /
# email. Values are printed verbatim without shell interpretation.

set -eu

usage() {
  cat >&2 <<EOF
Usage: $0 [os|git|github|all]

  os      Print OS-level identity (user, home, uid).
  git     Print git author identity (global scope, then repo fallback).
  github  Print authenticated GitHub login and host (requires gh; network).
  all     Print all of the above in order (default).
EOF
  exit 2
}

# ---- helpers ----------------------------------------------------------------

# Emit a key=value line. Value is printed verbatim.
emit() {
  printf '%s=%s\n' "$1" "$2"
}

# True if a command is on PATH.
have() {
  command -v "$1" >/dev/null 2>&1
}

# ---- os ---------------------------------------------------------------------

do_os() {
  if have whoami; then
    _user="$(whoami 2>/dev/null || true)"
    if [ -n "$_user" ]; then
      emit os.user "$_user"
    else
      emit os.user.status unresolved
    fi
  else
    emit os.user.status not_installed
  fi

  if [ -n "${HOME:-}" ]; then
    emit os.home "$HOME"
  else
    emit os.home.status unset
  fi

  if have id; then
    _uid="$(id -u 2>/dev/null || true)"
    if [ -n "$_uid" ]; then
      emit os.uid "$_uid"
    else
      emit os.uid.status unresolved
    fi
  else
    emit os.uid.status not_installed
  fi
}

# ---- git --------------------------------------------------------------------

# Read a git config value. Prefers --global; falls back to plain (which picks
# up repo-local config when run inside a work tree). Prints nothing on miss.
git_config_value() {
  _key="$1"
  _val="$(git config --global --get "$_key" 2>/dev/null || true)"
  if [ -z "$_val" ]; then
    _val="$(git config --get "$_key" 2>/dev/null || true)"
  fi
  printf '%s' "$_val"
}

do_git() {
  if ! have git; then
    emit git.status not_installed
    return 0
  fi

  _name="$(git_config_value user.name)"
  _email="$(git_config_value user.email)"

  if [ -n "$_name" ]; then
    emit git.name "$_name"
  else
    emit git.name.status unset
  fi

  if [ -n "$_email" ]; then
    emit git.email "$_email"
  else
    emit git.email.status unset
  fi
}

# ---- github -----------------------------------------------------------------

do_github() {
  if ! have gh; then
    emit github.status not_installed
    return 0
  fi

  # gh auth status writes to stderr and exits non-zero when not logged in.
  if ! gh auth status >/dev/null 2>&1; then
    emit github.status not_authenticated
    return 0
  fi

  # Login: gh api user --jq .login is the authoritative round-trip.
  _login="$(gh api user --jq .login 2>/dev/null || true)"
  if [ -n "$_login" ]; then
    emit github.login "$_login"
  else
    emit github.login.status unresolved
  fi

  # Host: prefer explicit env, else parse from `gh auth status --active`.
  # The active-account output starts with a bare hostname on its own line.
  # We intentionally avoid printing tokens or scopes.
  if [ -n "${GH_HOST:-}" ]; then
    emit github.host "$GH_HOST"
  else
    _host="$(gh auth status --active 2>&1 | awk 'NR==1 && /^[A-Za-z0-9.-]+$/ {print; exit}')"
    if [ -z "$_host" ]; then
      # Fallback for older gh: parse the "Logged in to <host>" line.
      _host="$(gh auth status 2>&1 | awk '/Logged in to/ {print $5; exit}')"
    fi
    if [ -n "$_host" ]; then
      emit github.host "$_host"
    else
      emit github.host github.com
    fi
  fi
}

# ---- dispatch ---------------------------------------------------------------

cmd="${1:-all}"
case "$cmd" in
  os)      do_os ;;
  git)     do_git ;;
  github)  do_github ;;
  all)     do_os; do_git; do_github ;;
  -h|--help|help) usage ;;
  *) echo "unknown subcommand: $cmd" >&2; usage ;;
esac
