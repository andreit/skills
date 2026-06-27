#!/usr/bin/env python3
"""char-count.py — per-platform character/word counter for marketing copy.

Reads text from stdin or a file, compares against the limits for the named
platform/field, and reports pass/warn/fail per line.

Usage:
    scripts/char-count.py <platform> [file]
    cat ad.txt | scripts/char-count.py google

Platforms (use one of these as the first arg):
    google             — RSA: aliased to google-headline; for descriptions, use google-description
    google-headline    — 30 chars
    google-description — 90 chars
    google-path        — 15 chars
    meta               — primary text: 125 visible / 3000 max (default)
    meta-primary       — 125 visible / 3000 max
    meta-headline      — 40 chars
    meta-description   — 30 chars
    linkedin-sponsored — 150 visible intro / 600 max
    linkedin-headline  — 70 chars
    linkedin-message-subject — 60 chars
    linkedin-message-body    — 1500 chars (aim < 500)
    x                  — 280 chars (tweet)
    x-card-headline    — 70 chars
    x-card-description — 200 chars
    tiktok             — 150 visible caption / 2200 max
    email-subject      — 60 chars (aim 4-7 words)
    email-preheader    — 80 chars
    aso-name           — 30 chars (Apple App name)
    aso-subtitle       — 30 chars (Apple subtitle)
    aso-keywords       — 100 chars total (Apple keywords field)
    aso-promo          — 170 chars (Apple promotional text)
    aso-description    — 4000 chars (both stores)
    play-short         — 80 chars (Google Play short description)
    meta-title         — 60 chars (SEO meta title)
    meta-description   — 160 chars (SEO meta description, conflicts with Meta ad)

Reads each non-empty line of input independently. Each line is treated as
a separate field value.

Exit code: 0 if all lines pass, 1 if any line fails.
"""

from __future__ import annotations

import sys
from typing import Optional

# (visible_limit, hard_limit) — None for hard_limit means single-limit field
LIMITS = {
    "google":                  (30,   None),    # alias for google-headline
    "google-headline":         (30,   None),
    "google-description":      (90,   None),
    "google-path":             (15,   None),
    "meta":                    (125,  3000),    # alias for meta-primary
    "meta-primary":            (125,  3000),
    "meta-headline":           (40,   None),
    "meta-description":        (30,   None),
    "linkedin-sponsored":      (150,  600),
    "linkedin-headline":       (70,   None),
    "linkedin-message-subject": (60,  None),
    "linkedin-message-body":   (500,  1500),    # aim for 500, hard limit 1500
    "x":                       (280,  None),
    "x-card-headline":         (70,   None),
    "x-card-description":      (200,  None),
    "tiktok":                  (150,  2200),
    "email-subject":           (60,   None),
    "email-preheader":         (80,   None),
    "aso-name":                (30,   None),
    "aso-subtitle":            (30,   None),
    "aso-keywords":            (100,  None),
    "aso-promo":               (170,  None),
    "aso-description":         (4000, None),
    "play-short":              (80,   None),
    "seo-meta-title":          (60,   None),
    "seo-meta-description":    (160,  None),
}


def usage() -> int:
    sys.stderr.write(__doc__)
    return 2


def read_input(path: Optional[str]) -> str:
    if path:
        with open(path, encoding="utf-8") as f:
            return f.read()
    return sys.stdin.read()


def main(argv: list[str]) -> int:
    if len(argv) < 2:
        return usage()

    platform = argv[1]
    if platform not in LIMITS:
        sys.stderr.write(f"error: unknown platform '{platform}'\n\n")
        return usage()

    visible_limit, hard_limit = LIMITS[platform]

    file_arg: Optional[str] = argv[2] if len(argv) >= 3 else None
    text = read_input(file_arg)

    lines = [ln for ln in text.splitlines() if ln.strip()]
    if not lines:
        sys.stderr.write("error: no non-empty lines in input\n")
        return 2

    print(f"Platform: {platform}")
    print(f"Visible limit: {visible_limit} chars" + (f"  ·  Hard limit: {hard_limit}" if hard_limit else ""))
    print()

    fail_count = 0
    warn_count = 0
    pass_count = 0

    for i, ln in enumerate(lines, start=1):
        ln_clean = ln.strip()
        chars = len(ln_clean)
        words = len(ln_clean.split())

        # Determine status
        if hard_limit is None:
            if chars > visible_limit:
                status = "FAIL"
                fail_count += 1
                reason = f"over {visible_limit}-char limit by {chars - visible_limit}"
            elif chars > visible_limit * 0.95:
                status = "WARN"
                warn_count += 1
                reason = f"within 5% of limit ({chars}/{visible_limit})"
            else:
                status = "PASS"
                pass_count += 1
                reason = f"{chars}/{visible_limit} chars"
        else:
            if chars > hard_limit:
                status = "FAIL"
                fail_count += 1
                reason = f"over hard limit ({chars}/{hard_limit})"
            elif chars > visible_limit:
                status = "WARN"
                warn_count += 1
                reason = f"over visible cutoff ({chars}/{visible_limit}) — body hidden behind 'See more'"
            else:
                status = "PASS"
                pass_count += 1
                reason = f"{chars}/{visible_limit} chars visible"

        # Email subject: also flag word count
        word_note = ""
        if platform == "email-subject":
            if words > 8:
                word_note = f"  ·  {words} words (aim 4–7)"
            else:
                word_note = f"  ·  {words} words"

        preview = ln_clean if len(ln_clean) <= 80 else ln_clean[:77] + "..."
        print(f"{status}  [{chars:>4}c {words:>3}w] {preview}{word_note}")
        if status != "PASS":
            print(f"        → {reason}")

    print()
    print(f"Summary: {pass_count} PASS, {warn_count} WARN, {fail_count} FAIL")

    return 1 if fail_count > 0 else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
