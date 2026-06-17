# Playbooks

End-to-end recipes for the most common Pandoc tasks. Each playbook is a one-line invocation plus the flags worth knowing.

## Markdown → standalone HTML

```sh
pandoc -s --toc --toc-depth=3 in.md -o out.html
```

Variants:
- Self-contained (no external CSS/JS/images): `--embed-resources -s`
- Custom theme: `--css=styles.css -s`
- Syntax highlighting style: `--syntax-highlighting=monokai`
- KaTeX for math: `--katex`
- Disable highlighting entirely: `--no-highlight`

## Markdown → PDF (xelatex, Unicode-safe default)

```sh
pandoc --pdf-engine=xelatex \
       -V geometry:margin=1in \
       -V mainfont="EB Garamond" \
       -V monofont="JetBrainsMono Nerd Font" \
       -V fontsize=11pt \
       --toc in.md -o out.pdf
```

Variants:
- Two-side book: `-V documentclass=scrbook -V classoption:twoside`
- A4: `-V papersize=a4`
- Numbered sections: `--number-sections`
- Cover page: include a YAML metadata block in the source with `title:`, `author:`, `date:`.
- Switch to no-TeX: `--pdf-engine=weasyprint` (HTML/CSS) or `--pdf-engine=typst`.

## Markdown → DOCX (Word) with custom styling

```sh
# One-time: generate a starter reference doc
pandoc -o house-style.docx --print-default-data-file reference.docx
# Open house-style.docx in Word, edit Heading 1, Title, Body Text styles, save.

# Use it:
pandoc --reference-doc=house-style.docx in.md -o out.docx
```

Variants:
- Add TOC: `--toc --toc-depth=2`
- Numbered sections: `--number-sections`
- Section breaks before chapters: `--top-level-division=chapter`
- Track-change input: `--track-changes=accept|reject|all` (DOCX *reader*, not writer)
- Raw page break: ```` ```{=openxml}\n<w:p><w:r><w:br w:type="page"/></w:r></w:p>\n``` ````

## Markdown → ODT

```sh
pandoc --reference-doc=house-style.odt in.md -o out.odt
```

Generate the starter: `pandoc -o house-style.odt --print-default-data-file reference.odt`.

## Markdown → reveal.js slides

```sh
pandoc -t revealjs -s -i --katex \
       -V theme=moon \
       -V revealjs-url=https://unpkg.com/reveal.js@5 \
       slides.md -o slides.html
```

Variants:
- Embedded (no internet): `--embed-resources -s -V revealjs-url=./reveal.js`
- Different theme: `-V theme=white|black|league|beige|sky|night|serif|simple|solarized`
- Hide controls: `-V controls=0`
- Speaker notes: include `::: notes ... :::` blocks; press `S` to open.

## Markdown → beamer PDF slides

```sh
pandoc -t beamer \
       -V theme:Madrid -V colortheme:beaver -V aspectratio=169 \
       slides.md -o slides.pdf
```

Variants:
- Code slides: `## Slide title {.fragile}`
- Long slides: `## Slide title {.allowframebreaks}`
- 16:9: `-V aspectratio=169`; 4:3 default.

## Markdown → PPTX

```sh
pandoc --reference-doc=template.pptx slides.md -o slides.pptx
```

Generate the starter: `pandoc -o template.pptx --print-default-data-file reference.pptx`. Edit slide layouts in PowerPoint.

## Markdown → EPUB 3

```sh
pandoc -t epub3 \
       --metadata-file=book.yaml \
       --epub-cover-image=cover.jpg \
       --css=epub.css \
       --split-level=1 \
       --toc --toc-depth=2 \
       chap*/*.md -o book.epub
```

Where `book.yaml`:
```yaml
title:
  - type: main
    text: My Book
creator:
  - role: author
    text: Jane Doe
identifier:
  - scheme: ISBN-13
    text: 978-3-16-148410-0
publisher: My Press
date: 2026-06-16
lang: en-US
rights: "© 2026 Jane Doe, CC BY-NC"
```

