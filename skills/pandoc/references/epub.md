# EPUB

Pandoc writes EPUB 3 (default) and EPUB 2.

## Quick start

```sh
pandoc -t epub3 \
       --epub-cover-image=cover.jpg \
       --css=epub.css \
       --metadata-file=book.yaml \
       --toc --toc-depth=2 \
       --split-level=1 \
       chap*/*.md -o book.epub
```

## CLI flags

| Flag | Purpose |
|---|---|
| `-t epub` or `-t epub3` | EPUB 3 (default and current). |
| `-t epub2` | EPUB 2 (legacy). |
| `--epub-cover-image=FILE` | Cover image; ≤1000px recommended. Auto-becomes the first page. |
| `--epub-metadata=FILE` | Dublin Core XML metadata. Prefer YAML metadata. |
| `--epub-embed-font=FILE` | Embed a font. Repeatable. Wildcards OK (`'DejaVuSans-*.ttf'`). Must be referenced in CSS `@font-face`. |
| `--epub-subdirectory=DIRNAME` | OCF subdir name (default `EPUB`; `''` = top level). Set to `''` for older readers. |
| `--epub-title-page=true\|false` | Generate a title page (default `true`). |
| `--split-level=N` | Heading level at which to split into chapter files (was `--epub-chapter-level`; default 1). |
| `--css=URL` | Stylesheet (repeatable). Without one, pandoc uses bundled `epub.css`. |

## YAML metadata (preferred for Markdown input)

This is the recommended way to set EPUB metadata when your source is Markdown.

```yaml
---
title:
  - type: main
    text: My Book
  - type: subtitle
    text: An Investigation of Metadata

creator:
  - role: author
    text: Jane Doe
  - role: editor
    text: John Smith

contributor:
  - role: translator
    text: K. Schmidt

identifier:
  - scheme: ISBN-13
    text: 978-3-16-148410-0
  - scheme: DOI
    text: doi:10.234234.234/33

publisher: My Press
date: 2026-06-16
lang: en-US
subject: ["History", "Metadata"]
description: A book about metadata.
type: book
rights: "© 2026 Jane Doe, CC BY-NC"

cover-image: cover.jpg

# Stylesheets
css:
  - epub.css

page-progression-direction: ltr     # ltr | rtl

# Accessibility (Schema.org)
accessibilityFeatures:
  - alternativeText
  - readingOrder
  - structuralNavigation
  - tableOfContents
accessibilityHazards:
  - none
accessModes:
  - textual
accessModeSufficient:
  - textual

# Apple iBooks specific
ibooks:
  version: 1.0
  specified-fonts: true
  scroll-axis: vertical

# Optional collection grouping
belongs-to-collection: "My Trilogy"
group-position: 1
---
```

### Recognized YAML fields

- `identifier` — scheme: ISBN-10, ISBN-13, DOI, URN, ISSN, etc.
- `title` — list of `{type: main|subtitle|short|collection, text: …}`.
- `creator` — list of `{role: MARC-relator, text: …}`. Common roles: `author`, `editor`, `translator`, `illustrator`, `compiler`, `redactor`.
- `contributor` — same shape as creator.
- `date`
- `lang` / `language`
- `subject`
- `description`
- `type` — Dublin Core type; e.g. `book`, `Text`.
- `format`, `relation`, `coverage`, `rights`
- `cover-image` — same as `--epub-cover-image`.
- `css` / `stylesheet` — list.
- `page-progression-direction` — `ltr` or `rtl`.
- `belongs-to-collection`, `group-position`.
- Accessibility: `accessModes`, `accessModeSufficient`, `accessibilityHazards`, `accessibilityFeatures`, `accessibilitySummary`.
- `ibooks.*` — Apple Books vendor-specific options.

## `epub:type` heading attributes (EPUB 3)

Tag headings with `epub:type` to mark front/back matter:

```markdown
# Acknowledgments {epub:type=acknowledgments}

# Foreword {epub:type=foreword}

# Appendix A {epub:type=appendix}
```

Pandoc auto-classifies headings into `frontmatter` / `bodymatter` / `backmatter` based on `epub:type`:

