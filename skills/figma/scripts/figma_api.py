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
         "endpoint is plan-gated (variables: Enterprise full members; dev resources: may need a Dev/Full seat)",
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
        body["comment_id"] = a.reply_to  # replies inherit the parent's position
    elif a.node_id:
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
    assert build("comment-post", "K", "hi", "--reply-to", "C1", "--node-id", "1-2")[2] == {"message": "hi", "comment_id": "C1"}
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
