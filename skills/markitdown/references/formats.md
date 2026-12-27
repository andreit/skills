# Supported formats — what to expect

MarkItDown handles a wide format surface but the output quality varies. This page is the per-format ground truth: which extra unlocks it, what works well, what doesn't, and the recommended escalation path.

## Quality summary

| Tier | Formats | Quality notes |
|---|---|---|
| Excellent | DOCX, HTML, plain text, JSON, CSV, IPYNB | Structure preserved cleanly |
| Good | PPTX, XLSX, EPUB, RSS, Wikipedia, YouTube transcripts | Some loss on complex layouts |
| Fair | PDF (text-only), images (with `exiftool` + `llm_client`), Outlook `.msg` | PDF tables sometimes misclassified |
| Needs Azure / plugin | Scanned PDFs, complex multi-column PDFs, **video**, multi-speaker audio | Built-ins insufficient |

## PDF

- **Extra:** `[pdf]` (`pdfminer.six`, `pdfplumber`)
- **What works:** Modern PDFs with embedded text. Headings and reading-order are usually correct. Tables that use clean rulings work well; borderless tables are often detected too.
- **What doesn't:**
  - **Scanned PDFs** — built-in extracts **nothing**. Use Azure Document Intelligence (`--use-docintel -e <endpoint>`), Azure Content Understanding (`--use-cu`), or the `markitdown-ocr` plugin.
  - **Encrypted PDFs** — not supported. Decrypt first (`qpdf --decrypt in.pdf out.pdf`).
  - **Complex multi-column scientific PDFs** — reading order may be wrong.
  - **Tables-as-images** — same as scanned.
- **Memory:** pages are closed eagerly, so memory stays bounded. PDFs over 128 MiB or 2 million characters raise `ResourceLimitExceeded`; `MarkItDown(pdf_limits=...)` changes the limits.

## DOCX (Microsoft Word)

- **Extra:** `[docx]` (`mammoth`, `lxml`)
- **What works:** Headings, lists, tables, links, images (as references), tracked changes (accepted), footnotes.
- **What doesn't:** `.doc` (legacy binary) and `.docm` (macro-enabled) — convert to `.docx` first.
- **Tip:** Pass `style_map=` to `MarkItDown(...)` to customize how Word styles map to Markdown (e.g. promoting a "Caption" style to a blockquote).

## XLSX / XLS (Excel)

- **Extras:** `[xlsx]` for modern, `[xls]` for legacy.
- **What works:** Each sheet emits a separate Markdown table preceded by a heading. Formulas show their cached value as of last save.
- **What doesn't:** Sheets that were never recalculated may show stale values. Encrypted workbooks not supported.
- **Big sheets:** Wide / tall sheets become large Markdown tables; consider trimming to relevant ranges before conversion.

## PPTX (PowerPoint)

- **Extra:** `[pptx]` (`python-pptx`)
- **What works:** Slide text, tables, speaker notes, and image placeholders. With `llm_client=` set, each slide's images are captioned via vision LLM.
- **What doesn't:** Animations, transitions, embedded objects. Macro-enabled `.pptm` not supported.

## HTML / RSS / Wikipedia / Bing SERPs

- **Always available** (core dep on `markdownify` and `beautifulsoup4`).
- Dedicated converters route Wikipedia and RSS through structure-aware paths; arbitrary HTML falls back to `markdownify`.
- `data:` URIs in `<img>` are **truncated** by default. Pass `--keep-data-uris` (CLI) or set the appropriate option in Python to preserve them.

## CSV / JSON / XML / plain text

- Always available. CSV becomes a Markdown table; large CSVs become large tables (consider chunking). JSON / XML / plain text pass through as fenced code blocks with light cleanup.

## EPUB

- Always available. Chapters become headings; the table of contents is preserved.

## Jupyter notebooks (`.ipynb`)

