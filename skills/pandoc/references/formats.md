# Pandoc formats

Pandoc 3.x reads ~50 formats and writes ~70. This page is a per-format reference: what works, gotchas, and recommended flags.

## Input formats

Names accepted by `-f`/`--from`. Discover live with `pandoc --list-input-formats`.

### Lightweight markup

| Format | Notes |
|---|---|
| `markdown` | Pandoc's extended Markdown; very permissive; supports YAML metadata, footnotes, citations, tables (4 styles), math, raw blocks, divs/spans. **Avoid on untrusted input** (use `commonmark`/`commonmark_x`). |
| `markdown_strict` | Original Markdown.pl-compatible; no extensions. |
| `markdown_phpextra` | PHP Markdown Extra. |
| `markdown_mmd` | MultiMarkdown. |
| `markdown_github` | Deprecated; use `gfm`. |
| `gfm` | GitHub-Flavored Markdown (CommonMark-based). Safer than `markdown` for untrusted input. |
| `commonmark` | Strict CommonMark. |
| `commonmark_x` | CommonMark + pandoc extensions (tables, footnotes, definition lists). Best balance of safety and expressiveness. |
| `djot` | New CommonMark successor by John MacFarlane. Cleaner grammar. |
| `rst` | reStructuredText. Round-trips well. |
| `org` | Emacs Org-mode. Honors `#+OPTIONS:` and similar directives. |
| `asciidoc` | AsciiDoctor flavor. |
| `textile` | Textile. |
| `muse` | Emacs Muse. |
| `t2t` | txt2tags. |
| `creole` | Creole 1.0. |

### HTML

| `html` | HTML5 / HTML4. `<div>`/`<span>` become native pandoc Divs/Spans by default (`+native_divs+native_spans`). For Markdown output, strip with `-f html-native_divs-native_spans` to avoid `:::` clutter. `iframe` `src=` is **fetched** — security concern; sandbox untrusted input. |

### Word-processor / publishing

| Format | Notes |
|---|---|
| `docx` | Word docx. Implies `--file-scope`. `--track-changes=accept\|reject\|all`. `--extract-media=DIR` to pull out images. `-f docx+styles` preserves all paragraph styles as `custom-style="…"` Divs/Spans for round-tripping. |
| `odt` | OpenDocument text. |
| `rtf` | Rich Text Format. |
| `epub` | EPUB 2 or 3. Implies `--file-scope`. `--extract-media` recommended. |
| `fb2` | FictionBook2. |
| `ipynb` | Jupyter notebook. `--ipynb-output=best\|all\|none` controls how output cells render. |
| `typst` | Typst. |
| `latex` | LaTeX. Macros are expanded best-effort; complex packages may not survive. |
| `man` | roff man pages. |
| `mdoc` | mdoc(7) BSD man pages. |
| `pod` | Perl POD. |
| `haddock` | Haskell Haddock. |
| `pptx` | PowerPoint. Slide text and structure preserved; animations and complex layouts dropped. |
| `docbook` / `jats` / `bits` | DocBook XML and JATS XML (BITS is an alias for JATS). |
| `opml` | OPML outlines. |
| `vimwiki` | Vimwiki. |
| `mediawiki` / `dokuwiki` / `tikiwiki` / `twiki` / `jira` | Wiki markups. |

### Data / bibliography

| Format | Notes |
|---|---|
| `csv` / `tsv` | Tables only. Each file becomes a single-table document. |
| `xlsx` | Excel. Read-only (no write). |
| `json` / `xml` | Pandoc's native AST in JSON or XML form (round-trip with `pandoc -t json` / `-t xml`). |
| `native` | Pandoc's native AST as Haskell-printed text. Read with `-f native`; write with `-t native`. Best for AST debugging. |
| `bibtex` / `biblatex` / `csljson` / `ris` / `endnotexml` | Bibliography readers. Output as `bibtex`/`biblatex`/`csljson`, or use directly with `--bibliography=`. |

### Notably **NOT** supported as input

- **PDF.** Pandoc cannot read PDF. Route to MarkItDown, Marker, Docling, Unstructured, MinerU, or open the PDF in Word/Google Docs and save as DOCX.
- **`.doc`** (old Word binary). Use `antiword` + DocBook pipe: `antiword -x db in.doc | pandoc -f docbook -o out.md`.
- **Images.** Pandoc treats images as opaque references; it does not OCR.
- **Video / audio.** No support; route via MarkItDown or Whisper.

## Output formats

Discover with `pandoc --list-output-formats`.

### Lightweight markup

