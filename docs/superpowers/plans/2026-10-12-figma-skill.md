# Figma Skill Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add `skills/figma/`, an umbrella router skill. It sends Figma work to the official Figma MCP skills, falls back to condensed references, and uses a stdlib REST script for reads plus REST-supported writes.

**Architecture:** `SKILL.md` (≤150 lines) holds triggers, principles, the workflow and a routing table. Deterministic logic lives in two scripts: `detect.sh` (environment facts) and `figma_api.py` (REST). Everything else is progressive-disclosure docs under `references/`. Same shape as `skills/github/`.

**Tech Stack:** POSIX sh, Python 3 stdlib (`urllib`, `argparse`, `json`), Markdown. No dependencies.

**Spec:** `docs/superpowers/specs/2026-10-12-figma-skill-design.md` (read it first).

## Global Constraints

- Directory name `figma` === frontmatter `name: figma`; frontmatter keys only `name`, `description`, `license` (`MIT`).
- `description` starts with "Use when …", ≤1024 chars, wrapped in double quotes (the ` #` YAML trap).
- `SKILL.md` body ≤150 lines; numbered, deterministic steps.
- No harness tool names (`Read`, `Bash`, `Grep`, …) in `SKILL.md`; no absolute paths in the skill; paths relative to the skill dir.
- Scripts: shebang + `chmod +x`; POSIX sh or Python 3 stdlib only.
- Hermes scan-safe: no literal loopback IP:port (write `localhost:3845`), no `curl | sh`, no `sudo`, no unpinned `npm install`/`pip install`/`npx`, no direct secret-env snippets in docs (scripts may read the token inside `load_secret()`; docs say "set `FIGMA_TOKEN`").
- Never print token values.
- `./scripts/lint.sh` must pass with 0 errors, and no new warnings for `figma`.
- Rate-limit facts verbatim: Starter or View/Collab seat → 20 MCP tool calls/month; Full/Dev seat on Pro/Org → 200/day; Enterprise → 600/day; per-minute 10 (Pro) / 15 (Org) / 20 (Enterprise). Confirmed exempt: `add_code_connect_map`, `create_new_file`, `whoami`, `generate_figma_design`. `use_figma` exemption is **unconfirmed**; docs must say so.
- REST cannot create or edit canvas nodes. Docs must never imply otherwise.
- Branch: `feat/figma-skill`. Commit messages end with:
  ```
  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_01Ky21ogVNGBtb8YtKFfj61r
  ```

## Review Focus

1. **Branch URLs:** `figma.com/design/<file>/branch/<branch>/…` must yield both keys. Comments use the branch key; dev resources need the main file key. *Pinned in Task 1 self-test (`branch_key` assert) and in rest-api.md (Task 3).*
2. **Node IDs copied from URLs use dashes** (`node-id=12-34`). Every subcommand must convert them to `12:34`. *Pinned in Task 1 self-test (`ids()`, `nodes`, `comment-post`, `dev-resource-create`).*
3. **A write without `--yes`** must never hit the network or need a token. *Pinned in Task 1 self-test (send stubbed to raise, token env removed).*
4. **A long `Retry-After` on 429** (Figma can return hours) must exit 2 at once, not hang. *Pinned in Task 1 self-test (mocked `urlopen`, `Retry-After: 3600`).*
5. **Secrets in detect output:** a set `FIGMA_TOKEN` shows its name, never its value. *Pinned in Task 2 check.*

---

### Task 1: Scaffold the skill + `figma_api.py`

**Files:**
- Create (via scaffold): `skills/figma/SKILL.md` (template, replaced in Task 4), `tests/figma.md` (replaced in Task 4)
- Create: `skills/figma/scripts/figma_api.py`
- Delete: `skills/figma/assets/` (unused), `skills/figma/scripts/.gitkeep`, `skills/figma/references/.gitkeep` (once those directories have files)

**Interfaces:**
- Produces the CLI used by `references/rest-api.md` and `SKILL.md`:
  `figma_api.py [--self-test] <cmd> …`. Reads: `parse-url URL`, `file KEY [--depth N]`, `nodes KEY IDS [--depth N]`, `images KEY IDS [--format png|jpg|svg|pdf] [--scale F]`, `variables KEY [--published]`, `components KEY`, `styles KEY`, `comments KEY [--as-md]`, `dev-resources KEY [--node-ids IDS]`. Writes (dry run unless `--yes`): `comment-post KEY MESSAGE [--node-id ID] [--reply-to COMMENT_ID]`, `comment-delete KEY COMMENT_ID`, `reaction-post KEY COMMENT_ID EMOJI`, `reaction-delete KEY COMMENT_ID EMOJI`, `dev-resource-create KEY NODE_ID NAME URL`, `dev-resource-update ID [--name] [--url]`, `dev-resource-delete KEY ID`, `variables-write KEY PAYLOAD.json`.
