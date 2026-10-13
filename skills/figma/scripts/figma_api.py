#!/usr/bin/env python3
"""figma_api.py — Figma REST API: all reads, plus the writes REST supports.

REST cannot create or edit canvas nodes — use the Figma MCP server (use_figma).
Write subcommands print the request and exit unless --yes is given.
Exit codes: 0 ok, 1 error, 2 usage (argparse), 3 rate-limited (429, wait too long).
Token: personal access token in FIGMA_TOKEN (or FIGMA_ACCESS_TOKEN); never printed.
Python 3 stdlib only. Run with --self-test for an offline check.
"""
import argparse
import http.client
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
         "endpoint is plan-gated (variables: Enterprise full members); "
         "only the author can delete a comment/reaction",
    404: "not found: wrong file key or node id (dev resources need the main file key, not a branch key)",
}
MAX_WAIT = 60  # ponytail: one capped retry on 429; longer or unparseable Retry-After → exit 3 and let the agent report it


class NoRedirect(urllib.request.HTTPRedirectHandler):
    """Figma's API never redirects; refusing keeps X-Figma-Token from following a Location."""

    def redirect_request(self, *a, **k):
        return None


urllib.request.install_opener(urllib.request.build_opener(NoRedirect))
SEG = {"key": r"[A-Za-z0-9]+", "node": r"[A-Za-z0-9:;_-]+", "id": r"[A-Za-z0-9_-]+",
       "one": r"[A-Za-z0-9:;_-]+"}  # one: a single node id, no commas


def validate(a):
    """Reject path/query segments that could escape their slot; runs before any URL is built."""
    for attr, kind in (("key", "key"), ("comment_id", "id"), ("reply_to", "id"), ("id", "id"),
                       ("ids", "node"), ("node_ids", "node"), ("node_id", "one")):
        v = getattr(a, attr, None)
        if v is None:
            continue
        parts = ids(v).split(",") if kind == "node" else [v]
        if not all(re.fullmatch(SEG[kind], x) for x in parts):
            sys.exit(f"error: invalid {attr}: {v!r}")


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
    try:
        with open(a.payload, encoding="utf-8") as f:
            body = json.load(f)
    except (OSError, ValueError) as e:
        sys.exit(f"error: cannot read payload {a.payload}: {e}")
    if not isinstance(body, dict):
        sys.exit("error: payload must be a JSON object")
    return "POST", f"/v1/files/{a.key}/variables", {}, body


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


def retry_wait(h):
    """Retry-After seconds (int/float, negatives clamped to 0); None if unparseable (e.g. HTTP-date)."""
    try:
        return max(0.0, float(h))
    except (TypeError, ValueError):
        return None


def fail(msg, code=1):
    print(f"error: {msg}", file=sys.stderr)
    sys.exit(code)


