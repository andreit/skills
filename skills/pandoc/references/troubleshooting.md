# Troubleshooting

Pandoc gives clear errors most of the time. When it doesn't, this is the order to investigate.

## Step 1: Inspect the AST

The fastest way to diagnose "why did pandoc do that" is to dump the intermediate representation:

```sh
# Human-readable native AST
pandoc -f <fmt> -t native in.<ext>

# JSON AST (pipe to jq for pretty print and queries)
pandoc -f <fmt> -t json in.<ext> | jq .

# Save to inspect later
pandoc -f docx -t native in.docx > ast.txt
```

If the AST looks right but the output looks wrong → writer or template bug. If the AST already looks wrong → reader or extension issue (try toggling extensions).

## Step 2: Enable verbose logging

```sh
pandoc --verbose in.md -o out.pdf       # DEBUG to stderr
pandoc --log=build.log in.md -o out.pdf # machine-readable JSON
pandoc --trace in.md -o out.pdf         # parser progress (developer)
pandoc --fail-if-warnings in.md         # exit nonzero on any warning (CI)
```

The JSON log includes every warning, the file/line of each issue, and the verbosity level. Filter it:
```sh
jq 'select(.verbosity == "WARNING")' build.log
```

## Step 3: Split multi-step pipelines

PDF generation is two steps. So is anything-via-filters.

```sh
# PDF debug
pandoc -s -o out.tex in.md      # produce the intermediate
xelatex out.tex                 # see the real engine error

# Filter debug
pandoc -t json in.md > ast.json
./myfilter target_format < ast.json > filtered.json
jq . filtered.json              # inspect filter output
pandoc -f json -t html5 < filtered.json -o out.html
```

## Common errors

### `pandoc: <stdin>: hGetContents: invalid argument (cannot decode byte ...)`

The input is not UTF-8. Convert it first:
```sh
iconv -f LATIN1 -t UTF-8 in.txt | pandoc
# OR for Windows-1252:
iconv -f CP1252 -t UTF-8 in.txt | pandoc
```

### `pandoc: pdflatex not found. Please select a different --pdf-engine or install pdflatex`

Install a TeX distribution (TeX Live, MiKTeX, MacTeX/BasicTeX) or switch engine:
```sh
pandoc --pdf-engine=tectonic in.md -o out.pdf      # self-installing
pandoc --pdf-engine=weasyprint in.md -o out.pdf    # HTML/CSS, no TeX
pandoc --pdf-engine=typst in.md -o out.pdf         # small standalone binary
```

### `! LaTeX Error: File '<package>.sty' not found.`

Missing TeX package. Install via your TeX distribution:
```sh
# TeX Live
tlmgr install <package>
tlmgr install collection-fontsrecommended    # for missing fonts

# MiKTeX
mpm --install=<package>

# BasicTeX (macOS)
sudo tlmgr install <package>
```

Common packages pandoc needs: `amsfonts`, `amsmath`, `lm`, `unicode-math`, `iftex`, `fancyvrb`, `longtable`, `booktabs`, `multirow`, `graphicx`, `bookmark`, `xcolor`, `soul`, `geometry`, `setspace`, `babel`, `framed`, `fontspec` (xelatex/lualatex).

### Blank PDF or "missing characters" with Chinese / Japanese / Korean / Hebrew / Arabic

`pdflatex` doesn't handle non-Latin scripts. Switch to `xelatex` or `lualatex` with appropriate fonts:

```sh
# Chinese
pandoc --pdf-engine=xelatex -V CJKmainfont='Noto Serif CJK SC' in.md -o out.pdf

# Japanese
pandoc --pdf-engine=xelatex -V CJKmainfont='Noto Serif CJK JP' in.md -o out.pdf

# Korean
pandoc --pdf-engine=xelatex -V CJKmainfont='Noto Serif CJK KR' in.md -o out.pdf

# Hebrew or Arabic (RTL)
pandoc --pdf-engine=xelatex -V dir=rtl -V mainfont='Noto Naskh Arabic' in.md -o out.pdf
```

For glyph fallback (e.g. emoji in a body-text font) with `lualatex`:
```yaml
mainfontfallback:
  - "FreeSans:"
  - "NotoColorEmoji:mode=harf"
```

