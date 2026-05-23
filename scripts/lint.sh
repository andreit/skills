#!/usr/bin/env python3
"""lint.sh — validate every skill in skills/.

Checks:
  - SKILL.md exists.
  - Frontmatter present, parseable, has required fields.
  - `name` matches directory and regex ^[a-z0-9]+(-[a-z0-9]+)*$, <=64 chars.
  - `description` is 1-1024 chars.
  - Only recognized frontmatter keys present (warns on unknown).
  - SKILL.md body <= MAX_LINES.
  - tests/<name>.md exists.
  - Scripts under skills/<name>/scripts/ have a shebang and are executable.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

MAX_LINES = 150
NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
ALLOWED_KEYS = {"name", "description", "license", "compatibility", "metadata"}
REQUIRED_KEYS = {"name", "description"}

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / "skills"
TESTS = ROOT / "tests"

errors: list[str] = []
warnings: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)


def warn(msg: str) -> None:
    warnings.append(msg)


def parse_frontmatter(text: str, where: str) -> dict[str, object] | None:
    """Minimal YAML-ish parser for the limited subset OpenCode accepts.

    Supports: scalar strings (quoted or bare), and one level of nested
    string-to-string maps (for `metadata`). Anything more exotic is rejected.
    """
    if not text.startswith("---\n"):
        err(f"{where}: missing opening '---' frontmatter delimiter")
        return None
    end = text.find("\n---", 4)
    if end == -1:
        err(f"{where}: missing closing '---' frontmatter delimiter")
        return None
    body = text[4:end]

    data: dict[str, object] = {}
    current_key: str | None = None
    current_map: dict[str, str] | None = None

    for lineno, raw in enumerate(body.splitlines(), start=2):
        if not raw.strip() or raw.lstrip().startswith("#"):
            continue
        if raw.startswith("  ") and current_map is not None:
            # nested map entry
            m = re.match(r"^  ([A-Za-z0-9_-]+):\s*(.*)$", raw)
            if not m:
                err(f"{where}:{lineno}: malformed nested entry: {raw!r}")
                continue
            k, v = m.group(1), m.group(2).strip()
            current_map[k] = v.strip('"').strip("'")
            continue

        # top-level key
        m = re.match(r"^([A-Za-z0-9_-]+):\s*(.*)$", raw)
        if not m:
            err(f"{where}:{lineno}: malformed line: {raw!r}")
            continue
        key, val = m.group(1), m.group(2)
        if val.strip() == "":
            # opens a nested map
            current_key = key
            current_map = {}
            data[key] = current_map
        else:
            data[key] = val.strip().strip('"').strip("'")
            current_key = None
            current_map = None

    return data


def lint_skill(skill_dir: Path) -> None:
    name = skill_dir.name
    skill_md = skill_dir / "SKILL.md"
    where = str(skill_md.relative_to(ROOT))

    if not skill_md.is_file():
        err(f"{where}: missing SKILL.md")
        return

    text = skill_md.read_text(encoding="utf-8")
    fm = parse_frontmatter(text, where)
    if fm is None:
        return

    # Required keys
    for k in REQUIRED_KEYS:
        if k not in fm:
            err(f"{where}: frontmatter missing required key '{k}'")

    # Unknown keys (warn only — OpenCode ignores them)
    for k in fm.keys():
        if k not in ALLOWED_KEYS:
            warn(f"{where}: unknown frontmatter key '{k}' (OpenCode will ignore it)")

    # name validation
    fm_name = fm.get("name")
    if isinstance(fm_name, str):
        if not NAME_RE.match(fm_name):
            err(f"{where}: name '{fm_name}' does not match ^[a-z0-9]+(-[a-z0-9]+)*$")
        if len(fm_name) > 64:
            err(f"{where}: name '{fm_name}' exceeds 64 chars")
        if fm_name != name:
            err(f"{where}: name '{fm_name}' does not match directory name '{name}'")

    # description validation
    desc = fm.get("description")
    if isinstance(desc, str):
        if not (1 <= len(desc) <= 1024):
            err(f"{where}: description length {len(desc)} out of bounds (1-1024)")
        if "TODO" in desc or "..." in desc:
            warn(f"{where}: description still contains placeholder text")

    # metadata must be string-to-string
    md = fm.get("metadata")
    if md is not None and not isinstance(md, dict):
        err(f"{where}: metadata must be a map")
    elif isinstance(md, dict):
        for k, v in md.items():
            if not isinstance(v, str):
                err(f"{where}: metadata.{k} must be a string")

    # body length
    end = text.find("\n---", 4)
    body_lines = text[end + 4 :].splitlines() if end != -1 else []
    if len(body_lines) > MAX_LINES:
        warn(f"{where}: body is {len(body_lines)} lines (>{MAX_LINES}); consider moving detail into references/")

    # test file
    test_file = TESTS / f"{name}.md"
    if not test_file.is_file():
        err(f"tests/{name}.md: missing test prompts for skill '{name}'")

    # scripts: shebang + executable
    scripts_dir = skill_dir / "scripts"
    if scripts_dir.is_dir():
        for p in scripts_dir.iterdir():
            if p.is_file() and p.name != ".gitkeep":
                rel = p.relative_to(ROOT)
                first = p.read_bytes()[:2]
                if first != b"#!":
                    err(f"{rel}: missing shebang (first two bytes must be '#!')")
                if not os.access(p, os.X_OK):
                    err(f"{rel}: not executable (run `chmod +x`)")


def main() -> int:
    if not SKILLS.is_dir():
        print("error: skills/ directory does not exist", file=sys.stderr)
        return 1

    skill_dirs = sorted(p for p in SKILLS.iterdir() if p.is_dir())
    if not skill_dirs:
        print("lint: no skills found in skills/ (nothing to validate)")
        return 0

    for d in skill_dirs:
        lint_skill(d)

    for w in warnings:
        print(f"warning: {w}")
    for e in errors:
        print(f"error: {e}", file=sys.stderr)

    print()
    print(f"lint: {len(skill_dirs)} skill(s), {len(errors)} error(s), {len(warnings)} warning(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