- Output: JSON on stdout. Exit codes: 0 ok, 1 HTTP/network/usage error, 2 rate-limited.
- Token: `FIGMA_TOKEN`, falling back to `FIGMA_ACCESS_TOKEN`.

- [ ] **Step 1: Scaffold**

Run: `./scripts/new-skill.sh figma && rm -rf skills/figma/assets`
Expected: prints `Created: …/skills/figma/SKILL.md` and `…/tests/figma.md`.

- [ ] **Step 2: Write the script, self-test included (the test is the `self_test()` function)**

Create `skills/figma/scripts/figma_api.py` with exactly this content:

```python
#!/usr/bin/env python3
"""figma_api.py — Figma REST API: all reads, plus the writes REST supports.

REST cannot create or edit canvas nodes — use the Figma MCP server (use_figma).
Write subcommands print the request and exit unless --yes is given.
Token: personal access token in FIGMA_TOKEN (or FIGMA_ACCESS_TOKEN); never printed.
Python 3 stdlib only. Run with --self-test for an offline check.
"""
import argparse
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

API = "https://api.figma.com"
URL_RE = re.compile(
    r"figma\.com/(?:design|file|board|slides|proto|make)/([A-Za-z0-9]+)"
    r"(?:/branch/([A-Za-z0-9]+))?"
)
WRITES = {
    "comment-post", "comment-delete", "reaction-post", "reaction-delete",
    "dev-resource-create", "dev-resource-update", "dev-resource-delete",
    "variables-write",
}
HINTS = {
    400: "bad request: check IDs and payload shape",
    403: "forbidden: token lacks the scope, the file isn't shared with you, or the "
         "endpoint is plan-gated (variables: Enterprise full members; dev resources: Dev seat)",
    404: "not found: wrong file key or node id (dev resources need the main file key, not a branch key)",
}
MAX_WAIT = 60  # ponytail: one capped retry on 429; longer Retry-After → exit 2 and let the agent report it


def parse_url(url):
    m = URL_RE.search(url)
    if not m:
        raise ValueError(f"not a Figma file URL: {url}")
    node = urllib.parse.parse_qs(urllib.parse.urlparse(url).query).get("node-id", [None])[0]
    return {
        "file_key": m.group(1),
        "branch_key": m.group(2),
        "node_id": node.replace("-", ":") if node else None,
    }


def ids(s):
    return ",".join(i.strip().replace("-", ":") for i in s.split(","))


def load_secret(*names):
    for n in names:
        v = os.environ.get(n)
        if v:
            return v
    sys.exit(f"error: set {names[0]} to a Figma personal access token")


def _dev_update(a):
    if not (a.name or a.url):
        sys.exit("error: dev-resource-update needs --name and/or --url")
    item = {"id": a.id, **{k: v for k, v in (("name", a.name), ("url", a.url)) if v}}
    return "PUT", "/v1/dev_resources", {}, {"dev_resources": [item]}


def _comment_post(a):
    body = {"message": a.message}
    if a.reply_to:
        body["comment_id"] = a.reply_to
    if a.node_id:
        body["client_meta"] = {"node_id": ids(a.node_id), "node_offset": {"x": 0, "y": 0}}
    return "POST", f"/v1/files/{a.key}/comments", {}, body


def _variables_write(a):
    with open(a.payload, encoding="utf-8") as f:
        return "POST", f"/v1/files/{a.key}/variables", {}, json.load(f)


# Each route: args -> (method, path, query, body)
ROUTES = {
    "file": lambda a: ("GET", f"/v1/files/{a.key}", {"depth": a.depth}, None),
    "nodes": lambda a: ("GET", f"/v1/files/{a.key}/nodes", {"ids": ids(a.ids), "depth": a.depth}, None),
    "images": lambda a: ("GET", f"/v1/images/{a.key}", {"ids": ids(a.ids), "format": a.format, "scale": a.scale}, None),
    "variables": lambda a: ("GET", f"/v1/files/{a.key}/variables/{'published' if a.published else 'local'}", {}, None),
    "components": lambda a: ("GET", f"/v1/files/{a.key}/components", {}, None),
    "styles": lambda a: ("GET", f"/v1/files/{a.key}/styles", {}, None),
    "comments": lambda a: ("GET", f"/v1/files/{a.key}/comments", {"as_md": "true" if a.as_md else None}, None),
    "dev-resources": lambda a: ("GET", f"/v1/files/{a.key}/dev_resources", {"node_ids": ids(a.node_ids) if a.node_ids else None}, None),
    "comment-post": _comment_post,
    "comment-delete": lambda a: ("DELETE", f"/v1/files/{a.key}/comments/{a.comment_id}", {}, None),
    "reaction-post": lambda a: ("POST", f"/v1/files/{a.key}/comments/{a.comment_id}/reactions", {}, {"emoji": a.emoji}),
    "reaction-delete": lambda a: ("DELETE", f"/v1/files/{a.key}/comments/{a.comment_id}/reactions", {"emoji": a.emoji}, None),
    "dev-resource-create": lambda a: ("POST", "/v1/dev_resources", {}, {"dev_resources": [
        {"name": a.name, "url": a.url, "file_key": a.key, "node_id": ids(a.node_id)}]}),
    "dev-resource-update": _dev_update,
    "dev-resource-delete": lambda a: ("DELETE", f"/v1/files/{a.key}/dev_resources/{a.id}", {}, None),
    "variables-write": _variables_write,
}


def full_url(path, query):
    q = urllib.parse.urlencode({k: v for k, v in query.items() if v is not None})
    return API + path + ("?" + q if q else "")


def send(method, url, body, token, retry=True):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "X-Figma-Token": token, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            raw = r.read()
            return json.loads(raw) if raw else {"status": r.status}
    except urllib.error.HTTPError as e:
        if e.code == 429:
            wait = int(e.headers.get("Retry-After") or MAX_WAIT + 1)
            if retry and wait <= MAX_WAIT:
                time.sleep(wait)
                return send(method, url, body, token, retry=False)
            print(f"error: rate limited (429); retry after {wait}s", file=sys.stderr)
            sys.exit(2)
        detail = e.read().decode(errors="replace")[:500]
        print(f"error: HTTP {e.code} {HINTS.get(e.code, '')}\n{detail}", file=sys.stderr)
        sys.exit(1)
    except urllib.error.URLError as e:
        print(f"error: network: {e.reason}", file=sys.stderr)
        sys.exit(1)


def parser():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--self-test", action="store_true", help="run offline checks and exit")
    sub = p.add_subparsers(dest="cmd")

    def cmd(_name, *pos, **opts):
        s = sub.add_parser(_name)
        for a in pos:
            s.add_argument(a)
        for flag, kw in opts.items():
            s.add_argument("--" + flag.replace("_", "-"), **kw)
        if _name in WRITES:
            s.add_argument("--yes", action="store_true", help="actually send (default: print request only)")
        return s

    cmd("parse-url", "url")
    cmd("file", "key", depth={"type": int})
    cmd("nodes", "key", "ids", depth={"type": int})
    cmd("images", "key", "ids", format={"choices": ["png", "jpg", "svg", "pdf"], "default": "png"},
        scale={"type": float})
    cmd("variables", "key", published={"action": "store_true"})
    cmd("components", "key")
    cmd("styles", "key")
    cmd("comments", "key", as_md={"action": "store_true"})
    cmd("dev-resources", "key", node_ids={})
    cmd("comment-post", "key", "message", node_id={}, reply_to={})
    cmd("comment-delete", "key", "comment_id")
    cmd("reaction-post", "key", "comment_id", "emoji")
    cmd("reaction-delete", "key", "comment_id", "emoji")
    cmd("dev-resource-create", "key", "node_id", "name", "url")
    cmd("dev-resource-update", "id", name={}, url={})
    cmd("dev-resource-delete", "key", "id")
    cmd("variables-write", "key", "payload")
    return p


def main(argv=None):
    p = parser()
    a = p.parse_args(argv)
    if a.self_test:
        return self_test()
    if not a.cmd:
        p.error("a subcommand is required")
    if a.cmd == "parse-url":
        try:
            print(json.dumps(parse_url(a.url)))
        except ValueError as e:
            sys.exit(f"error: {e}")
        return 0
    method, path, query, body = ROUTES[a.cmd](a)
    url = full_url(path, query)
    if a.cmd in WRITES and not a.yes:
        print(json.dumps({"dry_run": True, "method": method, "url": url, "body": body}, indent=2))
        return 0
    token = load_secret("FIGMA_TOKEN", "FIGMA_ACCESS_TOKEN")
    print(json.dumps(send(method, url, body, token), indent=2))
    return 0


def self_test():
    import contextlib
    import io

    assert parse_url("https://www.figma.com/design/AbC123/My-File?node-id=12-34&t=x") == {
        "file_key": "AbC123", "branch_key": None, "node_id": "12:34"}
    assert parse_url("https://figma.com/file/K1/Name") == {"file_key": "K1", "branch_key": None, "node_id": None}
    assert parse_url("https://www.figma.com/design/K1/branch/B2/Name?node-id=1-2")["branch_key"] == "B2"
    assert parse_url("https://www.figma.com/board/FJ9/Board")["file_key"] == "FJ9"
    try:
        parse_url("https://example.com/design/x")
        raise AssertionError("non-Figma URL accepted")
    except ValueError:
        pass
    assert ids("1-2, 3:4") == "1:2,3:4"

    def build(*argv):
        a = parser().parse_args(list(argv))
        m, path, q, b = ROUTES[a.cmd](a)
        return m, full_url(path, q), b

    assert build("nodes", "K", "1-2,3-4") == ("GET", API + "/v1/files/K/nodes?ids=1%3A2%2C3%3A4", None)
    assert build("images", "K", "1-2", "--format", "svg")[1] == API + "/v1/images/K?ids=1%3A2&format=svg"
    assert build("variables", "K", "--published")[1] == API + "/v1/files/K/variables/published"
    assert build("comment-post", "K", "hi", "--node-id", "1-2")[2] == {
        "message": "hi", "client_meta": {"node_id": "1:2", "node_offset": {"x": 0, "y": 0}}}
    assert build("reaction-delete", "K", "C1", ":+1:") == (
        "DELETE", API + "/v1/files/K/comments/C1/reactions?emoji=%3A%2B1%3A", None)
    assert build("dev-resource-create", "K", "1-2", "Storybook", "https://sb.example")[2] == {
        "dev_resources": [{"name": "Storybook", "url": "https://sb.example", "file_key": "K", "node_id": "1:2"}]}
    assert build("dev-resource-update", "D1", "--url", "https://x.example")[2] == {
        "dev_resources": [{"id": "D1", "url": "https://x.example"}]}

    # Writes without --yes must never touch the network or need a token.
    global send
    real_send, send = send, lambda *a, **k: (_ for _ in ()).throw(AssertionError("sent without --yes"))
    saved = {n: os.environ.pop(n, None) for n in ("FIGMA_TOKEN", "FIGMA_ACCESS_TOKEN")}
    try:
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            assert main(["comment-delete", "K", "C1"]) == 0
        assert json.loads(out.getvalue())["dry_run"] is True
    finally:
        send = real_send
        os.environ.update({k: v for k, v in saved.items() if v is not None})
    # A long Retry-After must exit 2 immediately, not sleep for hours.
    def limited(*a, **k):
        raise urllib.error.HTTPError(API, 429, "Too Many Requests", {"Retry-After": "3600"}, None)
    real_open, urllib.request.urlopen = urllib.request.urlopen, limited
    try:
        with contextlib.redirect_stderr(io.StringIO()):
            send("GET", API + "/v1/files/K", None, "t")
        raise AssertionError("429 did not exit")
    except SystemExit as e:
        assert e.code == 2
    finally:
        urllib.request.urlopen = real_open
    print("self-test: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

Then: `chmod +x skills/figma/scripts/figma_api.py && rm -f skills/figma/scripts/.gitkeep`

- [ ] **Step 3: Run the self-test**

Run: `python3 -I skills/figma/scripts/figma_api.py --self-test`
Expected: `self-test: ok`, in under 2 s (no network, no sleep).

- [ ] **Step 4: Prove the self-test bites.** Temporarily change `ids()` to `return s` and re-run Step 3.
Expected: `AssertionError`. Revert the change and re-run Step 3 → `self-test: ok`.

- [ ] **Step 5: Smoke-check the CLI without a token**

```sh
python3 -I skills/figma/scripts/figma_api.py comment-post K "hello" --reply-to C9   # dry-run JSON, exit 0
python3 -I skills/figma/scripts/figma_api.py dev-resource-update D1; echo $?        # "needs --name and/or --url", 1
env -u FIGMA_TOKEN -u FIGMA_ACCESS_TOKEN python3 -I skills/figma/scripts/figma_api.py file K; echo $?  # "set FIGMA_TOKEN …", 1
python3 -I skills/figma/scripts/figma_api.py parse-url "https://www.figma.com/design/K1/branch/B2/Name?node-id=1-2"
# {"file_key": "K1", "branch_key": "B2", "node_id": "1:2"}
```

- [ ] **Step 6: Commit**

```bash
git add skills/figma tests/figma.md
git commit -m "feat(figma): scaffold skill and REST script" -m "<attribution lines>"
```

### Task 2: `detect.sh`

**Files:**
- Create: `skills/figma/scripts/detect.sh`

**Interfaces:**
- Produces line-oriented facts read by SKILL.md workflow step 1: `mcp: figma remote|desktop server configured in <file>` or `mcp: no Figma MCP entry …`; `env: set (names only): …`; `official skills: figma-…` or `none installed …`; `python3: …`. Always exits 0.

- [ ] **Step 1: Write the failing check** (run it before the script exists; expect "No such file")

```sh
T=$(mktemp -d) && mkdir -p "$T/.claude/skills/figma-use" "$T/.copilot" \
 && echo '{"mcpServers":{"figma":{"url":"https://mcp.figma.com/mcp"}}}' > "$T/.copilot/mcp-config.json" \
 && (cd "$T" && HOME="$T" FIGMA_TOKEN=s3cr3t-value "$OLDPWD/skills/figma/scripts/detect.sh") > "$T/out"; echo "exit=$?"; cat "$T/out"
