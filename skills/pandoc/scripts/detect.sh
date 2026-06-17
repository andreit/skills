#!/usr/bin/env sh
# detect.sh — summarize the local Pandoc setup for an agent.
# Prints: pandoc CLI presence + version + features + user data dir,
# available PDF engines and LaTeX distributions, optional helpers
# (rsvg-convert, gladtex, antiword, epubcheck), any pandoc-server
# binary or symlink, and project-local defaults / templates / reference docs.
#
# Exits 0 even if pandoc is not detected (the output explains how to install).
# Never prints secrets.

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

# ---------- pandoc CLI ----------
if command -v pandoc >/dev/null 2>&1; then
  VER=$(pandoc --version 2>/dev/null | head -n1 || echo "pandoc unknown")
  echo "$VER"
  FEATS=$(pandoc --version 2>/dev/null | awk '/^Features:/ {sub(/^Features: /,""); print; exit}')
  [ -n "$FEATS" ] && echo "pandoc features: $FEATS"
  DATADIR=$(pandoc --version 2>/dev/null | awk -F': *' '/User data directory/ {print $2; exit}')
  [ -n "$DATADIR" ] && echo "user data dir:  $DATADIR"
  SCRIPTING=$(pandoc --version 2>/dev/null | awk -F': *' '/Scripting engine/ {print $2; exit}')
  [ -n "$SCRIPTING" ] && echo "scripting:      $SCRIPTING"
else
  echo "pandoc cli:     not installed"
  echo "                install: brew install pandoc          (macOS)"
  echo "                         apt-get install pandoc       (Debian/Ubuntu)"
  echo "                         winget install JohnMacFarlane.Pandoc (Windows)"
fi

# ---------- pandoc-server ----------
if command -v pandoc-server >/dev/null 2>&1; then
  echo "pandoc-server:  present"
elif [ -n "${FEATS:-}" ] && echo "$FEATS" | grep -q '+server'; then
  echo "pandoc-server:  binary supports +server; symlink with"
  echo "                ln -s \"\$(command -v pandoc)\" /usr/local/bin/pandoc-server"
else
  echo "pandoc-server:  not available"
fi

# ---------- PDF engines ----------
echo ""
echo "PDF engines on PATH:"
PDF_FOUND=""
for engine in pdflatex xelatex lualatex latexmk tectonic wkhtmltopdf weasyprint pagedjs-cli prince context groff pdfroff typst; do
  if command -v "$engine" >/dev/null 2>&1; then
    EVER=$("$engine" --version 2>/dev/null | head -n1 | cut -c1-72 || true)
    printf "  %-14s %s\n" "$engine" "${EVER:-found}"
    PDF_FOUND=1
  fi
done
if [ -z "$PDF_FOUND" ]; then
  echo "  (none found)"
  echo ""
  echo "  Recommended: install one PDF engine for PDF output."
  echo "    macOS:    brew install --cask basictex   (small TeX)"
  echo "              brew install tectonic           (self-contained, no TeX install)"
  echo "              brew install weasyprint         (HTML/CSS pipeline)"
  echo "              brew install typst              (modern, small)"
  echo "    Linux:    apt-get install texlive-xetex"
  echo "    Windows:  winget install MiKTeX.MiKTeX"
fi

# ---------- TeX distribution hints ----------
echo ""
echo "TeX distribution markers:"
TEX_FOUND=""
for tex_marker in \
  "/Library/TeX/texbin:MacTeX/BasicTeX (macOS)" \
  "/usr/local/texlive:TeX Live (user-installed)" \
  "/usr/share/texlive:TeX Live (system)" \
  "$HOME/Library/TinyTeX:TinyTeX (macOS, user)" \
  "$HOME/.TinyTeX:TinyTeX (user)" \
  "$HOME/.local/share/TinyTeX:TinyTeX (XDG)" \
  "C:/texlive:TeX Live (Windows)" \
  "C:/Program Files/MiKTeX:MiKTeX (Windows)"; do
  path="${tex_marker%%:*}"
  label="${tex_marker#*:}"
  if [ -e "$path" ]; then
    echo "  found: $label at $path"
    TEX_FOUND=1
  fi
done
[ -z "$TEX_FOUND" ] && echo "  (no obvious TeX install detected; check \`tlmgr --version\` separately)"

