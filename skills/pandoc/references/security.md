# Security

Pandoc is a powerful document parser/generator. When given untrusted input, several attack surfaces matter.

## Threat model summary

1. **Include directives** (LaTeX, Org, RST, Typst) can read arbitrary files from the host. → Use `--sandbox`.
2. **HTML `iframe src=`** is **fetched** by the HTML reader. → Use `--sandbox` or `-f html+raw_html`.
3. **Embedded resources** (RTF, FB2, EPUB, DOCX, ODT, HTML+`--embed-resources`) can pull arbitrary local files into the output. → Use `--sandbox`.
4. **Pandoc-Markdown reader** is highly permissive and can have pathological inputs that consume large amounts of memory / time. → Use a stricter reader (`commonmark_x`, `gfm`, `commonmark`) and set heap limits.
5. **Generated HTML** is **not sanitized**. Source documents can include raw HTML/JS via `raw_html`/`raw_attribute`. → Sanitize downstream (DOMPurify, bleach, etc.).
6. **Filters** (Lua or JSON) can do anything. → Audit them. Untrusted filters are equivalent to running arbitrary code.
7. **URL fetching** (HTTP/HTTPS) — pandoc fetches inputs given as URLs, plus `--bibliography`, `--csl`, `--epub-metadata`, `--include-*`, etc. → Restrict at the network layer, sandbox, or vet URLs.

## Mitigation checklist for untrusted input

```sh
pandoc --sandbox \
       -f commonmark_x \
       -t html5 \
       -s \
       --no-highlight \
       untrusted.md -o safe.html
# Then pass safe.html through an HTML sanitizer downstream.
```

Optional heap and time bounds:
```sh
pandoc --sandbox -f commonmark_x -t html5 untrusted.md +RTS -M512M -RTS
timeout 10s pandoc --sandbox …
```

## `--sandbox` in detail

`--sandbox[=true|false]` limits I/O operations performed by **readers and writers** to the files explicitly listed on the command line.

What it blocks:
- `\include`, `\input`, `\addbibresource{file}` in LaTeX.
- `#+INCLUDE:` in Org.
- `.. include::` in RST.
- `#import` in Typst.
- HTML `iframe src=` fetches.
- Image / font / stylesheet embedding from arbitrary paths in RTF, FB2, EPUB, DOCX, ODT writers.
- HTML `--embed-resources` pulling local files.

What it does **not** block:
- Filter execution (Lua / JSON filters).
- PDF production (shells out to TeX/Typst/etc.; sandboxing those is a separate problem).
- The reader fetching inputs directly given as URLs on the command line (those are explicit user input).

Note: some readers/writers (e.g. docx) need access to data files (`reference.docx`, `epub.css`). If those live on the filesystem, `--sandbox` will refuse to read them and you'll see an error. For sandboxed services, build pandoc with `embed_data_files` so the data files are baked into the binary.

## Reader choice for untrusted Markdown

| Reader | Verdict |
|---|---|
| `markdown` (Pandoc) | **Avoid for untrusted input.** Permissive, supports raw TeX/HTML, citations, math, footnotes, lots of extensions. Pathological inputs are possible. |
| `commonmark` | Strict CommonMark spec. Safer. No raw TeX, no citations, no footnotes by default. |
| `commonmark_x` | CommonMark + safe extensions (tables, footnotes, definition lists, attributes, smart). **Best balance** for untrusted input. |
| `gfm` | GitHub-Flavored Markdown. Strict and well-tested. |

Disable raw passthrough explicitly even on safe readers:
```sh
pandoc -f commonmark_x-raw_html-raw_tex-raw_attribute untrusted.md
```

## Output sanitization

Pandoc's HTML output is **not** sanitized. If the source contains raw HTML/JS (and the reader allows raw passthrough), it ends up in the output verbatim.

Pipe through a sanitizer downstream:

