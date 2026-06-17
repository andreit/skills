# Defaults files, templates, variables, metadata

Three layers of customization, in order of increasing power and complexity:

1. **CLI variables and metadata** (`-V`, `-M`, `--metadata-file`) — quick, ad-hoc.
2. **Defaults file** (`-d build.yaml`) — repeatable, version-controlled, every CLI option in YAML.
3. **Templates and reference docs** (`--template`, `--reference-doc`) — full layout control.

## Variables vs metadata

| | `-V`/`--variable` | `-M`/`--metadata` |
|---|---|---|
| Affects template substitution? | Yes | Yes |
| Affects document metadata? | No | Yes (visible to filters; written into some outputs) |
| Value escaping in templates? | Raw | Escaped |
| Typed values (bool/list/map)? | `--variable-json=KEY=JSON` only | `--metadata=KEY:VAL` parses as YAML |
| Repeated values build a list? | Yes (`-V author=A -V author=B` → list of two) | Same |

Rules of thumb:
- **Use `-V` for template-only knobs** (margins, font size, theme name, link colors).
- **Use `-M` for things that should appear in the document itself or be visible to filters** (author, date, lang).
- **Use a `--metadata-file=meta.yaml`** for anything structured (lists, nested maps).

## Common template variables

### HTML

```
document-css, mainfont, fontsize, fontcolor, monofont, monobackgroundcolor,
linkcolor, backgroundcolor, linestretch, maxwidth (default 36em),
margin-left, margin-right, margin-top, margin-bottom
```

### LaTeX / PDF

```
documentclass     # article, book, report, scrartcl, scrbook, scrreprt, memoir
classoption       # list
papersize         # letter, a4
geometry          # list, e.g. margin=1in
fontsize          # 10pt, 11pt, 12pt
fontfamily, fontfamilyoptions
mainfont, sansfont, monofont, mathfont
CJKmainfont, CJKsansfont, CJKmonofont
mainfontoptions, sansfontoptions, monofontoptions, mathfontoptions
mainfontfallback  # lualatex only
linestretch
indent
pagestyle
colorlinks
linkcolor, filecolor, citecolor, urlcolor, toccolor
links-as-notes
urlstyle
toc, toc-depth, lof, lot
thanks
biblatexoptions, biblio-style, biblio-title
pdfstandard       # ua-2, a-4f (lualatex)
pdf-trailer-id
```

### Beamer

```
aspectratio       # 43, 169, 1610, …
theme, colortheme, fonttheme, innertheme, outertheme
themeoptions      # list
navigation        # empty, frame, vertical, horizontal
section-titles
logo, titlegraphic
shorttitle, shortauthor, shortinstitute
beameroption
```

### reveal.js

```
theme             # default: black
revealjs-url      # CDN base URL
highlightjs-theme
title-slide-attributes
# Plus any reveal.js config option (false = 0)
```

### ConTeXt

```
fontsize, mainfont, linkcolor
headertext, footertext
layout, pagenumbering, papersize, whitespace
pdfa, pdfaiccprofile, pdfaintent
```

### wkhtmltopdf

```
footer-html, header-html
# Plus --css
```

### Auto-set by pandoc

```
body, date-meta, header-includes, include-before, include-after,
meta-json, numbersections, sourcefile, outputfile, pdf-engine,
curdir, pandoc-version
```

### Metadata (set on document, often visible in some outputs)

```
title, subtitle, author, date, abstract, abstract-title,
keywords, subject, description, category,
lang, dir, title-meta, author-meta, date-meta, pagetitle
```

## Defaults file (`-d build.yaml`)

A YAML file that bundles any combination of CLI options. Searched first in CWD, then in `$DATADIR/defaults/`. `.yaml` extension is appended if missing.

```sh
pandoc -d book.yaml in.md          # uses book.yaml
pandoc -d book                     # same; .yaml auto-appended
```

CLI flags **layer on top** of (override or extend) the defaults file. Multiple `-d` files merge; later wins.

### Annotated example

