# PDF engines

Pandoc has no PDF renderer of its own. It produces an intermediate format (LaTeX, ConTeXt, HTML, ms, or Typst) and shells out to a downstream PDF engine. The engine is chosen with `--pdf-engine=PROGRAM` and the intermediate format is chosen by `-t` (or inferred from the engine).

## Quick chooser

| Need | Engine | Why |
|---|---|---|
| Default English-only PDF | `pdflatex` | Fast, classic TeX; ships everywhere. |
| Unicode + system fonts | `xelatex` *(recommended default)* | Native `fontspec`, accepts any OS font, handles RTL/bidi via `bidi`. |
| Tagged / accessible (PDF/UA-2) | `lualatex` | Required for `pdfstandard=ua-2` in TeX Live ≥ 2025. |
| Lightweight CI build, no manual TeX install | `tectonic` | Self-contained; auto-fetches TeX packages on first run; caches them per-user. |
| Modern, very fast, math-and-text | `typst` | Small binary, no TeX; clean output; PDF/A-2b via `--pdf-engine-opt=--pdf-standard=a-2b`. |
| HTML/CSS-driven design | `weasyprint` *(if HTML pipeline)* | Modern CSS Paged Media; honors complex page styles. |
| Best-in-class HTML→PDF (commercial) | `prince` | Tagged PDFs via `--pdf-engine-opt=--tagged-pdf`. Non-free; trial watermark on commercial use. |
| HTML paged-media spec | `pagedjs-cli` | Node-based; CSS Paged Media polyfill. |
| Tagged PDF / PDF/A out of the box | `context` | ConTeXt is tagged by default; `-V pdfa` enables PDF/A. |
| Minimal install, terse typography | `pdfroff` *(or `groff`)* | groff with ms macros; small footprint. |
| Legacy WebKit-based HTML→PDF | `wkhtmltopdf` | Old/unmaintained; falls back when nothing else works. |

## Default engine per writer

| `-t` writer | Default `--pdf-engine` | Alternatives |
|---|---|---|
| `latex` (or none) | `pdflatex` | `xelatex`, `lualatex`, `tectonic`, `latexmk` |
| `context` | `context` | — |
| `html` | `weasyprint` | `prince`, `wkhtmltopdf`, `pagedjs-cli` |
| `ms` | `groff` | `pdfroff` (puts TOC before content) |
| `typst` | `typst` | — |

Pandoc enters PDF mode when `-o FILE.pdf` is used. Force engine/intermediate explicitly:
```sh
pandoc in.md --pdf-engine=xelatex   -o out.pdf
pandoc in.md -t typst --pdf-engine=typst -o out.pdf
pandoc in.md -t html  --pdf-engine=weasyprint -o out.pdf
pandoc in.md -t ms    --pdf-engine=pdfroff -o out.pdf
```

## Per-engine details

### `pdflatex`

- Bundled with TeX Live, MiKTeX, MacTeX/BasicTeX, TinyTeX.
- Limited Unicode (works for ASCII + accented Latin via inputenc tricks).
- Fastest TeX engine; smallest installation footprint.
- Cannot use system fonts; uses TeX font files only.
- Default if no engine specified.

### `xelatex` *(recommended default for prose with Unicode/system fonts)*

- Loads system fonts via `fontspec`. Set `mainfont`, `sansfont`, `monofont`, `mathfont`, `CJKmainfont` as `-V` variables.
- Required for bidirectional text (`bidi` package, set the `dir` variable).
- For CJK: `CJKmainfont`, requires `xecjk` package.
- Slightly slower than `pdflatex`; much faster than `lualatex`.

```sh
pandoc --pdf-engine=xelatex \
       -V mainfont="EB Garamond" -V monofont="JetBrainsMono NF" \
       -V CJKmainfont="Noto Serif CJK SC" \
       in.md -o out.pdf
```

### `lualatex`

- System fonts via `fontspec` (like xelatex), plus Lua scripting in TeX.
- Required for **tagged / accessible PDFs**: `-V pdfstandard=ua-2` (TeX Live ≥ 2025).
- Required for CJK with `luatexja`.
- Supports `mainfontfallback` for glyph-fallback chains:
  ```yaml
  mainfontfallback:
    - "FreeSans:"
    - "NotoColorEmoji:mode=harf"
  ```
- Slower startup than xelatex but more flexible.

### `tectonic` *(recommended for CI / containers)*

- Self-contained Rust binary, no TeX install needed.
- Auto-fetches missing TeX packages on first run, caches in `~/.cache/Tectonic/`.
- Good defaults; reproducible builds.

```sh
brew install tectonic
# or cargo install tectonic
pandoc --pdf-engine=tectonic in.md -o out.pdf
```

### `weasyprint`

- Modern HTML/CSS to PDF via Python.
- Requires `-t html` intermediate (which pandoc picks automatically if you only specify `--pdf-engine=weasyprint`).
- CSS Paged Media spec; `@page`, `@media print`, etc.
- PDF/UA-1 via:
  ```sh
  pandoc --pdf-engine=weasyprint \
         --pdf-engine-opt=--pdf-variant=pdf/ua-1 \
         in.md -o out.pdf
  ```

### `prince`