- **Frontmatter:** `prologue`, `abstract`, `acknowledgments`, `copyright-page`, `dedication`, `credits`, `keywords`, `imprint`, `contributors`, `other-credits`, `errata`, `revision-history`, `titlepage`, `halftitlepage`, `seriespage`, `foreword`, `preface`, `frontispiece`.
- **Backmatter:** `appendix`, `colophon`, `bibliography`, `index`.

## Embedding fonts

1. Reference fonts in CSS:
   ```css
   @font-face {
     font-family: 'DejaVu Sans';
     src: url('DejaVuSans.ttf') format('truetype');
   }
   @font-face {
     font-family: 'DejaVu Sans';
     font-weight: bold;
     src: url('DejaVuSans-Bold.ttf') format('truetype');
   }
   body { font-family: 'DejaVu Sans', sans-serif; }
   ```

2. Embed at conversion time:
   ```sh
   pandoc -t epub3 --css=epub.css \
          --epub-embed-font='DejaVuSans-*.ttf' \
          in.md -o book.epub
   ```

The wildcard glob picks up `DejaVuSans.ttf`, `DejaVuSans-Bold.ttf`, etc.

## Chapter splitting

`--split-level=N` controls where EPUB splits into chapter files (each `.xhtml` page in the EPUB container).

```sh
--split-level=1     # split at H1 (default)
--split-level=2     # split at H2
--split-level=0     # everything in one big file
```

Note: this affects file structure inside the EPUB, not navigation depth (which is `--toc-depth`).

## Linked vs embedded media

By default pandoc **downloads** every referenced image / media file (URL or local) and packs it into the EPUB. To leave a resource external (e.g. an embedded YouTube video):

```markdown
![](https://example.com/img.jpg){external=1}
```

Or in raw HTML:
```markdown
<img src="https://example.com/img.jpg" data-external="1" />
```

## Bundled CSS

If you don't pass `--css`, pandoc embeds its bundled `epub.css`. To customize:

```sh
pandoc --print-default-data-file=epub.css > epub.css
# Edit, then:
pandoc -t epub3 --css=epub.css in.md -o book.epub
```

Or override globally by dropping the edited file at `$DATADIR/epub.css`.

## Custom title page

If `--epub-title-page=false`, pandoc skips the auto-generated title page. To provide your own, include a Markdown file as the first input that contains your title page content.

## Validation

```sh
# Industry-standard EPUB validator
npx epubcheck book.epub
# OR: brew install epubcheck && epubcheck book.epub
```

Common issues to fix:
- Missing `identifier`, `language`, or `title` (required).
- Image MIME types not matching extensions.
- Fonts referenced in CSS but not embedded.
- Invalid date format (use ISO 8601: `YYYY-MM-DD`).

## Common patterns

### Single-file book

```sh
pandoc -t epub3 \
       --metadata title="My Book" \
       --metadata author="Jane Doe" \
       --epub-cover-image=cover.jpg \
       book.md -o book.epub
```

### Multi-chapter book

```sh
pandoc -t epub3 \
       --metadata-file=book.yaml \
       --epub-cover-image=cover.jpg \
       --css=epub.css \
       --split-level=1 \
       --toc --toc-depth=2 \
       chapters/01-intro.md \
       chapters/02-body.md \
       chapters/03-conclusion.md \
       -o book.epub
```

### EPUB with auto-rebase of relative image paths

When chapters live in subdirs and use relative `![](img.jpg)` paths:
```sh
pandoc -t epub3 -f markdown+rebase_relative_paths \
       --metadata-file=book.yaml \
       chap*/*.md -o book.epub
```

`+rebase_relative_paths` rewrites each image path relative to the source file it came from, so `chap1/img.jpg` and `chap2/img.jpg` work even after concatenation.

### From DOCX to EPUB

```sh
pandoc in.docx --extract-media=media \
       -t epub3 --epub-cover-image=cover.jpg \
       -o book.epub
```

`--extract-media` pulls images out of the DOCX zip into `media/`, then they're re-embedded into the EPUB.

## EPUB 2 vs EPUB 3

| Feature | EPUB 2 | EPUB 3 |
|---|---|---|
| HTML | XHTML 1.1 | HTML5 |
| MathML | No | Yes (native) |
| Video / audio | No | Yes |
| Scripted interactivity | No | Yes (constrained) |
| `epub:type` | No | Yes |
| Reader support | Universal | Universal (modern readers) |

Use EPUB 3 unless you have a specific reason to target an old reader.