grep -q 'figma remote server configured' "$T/out" && grep -q 'FIGMA_TOKEN' "$T/out" \
 && grep -q 'figma-use' "$T/out" && ! grep -q 's3cr3t' "$T/out" && echo "CHECK OK"
```

- [ ] **Step 2: Write the script**

```sh
#!/usr/bin/env sh
# detect.sh — summarize Figma tooling for an agent: MCP config (remote vs.
# desktop), Figma token env-var NAMES, installed official figma-* skills, and
# python3 for scripts/figma_api.py. Never prints secret values. Always exits 0.

set -u
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"

found=""
for f in \
  .mcp.json .vscode/mcp.json .cursor/mcp.json .gemini/settings.json \
  opencode.json opencode.jsonc .opencode/opencode.json \
  "$CFG/opencode/opencode.json" "$CFG/opencode/opencode.jsonc" \
  "$HOME/.gemini/settings.json" "$HOME/.copilot/mcp-config.json" "$HOME/.claude.json"; do
  [ -f "$f" ] || continue
  if grep -q 'mcp\.figma\.com' "$f" 2>/dev/null; then
    echo "mcp: figma remote server configured in $f"; found=1
  fi
  if grep -q ':3845/mcp' "$f" 2>/dev/null; then
    echo "mcp: figma desktop server configured in $f"; found=1
  fi