Validate: `npx epubcheck book.epub`.

## Markdown → standalone LaTeX source

```sh
pandoc -s -t latex in.md -o out.tex
```

Then compile manually with `pdflatex out.tex` (or your usual `latexmk`).

## DOCX → Markdown

```sh
pandoc in.docx \
       --extract-media=media \
       --wrap=none \
       -t markdown \
       -o out.md
```

Variants:
- Preserve all Word styles as `custom-style="…"` Divs/Spans for round-tripping: `-f docx+styles -t markdown`
- Accept/reject tracked changes: `--track-changes=accept` (default), `=reject`, or `=all` (wraps changes in spans for scripting).
- For GitHub-flavored output: `-t gfm`.

## DOCX → PDF (via DOCX → LaTeX → PDF)

```sh
pandoc --pdf-engine=xelatex in.docx -o out.pdf
```

For best results, the source DOCX should follow conventional Word styles (Heading 1, 2, …, Body Text). Custom styles will be lost.

## HTML → Markdown

```sh
pandoc -f html-native_divs-native_spans \
       -t markdown \
       --wrap=none \
       in.html -o out.md
```

Variants:
- Keep divs/spans as pandoc Divs: drop `-native_divs-native_spans`.
- Shift headings: `--shift-heading-level-by=-1` if H1 is the title and sections start at H2.
- Strip HTML comments: `--strip-comments`.
- Convert a URL: `pandoc -f html -t markdown https://example.com -o page.md`.

## HTML → DOCX

```sh
pandoc -f html-native_divs-native_spans \
       --reference-doc=house-style.docx \
       in.html -o out.docx
```

## HTML → EPUB 3

```sh
pandoc -t epub3 \
       --epub-cover-image=cover.jpg \
       --css=epub.css \
       --split-level=2 \
       in.html -o book.epub
```

## LaTeX → Markdown

```sh
pandoc in.tex -t markdown -o out.md
```

Variants:
- Convert citations to citeproc syntax: pandoc translates `\cite{key}` → `[@key]` automatically when the LaTeX is parsed.
- If pandoc doesn't understand a custom command, it becomes a `RawBlock` or `RawInline`; you may need a Lua filter to translate.

## LaTeX → DOCX

```sh
pandoc paper.tex --citeproc --bibliography=refs.bib -o paper.docx
```

## Bibliography format conversion

```sh
# BibTeX/BibLaTeX → CSL JSON
pandoc refs.bib -s -t csljson -o refs.json

# BibTeX/BibLaTeX → embedded CSL YAML in Markdown
pandoc refs.bib -s -t markdown -o refs.md

# CSL JSON → BibLaTeX
pandoc refs.json -s -t biblatex -o refs.bib

# RIS → CSL JSON
pandoc refs.ris -s -t csljson -o refs.json

# Rendered HTML bibliography
pandoc refs.bib -s --citeproc -o refs.html
```

## Citation rendering

```sh
pandoc --citeproc \
       --bibliography=refs.bib \
       --csl=ieee.csl \
       --metadata reference-section-title="References" \
       --metadata link-citations=true \
       paper.md -o paper.html
```

Switch CSL on the same source for different styles:
```sh
for csl in chicago-author-date apa ieee vancouver; do
  pandoc --citeproc --bibliography=refs.bib --csl="$csl.csl" \
         paper.md -o "paper-$csl.html"
done
```

## Repeatable build via defaults file

```sh
# Create build.yaml (see references/defaults-and-templates.md for full example):
cat > build.yaml <<'YAML'
from: markdown+emoji
to: pdf
output-file: book.pdf
input-files: [intro.md, body.md, outro.md]
pdf-engine: xelatex
standalone: true
table-of-contents: true
toc-depth: 2
number-sections: true
variables:
  documentclass: scrbook
  papersize: a4
  fontsize: 11pt
  mainfont: "EB Garamond"
  geometry: [margin=2cm]
citeproc: true
bibliography: [refs.bib]
csl: ieee.csl
YAML

pandoc -d build.yaml
```

