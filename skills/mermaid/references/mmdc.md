# `mmdc` — the Mermaid CLI

`@mermaid-js/mermaid-cli` (binary `mmdc`) renders Mermaid to SVG / PNG / PDF via headless Chromium (Puppeteer). Use it for CI, batch conversion, and pre-rendering diagrams for platforms that don't support Mermaid natively.

## Install

```sh
# npm global (recommended for interactive use)
npm install -g @mermaid-js/mermaid-cli

# npm project-local
npm install --save-dev @mermaid-js/mermaid-cli
./node_modules/.bin/mmdc -h

# npx one-off — note the -p because package name != binary name
npx -p @mermaid-js/mermaid-cli mmdc -i in.mmd -o out.svg

# Docker
docker pull minlag/mermaid-cli
docker run --rm -u $(id -u):$(id -g) \
    -v "$PWD:/data" \
    minlag/mermaid-cli \
    -i /data/in.mmd -o /data/out.svg

# GitHub Container Registry mirror
docker pull ghcr.io/mermaid-js/mermaid-cli/mermaid-cli
```

Homebrew formula is **no longer supported**. On WSL, install via `npm` inside the WSL environment (not Windows-side).

Node requirements: LTS Node.js (18+). Old Node (< 16) breaks.

## Basic use

```sh
mmdc -i input.mmd -o output.svg
mmdc -i input.mmd -o output.png
mmdc -i input.mmd -o output.pdf
```

The output extension picks the format. Override with `-e/--outputFormat svg|png|pdf` if the extension is missing or wrong.

Read from stdin:

```sh
cat diagram.mmd | mmdc -i - -o out.svg
```

Use `-i -`, **not** `/dev/stdin` — the latter breaks on WSL and older Node.

Read from a Markdown file: any ```` ```mermaid ```` code block is rendered to a separate SVG and the Markdown is rewritten with `![](./out-N.svg)` references:

```sh
mmdc -i README.template.md -o README.md              # writes README-1.svg, README-2.svg, …
mmdc -i README.md -o rendered.md -a images/          # artefacts folder for the SVGs
```

## Flags

| Flag | Purpose | Default |
|---|---|---|
| `-i, --input <file>` | Input file. `-i -` reads stdin. `.md`/`.markdown` triggers Markdown mode. | stdin (with warning) |
| `-o, --output <file>` | Output file. `-o -` writes stdout. | `<input>.svg` |
| `-e, --outputFormat <fmt>` | Force `svg` / `png` / `pdf`. | derived from `-o` |
| `-t, --theme <theme>` | `default` / `forest` / `dark` / `neutral` (built-ins only). | `default` |
| `-b, --backgroundColor <color>` | `white` / `transparent` / hex (`#F0F0F0`). Ignored for PDF. | `white` |
| `-w, --width <px>` | Puppeteer viewport width. | `800` |
| `-H, --height <px>` | Puppeteer viewport height. | `600` |
| `-s, --scale <n>` | `deviceScaleFactor` (float > 0). Higher = sharper PNG. | `1` |
| `-f, --pdfFit` | Scale PDF page to fit chart. | off |
| `-c, --configFile <file>` | JSON config → merged into `mermaidConfig` (theme, `themeVariables`, per-diagram opts, `themeCSS`). | none |
| `-C, --cssFile <file>` | CSS injected into the SVG as `<style>`. | none |
| `-I, --svgId <id>` | ID attribute for the generated `<svg>`. | auto |
| `-p, --puppeteerConfigFile <file>` | JSON passed to `puppeteer.launch()`. | headless: shell |
| `-a, --artefacts <dir>` | Output dir for extracted diagrams (Markdown mode). | alongside output |
| `-j, --jobs <n>` | Parallelism for multi-diagram Markdown input. | half CPUs |
| `-q, --quiet` | Suppress log output. | off |
| `--iconPacks <pkg>...` | Iconify packages to fetch (e.g. `@iconify-json/logos`). | `[]` |
| `--iconPacksNamesAndUrls <name#url>...` | Custom iconify packs. | `[]` |
| `-h`, `-V` / `--version` | Help / version. | |

## Config file (`-c config.json`)

For theming, per-diagram config, and CSS-in-config. This is where `themeVariables` lives:

```json
{
  "theme": "base",
  "themeVariables": {
    "primaryColor": "#0ea5e9",
    "lineColor": "#334155"
  },
  "flowchart": {
    "curve": "basis",
    "nodeSpacing": 50
  },
  "themeCSS": ".node rect { rx: 10; ry: 10; }"
}
```

**Prefer `themeCSS` inside `-c` over `--cssFile`** — the latter is a raw injection and doesn't merge cleanly with theme output.

## CSS file (`-C custom.css`)

Only for extra CSS not covered by `themeCSS`, e.g. `@keyframes` animations or `@font-face` rules.

## Puppeteer sandbox (Linux / Docker / CI)

Chromium refuses to run as root without `--no-sandbox`. Symptom:

```
Running as root without --no-sandbox is not supported. See https://crbug.com/638180
```

Fix: create `puppeteer-config.json`:

```json
{ "args": ["--no-sandbox", "--disable-setuid-sandbox"] }
```

Then:

```sh
mmdc -p puppeteer-config.json -i in.mmd -o out.svg
```

Or set `PUPPETEER_EXECUTABLE_PATH` to a system Chrome / Chromium:

```sh
export PUPPETEER_EXECUTABLE_PATH=/usr/bin/google-chrome
mmdc -i in.mmd -o out.svg
```

## Missing Chromium

If Puppeteer's bundled Chromium isn't installed (e.g., you set `PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true`), install it:

```sh
npx puppeteer browsers install chrome
```

Or use the Docker image (`minlag/mermaid-cli`) which bundles everything.

## Fonts on headless Linux

CJK, RTL, or non-Latin labels render as tofu blocks (▯) without matching fonts. In a container:

```sh
apt-get install -y fonts-liberation fonts-noto-cjk fonts-noto-hinted fonts-noto-color-emoji
```

Or the smaller `fonts-liberation fonts-dejavu-core` for basic coverage.

## Docker recipes

**Simple render:**

```sh
docker run --rm -u $(id -u):$(id -g) \
    -v "$PWD:/data" \
    minlag/mermaid-cli \
    -i /data/diagram.mmd -o /data/diagram.svg
```

**With config file:**

```sh
docker run --rm -u $(id -u):$(id -g) \
    -v "$PWD:/data" \
    minlag/mermaid-cli \
    -c /data/mermaid-config.json \
    -i /data/diagram.mmd -o /data/diagram.svg
```

**Markdown batch (rewrites the .md in place):**

```sh
docker run --rm -u $(id -u):$(id -g) \
    -v "$PWD:/data" \
    minlag/mermaid-cli \
    -i /data/README.md -o /data/README.rendered.md -a images/
```

**Podman:** needs `--userns keep-id` and `:z` on volumes for SELinux hosts:

```sh
podman run --rm --userns keep-id \
    -v "$PWD:/data:z" \
    minlag/mermaid-cli \
    -i /data/diagram.mmd -o /data/diagram.svg
```

## GitHub Actions

```yaml
- name: Render Mermaid diagrams
  run: |
    npm install -g @mermaid-js/mermaid-cli
    for f in docs/*.mmd; do
      out="${f%.mmd}.svg"
      npx mmdc -i "$f" -o "$out" -t neutral -b transparent
    done
```

Or with Docker (no npm needed in the job):

```yaml
- name: Render Mermaid
  run: |
    docker run --rm -u $(id -u):$(id -g) \
      -v "$PWD:/data" \
      minlag/mermaid-cli \
      -i /data/README.md -o /data/README.rendered.md
```

Existing action: `neenjaw/compile-mermaid-markdown-action` handles the whole pipeline.

## Icon packs (`--iconPacks`)

Register Iconify packs to unlock `logos:aws`, `mdi:cog`, etc. in `architecture-beta` diagrams and flowchart icon shapes:

```sh
mmdc --iconPacks @iconify-json/logos @iconify-json/mdi \
     -i architecture.mmd -o out.svg
```

Custom hosted packs:

```sh
mmdc --iconPacksNamesAndUrls azure#https://my-cdn.com/azure-icons.json \
     -i architecture.mmd -o out.svg
```

## Common errors & fixes

| Error | Cause | Fix |
|---|---|---|
| `Running as root without --no-sandbox is not supported.` | Chromium sandbox on root user (Docker default). | Use `-p puppeteer-config.json` with `--no-sandbox`. |
| `Error: Could not find Chrome (ver. XYZ).` | Puppeteer's Chromium missing. | `npx puppeteer browsers install chrome` or use `minlag/mermaid-cli` Docker image. |
| `EACCES: permission denied, mkdir '/…'` in Docker | Container writing as root, host mount owned by user. | `docker run -u $(id -u):$(id -g)`. |
| `Command 'mmdc' not found` after global install | npm global bin dir not on PATH. | Add `$(npm config get prefix)/bin` to PATH. |
| Diagram renders empty / clipped | Viewport too small. | Bump `-w` / `-H`. For flowcharts, try `-w 1600 -H 1200 -s 2`. |
| Fonts render as ▯ | Missing font files on headless container. | Install `fonts-liberation` and/or `fonts-noto-cjk`. |
| `Parse error on line N` | Invalid Mermaid syntax. | Run diagram through `references/failure-modes.md#auto-repair-checklist`. |
| PDF output huge or clipped | Auto page sizing. | Add `-f` to fit page to chart. |
| Slow rendering on large batches | Sequential rendering. | `-j <n>` parallelism, or split input across processes. |

## Programmatic Node.js API

Not covered by semver, but exists:

```js
import { run } from '@mermaid-js/mermaid-cli';

await run(
  'input.mmd',
  'output.svg',
  {
    outputFormat: 'svg',
    puppeteerConfig: { args: ['--no-sandbox'] },
    mermaidConfig: { theme: 'dark' }
  }
);
```

Prefer the CLI for scripts unless you need in-process control.

## Faster alternative: `mmdr` (Rust)

For CI batch jobs of simple diagrams, [`mermaid-rs-renderer`](https://github.com/1jehuang/mermaid-rs-renderer) (binary `mmdr`) is a native Rust renderer, 100–1400× faster than `mmdc`, no browser required.

```sh
cargo install mermaid-rs-renderer
# or: brew install mmdr, nix profile install nixpkgs#mmdr

mmdr -i input.mmd -o output.svg
```

Not feature-complete — verify the output before switching over. Great for simple `flowchart` / `sequence` / `class` in bulk.