done
[ -z "$found" ] && echo "mcp: no Figma MCP entry found in common locations (see references/mcp-setup.md)"

names=$(env | grep -Eo '^FIGMA_[A-Z0-9_]*=' | tr -d '=' | sort -u | tr '\n' ' ')
if [ -n "$names" ]; then echo "env: set (names only): $names"; else echo "env: no FIGMA_* variables set (REST fallback needs FIGMA_TOKEN)"; fi

skills=""
for d in .agents/skills .claude/skills "$HOME/.agents/skills" "$HOME/.claude/skills"; do
  for s in "$d"/figma-*; do
    [ -e "$s" ] && skills="$skills $(basename "$s")"
  done
done
skills=$(echo "$skills" | tr ' ' '\n' | sed '/^$/d' | sort -u | tr '\n' ' ')
if [ -n "$skills" ]; then echo "official skills: $skills"; else echo "official skills: none installed (use the condensed references/)"; fi

if command -v python3 >/dev/null 2>&1; then echo "python3: $(python3 --version 2>&1)"; else echo "python3: missing (REST fallback unavailable)"; fi
exit 0
```

Then: `chmod +x skills/figma/scripts/detect.sh && sh -n skills/figma/scripts/detect.sh`

- [ ] **Step 3: Re-run the Step 1 check**
Expected: `exit=0`, the four lines, and `CHECK OK`. Also run `./skills/figma/scripts/detect.sh` in the repo root: it should exit 0 and print no values.

- [ ] **Step 4: Commit:** `git add skills/figma/scripts/detect.sh && git commit -m "feat(figma): add detect.sh" -m "<attribution lines>"`

### Task 3: References

**Files:** Create under `skills/figma/references/`: `mcp-setup.md`, `limits-and-seats.md`, `tool-catalog.md`, `design-to-code.md`, `canvas-write.md`, `figjam-slides.md`, `rest-api.md`, `destructive-ops.md`. Then `rm -f skills/figma/references/.gitkeep`.

**Interfaces:** SKILL.md (Task 4) links each file by that exact name. Each file opens with a one-paragraph purpose and, where relevant, a "Source:" line with the official URL. Keep each one under about 150 lines.

Before writing, re-fetch these official pages; they are the source of truth over this plan if they disagree:
- https://developers.figma.com/docs/figma-mcp-server/tools-and-prompts/
- https://developers.figma.com/docs/figma-mcp-server/rate-limits-access/
- https://www.figma.com/mcp-catalog/ (per-client install guides)
- https://developers.figma.com/docs/rest-api/ (comments, dev-resources, variables, scopes pages)
- https://github.com/figma/mcp-server-guide/tree/main/skills (official skill names and `figma-use` rules)

- [ ] **Step 1: `mcp-setup.md`.** Required content:
  - Remote (`https://mcp.figma.com/mcp`, OAuth in the host, link-based prompts, has the write tools) vs. desktop (Figma desktop app → Dev Mode → enable the MCP server; `http://localhost:3845/mcp`; selection-based prompts; no remote-only tools). Recommend remote.
  - Per-harness config, each verified against the catalog's client guide:
    - OpenCode `opencode.json`: `{"mcp": {"figma": {"type": "remote", "url": "https://mcp.figma.com/mcp", "enabled": true}}}`
    - Gemini CLI `settings.json`: `{"mcpServers": {"figma": {"httpUrl": "https://mcp.figma.com/mcp"}}}`
    - Copilot CLI (user MCP config, or `/mcp add` interactively): `{"mcpServers": {"figma": {"type": "http", "url": "https://mcp.figma.com/mcp"}}}`
    - Claude Code: `claude mcp add --transport http figma https://mcp.figma.com/mcp`
  - First call triggers OAuth in the browser. Verify with the `whoami` tool, which is exempt from rate limits.
  - Installing the official skills: copy or symlink `skills/figma-*` from a checkout of `github.com/figma/mcp-server-guide`, pinned to a tag or commit, into the harness skills directory. Note that the repo also ships Claude/Cursor plugin manifests and a Gemini extension; point to its README. No `npx`.
  - Troubleshooting: tools missing → restart the session; 403 → file not shared or wrong seat; desktop server not reachable → Figma desktop app not running.
