# Citations and bibliographies

Pandoc has built-in support for academic citations via the **citeproc** filter (CSL — Citation Style Language). Citations work in **every output format**, not just LaTeX.

## Quick start

```sh
pandoc --citeproc \
       --bibliography=refs.bib \
       --csl=chicago-author-date.csl \
       paper.md -o paper.html
```

That's it. The same command works with `-o paper.docx`, `-o paper.pdf`, `-o paper.tex`, etc.

## Three citation paths

| Path | Flag(s) | Use when |
|---|---|---|
| **citeproc** | `--citeproc` (`-C`) | Default. Works for every output format. Produces fully formatted citations and a bibliography. |
| **natbib** | `--natbib` | LaTeX output destined for further processing with `bibtex`/`biber`. Emits raw `\cite` commands. |
| **biblatex** | `--biblatex` | LaTeX output destined for `biber`. Emits raw `\cite` commands. |

**They are mutually exclusive.** `--natbib`/`--biblatex` only make sense when pandoc emits LaTeX *source* (not PDF) for downstream processing.

In a defaults file:
```yaml
cite-method: citeproc      # or natbib / biblatex
```

## Bibliography flag

```sh
--bibliography=refs.bib        # repeatable
--bibliography=more.json
```

URLs are fetched. Files are searched in the resource path. Format is auto-detected from extension.

## Supported bibliography formats

| Extension | Format |
|---|---|
| `.bib` | BibTeX **or** BibLaTeX (auto-detected; BibLaTeX-only fields are recognized) |
| `.bibtex` | BibTeX (force, no BibLaTeX-only fields) |
| `.json` | CSL JSON |
| `.yaml` | CSL YAML (also accepted inline in document YAML metadata as `references:`) |
| `.ris` | RIS |
| `.xml` | EndNote XML |

You can also embed the bibliography **inline** in the document's YAML metadata:
```yaml
---
references:
- type: book
  id: doe99
  title: "Doe's Book"
  author:
    - family: Doe
      given: Jane
  issued:
    date-parts: [[1999]]
---
```

## CSL style

```sh
--csl=chicago-author-date.csl
--csl=ieee.csl
--csl=https://www.zotero.org/styles/nature
```

- Default: `chicago-author-date` (bundled).
- 2000+ styles available at <https://www.zotero.org/styles> (also git-cloneable from <https://github.com/citation-style-language/styles>).
- Files are searched first in CWD, then in `$DATADIR/csl/`.
- URLs are fetched.

## Citation syntax in Markdown

The `citations` extension is enabled by default in `markdown` and `markdown_phpextra`. Enable on others with `-f gfm+citations`, `-f commonmark_x+citations`.

```markdown
Single citation [@doe99].

Multiple [@doe99; @smith2000; @smith2004].

With locator and note [see @doe99, pp. 33-35 and *passim*; @smith04, chap. 1].

Suppressed author (just the year): Doe says blah [-@doe99].

In-text (author becomes part of the sentence): @smith04 says blah.

In-text with locator: @smith04 [p. 33] says blah.

Key with weird characters: [@{https://example.com/x}, p. 33].
```

### Suppressing in-text citations but keeping them in the bibliography (`nocite`)

```yaml
---
nocite: |
  @item1, @item2
---
```

Or to include **everything** in the bibliography:
```yaml
nocite: |
  @*
```

### Common metadata fields

```yaml
---
bibliography: refs.bib              # also via CLI
csl: ieee.csl                       # also via CLI
link-citations: true                # link citations to bibliography entries
link-bibliography: true             # link entries to URLs
notes-after-punctuation: true       # for note styles
suppress-bibliography: false        # set true to omit the bibliography
reference-section-title: "References"  # title for the auto-generated bib section
lang: en-US                         # affects locale and date formatting
---
```

## Where the bibliography appears

Pandoc emits the bibliography in a Div with `id="refs"` at the end of the document (or wherever you place an empty `::: {#refs} :::` Div).

Add a heading with `reference-section-title`:
```yaml
reference-section-title: "References"
```

To position the bibliography explicitly (e.g. before an appendix):
```markdown
# References

::: {#refs}
:::

# Appendix
```

## Converting bibliography formats

Pandoc bibliography readers and writers let you convert between formats:

```sh
# BibLaTeX → CSL JSON
pandoc refs.bib -s -t csljson -o refs.json

# BibLaTeX → CSL YAML (embedded in Markdown)
pandoc refs.bib -s -t markdown -o refs.md

# BibLaTeX → rendered HTML bibliography
pandoc refs.bib -s --citeproc -o refs.html

# CSL JSON → BibLaTeX
pandoc refs.json -s -t biblatex -o refs.bib
```

## Citation abbreviations

A JSON file mapping full journal names to abbreviations. Only used by some CSL styles.

```sh
--citation-abbreviations=ab.json
```

## LaTeX path: `--natbib` / `--biblatex`

When you intend to compile the LaTeX output yourself with `bibtex`/`biber` (e.g. an existing thesis pipeline):

```sh
pandoc --biblatex --bibliography=refs.bib paper.md -o paper.tex
# Then:
latexmk -pdf paper.tex
```

Variables affecting the LaTeX output:
- `biblio-style: authoryear`
- `biblatexoptions: [backend=biber, style=authoryear]`
- `biblio-title: References`

## Common gotchas

- **Forgetting `--citeproc`.** Without it, `[@doe99]` shows up literally in the output.
- **`--citeproc` + `--natbib`/`--biblatex` simultaneously.** Mutually exclusive.
- **`.bib` file not found.** Files are resolved relative to `--resource-path` (default: CWD). When using `-d defaults.yaml`, paths are relative to CWD, not the defaults file.
- **CSL style not found.** Pandoc searches `$PWD`, then `$DATADIR/csl/`. URL works too.
- **Cite key with `:` or `/`.** Wrap in braces: `[@{https://example.com/x}]`.
- **Cite key with a number prefix.** Cite keys cannot start with a digit; if your source uses `2020smith`, rename it.
- **No bibliography appearing.** Either no items were cited and `nocite: @*` not set, or `suppress-bibliography: true` is set. Add `reference-section-title` to give it a heading.
- **Footnote-style citations.** Use a footnote-style CSL (e.g. `chicago-fullnote-bibliography.csl`). Set `notes-after-punctuation: true` for English usage.
- **`lang` matters.** `lang: en-US` vs `lang: de-DE` changes locale-specific punctuation, "and" vs "und", date formatting, etc.

## Multilingual bibliographies

```yaml
lang: en-US
references:
- id: ueberLeben
  type: book
  title: "Über das Leben"
  language: de
  # … rest of CSL entry
```

The `language` field on individual entries overrides the document `lang` when CSL styles localize per-entry.

## Useful CSL styles

| Style | Use case |
|---|---|
| `chicago-author-date` | Default; humanities. |
| `chicago-fullnote-bibliography` | Footnote-style for history/philosophy. |
| `ieee` | Engineering. |
| `apa` | Psychology, social sciences. |
| `mla` | Humanities, US. |
| `vancouver` | Biomedical. |
| `harvard-cite-them-right` | UK humanities. |
| `nature`, `science`, `cell` | Journal-specific. |
| `acm-sig-proceedings` | Computer-science conferences. |

Search and preview: <https://editor.citationstyles.org/searchByName/>.
