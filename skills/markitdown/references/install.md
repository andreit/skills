# Installation

MarkItDown is split across two PyPI packages:

| Package | Purpose | Install |
|---|---|---|
| `markitdown` | Core library + `markitdown` CLI | `pip install 'markitdown[all]==0.1.10'` |
| `markitdown-mcp` | MCP server wrapping the core library | `pip install 'markitdown-mcp==0.0.1a9'` |

Installing `markitdown-mcp` transitively pulls `markitdown[all]`, so if you only want the MCP server, the second command is enough.

**Python 3.10 to 3.14** is required.

## Picking extras

`markitdown` keeps the core small and gates per-format dependencies behind extras. Pick a profile:

```sh
# Everything (recommended for general / agent use)
pip install 'markitdown[all]==0.1.10'

# Targeted (combine extras with commas)
pip install 'markitdown[pdf,docx,pptx]==0.1.10'
```

| Extra | Pulls in | Unlocks |
|---|---|---|
| `[all]` | All below | Everything |
| `[pdf]` | `pdfminer.six`, `pdfplumber` | PDF (text-only — see `formats.md`) |
| `[docx]` | `mammoth`, `lxml` | Microsoft Word |
| `[pptx]` | `python-pptx` | PowerPoint |
| `[xlsx]` | `pandas`, `openpyxl` | Modern Excel |
| `[xls]` | `pandas`, `xlrd` | Legacy `.xls` |
| `[outlook]` | `olefile` | Outlook `.msg` |
| `[audio-transcription]` | `pydub`, `SpeechRecognition` | `.wav` / `.mp3` / `.mp4` / `.flac` / `.aiff` transcription |
| `[youtube-transcription]` | `youtube-transcript-api` | YouTube URL → transcript |
| `[az-doc-intel]` | `azure-ai-documentintelligence`, `azure-identity` | Azure Document Intelligence (OCR, complex layouts) |
| `[az-content-understanding]` | `azure-ai-contentunderstanding`, `azure-identity` | Azure Content Understanding (docs / images / audio / **video**) |

Core deps (always installed): `beautifulsoup4`, `requests`, `markdownify`, `magika`, `charset-normalizer`, `defusedxml`, `certifi`. Magika is Google's ML file-type classifier — MarkItDown uses it to detect format from stream contents.

## External tools

- **`exiftool`** — used to extract metadata (EXIF, GPS, title, caption) from images and audio. Without it, image/audio output is essentially empty.
  - macOS: `brew install exiftool`
  - Debian/Ubuntu: `apt-get install libimage-exiftool-perl`
  - MarkItDown auto-discovers `exiftool` from `$PATH` and a few standard locations. Override with `EXIFTOOL_PATH=/path/to/exiftool` or `MarkItDown(exiftool_path=...)`.

## Editable / source install

```sh
# Start from a local checkout of microsoft/markitdown
cd /path/to/markitdown
pip install -e 'packages/markitdown[all]'
pip install -e packages/markitdown-mcp   # optional
```

## Verifying

```sh
markitdown --version
markitdown-mcp --help   # if installed

python -c "from markitdown import MarkItDown; print(MarkItDown().convert('README.md').markdown[:200])"
```

## Common install pitfalls

- **`FileConversionException` mentioning `MissingDependencyException` on first PDF.** You installed `markitdown` without `[pdf]` (or without `[all]`). Reinstall with the appropriate extra.
- **YouTube URL returns "no transcript".** Either the video has no captions or you forgot `[youtube-transcription]`. Verify with `pip show youtube-transcript-api`.
- **Audio gives `[No speech detected]`.** Either silence, or the Google Web Speech backend returned nothing. The built-in `[audio-transcription]` is intentionally lightweight — for production audio, use Whisper or Azure Content Understanding.
- **Image converts to nothing.** Either `exiftool` is not installed (no metadata) or no `llm_client` is configured (no caption). At least one of the two must be present for image output to be useful.
- **`python-pptx` errors on `.pptm` macros.** Macro-enabled Office files are not supported; convert to the non-macro variant first.
- **Encrypted PDF.** Not supported. Decrypt with `qpdf --decrypt in.pdf out.pdf` (or similar) before conversion.
