# Pandoc CLI

The `pandoc` executable is the primary interface. This page organizes the CLI surface by concern.

## Synopsis

```
pandoc [OPTIONS] [INPUT-FILE...]
```

- No input file → read from **stdin** (default reader: `markdown`).
- No `-o`/`--output` → write to **stdout** (default writer: `html`).
- Multiple input files → concatenated with blank lines, then parsed as one. Use `--file-scope` to parse each independently (auto for binary inputs).
- `-`-as-filename means stdin.
- `-o -` forces stdout even for binary writers (`docx`, `odt`, `epub2`, `epub3`).

## Format selection

```
-f FORMAT, -r FORMAT, --from=FORMAT, --read=FORMAT
-t FORMAT, -w FORMAT, --to=FORMAT,   --write=FORMAT
```

- Auto-detected from extension if omitted. `.md` → `markdown`, `.html` → `html`, `.tex` → `latex`, `.docx` → `docx`, `.epub` → `epub`, `.pdf` → `pdf` (output), `.rst` → `rst`, etc.
- `FORMAT` accepts `+EXT` and `-EXT` suffixes to toggle extensions:
  ```
  -f markdown+emoji+hard_line_breaks
  -f markdown_strict-fenced_code_blocks
  -f html-native_divs-native_spans
  -t gfm+yaml_metadata_block
  ```
- Discover what's installed:
  ```
  pandoc --list-input-formats
  pandoc --list-output-formats
  pandoc --list-extensions[=FORMAT]    # prefixed +/- = enabled/disabled by default
  ```

## I/O

| Flag | Purpose |
|---|---|
| `-o FILE`, `--output=FILE` | Write to FILE (`-` = stdout). Without it, output goes to stdout. |
| `--data-dir=DIR` | Override the user data directory (default `$HOME/.local/share/pandoc` on \*nix). |
| `-d FILE`, `--defaults=FILE` | Load a YAML/JSON defaults file (see `defaults-and-templates.md`). |
| `--resource-path=PATH` | `:`-separated (`;` on Windows) list of dirs searched for images / includes / bibliographies. CWD must be listed explicitly when used. |
| `--sandbox[=true|false]` | Restrict reader/writer I/O to the files on the command line. **Use for untrusted input.** |
| `--verbose` | Debug-level output to stderr. |
| `--quiet` | Suppress warnings. |
| `--fail-if-warnings` | Nonzero exit on any warning. Great for CI. |
| `--log=FILE` | Machine-readable JSON log of all messages. |
| `--trace` | Print parser-progress tracing (developer-oriented). |

## Standalone & templates

By default pandoc produces a **fragment** (no `<html>`, no `\documentclass`, etc.). Standalone is implied for `pdf`, `epub`, `epub3`, `docx`, `odt`, `fb2`.

| Flag | Purpose |
|---|---|
| `-s`, `--standalone` | Wrap output in the format's standalone template. |
| `--template=FILE\|URL` | Use a custom template (implies `--standalone`). |
| `-V KEY[=VAL]`, `--variable=KEY[=VAL]` | Set a template variable. Repeatable values accumulate into a list. |
| `--variable-json=KEY=JSON` | Set a typed variable (boolean, number, list, map). |
| `-M KEY[=VAL]`, `--metadata=KEY[=VAL]` | Set document metadata (also exposed to templates and filters). |
| `--metadata-file=FILE` | Load YAML/JSON metadata (repeatable; later overrides earlier). |
| `-H FILE`, `--include-in-header=FILE\|URL` | Verbatim injection into the standalone template header. Implies `-s`. |
| `-B FILE`, `--include-before-body=FILE\|URL` | Verbatim injection at start of body. Implies `-s`. |
| `-A FILE`, `--include-after-body=FILE\|URL` | Verbatim injection at end of body. Implies `-s`. |
| `-D FORMAT`, `--print-default-template=FORMAT` | Dump the built-in template for a format. |
| `--print-default-data-file=FILE` | Dump a built-in data file (e.g. `reference.docx`, `epub.css`, `templates/styles.html`). |

## TOC, numbering, sections

| Flag | Purpose |
|---|---|
| `--toc`, `--table-of-contents` | Insert (or instruct the format to insert) a TOC. Requires `-s`. |
| `--toc-depth=N` | Headings included in the TOC (default 3). |
| `--lof`, `--list-of-figures` | Only `latex`/`context`/`docx`. |
| `--lot`, `--list-of-tables` | Only `latex`/`context`/`docx`. |
| `-N`, `--number-sections` | Auto-number headings (LaTeX, ConTeXt, HTML, DOCX, ms, EPUB). |
| `--number-offset=A[,B,…]` | Start numbering at these offsets (implies `-N`). HTML/DOCX only. |
| `--shift-heading-level-by=N` | Shift all headings up or down. With `-N`, a leading level-N heading becomes the metadata `title`. |
| `--top-level-division=default\|section\|chapter\|part` | LaTeX/ConTeXt/DocBook/TEI top-level mapping. |

