#!/usr/bin/env python3
"""tagline-score.py — heuristic 4U scoring for tagline candidates.

The 4U test (Mike McCarthy / AWAI): Useful, Urgent, Unique, Ultra-specific.
Aim for 3/4 on any shippable tagline.

Usage:
    scripts/tagline-score.py "tagline 1" "tagline 2" "tagline 3"
    scripts/tagline-score.py --file candidates.txt
    echo "Just do it." | scripts/tagline-score.py -

This is a *heuristic* scoring tool. Final judgement is human. The goal is to
catch the obviously weak candidates so the writer can focus review effort on
the contenders. Stdlib only.

Each tagline is scored 0/1 on each of:
    Useful           — Does it promise a benefit the reader wants?
                       Heuristic: contains a benefit verb or outcome noun.
    Urgent           — Is there a reason to read now, not later?
                       Heuristic: contains time / action / imperative cues.
    Unique           — Does it say something the competitor can't say?
                       Heuristic: contains a distinguishing word; weak if pure cliché.
    Ultra-specific   — Numbers, names, exact outcomes?
                       Heuristic: contains digits, named brands, or concrete nouns.

Total: 0–4. The human picks based on context.
"""

from __future__ import annotations

import argparse
import re
import sys

# Heuristic vocabularies.
BENEFIT_VERBS = {
    "save", "saves", "cut", "cuts", "boost", "boosts", "grow", "grows",
    "ship", "ships", "build", "builds", "find", "finds", "stop", "stops",
    "win", "wins", "earn", "earns", "make", "makes", "get", "gets",
    "scale", "scales", "lead", "leads", "do", "does", "deliver", "delivers",
    "fix", "fixes", "create", "creates", "discover", "discovers",
    "transform", "transforms", "love", "loves", "trust", "trusts",
    "drive", "drives", "achieve", "achieves", "reach", "reaches",
    "free", "freed", "frees", "automate", "automates",
}

OUTCOME_NOUNS = {
    "growth", "speed", "time", "money", "trust", "freedom", "control",
    "results", "performance", "savings", "revenue", "leads", "customers",
    "users", "scale", "productivity", "focus", "clarity", "confidence",
    "uptime", "security", "compliance", "insights", "decisions",
    "outcomes", "wins", "deals", "conversions", "engagement",
}

TIME_URGENCY = {
    "now", "today", "instantly", "immediately", "fast", "faster", "fastest",
    "minute", "minutes", "second", "seconds", "hour", "hours", "day", "days",
    "week", "weeks", "real-time", "live", "first",
}

# Imperative pattern at start of tagline = often Urgent
IMPERATIVE_START_RE = re.compile(
    r"^(do|just\s+do|get|stop|start|try|find|build|ship|make|fix|see|join|read|watch|sign|book|claim|grab|own|take|move|act|go|run|jump|skip|use|switch|own|cut|save|win)\b",
    re.IGNORECASE,
)

# Heavily clichéd words / phrases (lower Unique score if present)
CLICHE_TERMS = {
    "leading", "industry-leading", "world-class", "best-in-class",
    "cutting-edge", "revolutionary", "innovative", "next-gen", "next-generation",
    "premier", "premium", "synergy", "transformative", "disruptive",
    "groundbreaking", "game-changing", "seamless", "robust", "scalable",
    "powerful", "intelligent", "smart", "advanced", "comprehensive",
    "holistic", "end-to-end", "future of", "future-proof",
}

# Specificity signals
NUMBER_RE = re.compile(r"\d")

# Brand-like / capitalized noun patterns (proper-noun heuristic — bigram, etc.)
PROPER_NOUN_RE = re.compile(r"\b[A-Z][a-z]{2,}\b")

# Concrete-noun list (small, illustrative — extend as needed)
CONCRETE_NOUNS = {
    "code", "data", "cloud", "team", "teams", "customer", "customers",
    "user", "users", "site", "page", "app", "video", "audio", "image",
    "report", "dashboard", "invoice", "email", "message", "document",
    "file", "folder", "project", "task", "workflow", "pipeline",
    "kitchen", "office", "home", "shop", "store", "garage",
}


def score_useful(t: str, words_lc: set[str]) -> tuple[int, str]:
    if words_lc & BENEFIT_VERBS:
        return 1, "contains benefit verb"
    if words_lc & OUTCOME_NOUNS:
        return 1, "contains outcome noun"
    return 0, "no clear benefit / outcome word"


def score_urgent(t: str, words_lc: set[str]) -> tuple[int, str]:
    if IMPERATIVE_START_RE.match(t.strip()):
        return 1, "starts with imperative verb"
    if words_lc & TIME_URGENCY:
        return 1, "contains time / urgency word"
    return 0, "no urgency cue"


