# pandoc-server

`pandoc-server` is the same `pandoc` binary, started in **HTTP server mode**. It exposes a small JSON API for running conversions in a sandboxed `PandocPure` monad (no I/O guarantees).

## Why use it

- You want pandoc as a long-lived service (no per-request CLI startup cost).
- You want a hard guarantee that pandoc cannot read files or fetch URLs (stronger than `--sandbox`).
- You need to integrate pandoc from a non-Haskell host without shelling out.
- You're rendering many small snippets (use `/batch`).

## Why not use it

- **No PDF output.** PDF requires shelling out to a TeX engine, which `PandocPure` disallows.
- **No filters.** Lua and JSON filters both need I/O.
- **No HTTP fetches.** All assets must be supplied in-band via the `files` map (see below).
- **No reading from disk.** Same reason.

For PDF or filter-using workloads, fall back to the regular CLI (run inside a container if you need isolation).

## Starting the server

The `pandoc` binary must be built with `+server` (the default for official binaries — check with `pandoc --version | grep Features`).

Either:
1. Rename or symlink the binary to `pandoc-server`:
   ```sh
   ln -s "$(command -v pandoc)" /usr/local/bin/pandoc-server
   pandoc-server --port 3030
   ```
2. Or run as a CGI script by symlinking to `pandoc-server.cgi`.

### Options

```
--port NUM           # default 3030
--timeout SECONDS    # default 2; or PANDOC_SERVER_TIMEOUT env var for CGI
--help
--version
```

## API endpoints

All POST endpoints accept JSON bodies. Responses content-negotiate on `Accept`:
- `application/json` → JSON wrapping a base64 body.
- `text/plain` → the raw textual output.
- `application/octet-stream` → raw binary output.

### `POST /`

Single conversion. Request body keys mirror CLI options.

```sh
curl -sX POST http://localhost:3030/ \
  -H 'Content-Type: application/json' \
  -d '{
    "text": "# Hello\n\nWorld.",
    "from": "markdown",
    "to":   "html",
    "standalone": true
  }'
```

Common request fields:

| Field | Type | Meaning |
|---|---|---|
| `text` | string (base64 for binary inputs) | The input document. |
| `from` | string | Reader format. |
| `to` | string | Writer format. |
| `standalone` | bool | Same as `-s`. |
| `template` | string | Template *content* (not path). |
| `variables` | object | Same as `-V key=val`. |
| `metadata` | object | Same as `-M`. |
| `wrap` | string | `auto` / `none` / `preserve`. |
| `columns` | number | Wrap width. |
| `table-of-contents` | bool | TOC. |
| `toc-depth` | number | |
| `number-sections` | bool | |
| `html-math-method` | object | `{method: mathjax\|katex\|mathml\|webtex, url?: …}`. |
| `incremental` | bool | `-i` for slides. |
| `slide-level` | number | |
| `reference-doc` | string (base64) | DOCX/ODT/PPTX reference content. |
| `epub-cover-image` | string (base64) | EPUB cover content. |
| `bibliography` | array of strings | Bibliography content (text), not paths. |
| `csl` | string | CSL content. |
| `citeproc` | bool | Process citations. |
| `cite-method` | string | `citeproc` / `natbib` / `biblatex`. |
| `embed-resources` | bool | |
| `files` | object `{path: base64-content}` | **In-band asset bundle.** See below. |

### `POST /batch`

Same as `/` but takes an **array** of request objects and returns an array of results. Single TCP roundtrip for many small conversions.

```sh
curl -sX POST http://localhost:3030/batch \
  -H 'Content-Type: application/json' \
  -d '[
    {"text": "# A", "from": "markdown", "to": "html"},
    {"text": "# B", "from": "markdown", "to": "html"}
  ]'
```

### `GET /version`

Returns the running pandoc version.

```sh
curl -s http://localhost:3030/version
# {"pandoc-version": [3, 10], "pandoc-types-version": [1, 24, ...]}
```

### `GET /babelmark`

Compatibility endpoint for the [Babelmark](https://babelmark.github.io/) Markdown comparison site. Query params: `text`, `from`, `to`, `standalone`. Returns `{html, version}`.

## The `files` map (in-band assets)

Because the server cannot read from disk, any resources you reference by path must be uploaded inline:

```json
{
  "text": "# Doc\n\n![](image.png)\n\nSee [@doe99].",
  "from": "markdown",
  "to": "html",
  "standalone": true,
  "citeproc": true,
  "bibliography": ["@book{doe99, title={Doe}, author={Jane Doe}, year={1999}}"],
  "files": {
    "image.png": "iVBORw0KGgoAAAANSUhEUgAA…(base64)…"
  }
}
```

The `files` map is conceptually the working directory the conversion runs in.

## Containerized deployment

The official `pandoc/core` image works:

```sh
docker run --rm -p 3030:3030 \
  --entrypoint pandoc-server \
  pandoc/core --port 3030
```

For TLS / auth, put a reverse proxy in front (Caddy, nginx, Traefik). `pandoc-server` has **no built-in auth**.

## When CLI > pandoc-server

| Need | Use |
|---|---|
| PDF output | CLI |
| Filters (Lua or JSON) | CLI |
| Reading local files / fetching URLs | CLI |
| Long-running interactive operator | CLI |
| Single conversion, no isolation requirement | CLI |
| Multi-tenant web service | pandoc-server (with reverse proxy) |
| Many small conversions in one batch | pandoc-server `/batch` |
| Hostile-input conversion with hard isolation | pandoc-server |

## Client-side usage example (Python)

```python
import base64
import requests

def convert(text, *, from_fmt="markdown", to_fmt="html", **opts):
    body = {"text": text, "from": from_fmt, "to": to_fmt, **opts}
    r = requests.post("http://localhost:3030/", json=body, timeout=10)
    r.raise_for_status()
    return r.text

html = convert("# Hello", standalone=True)
print(html)
```

## Limitations recap

`pandoc-server` runs in pandoc's `PandocPure` monad. This guarantees:
- No file reads.
- No file writes.
- No network access.
- No shelled-out commands.
- No Lua/JSON filters (they require IO).
- No PDF (requires shelling out).

The tradeoff is unbeatable I/O isolation for the cost of flexibility.