### "Cannot allocate memory" on Apple Silicon Macs

Known issue. Fully qualify the engine path:
```sh
pandoc --pdf-engine=/Library/TeX/texbin/xelatex in.md -o out.pdf
```

### Images in DOCX/EPUB not showing up after Markdown conversion

The images are inside the source container. Use `--extract-media`:
```sh
pandoc in.docx --extract-media=media -t markdown -o out.md
# Images are now under media/; relative links from out.md point at them.
```

For ipynb input, also need `--extract-media` (or `--embed-resources` for HTML output):
```sh
pandoc in.ipynb --extract-media=media -t markdown -o out.md
pandoc in.ipynb --embed-resources -s -t html5 -o out.html
```

For ipynb Jupyter visualizations that depend on `require.js`:
```sh
pandoc -s -o out.html in.ipynb \
       -V header-includes='<script src="https://cdnjs.cloudflare.com/ajax/libs/require.js/2.3.6/require.min.js"></script>'
```

### Markdown citations show up as raw `[@key]` in the output

You forgot `--citeproc`:
```sh
pandoc --citeproc --bibliography=refs.bib paper.md -o paper.html
```

### Empty bibliography section

- No items cited and `nocite: @*` not set. Add the YAML.
- `suppress-bibliography: true` is set. Remove it.
- Bibliography file not found. Check `--bibliography=` path; for `-d` defaults files, paths are relative to CWD (not the defaults file).
- Cite key in `[@key]` doesn't match any entry in the bib file. Check spelling.

### Tables in Markdown output have weird column widths

Pandoc records column widths when a pipe table row exceeds `--columns` (default 72). To suppress:
```sh
pandoc --columns=200 in.docx -t markdown -o out.md
# Or apply a Lua filter that drops column widths (see FAQ).
```

### HTML output uses `<div>` and `<span>` everywhere when converted from HTML to Markdown

The reader keeps native HTML containers by default:
```sh
pandoc -f html-native_divs-native_spans -t markdown in.html -o out.md
```

### "Heading numbers reset" or "section numbers wrong"

Use `--number-sections` and `--number-offset` to control numbering:
```sh
pandoc -N --number-offset=1,4 in.md -o out.html
# Section 2 starts; section 2.5 follows.
```

### Lua filter doesn't seem to do anything

1. Did you return the modified element?
   ```lua
   function Str(el)
     el.text = el.text:upper()
     return el                      -- without this, no change!
   end
   ```
2. Is the function name capitalized exactly? `Str`, not `str`.
3. Are you targeting the right element type? Use `pandoc -t native` to see the actual AST node names.
4. Locale-dependent patterns (`%p`, `%a`) behave differently on UTF-8 vs CP-1252 locales. Add `os.setlocale('C')` at the top.
5. Lua's `string` library is byte-oriented. For Unicode use `pandoc.text.upper`, `pandoc.text.lower`, etc.

### "Reading from URL fails with certificate error"

```sh
pandoc --no-check-certificate https://example.com/file.html -t markdown
# Or set proper certs via SSL_CERT_FILE / SSL_CERT_DIR
```

### DOCX output has the wrong styles / fonts / margins

You're using pandoc's default reference doc. Generate and edit your own:
```sh
pandoc -o my-ref.docx --print-default-data-file reference.docx
# Open in Word, edit styles (Heading 1, Title, Body Text, …), save.
pandoc --reference-doc=my-ref.docx in.md -o out.docx
```

### PPTX layouts are wrong

Your reference deck is missing one of the required layout names. Open the deck in PowerPoint → View → Slide Master and verify these exist:
```
Title Slide, Title and Content, Section Header,
Two Content, Comparison, Content with Caption, Blank
```

### EPUB validation errors

```sh
npx epubcheck book.epub        # or: brew install epubcheck && epubcheck book.epub
```

Common fixes:
- Required Dublin Core fields missing (`title`, `creator`/`author`, `identifier`, `language`). Add in YAML metadata.
- Date not ISO 8601: use `YYYY-MM-DD`.
- Image MIME types not matching extensions: check the source files.
- Fonts in CSS but not embedded: add `--epub-embed-font='Font-*.ttf'` or `--epub-embed-font=FontFile.ttf`.