if command -v tlmgr >/dev/null 2>&1; then
  echo "  tlmgr:   present (use 'tlmgr install <pkg>' to add packages)"
fi

# ---------- Optional helpers ----------
echo ""
echo "Optional helpers:"
for tool in rsvg-convert gladtex antiword epubcheck dot mermaid magick convert iconv jq; do
  if command -v "$tool" >/dev/null 2>&1; then
    case "$tool" in
      rsvg-convert) note="(SVG → PDF/PNG for LaTeX, RTF)" ;;
      gladtex)      note="(--gladtex math rendering)" ;;
      antiword)     note="(read legacy .doc via DocBook pipe)" ;;
      epubcheck)    note="(validate EPUB output)" ;;
      dot)          note="(graphviz; Lua filter usable)" ;;
      mermaid)      note="(mermaid CLI; pairs with mermaid-filter)" ;;
      magick|convert) note="(ImageMagick; for image filters)" ;;
      iconv)        note="(non-UTF-8 → UTF-8 input)" ;;
      jq)           note="(inspect pandoc JSON AST)" ;;
      *)            note="" ;;
    esac
    printf "  %-15s found  %s\n" "$tool" "$note"
  fi
done

# ---------- Project-local pandoc files ----------
echo ""
echo "Project-local pandoc files (under $ROOT):"
HITS=0
# Defaults files
for pattern in "*.defaults.yaml" "pandoc*.yaml" "build.yaml" "build.yml" ".pandoc.yaml"; do
  for f in $(find . -maxdepth 4 -type f -name "$pattern" 2>/dev/null | head -10); do
    [ -f "$f" ] && { echo "  defaults: $f"; HITS=$((HITS + 1)); }
  done
done
# Reference docs
for ref in $(find . -maxdepth 3 -type f \( -name "reference*.docx" -o -name "reference*.odt" -o -name "reference*.pptx" -o -name "house-style.docx" -o -name "house-style.pptx" \) 2>/dev/null | head -10); do
  [ -f "$ref" ] && { echo "  ref doc:  $ref"; HITS=$((HITS + 1)); }
done
# Templates
for tpl in $(find . -maxdepth 3 -type f \( -name "*.template" -o -name "*.latex.template" -o -name "*.html.template" -o -name "default.latex" -o -name "default.html5" \) 2>/dev/null | head -10); do
  [ -f "$tpl" ] && { echo "  template: $tpl"; HITS=$((HITS + 1)); }
done
# Lua filters
for lua in $(find . -maxdepth 3 -type f -name "*.lua" -not -path "*/node_modules/*" 2>/dev/null | head -10); do
  if [ -f "$lua" ] && head -20 "$lua" 2>/dev/null | grep -qE "pandoc\.|FORMAT|PANDOC_"; then
    echo "  lua filter: $lua"
    HITS=$((HITS + 1))
  fi
done
# Bibliographies
for bib in $(find . -maxdepth 3 -type f \( -name "*.bib" -o -name "*.bibtex" -o -name "references.json" -o -name "references.yaml" \) 2>/dev/null | head -5); do
  [ -f "$bib" ] && { echo "  biblio:   $bib"; HITS=$((HITS + 1)); }
done
# CSL files
for csl in $(find . -maxdepth 3 -type f -name "*.csl" 2>/dev/null | head -5); do
  [ -f "$csl" ] && { echo "  csl:      $csl"; HITS=$((HITS + 1)); }
done
[ "$HITS" -eq 0 ] && echo "  (none found)"

# ---------- User data dir contents ----------
if [ -n "${DATADIR:-}" ] && [ -d "$DATADIR" ]; then
  echo ""
  echo "User data dir ($DATADIR):"
  for sub in templates filters defaults metadata csl custom; do
    if [ -d "$DATADIR/$sub" ]; then
      COUNT=$(find "$DATADIR/$sub" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
      [ "$COUNT" -gt 0 ] && echo "  $sub/: $COUNT file(s)"
    fi
  done
  for f in reference.docx reference.odt reference.pptx epub.css default.csl abbreviations init.lua; do
    [ -f "$DATADIR/$f" ] && echo "  $f: present"
  done
fi

# ---------- pandoc-server / mcp config hints (none expected for pandoc) ----------
# Pandoc has no MCP server; pandoc-server is HTTP-only. Skip.

echo ""
echo "done."