- [ ] **Step 2: `limits-and-seats.md`.** Rate-limit table (Global Constraints values verbatim), exempt-tools list with the `use_figma` caveat, and the fact that the limits apply to read tools. Budgeting tactics: `get_metadata` once on large frames, then one parallel batch of `get_design_context` on chosen children; reuse responses within the session; don't re-screenshot unchanged nodes. When to switch to REST (`figma_api.py`): MCP absent, quota exhausted, or bulk reads/exports. Edit access: Starter/View/Collab seats are effectively read-only, so say so plainly.
- [ ] **Step 3: `tool-catalog.md`.** Grouped tables (Read / Write / Code Connect / FigJam & Slides), one line per tool with a remote-only flag. Use the tools-and-prompts page; exclude Weave, shaders and generative plugins, listing them in one "out of scope → official skills" line. Include the `create_design_system_rules` prompt, `download_assets` (max 20 nodes), `upload_assets` (PNG/JPG/GIF/WebP, ≤10 MB), `create_new_file` (goes to drafts).
- [ ] **Step 4: `design-to-code.md`** (condensed fallback; ends with "Full rules: official `figma-design-to-code` skill"):
  1. Get `get_design_context` with a screenshot; the screenshot is the visual target, never an asset.
  2. Sparse response → match child node IDs to the screenshot, then fetch the visible children in one parallel batch.
  3. Returned code defaults to React + Tailwind; treat it as a prototype and adapt it to the project stack and layout, not absolute positioning.
  4. Look in the project and installed design libraries for components and tokens first; reuse them, never hardcode values that have a token. Use `get_variable_defs` for tokens.
  5. A Code Connect mapping wins: use the mapped component.
  6. Download every static asset; leave no temporary Figma asset URLs in code; don't redraw SVGs.
  7. Verify only the requested scope against the screenshot; note any out-of-scope mismatches without fixing them.
