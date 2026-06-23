#!/usr/bin/env python3
"""backlog-prioritize.py — re-rank a Markdown backlog table.

Reads a Markdown table from stdin (or a file passed as argument). Re-emits it
ranked by RICE score (default) or MoSCoW priority (--moscow). Writes the
ranked table to stdout.

RICE expectations:
  Columns named (case-insensitive): Item, Reach, Impact, Confidence, Effort.
  Additional columns are preserved and re-emitted in input order.
  Confidence may be given as a percent ("80%"), a fraction ("0.8"), or a
  number ≤ 1.

  Score = (Reach * Impact * Confidence) / Effort
  Ranked descending by Score; ties broken by Effort ascending.

MoSCoW expectations:
  Columns named (case-insensitive): Item, Priority.
  Priority values: Must, Should, Could, Won't (any "won't" variant).
  Ranked Must > Should > Could > Won't; within a band, preserve input order.

Usage:
  cat backlog.md | scripts/backlog-prioritize.py
  scripts/backlog-prioritize.py backlog.md
  scripts/backlog-prioritize.py --moscow backlog.md

Exit codes:
  0 on success
  1 on malformed input (no table / missing required columns)
  2 on usage error
"""
from __future__ import annotations

import argparse
import re
import sys
from typing import Iterable


RICE_REQUIRED = {"item", "reach", "impact", "confidence", "effort"}
MOSCOW_REQUIRED = {"item", "priority"}
MOSCOW_ORDER = {"must": 0, "should": 1, "could": 2, "won't": 3, "wont": 3, "will not": 3}


def parse_number(s: str) -> float:
    """Parse a number from a cell. Accepts '1,200', '80%', '0.8', ' 3 ', etc."""
    s = s.strip().replace(",", "")
    if s.endswith("%"):
        return float(s[:-1]) / 100.0
    return float(s)


def parse_confidence(s: str) -> float:
    """Parse a confidence cell. Anything > 1 is treated as a percent."""
    v = parse_number(s)
    if v > 1.0:
        v = v / 100.0
    if v <= 0:
        raise ValueError(f"confidence must be > 0 (got {s!r})")
    return v


def find_table(lines: list[str]) -> tuple[int, int]:
    """Find the first GFM table block. Returns (header_line_idx, last_data_idx).

    A table is: a line of pipes ('| col | col |'), the next line a separator
    ('|---|---|'), then ≥1 data rows starting with '|'. Allows leading
    whitespace.
    """
    for i, line in enumerate(lines):
        stripped = line.strip()
        if not stripped.startswith("|") or not stripped.endswith("|"):
            continue
        if i + 1 >= len(lines):
            continue
        sep = lines[i + 1].strip()
        if not re.fullmatch(r"\|[\s\-:|]+\|", sep):
            continue
        # Walk forward to last data row
        last = i + 1
        j = i + 2
        while j < len(lines):
            row = lines[j].strip()
            if row.startswith("|") and row.endswith("|"):
                last = j
                j += 1
            else:
                break
        return i, last
    raise ValueError("no Markdown table found in input")


def split_row(line: str) -> list[str]:
    """Split a Markdown table row into cells, stripping the outer pipes."""
    inner = line.strip()
    if inner.startswith("|"):
        inner = inner[1:]
    if inner.endswith("|"):
        inner = inner[:-1]
    return [c.strip() for c in inner.split("|")]


def column_index(headers: list[str], name: str) -> int:
    lookup = {h.lower(): i for i, h in enumerate(headers)}
    try:
        return lookup[name.lower()]
    except KeyError:
        raise ValueError(f"required column '{name}' not found (got: {headers})")


