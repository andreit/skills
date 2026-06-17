# Slides

Pandoc renders Markdown to seven slide formats:

| Format | Output | Notes |
|---|---|---|
| `revealjs` | HTML + reveal.js JS | Most popular. Single file. Many themes. |
| `beamer` | PDF via LaTeX | Academic standard; needs a LaTeX engine. |
| `pptx` | PowerPoint .pptx | Editable in PowerPoint/Keynote. Use `--reference-doc`. |
| `slidy` | HTML + Slidy JS | Older but stable; large set of nav features. |
| `dzslides` | HTML5 + minimal JS | Single self-contained file. |
| `s5` | HTML + S5 JS | Older. |
| `slideous` | HTML + Slideous JS | Older. |

Most users want `revealjs` (HTML) or `beamer` (PDF) or `pptx` (Office editing).

## Slide structuring rules

Pandoc determines the **slide level**: the highest heading level that is followed *immediately* by content somewhere in the document.

| Heading level vs slide level | Becomes |
|---|---|
| At slide level (e.g. `##`) | New slide |
| Above slide level (e.g. `#`) | Section / title slide |
| Below slide level (e.g. `###`) | Sub-block (beamer block) inside the current slide |
| `---` (horizontal rule) | Always starts a new slide |

Override:
- `--slide-level=N` — force slide level to N (0–6).
- `--slide-level=0` — only horizontal rules start slides; headings are content.

Example with default detection:
```markdown
# Section A         <!-- title slide -->

## Slide 1          <!-- slide -->

Bullet point.

## Slide 2

### Sub-block      <!-- becomes a block inside Slide 2 -->

# Section B

## Slide 3

---

## Slide 4         <!-- forced new slide via --- -->
```

## Incremental lists

Toggle the default per-document with `-i` / `--incremental`. Override per-list with fenced divs:

```markdown
::: incremental
- Bullet one (appears on click)
- Bullet two
:::

::: nonincremental
- Always visible
- Always visible
:::
```

## Speaker notes

```markdown
## Slide

Slide body content.

::: notes
This is a speaker note. Visible in reveal.js speaker view (press `S`).
For pptx, populates the slide's notes pane.
For beamer, becomes a `\note{}`.
:::
```

For the **title slide** in pptx, put notes in YAML metadata:
```yaml
---
title: My Deck
notes: |
  Speaker notes for the title slide.
---
```

## Pauses

```markdown
## Slide

First paragraph.

. . .

Second paragraph (appears after a click in reveal.js/beamer).
```

Not supported in pptx.

## Two-column slides

```markdown
## Comparison

::: columns
::: {.column width="40%"}
Left content.
:::
::: {.column width="60%"}
Right content.
:::
:::
```

pptx ignores `width` and uses the layout's default split.

## Background images

```yaml
---
background-image: bg.jpg          # all slides
---
```

Per-slide via heading attributes (reveal.js / pptx):
```markdown
## Title slide {background-image="bg.jpg"}
```

## reveal.js

```sh
pandoc -t revealjs -s -i --katex \
       -V theme=moon \
       -V revealjs-url=https://unpkg.com/reveal.js@5 \
       slides.md -o slides.html
```

### Common reveal.js variables

```
theme              # default: black; others: white, league, beige, sky, night, serif, simple, solarized, moon
highlightjs-theme  # for syntax highlighting; default monokai
revealjs-url       # base URL; defaults to a CDN
center             # vertical centering
controls
progress
slideNumber
history
hash
keyboard
overview
loop
rtl
fragments
fragmentInURL
help
showNotes
mouseWheel
hideAddressBar
previewLinks
transition         # none, fade, slide, convex, concave, zoom
backgroundTransition
viewDistance
parallaxBackgroundImage, parallaxBackgroundSize
title-slide-attributes
```

False for boolean reveal.js settings = `0` (not literal `false`):
```yaml
controls: 0
loop: 1
```

### Self-contained reveal.js

```sh
pandoc -t revealjs -s --embed-resources --standalone -V theme=white slides.md -o slides.html
```

Note: dynamically loaded JS (e.g. reveal.js zoom plugin, speaker notes) may not work in fully self-contained mode.

## Beamer (PDF slides via LaTeX)

```sh
pandoc -t beamer \
       -V theme:Madrid -V colortheme:beaver -V fonttheme:professionalfonts \
       -V aspectratio=169 \
       slides.md -o slides.pdf
```

### Variables

```
theme              # any beamer theme: Madrid, Warsaw, Berlin, AnnArbor, Antibes, …
colortheme         # default, beaver, crane, dolphin, …
fonttheme          # default, professionalfonts, serif, structurebold, …
innertheme, outertheme, themeoptions (list)
aspectratio        # 43 (default), 169, 1610, 32, 54, 169, 1610, …
navigation         # empty, frame, vertical, horizontal
section-titles     # generate per-section title pages
logo, titlegraphic
shorttitle, shortauthor, shortinstitute
beameroption       # extra `\setbeameroption{…}`
```

### Frame attributes

```markdown
## Code slide {.fragile}

```python
print("hello")
```

## Long slide {.allowframebreaks}

Lots of content that may overflow a single frame …
```

### Speaker notes

```markdown
## Slide

::: notes
Speaker note becomes \note{}.
:::
```

Compile with `\setbeameroption{show notes}` to render notes in the PDF.

## PPTX

```sh
pandoc --reference-doc=template.pptx slides.md -o slides.pptx
```

### Generating a starter reference doc

```sh
pandoc -o custom-reference.pptx --print-default-data-file reference.pptx
# Open in PowerPoint, edit layouts and fonts, save.
```

### Required layout names

Your reference deck **must** contain these slide layouts:

```
Title Slide
Title and Content
Section Header
Two Content
Comparison
Content with Caption
Blank
```

Pandoc picks one per slide based on content:
- Slide with title + content → Title and Content.
- Slide with `# Section` heading (above slide level) → Section Header.
- Slide with `::: columns` → Two Content or Comparison.
- Empty title → Blank.

### Speaker notes in pptx

```markdown
## Slide title

Slide body.

::: notes
Notes pane.
:::
```

For the **title slide**, use YAML metadata:
```yaml
notes: |
  Title slide notes.
```

### Inserting images and tables

```markdown
## Image slide

![Caption](image.png)

## Table slide

| Header | Header |
|--------|--------|
| Cell   | Cell   |
```

Pandoc auto-selects the appropriate PPTX layout.

## reveal.js + Mermaid / D3 / etc.

Use `-V header-includes=` or `--include-in-header=` to inject CDN scripts:
```sh
pandoc -t revealjs -s \
       --include-in-header=mermaid-init.html \
       slides.md -o slides.html
```

Where `mermaid-init.html`:
```html
<script type="module">
  import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.esm.min.mjs';
  mermaid.initialize({ startOnLoad: true });
</script>
```

Then embed code blocks:
````markdown
```{.mermaid}
graph LR
  A --> B
```
````

(You'll also need to instruct reveal.js or your filter to render the code block as a diagram — out of scope for pandoc.)

## Quick examples

```sh
# Reveal.js single-file deck
pandoc -t revealjs -s -i --katex -V theme=white slides.md -o slides.html

# Beamer PDF
pandoc -t beamer -V theme:Berlin slides.md -o slides.pdf

# pptx with custom layouts
pandoc --reference-doc=template.pptx slides.md -o slides.pptx

# Standalone reveal.js with all assets embedded
pandoc -t revealjs -s --embed-resources -V theme=moon slides.md -o slides.html
```
