#!/usr/bin/env python3
"""voc-extract.py — surface high-frequency phrases from VoC source text.

Given a text file of reviews / call transcripts / support tickets / Reddit
threads / etc., extract the most frequent n-grams and surface verbatim
candidates the writer should consider reusing in copy.

Usage:
    scripts/voc-extract.py <file> [options]

Options:
    --min-n N        Minimum n-gram length (default: 2)
    --max-n N        Maximum n-gram length (default: 5)
    --top N          Top N n-grams to display per length (default: 20)
    --min-count N    Minimum occurrences to include (default: 3)
    --sentences      Also surface candidate verbatim sentences

The goal is *not* to do NLP. It's to surface raw frequent phrases so the
writer can confirm patterns and grab verbatims. Stdlib only.

Output goes to stdout. Pipe to a file if you want to save it:
    scripts/voc-extract.py reviews.txt > voc-frequencies.txt
"""

from __future__ import annotations

import argparse
import re
import sys
from collections import Counter
from typing import Iterable

# Stopwords for filtering trivial n-grams. Kept small / English-only.
# Add domain stopwords (company name, product name) via CLI in a future version.
STOPWORDS = {
    "a", "an", "the", "and", "or", "but", "if", "of", "to", "in", "on", "at",
    "for", "with", "by", "as", "is", "are", "was", "were", "be", "been",
    "being", "this", "that", "these", "those", "it", "its", "i", "we", "you",
    "your", "they", "them", "their", "he", "she", "his", "her", "have", "has",
    "had", "do", "does", "did", "will", "would", "can", "could", "should",
    "may", "might", "must", "shall", "from", "into", "than", "then", "so",
    "very", "just", "also", "not", "no", "yes", "but", "all", "any", "some",
    "more", "less", "much", "few", "many", "most", "such", "what", "which",
    "who", "whom", "whose", "when", "where", "why", "how", "there", "here",
    "out", "up", "down", "over", "under", "again", "further", "once",
}

TOKEN_RE = re.compile(r"\b[a-z][a-z0-9'-]{0,30}\b")


def tokenize(text: str) -> list[str]:
    """Lowercase + simple word tokenization. Stdlib only."""
    return TOKEN_RE.findall(text.lower())


def ngrams(tokens: list[str], n: int) -> Iterable[tuple[str, ...]]:
    if n <= 0 or len(tokens) < n:
        return
    for i in range(len(tokens) - n + 1):
        yield tuple(tokens[i : i + n])


def is_trivial_ngram(ng: tuple[str, ...]) -> bool:
    """Filter ngrams that are mostly stopwords or very short tokens."""
    non_stop = [w for w in ng if w not in STOPWORDS]
    if not non_stop:
        return True
    # If more than half are stopwords, skip
    if len(non_stop) < (len(ng) + 1) // 2:
        return True
    # Filter ngrams where every token is ≤2 chars (probably junk)
    if all(len(w) <= 2 for w in ng):
        return True
    return False


def split_sentences(text: str) -> list[str]:
    """Simple sentence splitter — punctuation-based, stdlib only."""
    # Replace common sentence terminators
    text = re.sub(r"\n+", " ", text)
    sentences = re.split(r"(?<=[.!?])\s+(?=[A-Z])", text)
    return [s.strip() for s in sentences if s.strip()]


def find_verbatim_candidates(
    sentences: list[str], top_ngrams: set[tuple[str, ...]], limit: int = 30
) -> list[str]:
    """Surface sentences that contain at least one top n-gram."""
    candidates = []
    seen = set()
    for s in sentences:
        # Sentence length filter: not too short, not too long
        if not (20 <= len(s) <= 200):
            continue
        words = tokenize(s)
        # Check if any top n-gram appears
        found = False
        for ng in top_ngrams:
            n = len(ng)
            for i in range(len(words) - n + 1):
                if tuple(words[i : i + n]) == ng:
                    found = True
                    break
            if found:
                break
        if found and s not in seen:
            seen.add(s)
            candidates.append(s)
            if len(candidates) >= limit:
                break
    return candidates


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract n-gram frequencies and verbatim candidates from VoC text.")
    parser.add_argument("file", help="Path to the input text file")
    parser.add_argument("--min-n", type=int, default=2, help="Minimum n-gram length (default: 2)")
    parser.add_argument("--max-n", type=int, default=5, help="Maximum n-gram length (default: 5)")
    parser.add_argument("--top", type=int, default=20, help="Top N n-grams to display per length (default: 20)")
    parser.add_argument("--min-count", type=int, default=3, help="Minimum occurrences to include (default: 3)")
    parser.add_argument("--sentences", action="store_true", help="Also surface candidate verbatim sentences")

    args = parser.parse_args()

    try:
        with open(args.file, encoding="utf-8") as f:
            text = f.read()
    except FileNotFoundError:
        sys.stderr.write(f"error: file not found: {args.file}\n")
        return 1
    except UnicodeDecodeError:
        sys.stderr.write(f"error: file is not UTF-8: {args.file}\n")
        return 1

    if not text.strip():
        sys.stderr.write("error: file is empty\n")
        return 1

    tokens = tokenize(text)
    if len(tokens) < args.max_n:
        sys.stderr.write(f"error: too few tokens ({len(tokens)}) for ngram length {args.max_n}\n")
        return 1

    print(f"VoC extract — {args.file}")
    print(f"Total words: {len(tokens):,}")
    print(f"Unique tokens: {len(set(tokens)):,}")
    print()

    # Collect top ngrams across all sizes for verbatim search later
    top_ngrams_all: set[tuple[str, ...]] = set()

    for n in range(args.min_n, args.max_n + 1):
        counter: Counter[tuple[str, ...]] = Counter()
        for ng in ngrams(tokens, n):
            if is_trivial_ngram(ng):
                continue
            counter[ng] += 1

        # Filter by min_count
        filtered = [(ng, c) for ng, c in counter.most_common(args.top * 2) if c >= args.min_count]
        filtered = filtered[: args.top]

        if not filtered:
            continue

        print(f"=== Top {n}-grams (min count {args.min_count}) ===")
        for ng, count in filtered:
            phrase = " ".join(ng)
            print(f"  {count:>4}  {phrase}")
            top_ngrams_all.add(ng)
        print()

    if args.sentences:
        sentences = split_sentences(text)
        verbatims = find_verbatim_candidates(sentences, top_ngrams_all, limit=30)
        if verbatims:
            print("=== Candidate verbatim sentences (containing top n-grams) ===")
            print("(Review and tag these per VoC swipe-file template — see references/voice-of-customer.md)")
            print()
            for i, s in enumerate(verbatims, start=1):
                print(f"  {i}. \"{s}\"")
            print()

    print("Done. Tag each verbatim with: Pain | Outcome | Objection | Switching trigger | Mechanism praise.")
    print("See references/voice-of-customer.md for the full mining playbook.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