- Always available. Cells are emitted in order; code cells become fenced code blocks; Markdown cells pass through; outputs (text, images, tables) are included.

## Outlook `.msg`

- **Extra:** `[outlook]` (`olefile`)
- From, To, and Subject become bold labels, followed by the body text under `## Content`. CC, date, and attachments are dropped.

## ZIP archives

- Always available. MarkItDown recurses into the archive and emits Markdown sections per file, each preceded by a heading naming the entry path.
- **Security:** Guard against zip bombs in untrusted input.

## Images (`.jpg`, `.jpeg`, `.png`)

- Always available, but **output is empty without one of two integrations:**
  1. `exiftool` on the system — extracts EXIF, GPS, title, caption.
  2. `llm_client=` in Python — appends an LLM-generated caption.
- For images embedded in PDFs / DOCX / XLSX, see the `markitdown-ocr` plugin (`pip install 'markitdown-ocr==0.1.3'`) — it adds vision-OCR over those embedded images when `enable_plugins=True`.

## Audio (`.wav`, `.mp3`, `.mp4`, `.flac`, `.aiff`)

- **Extra:** `[audio-transcription]` (`pydub`, `SpeechRecognition`)
- Uses `speech_recognition.recognize_google()` — the free Google Web Speech API:
  - Network call (no offline support).
  - Defaults to English; undocumented rate limit and quota.
  - No diarization (no speaker labels).
  - Returns `[No speech detected]` on silence / failure.
- For production audio (long-form, multi-speaker, non-English), use Azure Content Understanding (`--use-cu`) or implement a custom converter wrapping Whisper / Deepgram / Azure Speech.

## YouTube URLs

- **Extra:** `[youtube-transcription]` (`youtube-transcript-api`)
- Fetches video metadata + the auto-generated or manual transcript. Output includes title, channel, description, then the transcript.
- Fails if the video has no transcript (live streams without captions, age-restricted, region-blocked).

## Video

- **Built-in: not supported.**
- Use Azure Content Understanding (`--use-cu --cu-endpoint`) — auto-routes to `prebuilt-videoSearch`. Returns Markdown summarizing video content with timestamped sections.

## `data:` and `file:` URIs

- Accepted by the CLI, `convert()`, `convert_uri()`, and the MCP server.
- `data:` URIs are decoded according to their MIME type and routed through the normal detection pipeline.
- `file://` URIs read from local disk; behave the same as a path.

## HTTP / HTTPS URLs

- Accepted by the CLI, `convert()`, `convert_uri()`, and the MCP server.
- MarkItDown sets `Accept: text/markdown, text/html;q=0.9, ...` so servers that support content negotiation (Cloudflare, some docs hosts) can return Markdown directly.
- No auth, no JavaScript rendering. For SPA pages or paywalled content, prefer a real browser fetcher and pass the response via `convert_response(...)` in Python.

## Common escalation matrix

| Symptom | Cause | Fix |
|---|---|---|
| PDF converts to empty / whitespace | Scanned (image-only) PDF | Azure DI / Azure CU / `markitdown-ocr` plugin |
| `FileConversionException` mentioning `MissingDependencyException` | Required extra not installed | `pip install 'markitdown[<extra>]==0.1.10'` |
| `[No speech detected]` from audio | Silence / Google API failure | Switch to Azure CU or Whisper |
| Image converts to almost nothing | No `exiftool` and no `llm_client` | Install `exiftool` and/or pass `llm_client=` |
| HTML output is multi-MB | `data:` URIs preserved | Don't pass `--keep-data-uris` unless intentional |
| YouTube returns transcript-not-found | Video has no captions | Use a dedicated ASR over the audio |
| PPTX slides show no image content | No `llm_client=` | Pass an OpenAI-compatible client to `MarkItDown(llm_client=..., llm_model="<vision-capable model>")` |
| Excel cells show stale values | Workbook saved without recalc | Reopen in Excel + save, or write a converter that uses formula values |