def render_table(headers: list[str], rows: list[list[str]]) -> str:
    """Render a GFM-ish table. Pads cells to header width for readability."""
    widths = [len(h) for h in headers]
    for r in rows:
        for i, c in enumerate(r):
            if i < len(widths):
                widths[i] = max(widths[i], len(c))
    pad = lambda r: "| " + " | ".join((c.ljust(widths[i]) if i < len(widths) else c) for i, c in enumerate(r)) + " |"
    sep = "|" + "|".join("-" * (w + 2) for w in widths) + "|"
    out = [pad(headers), sep]
    for r in rows:
        out.append(pad(r))
    return "\n".join(out)


def rank_rice(headers: list[str], rows: list[list[str]]) -> tuple[list[str], list[list[str]]]:
    for col in RICE_REQUIRED:
        column_index(headers, col)
    i_reach = column_index(headers, "reach")
    i_impact = column_index(headers, "impact")
    i_conf = column_index(headers, "confidence")
    i_effort = column_index(headers, "effort")

    # Add or update a Score column at the end (or replace if present).
    score_idx: int
    if any(h.lower() == "score" for h in headers):
        score_idx = column_index(headers, "score")
    else:
        score_idx = len(headers)
        headers = headers + ["Score"]
        for r in rows:
            r.append("")

    scored: list[tuple[float, float, list[str]]] = []
    for r in rows:
        try:
            reach = parse_number(r[i_reach])
            impact = parse_number(r[i_impact])
            conf = parse_confidence(r[i_conf])
            effort = parse_number(r[i_effort])
            if effort <= 0:
                raise ValueError(f"effort must be > 0 (got {r[i_effort]!r})")
            score = (reach * impact * conf) / effort
            r[score_idx] = f"{score:.1f}"
            scored.append((-score, effort, r))  # negate for descending sort
        except Exception as e:
            # Keep the row but flag it.
            r[score_idx] = f"ERR: {e}"
            scored.append((float("inf"), float("inf"), r))

    scored.sort(key=lambda t: (t[0], t[1]))
    return headers, [t[2] for t in scored]


def rank_moscow(headers: list[str], rows: list[list[str]]) -> tuple[list[str], list[list[str]]]:
    for col in MOSCOW_REQUIRED:
        column_index(headers, col)
    i_pri = column_index(headers, "priority")

    def order_key(pair: tuple[int, list[str]]) -> tuple[int, int]:
        idx, r = pair
        raw = r[i_pri].strip().lower().rstrip(".")
        # Strip clarifiers like "won't (this release)" → "won't"
        raw = re.sub(r"\s*\(.*\)\s*$", "", raw)
        return (MOSCOW_ORDER.get(raw, 99), idx)

    indexed = list(enumerate(rows))
    indexed.sort(key=order_key)
    return headers, [r for _, r in indexed]


def main(argv: list[str]) -> int:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0] if __doc__ else "")
    p.add_argument("file", nargs="?", help="Markdown file (default: stdin)")
    p.add_argument("--moscow", action="store_true", help="Rank by MoSCoW priority instead of RICE")
    args = p.parse_args(argv)

    if args.file:
        try:
            text = open(args.file, "r", encoding="utf-8").read()
        except OSError as e:
            print(f"error: cannot read {args.file}: {e}", file=sys.stderr)
            return 2
    else:
        text = sys.stdin.read()

    lines = text.splitlines()
    try:
        h_idx, last_idx = find_table(lines)
    except ValueError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1

    headers = split_row(lines[h_idx])
    rows = [split_row(lines[i]) for i in range(h_idx + 2, last_idx + 1)]

    try:
        if args.moscow:
            headers, rows = rank_moscow(headers, rows)
            method = "MoSCoW"
        else:
            headers, rows = rank_rice(headers, rows)
            method = "RICE"
    except ValueError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1

    # Emit anything before the table verbatim, then the ranked table, then
    # anything after.
    before = lines[:h_idx]
    after = lines[last_idx + 1 :]
    ranked = render_table(headers, rows)

    out_lines: list[str] = []
    out_lines.extend(before)
    out_lines.append(ranked)
    out_lines.extend(after)
    print("\n".join(out_lines))
    print(f"\n<!-- ranked by {method} via scripts/backlog-prioritize.py -->", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