| Stack | Sanitizer |
|---|---|
| Browser / JS | [DOMPurify](https://github.com/cure53/DOMPurify) |
| Python | [bleach](https://github.com/mozilla/bleach) (deprecated for new use; consider `nh3`) |
| Node | [sanitize-html](https://github.com/apostrophecms/sanitize-html) |
| Ruby | [Loofah](https://github.com/flavorjones/loofah), [sanitize](https://github.com/rgrove/sanitize) |
| Rust | [ammonia](https://github.com/rust-ammonia/ammonia) |

## URL fetching

Pandoc fetches URLs in:
- The positional input file when given as `http(s)://`.
- `--bibliography=URL`
- `--csl=URL`
- `--epub-metadata=URL`
- `--include-in-header=URL`, `--include-before-body=URL`, `--include-after-body=URL`
- `--template=URL`

Controls:
- `--request-header=NAME:VAL` — custom headers (repeatable).
- `--no-check-certificate` — disables TLS verification (use sparingly).
- `http_proxy` env var — proxy.

When operating on untrusted input that may reference remote resources (e.g. HTML with `<img src="https://...">`), either:
1. Run pandoc behind an egress firewall / proxy that restricts outbound destinations.
2. Pre-process the input to strip remote references.
3. Use `--sandbox` (which only blocks file IO; URL fetches still go through but only for assets explicitly named in the input — review what the reader follows).

For maximum isolation, use `pandoc-server`, which runs in `PandocPure` and cannot fetch URLs at all.

## DoS hardening

Pandoc-Markdown's parser has known pathological inputs. Defend with:

1. **Use `commonmark_x` instead of `markdown`** for untrusted input.
2. **Heap limit:**
   ```sh
   pandoc … +RTS -M512M -RTS
   ```
   `-M30M` would be too restrictive for most real documents; tune per workload.
3. **Wall-clock timeout** (e.g. `timeout 30s pandoc …`).
4. **Per-process isolation** (containers, systemd units with memory/CPU caps).
5. **Concurrency limits** at the request layer.

## Filter safety

**Treat filters as untrusted code.** A Lua filter runs in pandoc's embedded Lua interpreter with access to the entire `pandoc.*` module (including `pandoc.pipe` for shell execution) and the standard Lua libraries (file I/O, OS, etc.). A JSON filter runs as a separate process with no sandboxing.

If you accept user-supplied filters, run pandoc in a tight container with no network and read-only filesystem, plus seccomp/AppArmor profiles.

## Embedded data files vs filesystem

When pandoc is built without `embed_data_files`, it reads templates, reference docs, CSL files, etc. from `$DATADIR`. In a sandboxed environment, this is a path the attacker may control by influencing `$XDG_DATA_HOME` / `$HOME`.

Mitigations:
- Build pandoc with `embed_data_files` for a self-contained binary.
- Pin `--data-dir` to a trusted location.
- Pin `--resource-path` to trusted locations only.

## YAML metadata

YAML metadata is parsed with a permissive parser. Don't accept untrusted YAML expecting only specific keys — extra keys may overflow into template variables or affect document rendering in unexpected ways.

For untrusted documents, strip YAML metadata before conversion (e.g. remove leading `---…---` blocks) or filter the metadata via a Lua filter that whitelists keys.

## A note on PDF output

PDF generation always shells out to an external engine. The engine itself (xelatex, weasyprint, typst, …) processes the intermediate format with its own attack surface:

- **LaTeX with `-shell-escape`** can execute arbitrary commands. Pandoc by default does not pass `-shell-escape`; don't add it unless you trust the input absolutely.
- **WeasyPrint / Prince / pagedjs-cli** can fetch remote CSS/fonts/images during PDF generation. Network-isolate the container.

For maximum isolation when generating PDFs from untrusted input:
1. Pre-render the LaTeX/HTML intermediate with `pandoc --sandbox -s -o out.tex …`.
2. Inspect / sanitize the intermediate.
3. Run the engine in a separate, network-isolated container with no `-shell-escape`.

## Quick reference: untrusted-input pipeline

```sh
# Convert untrusted Markdown to safe HTML (no PDF):
pandoc \
  --sandbox \
  -f commonmark_x-raw_html-raw_tex-raw_attribute \
  -t html5 \
  -s --no-highlight \
  --columns 100 \
  --wrap auto \
  untrusted.md -o safe.html
# Then: sanitize-html safe.html > display.html
```

```sh
# Service-grade: pandoc-server in PandocPure
pandoc-server --port 3030 --timeout 5
# All conversions through HTTP POST /. No filters, no PDF, no IO.
```

## Things not to do

- Don't run pandoc on untrusted input as root.
- Don't expose `pandoc-server` to the public internet without a reverse proxy enforcing auth, TLS, and rate limits.
- Don't combine `--sandbox=false` with user-supplied input.
- Don't pass user-controlled paths to `--resource-path`, `--data-dir`, `--include-*`, `--template`, `--reference-doc`, etc. without validation.
- Don't enable `-shell-escape` for any PDF engine on untrusted input.
- Don't trust filter scripts (Lua or JSON) supplied by users.