## Source/output wrap and width

| Flag | Purpose |
|---|---|
| `--wrap=auto\|none\|preserve` | Wrap source-output to `--columns` (auto), never (none), or preserve source newlines (preserve). Default `auto`. |
| `--columns=NUM` | Wrap column (default 72). Also affects plain-text table widths. |
| `--eol=crlf\|lf\|native` | Line endings (default `native`). |
| `--ascii` | Use entities/escapes only (HTML, XML, CommonMark, gfm, Markdown, roff, limited LaTeX). |
| `--markdown-headings=atx\|setext` | Markdown writer heading style (default `atx`). |
| `--reference-links` | Markdown/RST writer: reference-style links instead of inline. |
| `--reference-location=block\|section\|document` | Where reference defs go. |

## Reader options

| Flag | Purpose |
|---|---|
| `--track-changes=accept\|reject\|all` | DOCX reader. Default `accept`. `all` wraps changes in spans for scripting. |
| `--extract-media=DIR\|FILE.zip` | Extract images/media from input; rewrites the AST to point at the extracted files. Used heavily for DOCX/EPUB → Markdown. |
| `--abbreviations=FILE` | List of abbreviations (Markdown reader; prevents period-followed-by-space being treated as sentence end). |
| `--default-image-extension=EXT` | Auto-append `.png` etc. to image paths missing an extension (Markdown/LaTeX readers). |
| `--preserve-tabs` | Don't expand tabs in code blocks. |
| `--tab-stop=N` | Tab width (default 4). |
| `--file-scope` | Parse multiple files independently and prefix identifiers. Auto for binary inputs. |
| `--strip-comments` | Strip HTML comments rather than passing through. |
| `--ipynb-output=all\|none\|best` | How to render Jupyter output cells (default `best`). |
| `--typst-input=KEY[=VAL]` | Set a value for the typst reader's `sys.inputs`. |

## Writer options (general)

| Flag | Purpose |
|---|---|
| `--embed-resources` | Embed scripts/styles/images/videos as `data:` URIs in HTML output. Replaces deprecated `--self-contained`. |
| `--link-images` | (ODT only) Link instead of embed. |
| `--html-q-tags` | `<q>` for quotes in HTML (needs `smart` extension on the reader). |
| `--syntax-highlighting=default\|none\|idiomatic\|STYLE\|FILE.theme` | Code highlighting. Built-in styles: `pygments` (default), `kate`, `monochrome`, `breezeDark`, `espresso`, `zenburn`, `haddock`, `tango`. |
| `--syntax-definition=FILE.xml` | Add a KDE XML syntax definition (e.g. a custom language). Repeatable. |
| `--print-highlight-style=STYLE\|FILE` | Dump a style as JSON (`.theme`) for editing. |
| `--dpi=NUMBER` | Default DPI for px↔in conversions (default 96). |
| `--listings` | Use LaTeX `listings` package for code (legacy; prefer `--syntax-highlighting`). |
| `--id-prefix=STRING` | Prefix all auto-generated identifiers to avoid collisions. |
| `--title-prefix=STRING` | HTML only; prefixes `<title>`. |
| `--css=URL` | HTML/EPUB stylesheet (repeatable). |
| `--reference-doc=FILE\|URL` | DOCX/ODT/PPTX style reference document. |
| `--request-header=NAME:VAL` | HTTP header for URL fetching (repeatable). |
| `--no-check-certificate` | Disable TLS cert verification for URL fetches. |

## DOCX / ODT / PPTX

| Flag | Purpose |
|---|---|
| `--reference-doc=FILE` | Styles, margins, headers/footers (DOCX/ODT), slide layouts (PPTX). |
| `--track-changes=…` | (reader) `accept`/`reject`/`all`. |
| `--extract-media=…` | (reader) Pull out images/media. |
| `--split-level=N` | (epub3 / chunkedhtml) Split into chapters at heading level N. (Was `--epub-chapter-level`.) |

## EPUB

| Flag | Purpose |
|---|---|
| `--epub-cover-image=FILE` | Cover image (≤1000px recommended). |
| `--epub-metadata=FILE` | Dublin Core XML (or use YAML metadata). |
| `--epub-embed-font=FILE` | Embed a font (repeatable; wildcards OK). Must be referenced in CSS `@font-face`. |
| `--epub-subdirectory=DIRNAME` | OCF subdir name (default `EPUB`; `''` = top level). |
| `--epub-title-page=true\|false` | Generate a title page (default true). |
| `--css=FILE\|URL` | CSS for the book. |

## Citations

| Flag | Purpose |
|---|---|
| `-C`, `--citeproc` | Process citations using citeproc/CSL. |
| `--bibliography=FILE` | Bibliography (repeatable; URLs OK). Auto-detect format from extension. |
| `--csl=FILE` | CSL style (default `chicago-author-date`). |
| `--citation-abbreviations=FILE` | JSON of journal abbreviations. |
| `--natbib` | LaTeX output: emit natbib `\cite` commands (no citeproc). |
| `--biblatex` | LaTeX output: emit biblatex `\cite` commands (no citeproc). |