def score_unique(t: str, words_lc: set[str]) -> tuple[int, str]:
    cliche_hits = words_lc & CLICHE_TERMS
    if cliche_hits:
        return 0, f"contains cliché term(s): {', '.join(sorted(cliche_hits))}"
    # Multi-word cliché phrase check
    t_lc = t.lower()
    if "future of" in t_lc or "next generation" in t_lc:
        return 0, "contains generic 'future of' / 'next generation' phrasing"
    # Heuristic: shorter taglines with fewer common words are more unique
    if len(t.split()) <= 4:
        return 1, "concise, distinctive structure"
    return 1, "no cliché triggers"


def score_ultra_specific(t: str, words_lc: set[str]) -> tuple[int, str]:
    reasons = []
    if NUMBER_RE.search(t):
        reasons.append("contains digit")
    # Proper noun excluding common words at start
    proper_nouns = [
        n for n in PROPER_NOUN_RE.findall(t)
        if n.lower() not in {"the", "your", "our", "this", "that"}
    ]
    # Exclude first word from proper-noun count if it's just sentence-start capitalization
    words = t.split()
    if proper_nouns and words and proper_nouns[0] == words[0]:
        proper_nouns = proper_nouns[1:]
    if proper_nouns:
        reasons.append(f"contains specific named entity: {', '.join(proper_nouns)}")
    if words_lc & CONCRETE_NOUNS:
        reasons.append("contains concrete noun")
    if reasons:
        return 1, "; ".join(reasons)
    return 0, "no number / named entity / concrete noun"


def score_tagline(tagline: str) -> dict:
    t = tagline.strip().strip('"').strip("'")
    words = t.split()
    word_count = len(words)
    char_count = len(t)
    words_lc = {w.strip(".,!?;:").lower() for w in words}

    useful_s, useful_r = score_useful(t, words_lc)
    urgent_s, urgent_r = score_urgent(t, words_lc)
    unique_s, unique_r = score_unique(t, words_lc)
    specific_s, specific_r = score_ultra_specific(t, words_lc)

    total = useful_s + urgent_s + unique_s + specific_s

    return {
        "tagline": t,
        "chars": char_count,
        "words": word_count,
        "useful": (useful_s, useful_r),
        "urgent": (urgent_s, urgent_r),
        "unique": (unique_s, unique_r),
        "specific": (specific_s, specific_r),
        "total": total,
    }


def format_score(result: dict) -> str:
    lines = []
    lines.append(f"  Tagline:        {result['tagline']!r}  ({result['words']} words, {result['chars']} chars)")
    lines.append(f"  Useful (0/1):   {result['useful'][0]}  ·  {result['useful'][1]}")
    lines.append(f"  Urgent (0/1):   {result['urgent'][0]}  ·  {result['urgent'][1]}")
    lines.append(f"  Unique (0/1):   {result['unique'][0]}  ·  {result['unique'][1]}")
    lines.append(f"  Ultra-spec (0/1):{result['specific'][0]}  ·  {result['specific'][1]}")
    lines.append(f"  TOTAL:          {result['total']}/4")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description="Score tagline candidates on the 4U test.")
    parser.add_argument("taglines", nargs="*", help="Tagline candidates (each as a separate argument)")
    parser.add_argument("--file", help="Read taglines from a file, one per line")
    args = parser.parse_args()

    taglines: list[str] = []

    if args.file:
        try:
            with open(args.file, encoding="utf-8") as f:
                taglines.extend([ln.strip() for ln in f if ln.strip() and not ln.startswith("#")])
        except FileNotFoundError:
            sys.stderr.write(f"error: file not found: {args.file}\n")
            return 1

    if args.taglines:
        # Check for stdin marker
        if args.taglines == ["-"]:
            taglines.extend([ln.strip() for ln in sys.stdin if ln.strip()])
        else:
            taglines.extend(args.taglines)

    if not taglines:
        sys.stderr.write(__doc__)
        return 2

    results = [score_tagline(t) for t in taglines]

    # Sort by total desc
    results.sort(key=lambda r: r["total"], reverse=True)

    print("Tagline 4U Scoring (Useful / Urgent / Unique / Ultra-specific)")
    print("=" * 70)
    print()

    for r in results:
        print(format_score(r))
        print()

    # Summary
    print("=" * 70)
    print("Summary:")
    counts: dict[int, int] = {}
    for r in results:
        counts[r["total"]] = counts.get(r["total"], 0) + 1
    for score in sorted(counts.keys(), reverse=True):
        print(f"  {score}/4: {counts[score]} candidate(s)")

    print()
    print("Recommendation: ship candidates scoring 3/4 or higher. Re-write the rest.")
    print("Note: this is a heuristic. Final pick is a human judgement matched to brand voice.")

    return 0


if __name__ == "__main__":
    sys.exit(main())
