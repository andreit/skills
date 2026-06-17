# Installing Pandoc

Pandoc is a single, statically-linked executable. The Haskell library and CLI ship together.

## Platform install

### macOS

```sh
# Recommended
brew install pandoc

# With a small TeX distribution (recommended for PDF output)
brew install --cask basictex          # ~100 MB; install more packages with `tlmgr install …`
# OR a tiny TeX (~250 MB): follow TinyTeX's manual install instructions from the official site instead of piping a remote shell script.

# Helpers
brew install librsvg                  # rsvg-convert for SVG → PDF
```

Also available: MacPorts (`port install pandoc`), [Conda Forge](#conda-forge), the official `.pkg` installer at <https://github.com/jgm/pandoc/releases/latest>.

### Linux

```sh
# Debian/Ubuntu
apt-get install pandoc texlive librsvg2-bin

# Fedora
dnf install pandoc texlive librsvg2-tools

# Arch
pacman -S pandoc texlive-most librsvg

# Distro packages may lag; for latest, install the .deb from GitHub Releases:
DEB=pandoc-3.x-amd64.deb
wget https://github.com/jgm/pandoc/releases/latest/download/$DEB
dpkg -i $DEB
```

### Windows

```powershell
# Recommended
winget install --source winget --exact --id JohnMacFarlane.Pandoc

# Alternatives
choco install pandoc rsvg-convert miktex python
# OR the .msi from https://github.com/jgm/pandoc/releases/latest
```

`miktex` is the recommended TeX distribution on Windows. For an all-users install:
```powershell
msiexec /i pandoc-VERSION.msi ALLUSERS=1
```

### Docker

```sh
# Just pandoc
docker run --rm -v "$PWD:/data" pandoc/core in.md -o out.html

# With LaTeX (~1 GB, for PDF output)
docker run --rm -v "$PWD:/data" --user "$(id -u):$(id -g)" \
  pandoc/latex in.md -o out.pdf
```

Tagged images: `pandoc/core:3`, `pandoc/latex:3`, plus `:edge`, `:latest`, `:<version>`. Source: <https://github.com/pandoc/dockerfiles>.

### Conda Forge

```sh
conda install -c conda-forge pandoc
pixi   global install pandoc
micromamba install pandoc
```

### CI

- **GitHub Actions:** see <https://github.com/pandoc/pandoc-action-example> for a maintained `pandoc/actions` action. Or just `apt-get install pandoc texlive-xetex` on `ubuntu-latest`.
- **GitLab CI/CD:** see <https://gitlab.com/pandoc/pandoc-ci-example>. The `pandoc/latex` Docker image works well as a job image.

## PDF engines (install one)

Pandoc has no PDF rendering of its own; it shells out to one of:

| Engine | Install | When |
|---|---|---|
| `pdflatex` / `xelatex` / `lualatex` | TeX Live, MiKTeX, MacTeX, BasicTeX, TinyTeX | Default. `xelatex` for Unicode/system fonts, `lualatex` for tagged PDF (PDF/UA). |
| `tectonic` | `cargo install tectonic` or [download](https://tectonic-typesetting.github.io/) | Self-contained; auto-fetches TeX packages on first run. Great for CI. |
| `weasyprint` | `pip install 'weasyprint==69.0'` or `brew install weasyprint` | HTML/CSS pipeline, no TeX. |
| `prince` | <https://www.princexml.com> (non-free, free for non-commercial) | Best-in-class HTML→PDF, tagged PDF support. |
| `pagedjs-cli` | `npm install -g pagedjs-cli@0.4.3` | HTML paged-media spec. |
| `wkhtmltopdf` | `brew install wkhtmltopdf`; package managers | Legacy WebKit; old, but widely available. |
| `typst` | `brew install typst`, `cargo install typst-cli`, [releases](https://github.com/typst/typst/releases) | Fast modern engine; small download. |
| `context` | Part of ConTeXt distribution; `brew install context` | Tagged PDFs out of the box, PDF/A via `-V pdfa`. |
| `pdfroff` / `groff` | `brew install groff`; `apt-get install groff` | Lightweight, terse output; ms macros. |

See `pdf-engines.md` for tradeoffs and when to pick each.

## Optional helpers

| Tool | What it adds |
|---|---|
| `rsvg-convert` (librsvg) | Lets pandoc embed SVG images in PDFs that can't read SVG natively (LaTeX, RTF). |
| `librsvg` | Same. |
| `gladtex` | `--gladtex` HTML math rendering. |
| `node` / `python` / `perl` / `ruby` / `Rscript` / `runhaskell` | For JSON filters in those languages (Lua filters are built-in). |
| `pandoc-crossref` (filter) | Numbered figures, tables, equations, sections; pair with `--filter pandoc-crossref`. |
| `pandoc-include` (filter) | `!include` directives in Markdown. |
| `xetex`/`luatex` fonts | For PDF Unicode, install a few via your TeX distribution (TeX Live: `tlmgr install collection-fontsrecommended`). |

## Verify

```sh
pandoc --version
# Reports:
#   - version
#   - features (e.g. `+server +lua`)
#   - scripting engine (Lua 5.4)
#   - user data directory
```

The **user data directory** (`$HOME/.local/share/pandoc` on \*nix/macOS, `%APPDATA%\pandoc` on Windows) is where pandoc looks for `defaults/`, `templates/`, `filters/`, `metadata/`, `csl/`, custom readers/writers, and the `reference.docx` / `reference.odt` / `reference.pptx` / `epub.css` overrides. It is **not** created automatically — `mkdir -p` it yourself when you want to drop in overrides.

Check feature flags:
```sh
pandoc --version | grep Features
# Features: +server +lua
```
- `+server` — `pandoc-server` mode available (rename or symlink the binary as `pandoc-server`).
- `+lua` — Lua filters and custom readers/writers available.

## Bash completion

```sh
eval "$(pandoc --bash-completion)"
# To make it available in future shells, add the above line to your preferred shell startup file.
```

## Build from source (advanced)

```sh
# Quick stack method
stack setup && stack install pandoc-cli

# Quick cabal method
cabal update && cabal install pandoc-cli

# Embed data files for a relocatable binary
cabal install pandoc-cli --flags=embed_data_files
# OR with stack:
stack install pandoc-cli --flag pandoc:embed_data_files
```

Compile flags worth knowing:
- `+embed_data_files` — bake templates, CSL files, reference docs into the binary. Required if you want `--sandbox` to work without external data files.
- `+lua` (pandoc-cli) — Lua filter and custom writer support (default on).
- `+server` (pandoc-cli) — `pandoc-server` mode (default on).
