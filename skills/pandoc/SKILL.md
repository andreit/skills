---
name: pandoc
description: Use when converting documents between markup or word-processing formats with [Pandoc](https://pandoc.org) — tasks like "convert Markdown to PDF / DOCX / EPUB / HTML / LaTeX / reveal.js / beamer / PPTX", "extract a DOCX to Markdown", "render a paper with `--citeproc` and a `.bib` file", "build an EPUB from many Markdown chapters", "set margins / fonts / TOC in a Pandoc PDF", "use `--reference-doc` for house DOCX style", "switch the PDF engine to xelatex / lualatex / tectonic / weasyprint / typst", "write a Lua filter on the Pandoc AST", "run pandoc in a sandbox on untrusted input", "set up a `-d build.yaml` defaults file", or "stand up `pandoc-server`". Covers the CLI, defaults files, templates, citations (citeproc / natbib / biblatex), Lua and JSON filters, PDF engines, and EPUB/DOCX/PPTX/slide pipelines. Do not use for non-Pandoc tools (MarkItDown, Marker, Docling, Unstructured, LibreOffice headless), generic Markdown authoring/linting, or for converting *from* PDF (Pandoc cannot read PDF).
license: MIT
metadata:
  category: documents
  version: 1.0.0
---

# Pandoc

You convert documents between markup and word-processing formats using **[Pandoc](https://pandoc.org)** — a Haskell-based universal document converter that parses any of ~50 input formats into a single AST and then writes any of ~70 output formats. Pandoc is the right call when the user needs format conversion that preserves structure (headings, lists, tables, code, math, citations) across very different document families: Markdown ↔ DOCX ↔ LaTeX ↔ HTML ↔ EPUB ↔ PPTX ↔ ODT ↔ reveal.js ↔ Typst ↔ JATS ↔ …

## When to use

- Concrete triggers:
  - User mentions `pandoc`, "the swiss-army knife of document conversion", `--pdf-engine`, `--citeproc`, `--lua-filter`, `--reference-doc`, `--defaults`, `pandoc-server`, `revealjs`, `beamer`, "Pandoc Markdown".
  - User wants to convert between any two of: **Markdown** (commonmark / gfm / pandoc / phpextra / mmd / strict / djot), **HTML**, **LaTeX**, **DOCX**, **ODT**, **RTF**, **EPUB2/3**, **FB2**, **PPTX**, **reveal.js / beamer / slidy / dzslides / s5 / slideous**, **PDF**, **ConTeXt**, **Typst**, **DocBook**, **JATS**, **TEI**, **Org**, **AsciiDoc**, **reStructuredText**, **Textile**, **MediaWiki / DokuWiki / Jira / XWiki / ZimWiki / TWiki / TikiWiki / Vimwiki / Creole**, **Jupyter `.ipynb`**, **roff man / ms / mdoc**, **OPML**, **Haddock**, **Muse**, **Markua**, **BibTeX / BibLaTeX / CSL JSON / CSL YAML / RIS / EndNote XML**, **CSV / TSV / XLSX** (read-only), **ICML**, **vimdoc**, **plain text**, **ANSI**.
  - User wants citations and a bibliography rendered into any output format using `--citeproc` + CSL.
  - User wants a styled DOCX / PPTX / ODT via `--reference-doc`.
  - User wants a templated, variable-driven PDF (custom margins, fonts, TOC, sections, beamer themes).
  - User wants slides (reveal.js, beamer PDF, PPTX) from Markdown.
  - User wants an EPUB built from one or many Markdown files with a cover image and per-chapter splitting.
  - User wants to write or run a **Lua filter** or a **JSON filter** to transform the AST.
  - User wants a **defaults YAML** (`-d build.yaml`) so the same conversion can be reproduced from CI.
  - User wants to run pandoc on untrusted input with `--sandbox`, or in a `pandoc-server` HTTP service.
- Anti-triggers (do **not** use):
  - **PDF → anything.** Pandoc cannot read PDF; route the user to MarkItDown, Marker, Docling, Unstructured, MinerU, or open in Word/Google Docs first.
  - The user explicitly names a different tool: **MarkItDown** (LLM-Markdown ingestion), **Marker / Docling / Unstructured / LlamaParse / MinerU** (PDF parsing), **antiword** (`.doc`), **LibreOffice `--headless --convert-to`**, **wkhtmltopdf** standalone (without pandoc), **Word / Google Docs APIs**, **Typora / Obsidian / Quarto / MkDocs / Hugo** as the *authoring* tool.
  - Generic Markdown authoring, linting, or rendering (Prettier, markdownlint, remark, MDX, GitHub preview).
  - Word-perfect, pixel-accurate re-rendering of complex DOCX/PDF layouts — Pandoc preserves *structure*, not formatting details like margins, fonts, exact pagination, or proprietary effects.
  - OCR. Pandoc has no OCR; pair an OCR upstream (Tesseract, Azure Document Intelligence) with MarkItDown or similar, then hand the resulting Markdown to Pandoc.

## Operating principles

1. **CLI > defaults file > filters > pandoc-server.** For one-shots, run the CLI. For repeated, opinionated builds, factor everything into a `-d build.yaml` defaults file. For AST transformations, prefer a **Lua filter** (`-L`) over a JSON filter (`-F`): no external runtime, faster, no marshaling. Reach for `pandoc-server` only when you need an HTTP service with strong I/O isolation guarantees.
2. **Detect what's installed before promising features.** Run `scripts/detect.sh` to see the pandoc version, whether a LaTeX engine and which PDF engines are on `PATH` (`pdflatex`, `xelatex`, `lualatex`, `tectonic`, `weasyprint`, `prince`, `wkhtmltopdf`, `pagedjs-cli`, `typst`, `context`, `pdfroff`), and whether `rsvg-convert` (for SVGs in PDFs) is present.
3. **Pandoc preserves structure, not pixels.** Headings, lists, tables, code, math, citations, footnotes, definition lists, divs/spans round-trip well. Page geometry, exact fonts, complex multi-column layouts, embedded macros, and proprietary effects (Word SmartArt, animated PPTX transitions, advanced LaTeX classes) do not. Tell the user before they're surprised.
4. **Pandoc cannot read PDF.** If the source is a PDF, route to MarkItDown / Marker / Docling first to get Markdown, then hand the Markdown to Pandoc for the *next* hop.
5. **Pick the PDF engine deliberately.** `xelatex` / `lualatex` for Unicode and system fonts (most modern PDFs); `tectonic` for self-contained CI builds; `weasyprint` / `prince` / `pagedjs-cli` for HTML/CSS-driven typography; `typst` for fast, modern math-and-text PDFs; `context` for tagged PDFs and PDF/A; `wkhtmltopdf` only as a legacy fallback. See `references/pdf-engines.md`.
6. **`--standalone` (`-s`) is mandatory for most non-fragment outputs.** It's auto-implied for `pdf`, `epub`, `epub3`, `docx`, `odt`, `fb2`. For HTML, LaTeX, RTF, ICML, OPML, reveal.js, beamer, etc. you must pass `-s` or get a body fragment. See `references/cli.md`.
7. **Push styling out of CLI flags into a defaults file or a template/reference-doc as soon as it grows.** Three `-V` flags is fine; ten is a smell. Move to `-d build.yaml`, `--template=letter.tex`, or `--reference-doc=house.docx`. See `references/defaults-and-templates.md`.
8. **For citations, default to `--citeproc` + CSL.** Only reach for `--natbib` / `--biblatex` when the user is producing LaTeX for downstream BibTeX/Biber processing — they are mutually exclusive with `--citeproc` and produce unprocessed `\cite` commands. See `references/citations.md`.
9. **Sandbox untrusted input.** Pandoc readers can follow `include` directives (LaTeX, Org, RST, Typst) and `iframe src=` (HTML), and embed local files into RTF/EPUB/DOCX/ODT/HTML+`--embed-resources`. Pass `--sandbox` for any input you don't trust, and prefer the `commonmark`/`commonmark_x`/`gfm` readers over `markdown` (Pandoc-Markdown) for hostile input. See `references/security.md`.
10. **When a conversion looks wrong, look at the AST.** `pandoc -t native in.md` (or `-t json | jq .`) dumps Pandoc's intermediate tree. That is almost always the fastest way to diagnose "why did the table break / footnote disappear / heading nest wrong".

## Workflow

1. **Detect the environment.** Run `scripts/detect.sh` to summarize the pandoc version, available PDF engines and LaTeX distribution, `rsvg-convert`, and any defaults / template / reference-doc files already living in the project.
2. **Identify source and target formats.** Pandoc auto-detects from filename extensions, but always specify `-f`/`-t` explicitly when the user has a non-standard extension or is piping. Use `pandoc --list-input-formats` / `--list-output-formats` to confirm.
3. **Pick the surface.**
   - One-shot conversion → CLI (`references/cli.md`).
   - Repeatable / CI build with many flags → defaults file (`references/defaults-and-templates.md`).
   - Per-document AST transformation (e.g. number figures, rewrite citations, inject TikZ images) → Lua filter (`references/filters.md`), JSON filter as fallback.
   - Multi-user web service or maximum-isolation conversion → `pandoc-server` (`references/pandoc-server.md`).
4. **Build the conversion command.** Start from the playbooks in `references/playbooks.md` (Markdown → PDF / DOCX / EPUB / reveal.js / beamer / PPTX / HTML; DOCX → Markdown; HTML → Markdown). Layer in: `-s` if needed, `--toc[ --toc-depth=N]`, `--number-sections`, `--shift-heading-level-by=N`, `--wrap=none|auto|preserve`, `--columns=N`, `--extract-media=DIR`, `--embed-resources`, `--reference-doc=…`, `--template=…`, `-V key[=val]` for template variables. Per-format details in `references/formats.md`.
5. **Style choices, in escalating order.** (a) Built-in template + a few `-V` variables (margins, font, link colors). (b) `--reference-doc` for DOCX/ODT/PPTX. (c) Custom template generated via `pandoc -D <fmt> > my.tmpl`, edited, then `--template=my.tmpl`. (d) Custom CSS for HTML/EPUB via `--css`. See `references/defaults-and-templates.md`.
6. **Citations and bibliographies.** Default to `pandoc --citeproc --bibliography=refs.bib --csl=ieee.csl in.md -o out.{html,docx,pdf}`. For LaTeX output destined for BibTeX/Biber, use `--natbib` or `--biblatex` instead (no `--citeproc`). Full details in `references/citations.md`.
7. **Slides.** `-t revealjs -s -i` for HTML slides (incremental lists with `-i`; KaTeX via `--katex`; theme via `-V theme=…`). `-t beamer` (PDF via LaTeX, themes via `-V theme=…`/`colortheme`/`fonttheme`). `pptx` with `--reference-doc=template.pptx`. Slide structure follows `--slide-level=N` and horizontal rules. See `references/slides.md`.
8. **EPUB.** `-t epub3 --epub-cover-image=cover.jpg --css=epub.css --split-level=2`. Use YAML metadata for `title`, `creator`, `identifier`, `rights`, `lang`, `accessibilityFeatures`. See `references/epub.md`.
9. **Batches.** `scripts/batch-convert.sh ./in ./out '*.md' -- -t docx -s` for many files. For complex per-file behavior, prefer a defaults file plus a shell loop, or call pandoc from a script that reuses the same flags.
10. **Verify.** Open the output. Check: headings preserved (and not shifted), tables intact (especially when round-tripping via Markdown — wide tables may need `--wrap=none`), TOC inserted, images present (binary outputs embed; HTML refers; use `--extract-media` going *out* of DOCX/EPUB), citations rendered (not raw `[@key]`), no LaTeX errors in the case of PDF (rerun with `-s -o out.tex` and try `pdflatex out.tex` to inspect). If anything looks off, dump the AST: `pandoc -f <fmt> -t native in.<ext> | less`.
11. **For untrusted input, pass `--sandbox`** and prefer `-f commonmark_x` over `-f markdown`. Read `references/security.md` before exposing pandoc to user-supplied content over the network.

## Common task playbooks

- **"Convert this Markdown to a styled PDF."** → `pandoc --pdf-engine=xelatex -V geometry:margin=1in -V mainfont="EB Garamond" -V fontsize=11pt --toc in.md -o out.pdf`. If PDF generation fails, regenerate the intermediate (`pandoc -s -o out.tex in.md`) and run `xelatex out.tex` to read the real LaTeX error.
- **"Convert Markdown to a DOCX that matches our house style."** → `pandoc -o custom-reference.docx --print-default-data-file reference.docx`, open it in Word, edit the styles (Heading 1, Body Text, Title, etc.), save. Then `pandoc --reference-doc=custom-reference.docx in.md -o out.docx`. See `references/formats.md`.
- **"Extract a DOCX into Markdown, including the images."** → `pandoc --extract-media=media --wrap=none -t markdown in.docx -o out.md`. Add `-f docx+styles -t markdown` to preserve all paragraph styles as `custom-style="…"` Divs for round-tripping.
- **"Convert HTML to Markdown without the div/span clutter."** → `pandoc -f html-native_divs-native_spans -t markdown in.html -o out.md`. Add `--shift-heading-level-by=-1` if the HTML uses H1 for the document title and H2+ for sections.
- **"Render a Markdown manuscript with citations and a bibliography."** → `pandoc --citeproc --bibliography=refs.bib --csl=chicago-author-date.csl --metadata link-citations=true paper.md -o paper.pdf`. For LaTeX-pipeline output, swap `--citeproc` for `--biblatex` and pass to `latexmk` downstream.
- **"Build reveal.js slides from Markdown."** → `pandoc -t revealjs -s -i --katex -V theme=moon -V revealjs-url=https://unpkg.com/reveal.js@5 slides.md -o slides.html`. Slides split on the heading at `--slide-level` (auto-detected) or on `---`. For incremental control per-list use `::: incremental` / `::: nonincremental` fenced divs.
- **"Build LaTeX beamer slides."** → `pandoc -t beamer -V theme:Madrid -V aspectratio=169 slides.md -o slides.pdf`. Use `# Slide title {.fragile}` for code-bearing slides, `{.allowframebreaks}` for long content.
- **"Build PPTX slides matching our deck template."** → `pandoc --reference-doc=template.pptx slides.md -o slides.pptx`. The reference doc must contain layouts named `Title Slide`, `Title and Content`, `Section Header`, `Two Content`, `Comparison`, `Content with Caption`, `Blank`. See `references/slides.md`.
- **"Build an EPUB from many Markdown files."** → `pandoc -t epub3 --metadata-file=book.yaml --epub-cover-image=cover.jpg --css=epub.css --split-level=1 --toc --toc-depth=2 chap*/*.md -o book.epub`. Use `+rebase_relative_paths` to keep images linked relative to each chapter's directory.
- **"Run a Pandoc build from CI without 17 CLI flags."** → Author `build.yaml` per `references/defaults-and-templates.md` and invoke `pandoc -d build.yaml`. CLI flags still layer on top.
- **"Write a Lua filter to renumber figures / strip footnotes / replace placeholders."** → `--lua-filter=my.lua`. Templates and examples in `references/filters.md`.
- **"Convert untrusted user-supplied Markdown to HTML for display."** → `pandoc --sandbox -f commonmark_x -t html5 -s untrusted.md -o safe.html`, then run the output through an HTML sanitizer. Never use the permissive `markdown` reader on hostile input.
- **"Render PDFs without TeX (e.g. in a container without LaTeX)."** → Use `--pdf-engine=weasyprint` (HTML+CSS), `--pdf-engine=typst`, or `--pdf-engine=tectonic` (auto-installs TeX packages on demand into a per-user cache).
- **"Why did pandoc say `pdflatex not found`?"** → Either install a TeX distribution (TeX Live, MiKTeX, MacTeX/BasicTeX) or switch the engine: `--pdf-engine=tectonic` is the lightest install; `--pdf-engine=weasyprint` skips TeX entirely.

## Resources

- `scripts/detect.sh` — prints pandoc version + features, which PDF engines and TeX distros are on PATH, `rsvg-convert` presence, and any defaults / template / reference-doc files in the project. Never prints secrets.
- `scripts/batch-convert.sh` — glob-to-directory batch converter: `batch-convert.sh ./in ./out '*.md' -- -t docx -s`. Idempotent (skips files whose output is newer than source).
- `references/install.md` — installing pandoc per platform, what comes bundled, recommended LaTeX distros (TeX Live, MiKTeX, BasicTeX, TinyTeX, tectonic), `rsvg-convert`, the Docker image (`pandoc/core`, `pandoc/latex`), and the GitHub Actions / GitLab CI patterns.
- `references/cli.md` — full CLI surface organized by concern: I/O, format selection, reader options, writer options, standalone & templates, TOC & numbering, wrap & columns, embed-resources, syntax highlighting, includes, sandboxing, introspection (`--list-*`, `-D`, `--print-default-data-file`, `--bash-completion`), exit codes.
- `references/formats.md` — every input and output format with one-paragraph notes: what works well, gotchas, recommended flags. Includes the per-format compatibility matrix.
- `references/playbooks.md` — end-to-end recipes for the most common conversions (Markdown → PDF/DOCX/EPUB/reveal.js/beamer/PPTX/HTML; DOCX → Markdown; HTML → Markdown; bibliography format swaps; sandboxed builds; multi-format pipelines; tagged PDFs).
- `references/pdf-engines.md` — every supported `--pdf-engine` value: tradeoffs, install hints, when to pick each one, `--pdf-engine-opt=…` passthrough, debugging "PDF didn't build" errors.
- `references/defaults-and-templates.md` — `-d build.yaml` defaults file schema with annotated example, custom templates via `--template=`, `-V`/`--variable` vs `-M`/`--metadata`, key variables for HTML / LaTeX / beamer / ConTeXt / reveal.js / DOCX, generating reference docs (`reference.docx`, `reference.odt`, `reference.pptx`).
- `references/citations.md` — `--citeproc` + CSL workflow, supported bibliography formats (BibTeX / BibLaTeX / CSL JSON / CSL YAML / RIS / EndNote XML), citation syntax (`[@key, p. 33]`, `-@key`, `@*` nocite), placement & headings (`reference-section-title`), the `--natbib` / `--biblatex` LaTeX path.
- `references/slides.md` — `revealjs`, `beamer`, `pptx`, `slidy`, `dzslides`, `s5`, `slideous` writers; `--slide-level`, incremental lists, columns, speaker notes, themes, PPTX reference-doc layout names.
- `references/epub.md` — EPUB2/3 specifics: cover images, `--split-level`, embedded fonts, `--css`, YAML metadata for Dublin Core + accessibility, `epub:type` heading attributes.
- `references/filters.md` — Lua filters (preferred), JSON filters, where pandoc looks, ordering with `--citeproc`, AST primer (`Pandoc { meta, blocks }` → `Block` / `Inline` types), runnable example filters (heading shift, figure numbering, TikZ rendering), Lua filter pitfalls (Unicode-unaware string lib, locale).
- `references/pandoc-server.md` — when to use it, the HTTP API (`/`, `/batch`, `/version`, `/babelmark`), the `files` map for in-band assets, what it can't do (no PDF, no filters, no HTTP fetches).
- `references/security.md` — sandbox guarantees and limits, untrusted input checklist (`--sandbox`, `commonmark*` readers, downstream HTML sanitizer, heap limits via `+RTS -M…M -RTS`), URL fetching (`--request-header`, `--no-check-certificate`), the `include`/`iframe` threat model.
- `references/troubleshooting.md` — debug techniques (`--verbose`, `--trace`, `--log=file.json`, `-t native` AST dump, splitting PDF builds via `-s -o out.tex`), font / CJK / RTL gotchas, missing-LaTeX-package errors, "image not embedded" diagnostics, exit-code table.