- [ ] **Step 5: `canvas-write.md`** (condensed fallback; ends with "Full rules: official `figma-use` skill, which is mandatory before `use_figma` when installed"):
  - Inspect existing content before writing.
  - `use_figma` runs plain JS with top-level `await`; send data back with `return`; `console.log` isn't returned; `figma.notify` throws.
  - Colors are 0–1 `{r,g,b}`, with opacity on the paint. Fills and strokes are read-only arrays: clone, modify, reassign.
  - Load fonts (`await figma.loadFontAsync`) before any text edit; check style names with `listAvailableFontsAsync`.
  - Use `await figma.setCurrentPageAsync(page)` once per call (the sync setter throws). For multi-page work, issue parallel calls.
  - Use auto layout for containers. Append the child before setting `HUG`/`FILL`. `resize()` before `layoutSizing*`.
  - Return every created or mutated node ID. Nothing persists between calls, so pass IDs as literals.
  - Set `variable.scopes` explicitly.
  - Place new top-level nodes away from (0,0).
  - On error, follow `safeToRetryWithoutCanvasRead`.
  - Screenshot once after composing and once after a fix.
- [ ] **Step 6: `figjam-slides.md`.** `generate_diagram` (flowchart, Gantt, state, sequence, architecture, ERD; from Mermaid or a description). Draft Mermaid with this repo's `mermaid` skill, then call the tool by name. FigJam reads go through `get_figjam`. Slides edits go through `use_figma`, deferring to `figma-use-slides`. FigJam edits defer to `figma-use-figjam`.
- [ ] **Step 7: `rest-api.md`:**
  - **MCP vs. REST capability table:** reads ✅/✅; canvas nodes ✅/❌; variables ✅/⚠️ Enterprise full members; comments read/✅ write; dev resources —/✅ Dev seat; new files, diagrams and Code Connect ✅/❌.
  - **Command → endpoint → scope table** for every `figma_api.py` subcommand:
    - `file`/`nodes`/`images`/`components`/`styles`: `file_content:read`
    - `comments`: `file_comments:read`
    - `dev-resources`: `file_dev_resources:read`
    - `variables`: `file_variables:read`
    - comment and reaction writes: `file_comments:write`
    - dev-resource writes: `file_dev_resources:write`
    - `variables-write`: `file_variables:write`
  - **Least privilege:** create the token with only the needed scopes; set `FIGMA_TOKEN` in the shell or a secrets manager; never paste it into chat or commit it.
  - **URL rules:** `parse-url`, dash→colon, branch key vs. main key (dev resources need the main key).
  - **Gotchas:**
    - `images` returns signed URLs that expire, so download them promptly.
    - Only the author can delete a comment or reaction.
    - Replies to replies aren't allowed.
    - `variables-write` takes the bulk envelope (`variableCollections`, `variableModes`, `variables`, `variableModeValues`), applied in that order.
    - Exit code 2 means rate-limited; report the wait.
    - A 403 from `variables` or `variables-write` usually means a non-Enterprise plan; use MCP `get_variable_defs` to read and `use_figma` to write.
  - **Write flow:** run without `--yes`, show the dry-run JSON to the user, get confirmation, re-run with `--yes`.