| Format | Notes |
|---|---|
| `markdown` | Pandoc Markdown. `--markdown-headings=atx\|setext`, `--wrap=auto\|none\|preserve`, `--reference-links` and `--reference-location=block\|section\|document` style controls. |
| `gfm` | GitHub-Flavored Markdown. |
| `commonmark` / `commonmark_x` | CommonMark. |
| `djot` | Djot. |
| `markdown_strict` / `markdown_phpextra` / `markdown_mmd` / `markua` | Other Markdown flavors. |
| `rst` | reStructuredText. Use `--list-tables` for list-table output. |
| `org` | Emacs Org-mode. |
| `asciidoc` / `asciidoc_legacy` | AsciiDoctor / asciidoc-py. |
| `textile` | Textile. |
| `muse` | Emacs Muse. |
| `bbcode` (and `_phpbb`, `_steam`, `_xenforo`, `_fluxbb`, `_hubzilla`) | Forum BBCode flavors. |
| `xwiki` / `zimwiki` / `mediawiki` / `dokuwiki` / `jira` | Wiki output. |
| `plain` | Plain text (no formatting). |
| `ansi` | Terminal-formatted with ANSI escape codes. Useful for `pandoc in.md -t ansi` in a terminal. |

### HTML & web

| Format | Notes |
|---|---|
| `html` / `html5` | HTML5 (polyglot). Default writer. Use `-s` for standalone. Use `--embed-resources` to inline scripts/styles/images. `--css=URL` for stylesheets. |
| `html4` | XHTML 1.0 Transitional. |
| `chunkedhtml` | Zip of multi-page HTML or, if `-o` has no extension, an unpacked directory. `--chunk-template="%i.html"` controls filenames. |

### Slides

| Format | Notes |
|---|---|
| `revealjs` | reveal.js. `-s -i --katex -V theme=… -V revealjs-url=…`. See `slides.md`. |
| `beamer` | PDF via LaTeX. `-V theme:Madrid -V aspectratio=169`. |
| `pptx` | PowerPoint. `--reference-doc=template.pptx` for house style. |
| `slidy` / `slideous` / `s5` / `dzslides` | Other HTML slide frameworks. |

### Word-processor / publishing

| Format | Notes |
|---|---|
| `docx` | Word. `--reference-doc=ref.docx` for styles. Auto-standalone. |
| `odt` | OpenDocument text. `--reference-doc=ref.odt`. |
| `opendocument` | OpenDocument XML (just the body). |
| `rtf` | RTF. Use `-s` for standalone. |
| `epub` / `epub3` / `epub2` | EPUB. `--epub-cover-image`, `--epub-embed-font`, `--epub-metadata`, `--css`, `--split-level=N`. See `epub.md`. |
| `fb2` | FictionBook2. |
| `icml` | InDesign ICML. `-s` required. |
| `pdf` | PDF (via `--pdf-engine`). See `pdf-engines.md`. |
| `latex` | LaTeX source. Use `-s` for standalone. `--listings` for code (legacy). `--top-level-division=chapter\|part`. |
| `context` | ConTeXt. |
| `texinfo` | GNU Texinfo. |
| `ms` | roff ms. |
| `man` | roff man page. |
| `markdown` (with `--standalone`) | Standalone Markdown with YAML metadata header. |
| `ipynb` | Jupyter notebook. |
| `typst` | Typst source. |
| `vimdoc` | Vim help (`:help`-style). |
| `tei` | TEI Simple. |
| `docbook` / `docbook4` / `docbook5` | DocBook XML. |
| `jats` / `jats_archiving` / `jats_articleauthoring` / `jats_publishing` | JATS XML (default = archiving). |
| `haddock` | Haskell Haddock. |
| `opml` | OPML. |

### Serialization

| `json` / `xml` / `native` | Pandoc's AST. Use for filter debugging and `pandoc-server` pipelines. |

### Bibliography

| `bibtex` / `biblatex` / `csljson` | Bibliography output (re-emit a bib file in a different format). |

## Per-format cheat sheet

### Markdown → DOCX

