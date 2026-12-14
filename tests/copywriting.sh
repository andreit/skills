#!/usr/bin/env sh
# Script tests for copywriting. Run by scripts/lint.sh from the repo root. Offline.
# shellcheck source-path=SCRIPTDIR source=lib.sh
. "$(dirname "$0")/lib.sh"
s="$root/skills/copywriting/scripts"
cd "$tmp" || exit 1

# new-asset.sh: scaffolds into the cwd, refuses to overwrite, rejects unknown kinds
expect_has "new-asset: creates brief" 0 "Created: brief-spring-launch.md" "$s/new-asset.sh" brief "Spring Launch"
expect_has "new-asset: title replaces placeholder" 0 "# Spring Launch" head -1 brief-spring-launch.md
expect_has "new-asset: no overwrite" 1 "refusing to overwrite" "$s/new-asset.sh" brief "Spring Launch"
expect_has "new-asset: unknown kind" 2 "unknown kind 'bogus'" "$s/new-asset.sh" bogus

# brief-check.sh: the scaffolded brief passes; an empty brief fails on missing sections
printf '# Empty\n' > empty.md
expect_has "brief-check: scaffolded brief passes" 0 "0 FAIL" "$s/brief-check.sh" brief-spring-launch.md
expect_has "brief-check: empty brief fails" 1 "Asset/Channel section missing" "$s/brief-check.sh" empty.md
expect_has "brief-check: missing file" 1 "file not found" "$s/brief-check.sh" nope.md

# copy-check.sh: banned superlatives, lazy CTAs and !!! fail; clean copy with a CTA passes
printf '# Invoices\n\nWorld-class, best-in-class invoicing!!!\n\n[Click here]\n' > slop.md
printf '# Invoices\n\nSend invoices in two clicks.\n\n**Start your free trial**\n' > clean.md
expect_has "copy-check: world-class" 1 "'world-class'" "$s/copy-check.sh" slop.md
expect_has "copy-check: lazy CTA" 1 "lazy CTA 'click here'" "$s/copy-check.sh" slop.md
expect_has "copy-check: !!!" 1 "multiple !/?" "$s/copy-check.sh" slop.md
expect_has "copy-check: missing file" 1 "file not found" "$s/copy-check.sh" nope.md
expect_has "copy-check: capitalised CTA counts" 0 "Summary: 1 PASS, 0 WARN, 0 FAIL" "$s/copy-check.sh" clean.md

# char-count.py: limits per platform
printf 'Short headline\nThis headline is far too long for Google ads RSA\n' > heads.txt
expect_has "char-count: over limit fails" 1 "over 30-char limit by 18" "$s/char-count.py" google-headline heads.txt
expect_has "char-count: summary" 1 "Summary: 1 PASS, 0 WARN, 1 FAIL" "$s/char-count.py" google-headline heads.txt
expect_has "char-count: unknown platform" 2 "unknown platform 'nope'" "$s/char-count.py" nope heads.txt

# tagline-score.py: a specific, urgent benefit scores 4/4; a vague claim scores 1/4
expect_has "tagline: strong" 0 "4/4: 1 candidate(s)" "$s/tagline-score.py" "Save 3 hours a week on invoices, starting today"
expect_has "tagline: weak" 0 "1/4: 1 candidate(s)" "$s/tagline-score.py" "The best solution"

# voc-extract.py: repeated phrases surface with counts
printf 'The setup was painless and fast.\nSetup was painless, honestly.\nI loved how painless setup was.\nSupport answered in minutes.\n' > voc.txt
expect_has "voc: 2-gram count" 0 "     3  setup was" "$s/voc-extract.py" voc.txt --min-count 2
expect_has "voc: missing file" 1 "file not found: nope.txt" "$s/voc-extract.py" nope.txt
expect_has "voc: 3-gram" 0 "     2  setup was painless" "$s/voc-extract.py" voc.txt --min-count 2

finish
