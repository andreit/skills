#!/usr/bin/env python3
"""lint.sh — validate every skill in skills/.

Checks:
  - SKILL.md exists.
  - Frontmatter present, parseable, has required fields.
  - `name` matches directory and regex ^[a-z0-9]+(-[a-z0-9]+)*$, <=64 chars.
  - `description` is 1-1024 chars.
  - Only recognized frontmatter keys present (warns on unknown).
  - Bare (unquoted) frontmatter values containing ' #' — strict YAML parsers
    truncate at the '#' (comment), so this is a silent-truncation trap.
  - SKILL.md body <= MAX_LINES.
  - tests/<name>.md exists.
  - Scripts under skills/<name>/scripts/ have a shebang, are executable, and
    parse: `sh -n`/`bash -n` for shell, compile() for Python, plus
    `shellcheck -S warning` on shell scripts when shellcheck is installed.
  - tests/<name>.sh, if present, parses, runs (via sh, 120s limit), and exits 0.
  - metadata.category is one of CATEGORIES; metadata.version is MAJOR.MINOR.PATCH.
  - A skill changed since the merge-base with $LINT_BASE (default origin/main)
    has a new metadata.version.
  - The plugin description (skill description up to the first ' — ') is <=500
    chars, claude.ai's limit.
  - .claude-plugin/marketplace.json lists exactly one plugin per skill, built
    from the frontmatter. `--write-marketplace` regenerates it.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

MAX_LINES = 150
VERSION_RE = re.compile(r"^\d+\.\d+\.\d+$")
NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
ALLOWED_KEYS = {"name", "description", "license", "compatibility", "metadata"}
REQUIRED_KEYS = {"name", "description"}

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / "skills"
TESTS = ROOT / "tests"
SHELLCHECK = shutil.which("shellcheck")
TEST_TIMEOUT = 120  # seconds per tests/<name>.sh
MAX_PLUGIN_DESC = 500  # claude.ai warns on longer plugin descriptions at marketplace sync
MARKETPLACE = ROOT / ".claude-plugin" / "marketplace.json"
# Marketplace categories, set per skill as `metadata.category`; /plugin groups by them.
CATEGORIES = {"engineering", "web-stack", "design", "documents", "product", "productivity"}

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
            data[key] = unquote(val.strip())
            current_key = None
            current_map = None

    return data


def unquote(v: str) -> str:
    """Strip quotes; decode backslash escapes in a double-quoted scalar (\\" -> ")."""
    if len(v) >= 2 and v[0] == v[-1] == '"':
        try:
            return json.loads(v)  # YAML double-quoted escapes are a superset of JSON's
        except ValueError:
            pass
    return v.strip('"').strip("'")


def is_fully_quoted(val: str) -> bool:
    """True if val is entirely wrapped in matching '...' or "..." quotes.

    Whitespace inside the quoted region is fine; a trailing '#comment' after
    the closing quote would still be YAML-truncated, but that's a separate
    (much rarer) trap. This is the common case we want to catch.
    """
    v = val.strip()
    if len(v) < 2:
        return False
    return (v[0] == v[-1]) and v[0] in ('"', "'")


def check_yaml_hash_trap(text: str, where: str) -> None:
    """Warn on bare (unquoted) frontmatter values containing ' #'.

    Strict YAML parsers (including the one OpenCode uses at runtime) treat
    ' #' in a bare scalar as the start of a comment and drop everything from
    the '#' to end-of-line. The repo's lint parser is intentionally lenient
    and does NOT strip inline comments, so this bug went undetected for skills
    that describe GitHub / IRC / Slack / etc. — anywhere '#' appears naturally
    (issue/PR numbers, C# / F# names, channel names, hex colors, etc.).

    Recommendation to the author: wrap the value in double quotes (escape any
    inner '"' as '\\"') or rephrase to avoid ' #'.
    """
    if not text.startswith("---\n"):
        return
    end = text.find("\n---", 4)
    if end == -1:
        return
    body = text[4:end]

    # Match either top-level `key: value` or nested `  key: value` (two-space
    # indent inside a map). Only inspect the value portion.
    line_re = re.compile(r"^(?:  )?([A-Za-z0-9_-]+):\s*(.+)$")

    for lineno, raw in enumerate(body.splitlines(), start=2):
        stripped = raw.strip()
        if not stripped or stripped.startswith("#"):
            continue
        m = line_re.match(raw)
        if not m:
            continue
        key, val = m.group(1), m.group(2)
        # Only bare (unquoted) scalars are at risk.
        if is_fully_quoted(val):
            continue
        # ' #' anywhere in the bare value is the trap. YAML also treats
        # tabs+# as a comment separator, but leading whitespace before '#'
        # is what matters; ' #' catches the typical natural-language case.
        idx = val.find(" #")
        if idx == -1:
            # Also flag a bare value that starts with '#' — YAML treats the
            # whole value as empty in that case, which is almost never intent.
            if val.lstrip().startswith("#"):
                warn(
                    f"{where}:{lineno}: bare frontmatter value for '{key}' "
                    f"starts with '#'; YAML will parse this as empty. "
                    f"Wrap the value in double quotes."
                )
            continue
        truncated_at = val[:idx]
        dropped = val[idx:].rstrip()
        warn(
            f"{where}:{lineno}: bare frontmatter value for '{key}' contains ' #'; "
            f"strict YAML will truncate to {truncated_at!r} and drop {dropped!r}. "
            f"Wrap the value in double quotes or rephrase to avoid ' #'."
        )


def lint_skill(skill_dir: Path) -> dict[str, object]:
    name = skill_dir.name
    skill_md = skill_dir / "SKILL.md"
    where = str(skill_md.relative_to(ROOT))

    if not skill_md.is_file():
        err(f"{where}: missing SKILL.md")
        return {}

    text = skill_md.read_text(encoding="utf-8")
    fm = parse_frontmatter(text, where)
    if fm is None:
        return {}

    # Warn on ' #' in bare frontmatter values (strict YAML truncation trap).
    check_yaml_hash_trap(text, where)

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
        n = len(plugin_description(desc))
        if n > MAX_PLUGIN_DESC:
            err(f"{where}: plugin description is {n} chars (max {MAX_PLUGIN_DESC}); "
                f"put ' — ' after a short opening summary in the description")
    elif desc is not None:  # `description:` with no value parses as an empty map
        err(f"{where}: description is empty")
        fm["description"] = ""

    # metadata must be string-to-string
    md = fm.get("metadata")
    if md is not None and not isinstance(md, dict):
        err(f"{where}: metadata must be a map")
    elif isinstance(md, dict):
        for k, v in md.items():
            if not isinstance(v, str):
                err(f"{where}: metadata.{k} must be a string")
    category = md.get("category") if isinstance(md, dict) else None
    if category not in CATEGORIES:
        err(f"{where}: metadata.category is {category!r}; use one of {sorted(CATEGORIES)}")
    version = md.get("version") if isinstance(md, dict) else None
    if not (isinstance(version, str) and VERSION_RE.match(version)):
        err(f"{where}: metadata.version is {version!r}; use MAJOR.MINOR.PATCH, bumped on every change")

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
                check_parses(p, rel)

    # optional script tests
    test_script = TESTS / f"{name}.sh"
    if test_script.is_file():
        rel = test_script.relative_to(ROOT)
        check_parses(test_script, rel)
        try:
            r = subprocess.run(["sh", str(test_script)], cwd=ROOT, capture_output=True,
                               text=True, timeout=TEST_TIMEOUT)
        except subprocess.TimeoutExpired:
            err(f"{rel}: timed out after {TEST_TIMEOUT}s")
            return fm
        if r.returncode != 0:
            err(f"{rel}: failed (exit {r.returncode})\n{(r.stdout + r.stderr).strip()}")
    return fm


def plugin_description(desc: str) -> str:
    """The skill description's opening summary: everything before the first ' — '.

    People browsing plugins read this; the model routes on the full text in SKILL.md.
    """
    return desc.split(" — ", 1)[0].rstrip(".") + "."


def build_marketplace(skills: dict[str, dict[str, object]]) -> str:
    """The marketplace manifest: one plugin per skill, so users install only what they pick.

    Claude Code and Copilot CLI read .claude-plugin/marketplace.json. A plugin whose
    source is a skill directory loads that directory's SKILL.md as its one skill.
    """
    manifest = {
        "name": "andreit-skills",
        "owner": {"name": "andreit"},
        "description": "Agent Skills (SKILL.md) for developer platforms, docs, and product work. "
                       "Each skill is its own plugin: install only the ones you want.",
        "plugins": [
            {
                "name": name,
                "source": f"./skills/{name}",
                "description": plugin_description(fm.get("description", "")),
                "category": fm.get("metadata", {}).get("category", ""),
                "version": fm.get("metadata", {}).get("version", ""),
                **({"license": fm["license"]} if "license" in fm else {}),
            }
            for name, fm in skills.items()
        ],
    }
    return json.dumps(manifest, indent=2, ensure_ascii=False) + "\n"


def check_parses(p: Path, rel: Path) -> None:
    # Interpreter name from the shebang: `#!/bin/sh`, `#!/usr/bin/env python3`.
    words = p.read_bytes().split(b"\n", 1)[0][2:].decode(errors="replace").split()
    if words and os.path.basename(words[0]) == "env":
        words = words[1:]
    interp = os.path.basename(words[0]) if words else ""
    if interp.startswith("python"):
        try:
            compile(p.read_bytes(), str(rel), "exec")
        except SyntaxError as e:
            err(f"{rel}: Python syntax error: {e}")
        return
    if interp not in ("sh", "dash", "bash"):
        return
    r = subprocess.run(["bash" if interp == "bash" else "sh", "-n", str(p)],
                       capture_output=True, text=True)
    if r.returncode != 0:
        err(f"{rel}: shell syntax error: {r.stderr.strip()}")
    elif SHELLCHECK:
        r = subprocess.run([SHELLCHECK, "-x", "-S", "warning", str(p)], capture_output=True, text=True)
        if r.returncode != 0:
            err(f"{rel}: shellcheck findings:\n{r.stdout.strip()}")


def git(*args: str) -> str | None:
    r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else None


def check_version_bumps(skills: dict[str, dict[str, object]]) -> None:
    """Error when a skill changed since the base branch but kept its version.

    Installed plugins only update when the version changes, so a missed bump
    means users never get the change. Base is $LINT_BASE, default origin/main
    (CI checks out full history for this).
    """
    base_ref = os.environ.get("LINT_BASE", "origin/main")
    base = git("merge-base", "HEAD", base_ref)
    if base is None:
        warn(f"version-bump check skipped: no merge-base with {base_ref}")
        return
    base = base.strip()
    changed = git("diff", "--name-only", base, "--", "skills/") or ""
    for name in sorted({line.split("/")[1] for line in changed.splitlines() if line.count("/") >= 2}):
        if name not in skills:
            continue  # skill deleted
        old_text = git("show", f"{base}:skills/{name}/SKILL.md")
        if old_text is None:
            continue  # new skill
        old_md = (parse_frontmatter(old_text, f"{base_ref}:skills/{name}/SKILL.md") or {}).get("metadata")
        old = old_md.get("version") if isinstance(old_md, dict) else None
        new = skills[name].get("metadata", {}).get("version")
        if old is not None and old == new:
            err(f"skills/{name}: changed since {base_ref} but metadata.version is still {old}; bump it")


def main() -> int:
    if not SKILLS.is_dir():
        print("error: skills/ directory does not exist", file=sys.stderr)
        return 1

    skill_dirs = sorted(p for p in SKILLS.iterdir() if p.is_dir())
    if not skill_dirs:
        print("lint: no skills found in skills/ (nothing to validate)")
        return 0

    skills = {d.name: lint_skill(d) for d in skill_dirs}
    check_version_bumps(skills)
    want = build_marketplace(skills)
    if "--write-marketplace" in sys.argv[1:] and not errors:
        MARKETPLACE.parent.mkdir(exist_ok=True)
        MARKETPLACE.write_text(want, encoding="utf-8")
        print(f"wrote {MARKETPLACE.relative_to(ROOT)}")
    elif not MARKETPLACE.is_file() or MARKETPLACE.read_text(encoding="utf-8") != want:
        err(f"{MARKETPLACE.relative_to(ROOT)}: out of date with skills/ "
            f"(run ./scripts/lint.sh --write-marketplace)")

    for w in warnings:
        print(f"warning: {w}")
    for e in errors:
        print(f"error: {e}", file=sys.stderr)

    print()
    sc = "shellcheck on" if SHELLCHECK else "shellcheck not installed, skipped"
    print(f"lint: {len(skill_dirs)} skill(s), {len(errors)} error(s), {len(warnings)} warning(s); {sc}")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