```sh
pandoc in.md --reference-doc=house.docx -o out.docx
```
- Standalone is implicit. `--toc --toc-depth=2` adds a TOC instruction.
- Raw OpenXML: ```` ```{=openxml} ```` blocks for page breaks etc.
- `--top-level-division=chapter` inserts section breaks before H1.

### DOCX → Markdown

```sh
pandoc in.docx --extract-media=media --wrap=none -t markdown -o out.md
```
- `-f docx+styles` preserves all paragraph styles as `custom-style="…"` Divs for round-tripping.
- `--track-changes=accept\|reject\|all`.

### HTML → Markdown

```sh
pandoc -f html-native_divs-native_spans -t markdown in.html -o out.md
```
- Drop the `-native_divs-native_spans` to keep HTML containers as pandoc Divs/Spans.
- `--shift-heading-level-by=-1` if HTML uses H1 for title and H2+ for sections.

### Markdown → PDF (LaTeX)

```sh
pandoc --pdf-engine=xelatex \
       -V geometry:margin=1in -V mainfont="EB Garamond" -V fontsize=11pt \
       --toc in.md -o out.pdf
```
- Switch `--pdf-engine` based on needs (see `pdf-engines.md`).
- Inspect failures: `pandoc -s -o out.tex in.md && xelatex out.tex`.

### Markdown → EPUB

```sh
pandoc -t epub3 --epub-cover-image=cover.jpg --css=epub.css \
       --split-level=2 --toc --toc-depth=2 chap*/*.md -o book.epub
```
- See `epub.md` for YAML metadata.

### Markdown → reveal.js slides

```sh
pandoc -t revealjs -s -i --katex -V theme=moon slides.md -o slides.html
```
- See `slides.md`.

### Markdown → PPTX

```sh
pandoc --reference-doc=template.pptx slides.md -o slides.pptx
```
- Reference doc must contain the standard layout names. See `slides.md`.

### CSV → Markdown table

```sh
pandoc data.csv -o data.md
```
- `--columns=120` widens the rendered table.

### LaTeX → DOCX

```sh
pandoc paper.tex -o paper.docx
```
- Pandoc parses many but not all LaTeX packages. Inspect AST first: `pandoc paper.tex -t native | less`.
- `--natbib`/`--biblatex` only emit raw `\cite`, no formatting; for rendered citations use `--citeproc --bibliography=refs.bib`.

### Bibliography format conversion

```sh
pandoc refs.bib -s -t csljson -o refs.json
pandoc refs.bib -s -t markdown -o refs.md   # CSL YAML refs in Markdown
pandoc refs.bib -s --citeproc -o refs.html  # formatted bibliography
```

### Round-tripping caveats

- **Markdown ↔ DOCX:** structure preserved, but custom Word styles need `-f docx+styles` round-trip mode.
- **HTML ↔ Markdown:** lossy in both directions; tables in HTML may end up as Pandoc grid tables which look odd in Markdown source.
- **DOCX ↔ ODT:** mostly clean via Pandoc AST; use the matching `--reference-doc` for each writer.
- **PPTX ↔ Markdown:** slide structure preserved (via `--slide-level`); animations, transitions, complex layouts lost.
- **EPUB ↔ DOCX:** structure preserved; CSS dropped on input; styles must be reapplied via `--reference-doc` on output.

## Extension toggles

Format-specific extensions toggle with `+EXT` / `-EXT` on `-f` or `-t`:

```sh
pandoc -f markdown+emoji+hard_line_breaks -t html5 in.md
pandoc -f markdown-implicit_figures      -t docx  in.md
pandoc -f markdown_strict+fenced_code_blocks ...
pandoc -t markdown+gfm_auto_identifiers  ...
```

Discover per-format:
```sh
pandoc --list-extensions=markdown      # all 50+ pandoc-markdown extensions, +/- = default
pandoc --list-extensions=gfm
pandoc --list-extensions=html
```

Commonly toggled:
- `+yaml_metadata_block` — YAML metadata at top of document.
- `+citations` — `[@key]` syntax (default in `markdown`, off in `commonmark`/`gfm`).
- `+tex_math_dollars`, `+tex_math_single_backslash`, `+tex_math_double_backslash`, `+tex_math_gfm` — math syntax.
- `+raw_html`, `+raw_tex`, `+raw_attribute` — passthrough raw blocks.
- `+fenced_divs`, `+bracketed_spans` — `:::` containers and `[…]{.class}` spans.
- `+native_divs`, `+native_spans` — keep HTML `<div>`/`<span>` as pandoc Divs/Spans on HTML input.
- `+implicit_figures` — single-image paragraphs become figures.
- `+rebase_relative_paths` — when concatenating multiple Markdown files, rewrite image/link paths relative to each source file.
- `+styles` — DOCX/ODT reader: preserve all paragraph styles as `custom-style="…"`.
- `+attributes`, `+header_attributes`, `+link_attributes`, `+fenced_code_attributes` — `{#id .class key=val}` attribute syntax.
- `+gutenberg` — Project Gutenberg metadata extras.