## Math (HTML output)

| Flag | Purpose |
|---|---|
| `--mathjax[=URL]` | Wrap math in MathJax delimiters; load MathJax JS (default Cloudflare CDN). |
| `--katex[=URL]` | Use KaTeX (faster than MathJax). |
| `--mathml` | Render as MathML (native in epub3, docbook, jats, html5; default in odt). |
| `--webtex[=URL]` | Convert math to `<img>` referencing a URL-encoded formula (default CodeCogs). |
| `--gladtex` | Wrap in `<eq>` for `gladtex` post-processing. |

## PDF

| Flag | Purpose |
|---|---|
| `--pdf-engine=PROGRAM` | One of: `pdflatex`, `xelatex`, `lualatex`, `latexmk`, `tectonic`, `wkhtmltopdf`, `weasyprint`, `pagedjs-cli`, `prince`, `context`, `groff`, `pdfroff`, `typst`. Default per `-t`. |
| `--pdf-engine-opt=STRING` | Pass through a flag to the PDF engine. Repeatable. |

PDF triggers when `-o` ends in `.pdf`. See `pdf-engines.md` for picking an engine.

## Introspection

```sh
pandoc -v / --version                  # version + features + user data dir
pandoc -h / --help                     # usage
pandoc --list-input-formats
pandoc --list-output-formats
pandoc --list-extensions[=FORMAT]      # +ext (enabled) / -ext (disabled)
pandoc --list-highlight-languages      # supported syntax-highlight languages
pandoc --list-highlight-styles         # supported highlight color schemes
pandoc -D FORMAT                       # dump default template for FORMAT
pandoc --print-default-data-file=FILE  # dump bundled data file (reference.docx, epub.css, …)
pandoc --print-highlight-style=STYLE   # dump style as JSON .theme for editing
pandoc --bash-completion               # bash completion script
```

## Filters

| Flag | Purpose |
|---|---|
| `-F PROGRAM`, `--filter=PROGRAM` | JSON filter; receives `argv[1] = TARGET_FORMAT`. |
| `-L SCRIPT`, `--lua-filter=SCRIPT` | Lua filter; runs in the embedded Lua 5.4 interpreter. |

Filters apply in **command-line order**, interleaved with `--citeproc` (which itself is implemented as a built-in filter). See `filters.md`.

Lookup order:
- JSON filter: explicit path → `$DATADIR/filters/` → `$PATH` (executable only).
- Lua filter: explicit path → `$DATADIR/filters/`.

## Reading from URLs

```sh
pandoc -f html -t markdown https://www.fsf.org
pandoc -f html -t markdown --request-header User-Agent:"Mozilla/5.0" https://...
# Proxy via env var: http_proxy=http://...
```

## Stdin / stdout patterns

```sh
# Pipe Markdown to HTML
echo "**hi**" | pandoc

# Pipe through with explicit formats
curl -s https://example.com/page.html | pandoc -f html -t markdown > page.md

# Force stdout for binary (default: refuses to write binary to terminal)
pandoc in.md -o -                      # writes HTML to stdout (default writer)
pandoc in.md -t docx -o -              # forces docx bytes to stdout
```

## Exit codes (selected)

| Code | Meaning |
|---|---|
| 0 | Success |
| 1 | PandocIOError |
| 3 | PandocFailOnWarningError |
| 6 | PandocOptionError |
| 21 / 22 | Unknown reader / writer |
| 23 | Unsupported extension |
| 24 / 25 | Citeproc / bibliography error |
| 31 | EPUB subdirectory error |
| 43 / 47 / 66 | PDF error / PDF program not found / MakePDF |
| 61 | HttpError |
| 83 / 84 | Filter / Lua error |
| 91 | Macro loop |
| 92 / 93 | UTF-8 / ipynb decoding |
| 97 / 98 / 99 | Could not find data / metadata / resource file |

Full list with `pandoc --help` and in the User's Guide.

## Tips for agents

- **Always include `-s` for HTML, LaTeX, RTF, ICML, OPML, reveal.js, beamer, etc.** Skipping it produces a fragment that opens as an empty page or invalid file.
- **For multi-flag conversions, write a `-d build.yaml`.** Easier to read, version-controllable, and inherits cleanly across CI runs. See `defaults-and-templates.md`.
- **Quote filenames with spaces.** And paths containing `&` or `$`.
- **Don't combine `--citeproc` with `--natbib`/`--biblatex`.** They're mutually exclusive.
- **For sandboxed runs, prefer `commonmark_x` over `markdown`.** Pandoc-Markdown is a powerful but permissive parser; CommonMark is safer for hostile input.
- **`-t native` dumps the AST.** Use it (and `-t json | jq .`) to debug "why did pandoc do that".