- [ ] **Step 8: `destructive-ops.md`.** Table: operation | why confirm | undo:
  - `use_figma` mutations on files not created in this session: undo via version history.
  - Deleting nodes, pages or components: version history.
  - Variable or collection changes in shared libraries: version history, but published consumers may update.
  - `add_code_connect_map` / `send_code_connect_mappings` on shared components: remap.
  - `create_new_file` team or org placement: delete the file.
  - `generate_image`: spends AI credits, not refundable.
  - Weave runs: credits; out of scope.
  - REST `comment-delete`: **not undoable**.
  - `reaction-delete`: re-add.
  - `dev-resource-delete`: re-create.
  - `variables-write`: version history.

  Rule: state the exact target (file, node, comment) and get an explicit yes before running.
- [ ] **Step 9: Scan and commit**

```sh
grep -nE '127\.0\.0\.1|sudo |curl [^|]*\| *sh|npx |npm install|pip install|os\.getenv|os\.environ\[' skills/figma/references/*.md || echo "scan clean"
git add skills/figma/references && git commit -m "docs(figma): add references" -m "<attribution lines>"
```
Expected: `scan clean`.

### Task 4: `SKILL.md` + eval prompts

**Files:**
- Modify (replace entirely): `skills/figma/SKILL.md`, `tests/figma.md`

**Interfaces:** Consumes every script and reference name from Tasks 1–3 exactly as named.

- [ ] **Step 1: Write `skills/figma/SKILL.md`.** Follow the shape of `skills/github/SKILL.md`. Frontmatter:

```yaml
---
name: figma
description: "Use when working with Figma files or the Figma MCP server — including tasks like \"implement this Figma design\", \"build this screen from a figma.com link\", \"export these icons from Figma as SVG\", \"pull design tokens/variables from Figma into our Tailwind config\", \"add a component with variants to our Figma library\", \"create a FigJam diagram of this flow\", \"map our components with Code Connect\", \"reply to the comments on this Figma file\", \"attach a Storybook link to this Figma component\", \"set up the Figma MCP server\", or \"I'm out of Figma MCP calls\". Routes to Figma's official skills (figma-design-to-code, figma-use, …) when installed, otherwise uses condensed references; falls back to the Figma REST API for reads, comments, dev resources and variables when MCP is missing or out of quota. Do not use for Sketch, Penpot, Adobe XD, Framer, Canva, generic CSS/UI work with no Figma source, Mermaid diagrams with no FigJam target, or Adobe Portfolio sites."
license: MIT
---
```

