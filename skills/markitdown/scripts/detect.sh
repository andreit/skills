#!/usr/bin/env sh
# detect.sh — summarize the local MarkItDown setup for an agent.
# Prints: markitdown CLI presence + version, markitdown-mcp presence,
# Python version, installed extras (which optional deps are importable),
# exiftool availability, MCP config files mentioning a markitdown server,
# and Azure env-var NAMES (never values).
#
# Exits 0 even if no MarkItDown is detected.

set -eu

ROOT="${1:-$PWD}"
cd "$ROOT"

# CLI presence
if command -v markitdown >/dev/null 2>&1; then
  VER=$(markitdown --version 2>/dev/null | head -n1 || echo "unknown")
  echo "markitdown cli: $VER"
else
  echo "markitdown cli: not installed (install: pip install 'markitdown[all]==0.1.10')"
fi

# MCP server presence
if command -v markitdown-mcp >/dev/null 2>&1; then
  echo "markitdown-mcp: present"
else
  echo "markitdown-mcp: not installed (install: pip install 'markitdown-mcp==0.0.1a9')"
fi

# Python version
if command -v python3 >/dev/null 2>&1; then
  PYV=$(python3 -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])' 2>/dev/null)
  echo "python: $PYV"
else
  echo "python: python3 not on PATH"
fi

# Which optional MarkItDown extras are usable?
# We probe by importing the underlying library that each extra brings in.
if command -v python3 >/dev/null 2>&1; then
  python3 - <<'PY' 2>/dev/null || true
import importlib
EXTRAS = {
    "pdf":                  ["pdfminer.high_level", "pdfplumber"],
    "docx":                 ["mammoth"],
    "pptx":                 ["pptx"],
    "xlsx":                 ["openpyxl", "pandas"],
    "xls":                  ["xlrd"],
    "outlook":              ["olefile"],
    "audio-transcription":  ["pydub", "speech_recognition"],
    "youtube-transcription":["youtube_transcript_api"],
    "az-doc-intel":         ["azure.ai.documentintelligence"],
    "az-content-understanding": ["azure.ai.contentunderstanding"],
}
ok = []
miss = []
for extra, mods in EXTRAS.items():
    have = True
    for m in mods:
        try:
            importlib.import_module(m)
        except Exception:
            have = False
            break
    (ok if have else miss).append(extra)
print("extras installed: " + (", ".join(ok) if ok else "none"))
print("extras missing:   " + (", ".join(miss) if miss else "none"))
PY
fi

# exiftool — improves image / audio metadata
if command -v exiftool >/dev/null 2>&1; then
  EXVER=$(exiftool -ver 2>/dev/null | head -n1 || echo "unknown")
  echo "exiftool: $EXVER"
else
  echo "exiftool: not installed (improves image/audio metadata extraction)"
fi

# Azure env var NAMES (never values)
# awk's ENVIRON yields names only; `env` output would split multi-line values.
AZ_ENV=$(awk 'BEGIN { for (k in ENVIRON) print k }' | grep -E '^(AZURE_|DOCINTEL_|CU_|MARKITDOWN_)' | sort -u | tr '\n' ' ' || true)
[ -n "$AZ_ENV" ] && echo "azure / markitdown env vars (names only): $AZ_ENV"

# MCP config — check common locations for a markitdown server entry
MCP_FOUND=""
for f in .mcp.json .cursor/mcp.json .claude/mcp.json .vscode/mcp.json .opencode/mcp.json \
         opencode.json opencode.jsonc \
         "$HOME/.config/opencode/opencode.json" \
         "$HOME/.config/opencode/opencode.jsonc" \
         "$HOME/Library/Application Support/Claude/claude_desktop_config.json" \
         "$HOME/.config/claude-desktop/claude_desktop_config.json"; do
  if [ -f "$f" ] && grep -q "markitdown" "$f" 2>/dev/null; then
    echo "mcp: markitdown server referenced in $f"
    MCP_FOUND=1
  fi
done
[ -z "$MCP_FOUND" ] && echo "mcp: no markitdown server found in common MCP config locations"

# Ingestion-pipeline hints — files in the cwd that suggest a batch job
PIPELINE_HITS=$(grep -rlE "from markitdown|import markitdown|markitdown-mcp|MarkItDown\(" \
  --include='*.py' --include='*.sh' --include='*.json' --include='*.toml' \
  . 2>/dev/null | head -10 || true)
if [ -n "$PIPELINE_HITS" ]; then
  echo "project references markitdown:"
  echo "$PIPELINE_HITS" | sed 's/^/  - /'
fi