def send(method, url, body, token, retry=True):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method, headers={
        "X-Figma-Token": token, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            raw = r.read()
            status = r.status
        try:
            return json.loads(raw) if raw else {"status": status}
        except ValueError:
            fail(f"non-JSON response: {raw[:200].decode(errors='replace')}")
    except urllib.error.HTTPError as e:
        if 300 <= e.code < 400:
            host = urllib.parse.urlparse(e.headers.get("Location") or "").netloc or "unknown"
            fail(f"HTTP {e.code} redirect to {host} refused (the token is never forwarded)")
        if e.code == 429:
            raw = (e.headers.get("Retry-After") or "").strip() or None  # empty/blank = absent
            wait = retry_wait(raw) if raw else MAX_WAIT + 1
            if retry and wait is not None and wait <= MAX_WAIT:
                time.sleep(wait)
                return send(method, url, body, token, retry=False)
            fail("rate limited (429); no Retry-After given" if raw is None
                 else f"rate limited (429); retry after {raw if wait is None else f'{wait:g}s'}", 3)
        try:
            detail = e.read().decode(errors="replace")[:500]
        except (OSError, http.client.HTTPException):
            detail = ""
        fail(f"HTTP {e.code} {HINTS.get(e.code, '')}\n{detail}")
    except urllib.error.URLError as e:
        fail(f"network: {e.reason}")
    except (OSError, http.client.HTTPException) as e:  # timeouts, resets, truncated bodies
        fail(f"network: {e or type(e).__name__}")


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
    validate(a)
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
    stubbed = lambda *a, **k: (_ for _ in ()).throw(AssertionError("sent without --yes"))
    real_send, send = send, stubbed
    saved = {n: os.environ.pop(n, None) for n in ("FIGMA_TOKEN", "FIGMA_ACCESS_TOKEN")}
    try:
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            assert main(["comment-delete", "K", "C1"]) == 0
        assert json.loads(out.getvalue())["dry_run"] is True
        def limited(retry_after):
            def f(*a, **k):
                raise urllib.error.HTTPError(API, 429, "Too Many Requests", {"Retry-After": retry_after}, None)
            return f

        def run(fn):
            """Call fn with stderr/stdout swallowed (stdout kept in run.out); return its SystemExit code (None if it returned)."""
            run.out, run.err = io.StringIO(), io.StringIO()
            try:
                with contextlib.redirect_stderr(run.err), contextlib.redirect_stdout(run.out):
                    fn()
            except SystemExit as e:
                return 1 if isinstance(e.code, str) else e.code  # sys.exit("msg") exits 1
            return None

        def with_open(stub, fn):
            global send  # real send (its 429 retry recurses via the global) only while urlopen is stubbed
            real, send = urllib.request.urlopen, real_send
            urllib.request.urlopen = stub
            try:
                return run(fn)
            finally:
                urllib.request.urlopen, send = real, stubbed

        get = lambda: real_send("GET", API + "/v1/files/K", None, "t")
        # A long Retry-After must exit 3 immediately, not sleep for hours.
        assert with_open(limited("3600"), get) == 3
        # HTTP-date Retry-After: unparseable counts as too long, no crash.
        assert with_open(limited("Wed, 21 Oct 2026 07:28:00 GMT"), get) == 3
        assert with_open(limited("-5"), get) == 3  # clamped to 0: one retry, then exits 3
        assert with_open(limited(None), get) == 3 and "no Retry-After" in run.err.getvalue()  # absent header: don't invent a number
        for blank in ("", "  "):  # empty/blank header counts as absent too
            assert with_open(limited(blank), get) == 3 and "no Retry-After" in run.err.getvalue(), repr(blank)
        assert retry_wait("1.5") == 1.5 and retry_wait("-5") == 0 and retry_wait("Wed, 21 Oct") is None
        # Network and response failures are clean exit 1, never a traceback.
        def boom(exc):
            def f(*a, **k):
                raise exc
            return f
        for exc in (TimeoutError(), ConnectionResetError(), http.client.IncompleteRead(b""), OSError("x")):
            assert with_open(boom(exc), get) == 1, exc
        class Html(io.BytesIO):
            status = 200

        assert with_open(lambda *a, **k: Html(b"<html>oops"), get) == 1
        assert any(isinstance(h, NoRedirect) for h in urllib.request._opener.handlers)
        # Redirects are refused so the token never follows a Location header.
        assert NoRedirect().redirect_request(None, None, 302, "Found", {}, "https://evil.example/") is None
        assert with_open(boom(urllib.error.HTTPError(API, 302, "Found", {"Location": "https://evil.example/x"}, None)), get) == 1
        # Path segments are validated before any URL is built or printed.
        for argv in (["file", "../x"], ["file", "K?x=1"], ["nodes", "K", ""], ["nodes", "K", "1-2,"],
                     ["images", "K", "../1"], ["comment-delete", "K/../x", "C1"], ["comment-delete", "K", "a/b"],
                     ["reaction-post", "K", "C?1", ":+1:"], ["dev-resources", "K", "--node-ids", ""],
                     ["dev-resource-delete", "K", "../x"], ["dev-resource-create", "K", "1-2,3-4", "n", "https://x.example"], ["comment-post", "K", "hi", "--reply-to", "a b"]):
            assert run(lambda: main(argv)) == 1, argv
            assert run.out.getvalue() == "", argv
        # variables-write payload: missing / invalid / non-object file is a clean error, even in dry-run.
        assert run(lambda: main(["variables-write", "K", "/nonexistent/payload.json"])) == 1
        import tempfile
        with tempfile.NamedTemporaryFile("w", suffix=".json") as tf:
            tf.write("[1]")
            tf.flush()
            assert run(lambda: main(["variables-write", "K", tf.name])) == 1
        assert "only the author can delete" in HINTS[403] and "Dev/Full" not in HINTS[403]
    finally:
        send = real_send
        os.environ.update({k: v for k, v in saved.items() if v is not None})
    print("self-test: ok")
    return 0


if __name__ == "__main__":
    try:
        rc = main()
        sys.stdout.flush()
        sys.exit(rc)
    except BrokenPipeError:  # e.g. `| head`: silence the interpreter-exit flush error too
        os.dup2(os.open(os.devnull, os.O_WRONLY), sys.stdout.fileno())
        sys.exit(1)
