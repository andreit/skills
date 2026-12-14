#!/usr/bin/env sh
# Script tests for market-research. Run by scripts/lint.sh from the repo root. Offline.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"
s="$root/skills/market-research/scripts"
cd "$tmp" || exit 1

# sample-size.py: textbook values for proportions at 95% CL, p = 0.5
expect_has "sample-size: n for ±5%" 0 "required n    = 385" "$s/sample-size.py" --moe 0.05
expect_has "sample-size: n for ±3%" 0 "required n    = 1068" "$s/sample-size.py" --moe 0.03
expect_has "sample-size: FPC shrinks n" 0 "required n    = 278" "$s/sample-size.py" --moe 0.05 --population 1000
expect_has "sample-size: MoE for n=400" 0 "±4.90%" "$s/sample-size.py" --moe-from-n --n 400
expect_has "sample-size: MoE out of range" 2 "" "$s/sample-size.py" --moe 2

# new-artifact.sh: scaffolds into the cwd, refuses to overwrite, rejects unknown kinds
expect_has "new-artifact: creates brief" 0 "Created: brief-q3-study.md" "$s/new-artifact.sh" brief "Q3 Study"
expect_has "new-artifact: no overwrite" 1 "" "$s/new-artifact.sh" brief "Q3 Study"
expect_has "new-artifact: unknown kind" 2 "" "$s/new-artifact.sh" bogus
expect_has "new-artifact: survey" 0 "Created: survey.md" "$s/new-artifact.sh" survey

# brief-check.sh / survey-check.sh: empty input fails; the survey template passes
printf '# Empty\n' > empty.md
expect_has "brief-check: empty brief fails" 1 "FAIL" "$s/brief-check.sh" empty.md
expect_has "survey-check: empty fails" 1 "FAIL" "$s/survey-check.sh" empty.md
expect_has "survey-check: template passes" 0 "0 FAIL" "$s/survey-check.sh" survey.md

# survey-check.sh: a leading question is flagged (a WARN, not a FAIL)
printf '# Survey\n\nYou can opt out at any time. Prefer not to say is always an option.\n\nQ1. Don'"'"'t you agree our app is amazing?\n' > leading.md
expect_has "survey-check: leading question warns" 0 "WARN  1 line(s) contain leading phrasing" "$s/survey-check.sh" leading.md

finish
