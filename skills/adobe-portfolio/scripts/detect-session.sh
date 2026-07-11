#!/usr/bin/env sh
# detect-session.sh — read-only preflight for Adobe Portfolio automation.
#
# Adobe Portfolio has no API/CLI/MCP; this skill drives the GUI editor in a
# browser the user is already signed in to. This script performs a lightweight,
# read-only preflight and prints STATUS ONLY. It never reads, stores, prints, or
# transmits any credentials, cookies, or session tokens.
#
# What it does:
#   - Prints the dashboard URL to open in the controlled browser.
#   - Checks that portfolio.adobe.com is reachable over the network (does NOT
#     authenticate and cannot see your session from the shell).
#   - Reminds you that the actual auth check is: open the dashboard in the
#     browser tool and confirm it does NOT redirect to a sign-in screen.
#
# Exit codes:
#   0 - dashboard host reachable (network OK); verify auth in the browser
#   2 - dashboard host not reachable (network/DNS issue)

set -eu

DASHBOARD_URL="https://portfolio.adobe.com/sites"
HOST="portfolio.adobe.com"

echo "Adobe Portfolio — session preflight (read-only, no secrets accessed)"
echo
echo "Dashboard URL:   $DASHBOARD_URL"
echo "Editor entry:    open a site from the dashboard to load the editor"
echo

reachable=1
if command -v curl >/dev/null 2>&1; then
  # -I: headers only; -s silent; -m timeout. We only look at reachability,
  # never response bodies, cookies, or auth state.
  if curl -sI -m 10 "https://$HOST" >/dev/null 2>&1; then
    reachable=0
  fi
elif command -v ping >/dev/null 2>&1; then
  if ping -c 1 -t 5 "$HOST" >/dev/null 2>&1; then
    reachable=0
  fi
fi

if [ "$reachable" -eq 0 ]; then
  echo "Network:         $HOST is reachable."
else
  echo "Network:         could NOT reach $HOST — check connectivity."
fi

echo
echo "Auth check (do this in the browser tool, NOT here):"
echo "  1. Navigate to $DASHBOARD_URL in the controlled browser."
echo "  2. Wait for it to load."
echo "  3. If it shows the sites dashboard  -> you are signed in; proceed."
echo "     If it redirects to an Adobe sign-in screen -> STOP and ask the user"
echo "     to sign in themselves, then resume. Never enter credentials."
echo
echo "Reminder: never publish, unpublish, or delete without explicit user consent."

[ "$reachable" -eq 0 ] || exit 2
exit 0