```yaml
# build.yaml — repeatable book build
from: markdown+emoji+yaml_metadata_block
to: pdf
output-file: book.pdf
input-files:
  - frontmatter.md
  - chapters/chap-01.md
  - chapters/chap-02.md
  - chapters/chap-03.md
  - backmatter.md

standalone: true
table-of-contents: true
toc-depth: 2
number-sections: true
top-level-division: chapter
shift-heading-level-by: 0

pdf-engine: xelatex
pdf-engine-opts:
  - -shell-escape

# Template knobs
variables:
  documentclass: scrbook
  classoption: [twoside, openright]
  papersize: a4
  fontsize: 11pt
  geometry: [margin=2.5cm]
  mainfont: "EB Garamond"
  sansfont: "Source Sans Pro"
  monofont: "JetBrainsMono NF"
  linkcolor: NavyBlue
  toccolor: black
  colorlinks: true
  linestretch: 1.15

# Document metadata (also visible to filters)
metadata:
  title: "My Book"
  author:
    - Jane Doe
    - John Smith
  date: 2026-06-16
  lang: en-US

# Citations
citeproc: true
bibliography:
  - refs.bib
csl: chicago-author-date.csl

# Filters, in order. Lua auto-detected by .lua extension.
filters:
  - my-helpers.lua
  - citeproc                  # built-in citeproc
  - postprocess.lua

# Reader hints
file-scope: true
wrap: none
columns: 100

# Resources
resource-path:
  - .
  - assets
  - figures
include-in-header:
  - latex-headers.tex
include-before-body:
  - cover-page.tex

# Behavior
verbosity: INFO               # ERROR | WARNING | INFO
fail-if-warnings: false
sandbox: false
log-file: build.log
```

### Path interpolation

In **file-path fields only**, these tokens are interpolated:
- `${HOME}` — `$HOME`
- `${USERDATA}` — current user data directory
- `${.}` — directory of the defaults file itself

```yaml
include-in-header:
  - ${.}/templates/header.tex
csl: ${USERDATA}/csl/ieee.csl
```

### Defaults file ↔ CLI flag mapping

Most CLI flag names become the same key in YAML, with hyphens. Major groupings:

| Concern | Keys |
|---|---|
| I/O | `input-file`, `input-files`, `output-file`, `from`/`reader`, `to`/`writer`, `data-dir`, `defaults` |
| Logging | `verbosity` (`ERROR`/`WARNING`/`INFO`), `fail-if-warnings`, `sandbox`, `log-file`, `trace` |
| Reader | `shift-heading-level-by`, `indented-code-classes`, `default-image-extension`, `file-scope`, `preserve-tabs`, `tab-stop`, `track-changes`, `extract-media`, `abbreviations`, `typst-inputs` |
| Filters | `filters:` list — entries auto-detect `.lua` as Lua, anything else as JSON. Force type: `{type: lua\|json\|citeproc, path: …}` |
| Metadata | `metadata`, `metadata-files` |
| Writer | `standalone`, `template`, `variables`, `eol`, `dpi`, `wrap`, `columns`, `table-of-contents`, `toc-depth`, `number-sections`, `number-offset`, `top-level-division`, `listings`, `markdown-headings`, `reference-location`, `section-divs`, `identifier-prefix`, `title-prefix` |
| Format-specific | `self-contained`, `embed-resources`, `ascii`, `reference-links`, `css`, `reference-doc`, `include-in-header`, `include-before-body`, `include-after-body`, `resource-path` |
| EPUB | `epub-cover-image`, `epub-title-page`, `epub-metadata`, `epub-fonts`, `split-level`, `chunk-template`, `epub-subdirectory` |
| PDF | `pdf-engine`, `pdf-engine-opts` |
| Citations | `citeproc`, `bibliography`, `csl`, `citation-abbreviations`, `cite-method` (`citeproc`/`natbib`/`biblatex`) |
| Math | `html-math-method: {method: …, url: …}` |

Defaults nested in an *included* defaults file always lose to the file that includes them.

## Custom templates

Templates are text files with `$variable$` substitution. To create one, dump the built-in and edit:

```sh
pandoc -D html5  > my.html        # built-in HTML5 template
pandoc -D latex  > my.tex         # built-in LaTeX template
pandoc -D revealjs > my.html
pandoc -D beamer > my.tex
```

Then use:
```sh
pandoc --template=my.html in.md -o out.html
```

To override defaults globally, drop the edited template into:
- `$DATADIR/templates/default.html` (and `default.latex`, `default.openxml` for DOCX, `default.opendocument` for ODT, …)

PPTX has **no template** — use `--reference-doc` instead.

### Template syntax

```
$variable$
${variable}                          # alt form
$$                                   # literal $
$-- comment

$if(foo)$ … $elseif(bar)$ … $else$ … $endif$

$for(author)$
  $author$$sep$, $endfor$
                                     # `it` is anaphoric: $for(author)$$it$ ...$endfor$ also works

${ styles() }                        # partial
${ articles:bibentry()[; ] }         # partial with separator

$^$                                  # alignment marker (subsequent lines align here)
```

Inside loops, the loop variable shadows the outer scope. Variables that are lists are iterated; scalars are looped once.

## Reference documents (DOCX / ODT / PPTX)

The `--reference-doc=FILE` flag tells pandoc to **steal styles** from FILE rather than use built-in defaults. The body content of FILE is discarded.

```sh
# 1. Generate a starter reference doc
pandoc -o custom-reference.docx --print-default-data-file reference.docx
pandoc -o custom-reference.odt  --print-default-data-file reference.odt
pandoc -o custom-reference.pptx --print-default-data-file reference.pptx

# 2. Open it in Word / LibreOffice / PowerPoint, edit styles.
#    Save with the same filename.

# 3. Use as the style source
pandoc --reference-doc=custom-reference.docx in.md -o out.docx
```

To make it a system-wide default, drop the file at:
- `$DATADIR/reference.docx`
- `$DATADIR/reference.odt`
- `$DATADIR/reference.pptx`

### Styles pandoc uses (DOCX/ODT)

**Paragraph styles:**
```
Normal, Body Text, First Paragraph, Compact,
Title, Subtitle, Author, Date, Abstract, AbstractTitle,
Heading 1, Heading 2, … Heading 9,
Block Text, Bibliography,
Source Code, Footnote Block Text, Footnote Text,
Definition Term, Definition,
Caption, Table Caption, Image Caption,
Figure, Captioned Figure,
TOC Heading
```

**Character styles:**
```
Default Paragraph Font, Verbatim Char,
Footnote Reference, Hyperlink, Section Number
```

**Table style:** `Table`.

### PPTX layouts

The reference deck must contain layouts named:
```
Title Slide, Title and Content, Section Header,
Two Content, Comparison, Content with Caption, Blank
```

Pandoc selects one automatically per slide based on content.

### Custom styles in Markdown source

```markdown
[Get out]{custom-style="Emphatically"}, he said.

::: {custom-style="Poetry"}
| A Bird came down the Walk---
| He did not know I saw---
:::
```

These map to character / paragraph styles of the same name in the reference doc. For DOCX/ODT/ICML.

### Round-tripping DOCX through Markdown

To preserve all Word styles as `custom-style="…"` Divs and Spans:
```sh
pandoc -f docx+styles -t markdown in.docx -o out.md
# Edit Markdown …
pandoc --reference-doc=ref.docx out.md -o out.docx
```

## Data files via `--print-default-data-file`

Pandoc bundles many data files; dump them with `--print-default-data-file=FILE`:

```
templates/default.html5        # bundled template
templates/styles.html          # template partial
templates/default.latex
templates/default.opendocument # for ODT
templates/default.openxml      # for DOCX (limited)
reference.docx                 # the DOCX reference doc
reference.odt
reference.pptx
epub.css                       # default EPUB CSS
abbreviations
default.csl                    # default CSL (chicago-author-date)
init.lua                       # Lua interpreter init
```

Place edited versions in `$DATADIR/` with the same relative path to override.

```sh
mkdir -p ~/.local/share/pandoc/templates
pandoc -D html5 > ~/.local/share/pandoc/templates/default.html5
```