- Commercial (free for non-commercial use; watermark otherwise).
- Best-in-class HTML→PDF: hyphenation, footnotes, complex tables.
- Tagged PDF: `--pdf-engine-opt=--tagged-pdf`.

### `pagedjs-cli`

- Node.js implementation of CSS Paged Media spec.
- `npm install -g pagedjs-cli@0.4.3`.

### `wkhtmltopdf`

- Old WebKit; unmaintained upstream.
- Doesn't support modern CSS (no flexbox, no grid).
- Use only when nothing else is available.

### `typst` *(fast, modern, no TeX)*

- Small standalone binary; no LaTeX needed.
- Pandoc emits Typst markup as intermediate.
- PDF/A-2b: `--pdf-engine-opt=--pdf-standard=a-2b`.
- Good math; great for academic-style PDFs.

```sh
brew install typst
pandoc -t typst --pdf-engine=typst in.md -o out.pdf
```

Typst-specific variables:
```sh
pandoc -t typst --pdf-engine=typst \
       -V papersize=a4 -V margin=2cm -V mainfont="DejaVu Sans" \
       in.md -o out.pdf
```

### `context`

- ConTeXt — TeX-family but very different toolchain.
- Tagged PDF by default; PDF/A via `-V pdfa`.
- Use `-t context+tagging` for tagging-optimized markup.

```sh
pandoc -t context --pdf-engine=context -V pdfa in.md -o out.pdf
```

### `groff` / `pdfroff`

- Lightweight; ms macros.
- `pdfroff` (a wrapper) puts the TOC at the start of the document, not the end.

```sh
pandoc -t ms --pdf-engine=pdfroff in.md -o out.pdf
```

## Passing engine-specific options

`--pdf-engine-opt=STRING` is repeatable and not deduplicated; each becomes one argument to the engine.

```sh
# latexmk: aux dir
pandoc --pdf-engine=latexmk --pdf-engine-opt=-outdir=build in.md -o out.pdf

# weasyprint: PDF/UA-1
pandoc --pdf-engine=weasyprint --pdf-engine-opt=--pdf-variant=pdf/ua-1 in.md -o out.pdf

# prince: tagged
pandoc --pdf-engine=prince --pdf-engine-opt=--tagged-pdf in.md -o out.pdf

# typst: PDF/A
pandoc --pdf-engine=typst --pdf-engine-opt=--pdf-standard=a-2b in.md -o out.pdf
```

## Debugging PDF builds

PDF generation is a two-step process. When it fails, separate the steps:

```sh
# 1. Generate the intermediate (LaTeX/HTML/Typst/ms)
pandoc -s -o out.tex in.md

# 2. Run the engine directly to see real errors
xelatex out.tex                     # or weasyprint out.html out.pdf
```

For LaTeX errors, common causes:
- **Missing package** — install it via your TeX distro: `tlmgr install <pkg>` (TeX Live), `mpm --install=<pkg>` (MiKTeX), `tlmgr install collection-fontsrecommended` (after BasicTeX install).
- **Missing font** — switch to `xelatex`/`lualatex`, set `mainfont` to something on your system, or `tlmgr install collection-fontsrecommended`.
- **Unicode characters** — switch to `xelatex` or `lualatex` from `pdflatex`.
- **CJK characters** — `--pdf-engine=xelatex -V mainfont='Source Han Serif SC'` (xecjk) or `lualatex` (luatexja).
- **RTL text** — `--pdf-engine=xelatex -V dir=rtl`.

## PDF/A and accessibility

Roughly easiest to hardest:

| Output | How |
|---|---|
| PDF/A-1b via ConTeXt | `--pdf-engine=context -V pdfa` |
| PDF/A-2b via Typst | `--pdf-engine=typst --pdf-engine-opt=--pdf-standard=a-2b` |
| Tagged PDF / PDF/UA via lualatex | `--pdf-engine=lualatex -V pdfstandard=ua-2` (TeX Live ≥ 2025) |
| Tagged PDF via Prince | `--pdf-engine=prince --pdf-engine-opt=--tagged-pdf` |
| PDF/UA-1 via Weasyprint | `--pdf-engine=weasyprint --pdf-engine-opt=--pdf-variant=pdf/ua-1` |
| PDF/A via pdflatex + pdfx | `--pdf-engine=pdflatex` with `\usepackage[a-2u,mathxmp]{pdfx}` in `header-includes`. |

## Reproducible PDFs

Pandoc honors `SOURCE_DATE_EPOCH` for build timestamps. Also set `pdf-trailer-id` metadata for LaTeX outputs.

```sh
SOURCE_DATE_EPOCH=1700000000 pandoc --pdf-engine=xelatex \
  -M pdf-trailer-id='deterministic-build' in.md -o out.pdf
```

## "Cannot allocate memory" on M1 Macs

A known issue. Fully qualify the engine path:
```sh
pandoc --pdf-engine=/Library/TeX/texbin/xelatex in.md -o out.pdf
```

## "pandoc failed because PDF program not found"

Either install one (see `install.md`) or pick an engine that's already on your system. To probe:
```sh
for e in pdflatex xelatex lualatex tectonic weasyprint prince wkhtmltopdf pagedjs-cli typst context pdfroff; do
  command -v "$e" >/dev/null 2>&1 && echo "found: $e"
done
```

`scripts/detect.sh` does this automatically.