### `pandoc: Could not find data file …`

Pandoc can't find a bundled data file. Either:
- It's looking in `--data-dir` (or `$DATADIR`) that doesn't exist.
- The pandoc binary doesn't have `embed_data_files` and the data isn't on disk.
- A custom template/CSL/reference doc path is wrong.

Check:
```sh
pandoc --version | grep "User data directory"
ls -la "$(pandoc --version | awk -F': ' '/User data dir/ {print $2}')"
```

### Filter execution is too slow

If you're using a JSON filter (Python, Node, etc.), the bottleneck is JSON marshaling. Port to Lua:
- Lua filters run in pandoc's embedded interpreter — no marshaling overhead.
- Typically 5–10× faster.

## Per-format gotchas

### LaTeX / PDF

- Images need to be PNG/PDF for `pdflatex`; `xelatex`/`lualatex` also accept JPG.
- SVG: install `rsvg-convert` (librsvg) — pandoc shells out to convert SVGs to PDFs.
- Wide tables: `\usepackage{longtable}` is bundled; cells crossing rows need `\usepackage{multirow}`.
- Code highlighting: `--syntax-highlighting=idiomatic` uses the `listings` package; the default uses pandoc's internal highlighter (output as colored TeX).
- Indented paragraphs vs space between: set `indent: true` or `linestretch: 1.25`.

### DOCX

- Track changes: `--track-changes=accept|reject|all`.
- Section breaks: `--top-level-division=chapter` inserts before H1.
- Raw OpenXML for special features:
  ````
  ```{=openxml}
  <w:p><w:r><w:br w:type="page"/></w:r></w:p>
  ```
  ````

### EPUB

- Cover image: ≤ 1000 pixels in either dimension is recommended.
- Multi-language books: set `language` per `references` entry.
- Page progression: `page-progression-direction: rtl` for Japanese/Arabic vertical/right-to-left books.

### Reveal.js

- KaTeX for math: `--katex` (faster than MathJax for slides).
- Custom theme: provide your own CSS via `-V theme=mytheme` and `-V revealjs-url=…` pointing to your reveal.js install.

### Beamer

- Code in a slide: add `.fragile` class to the slide header.
- Long slides: add `.allowframebreaks` class.

## Exit codes for scripting

| Code | Common cause | Fix |
|---|---|---|
| 0 | success | — |
| 1 | I/O error (file not found, permission) | Check paths and perms |
| 3 | `--fail-if-warnings` triggered | Read warnings, fix or remove the flag |
| 6 | Bad CLI option | `pandoc --help`; check option syntax |
| 21/22 | Unknown reader/writer | `pandoc --list-input-formats` / `--list-output-formats` |
| 23 | Unsupported extension | `pandoc --list-extensions=<fmt>` |
| 24 | Citeproc error | Inspect citations and CSL style |
| 25 | Bibliography error | Check bib file syntax (`pandoc refs.bib -t csljson` to validate) |
| 31 | EPUB subdir error | Adjust `--epub-subdirectory` |
| 43 | PDF error | Run engine standalone on the intermediate |
| 47 | PDF program not found | Install or `--pdf-engine=` something else |
| 61 | HTTP error | Check URL; try `--no-check-certificate`; check proxy |
| 83/84 | Filter / Lua error | Run filter standalone with `-t json` pipe |
| 91 | Macro loop | Check LaTeX `\newcommand` definitions |
| 92/93 | UTF-8 / ipynb decoding | Convert input to UTF-8 |
| 97/98/99 | Could not find data / metadata / resource file | Check `--resource-path`, `--data-dir`, `--metadata-file` |

## Performance

- For long-running services, prefer `pandoc-server` (no per-conversion startup cost).
- Lua filters > JSON filters (no marshaling).
- `--quiet` skips warning rendering.
- Heap limit if needed: `pandoc … +RTS -M512M -RTS`.

## Where to ask

- FAQ: <https://pandoc.org/faqs.html>
- Discussion forum (Q&A): <https://github.com/jgm/pandoc/discussions>
- Issue tracker: <https://github.com/jgm/pandoc/issues>
- User's Guide: <https://pandoc.org/MANUAL.html>
- Lua filter reference: <https://pandoc.org/lua-filters.html>
