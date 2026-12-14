#!/usr/bin/env sh
# Script tests for figma. Run by scripts/lint.sh from the repo root. Offline.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"
s="$root/skills/figma/scripts"

# figma_api.py ships its own offline self-test.
expect "figma_api: self-test" 0 "self-test: ok" "$s/figma_api.py" --self-test

# detect.sh: reports a token by name and never prints its value.
expect_has "detect: token name" 0 "env: FIGMA_TOKEN set" \
  env -i PATH="$PATH" HOME="$tmp" FIGMA_TOKEN=not-a-real-value-7f3a sh "$s/detect.sh"
run_cmd env -i PATH="$PATH" HOME="$tmp" FIGMA_TOKEN=not-a-real-value-7f3a sh "$s/detect.sh"
case "$out" in *not-a-real-value-7f3a*) report "detect: value never printed" 0 "no token value" ;; esac

finish