Body sections, in order:
- `# Figma`: persona line ("senior design engineer…").
- **The top failure mode:** inventing file keys, node IDs, component keys or variable names.
- `## When to use`: concrete triggers (figma.com/design|file|board|slides|proto URLs, MCP tool names, `FIGMA_TOKEN`, official skill names) and anti-triggers (same list as the description).
- `## Operating principles` (7, from the spec):
  1. MCP first. Use REST for reads, comments, dev resources and variables when MCP is missing or out of quota. Canvas edits are MCP-only; say so.
  2. Live state, never guessed: parse the URL with `scripts/figma_api.py parse-url`.
  3. Budget calls (`references/limits-and-seats.md`).
  4. Defer to the official skills when installed. They are mandatory before their tools, e.g. `figma-use` before `use_figma`.
  5. Confirm writes per `references/destructive-ops.md`. REST writes run first without `--yes`.
  6. Never print or echo tokens.
  7. Report seat and plan limits plainly.
- `## Workflow`:
  1. Run `scripts/detect.sh`.
  2. Parse the URL.
  3. Check the budget.
  4. Route with the table.
  5. Confirm destructive or credit-spending steps.
  6. Execute.
  7. Verify: screenshot for visual work, re-read after writes.
  8. Report constraints. If a canvas edit is blocked, offer to leave it as a Figma comment via `comment-post`.
- `## Routing`: the spec's routing table verbatim, plus the out-of-scope line (shaders, generative plugins, Weave, motion, SwiftUI → the official skill if present, else say unsupported). If an official skill is missing, add a one-line pointer to `references/mcp-setup.md` for installing it.
- `## Common task playbooks` (one line each):
  - implement a frame
  - export icons (`download_assets` or REST `images --format svg`)
  - tokens → Tailwind (`get_variable_defs`; REST `variables` on Enterprise)
  - add a component (`figma-use` + `figma-generate-library`)
  - FigJam diagram (`mermaid` skill → `generate_diagram`)
  - Code Connect
  - reply to comments (REST `comments` → `comment-post --reply-to`, dry run first)
  - attach a Storybook link (`dev-resource-create`)
  - out of quota
  - MCP setup
- `## Resources`: one line per script and per reference file.

- [ ] **Step 2: Write `tests/figma.md`** with the spec's prompts.

Should trigger:
- implement a frame from a figma.com URL
- tokens → Tailwind config
- export icons as SVG
- FigJam flowchart of an auth flow
- Button component with variants in the library
- set up the Figma MCP in OpenCode
- out of Figma MCP calls, still read this file
- map React components with Code Connect
- reply to design-review comments
- attach a Storybook link as a dev resource
- edit a canvas while out of quota (should trigger and state the limit)

Should NOT trigger:
- a Sketch symbol
- a Penpot export
- an Adobe XD prototype
- a Framer landing page
- a Canva poster
- "write CSS for a card" with no Figma source
- "draw a Mermaid sequence diagram" with no FigJam target
- an Adobe Portfolio page

- [ ] **Step 3: Lint**

Run: `./scripts/lint.sh && awk '/^---$/{n++; next} n>=2' skills/figma/SKILL.md | wc -l`
Expected: `0 error(s)`, no warnings mentioning `figma`, body ≤150. Then `grep -nE '\b(Read|Bash|Grep|Glob|Edit|Write)\b' skills/figma/SKILL.md` should return no tool-name usages. Ordinary English ("read the file") is fine; reword any hit that names a harness tool.

- [ ] **Step 4: Commit:** `git add skills/figma/SKILL.md tests/figma.md && git commit -m "feat(skill): add figma" -m "<attribution lines>"`

### Task 5: Install and manual eval

**Files:** none changed unless the eval finds a routing bug.

- [ ] **Step 1:** `./scripts/install.sh --target claude --dry-run`, then `./scripts/install.sh --target claude`. Expected: a symlink `~/.claude/skills/figma` → repo.
- [ ] **Step 2:** In a **new** Claude Code session, try two should-trigger prompts and two should-NOT prompts from `tests/figma.md`. Record pass/fail in the final report. If a prompt misroutes, adjust the `description` and re-run Task 4 Step 3.
- [ ] **Step 3:** Run `./scripts/lint.sh` one last time; it must be green. Report the branch state; do not push or open a PR unless asked.