CLI flags layer on top:
```sh
pandoc -d build.yaml --output=draft.pdf --metadata=date=2026-06-16
```

## Untrusted-input safe-mode

```sh
pandoc \
  --sandbox \
  -f commonmark_x \
  -t html5 -s \
  --no-highlight \
  untrusted.md -o safe.html
# Pipe safe.html through an HTML sanitizer downstream.
```

See `security.md` for the full threat model.

## Long-running service

```sh
# Start the server (renames pandoc → pandoc-server)
ln -s "$(command -v pandoc)" /usr/local/bin/pandoc-server
pandoc-server --port 3030

# Convert via HTTP
curl -sX POST http://localhost:3030/ \
  -H 'Content-Type: application/json' \
  -d '{"text": "# Hello", "from": "markdown", "to": "html", "standalone": true}'
```

See `pandoc-server.md` for the full API.

## Reading directly from URLs

```sh
pandoc -f html -t markdown https://www.fsf.org -o fsf.md

# With custom headers (e.g. for sites that gate on User-Agent)
pandoc -f html -t markdown \
       --request-header User-Agent:"Mozilla/5.0" \
       https://example.com/page.html -o page.md
```

For multiple URLs, loop:
```sh
for url in $(cat urls.txt); do
  slug=$(echo "$url" | sed 's#.*/##; s/[^A-Za-z0-9._-]/_/g')
  pandoc -f html -t markdown "$url" -o "out/$slug.md"
done
```

## Heading-level normalization across many files

```sh
# Demote every heading by one level (e.g. when prepping an outline as a chapter)
pandoc --shift-heading-level-by=1 outline.md -o chapter.md

# Promote (e.g. when splitting a chapter into independent docs)
pandoc --shift-heading-level-by=-1 chapter.md -o doc.md
# With -1, a leading level-1 heading becomes the metadata title.
```

## Render with custom Lua filter

```sh
# A simple filter that highlights TODO spans
cat > todo.lua <<'LUA'
function Span(el)
  if el.classes:includes('todo') then
    el.attributes.style = 'background:yellow;padding:0 4px;'
    return el
  end
end
LUA

pandoc -L todo.lua in.md -o out.html
```

## Markdown → many formats in one shell

```sh
for fmt in html5 docx odt epub3 pdf latex revealjs; do
  ext=$fmt
  case "$fmt" in
    html5)    ext=html ;;
    revealjs) ext=html ;;
  esac
  pandoc -s in.md -t "$fmt" -o "out.$ext"
done
```

## Mass batch with `scripts/batch-convert.sh`

```sh
# Convert all .md to .docx
./scripts/batch-convert.sh ./markdown ./word '*.md' -- -t docx -s

# Convert all .docx to .md, extracting media
./scripts/batch-convert.sh ./word ./markdown '*.docx' -- \
  --extract-media=./media --wrap=none -t markdown
```

## Tagged / accessible PDFs

| Standard | Engine | Command |
|---|---|---|
| PDF/UA-2 | `lualatex` | `--pdf-engine=lualatex -V pdfstandard=ua-2` |
| PDF/UA-1 | `weasyprint` | `--pdf-engine=weasyprint --pdf-engine-opt=--pdf-variant=pdf/ua-1` |
| Tagged | `prince` | `--pdf-engine=prince --pdf-engine-opt=--tagged-pdf` |
| PDF/A-2b | `typst` | `--pdf-engine=typst --pdf-engine-opt=--pdf-standard=a-2b` |
| PDF/A | `context` | `--pdf-engine=context -V pdfa` |

## Print everything pandoc knows about a format

```sh
pandoc --list-input-formats
pandoc --list-output-formats
pandoc --list-extensions=markdown    # all 50+ extensions, +/- = default
pandoc --list-extensions=html
pandoc --list-extensions=docx
pandoc --list-highlight-styles
pandoc --list-highlight-languages
pandoc -D html5                      # dump the bundled template
pandoc --print-default-data-file=reference.docx -o ref.docx
```
