---
name: markitdown
description: Use when converting proprietary document formats or web resources into Markdown for LLM ingestion, RAG indexing, or token-efficient context — tasks like "convert this PDF to markdown", "extract text from a DOCX/PPTX/XLSX", "ingest a YouTube transcript", "scrape this Wikipedia page", "OCR a scanned PDF with Azure Document Intelligence", "caption images with an LLM", "process an EPUB / Outlook .msg / Jupyter notebook / ZIP archive", "install the markitdown CLI", "wire up the markitdown-mcp server", or "build a batch ingestion pipeline". Covers Microsoft's MarkItDown utility, its CLI, the `markitdown-mcp` MCP server, the Python API, optional extras (PDF, DOCX, PPTX, XLSX, audio, YouTube, Azure Document Intelligence, Azure Content Understanding), and plugins. Do not use for non-MarkItDown converters (Pandoc, Marker, Docling, Unstructured, LlamaParse), high-fidelity PDF rendering, or generic Markdown authoring/linting.
license: MIT
metadata:
  category: documents
  version: 1.0.0
---

# MarkItDown

You convert proprietary document formats and web resources into Markdown using Microsoft's [MarkItDown](https://github.com/microsoft/markitdown) — a lightweight Python tool whose only job is producing **LLM-friendly Markdown** (structure preserved, not pixel-perfect). Always prefer the **MCP server** when one is registered with the agent harness; fall back to the **CLI**; reach for the **Python API** only when you need features the CLI/MCP do not expose (Azure backends, LLM image captions, custom converters, streaming pipelines).

## When to use

- Concrete triggers:
  - User mentions MarkItDown, `markitdown`, `markitdown-mcp`, installing the MarkItDown package, `microsoft/markitdown`, `MarkItDown()`, `convert_to_markdown`.
  - User wants to convert: **PDF**, **DOCX / DOC**, **XLSX / XLS**, **PPTX**, **HTML**, **CSV**, **JSON / XML**, **EPUB**, **Outlook `.msg`**, **Jupyter `.ipynb`**, **`.zip`**, **images** (`.jpg`, `.jpeg`, `.png`), **audio** (`.wav`, `.mp3`, `.mp4`, `.flac`, `.aiff`), **YouTube URLs**, **Wikipedia pages**, **RSS / Atom feeds**, **Bing SERPs**, **`data:` URIs**, **`file:` URIs**, or any HTTP(S) page to Markdown for LLM consumption / RAG / context-window economy.
  - User asks to build an ingestion pipeline that normalizes mixed sources into a single Markdown stream.
  - User wants OCR for scanned PDFs via **Azure Document Intelligence** or multimodal extraction (incl. video) via **Azure Content Understanding**.
  - User asks to install, register, or debug `markitdown-mcp` in OpenCode / Claude Desktop / another MCP-capable harness.
- Anti-triggers (do **not** use):
  - High-fidelity, human-readable PDF → Markdown / HTML rendering (prefer Pandoc, Marker, Docling, MinerU).
  - Other ingestion tools the user explicitly names: Unstructured, LlamaParse, Docling, Tika, textract (the OS one), pdfplumber-by-hand, Mathpix.
  - Generic Markdown authoring, linting, or rendering (Prettier, markdownlint, remark, MDX).
  - Web scraping requiring full-browser rendering or auth flows (use Playwright, Firecrawl, Jina Reader, or a fetcher of the user's choice; MarkItDown does plain HTTP only).
  - Production-grade audio transcription, speaker diarization, or non-English ASR (use Whisper / Deepgram / Azure Speech; MarkItDown's built-in audio uses Google's free Web Speech API).
  - Video → text without Azure Content Understanding (MarkItDown has no native video support).

## Operating principles

1. **MCP > CLI > Python API.** Reach for the surface in this order: (a) if a `markitdown` MCP server is registered with the harness, call its `convert_to_markdown(uri)` tool; (b) otherwise shell out to the `markitdown` CLI; (c) drop to Python only when you need Azure backends, LLM image captions, custom converters, or fine-grained streaming. See `references/mcp-server.md`, `references/cli.md`, `references/python-api.md`.
2. **Install only the extras you need.** Default to `pip install 'markitdown[all]==0.1.6'` for general use, but if the user has a tight dependency budget, pick targeted extras (`[pdf]`, `[docx]`, `[pptx]`, `[xlsx]`, `[xls]`, `[outlook]`, `[audio-transcription]`, `[youtube-transcription]`, `[az-doc-intel]`, `[az-content-understanding]`). See `references/install.md`.
3. **Markdown is for machines, not humans.** MarkItDown preserves headings, lists, tables, and links — not exact visual layout, fonts, or page breaks. If the user wants a publication-quality conversion, route them to a different tool and say so.
4. **Scanned PDFs need OCR; built-in PDF does not.** The default PDF converter (pdfplumber + pdfminer.six) extracts only **embedded text**. For scans/images-only PDFs, recommend Azure Document Intelligence (`--use-docintel`/`-d -e <endpoint>`), Azure Content Understanding (`--use-cu`), or the [`markitdown-ocr`](https://github.com/microsoft/markitdown/tree/main/packages/markitdown-ocr) plugin (which uses an LLM vision model on embedded images). See `references/formats.md` and `references/azure-backends.md`.
5. **Treat `convert()` as permissive — never feed it untrusted input.** The generic `convert()` will silently fetch HTTP URLs, read `file:` URIs, and decode `data:` URIs. In security-sensitive code, use the narrower `convert_local()`, `convert_stream()`, or `convert_response()`. See `references/python-api.md` and `references/security.md`.
6. **The MCP server is a thin wrapper.** It exposes exactly **one** tool — `convert_to_markdown(uri: str) -> str` — and accepts only `http:`, `https:`, `file:`, `data:` URIs. It does **not** expose Azure backends, LLM captions, or hints. For anything beyond URI→Markdown, fall back to CLI or Python.
7. **Hint when piping.** `markitdown` reads from stdin when no filename is passed, but format detection then depends on the Magika ML classifier. If you know the format, pass `-x <ext>` and/or `-m <mime>` to short-circuit guesswork (e.g. `cat blob | markitdown -x pdf`).
8. **Reuse one `MarkItDown` instance across many conversions.** Instantiation costs include loading Magika and (optionally) wiring up an HTTP session. For batch jobs, build it once and call `convert()` many times.
9. **MCP bind only to localhost.** `markitdown-mcp` has **no authentication**. If running `--http`, leave `--host 127.0.0.1` and sandbox with Docker if you must expose it. Plugins are gated by `MARKITDOWN_ENABLE_PLUGINS=true`. See `references/mcp-server.md`.

## Workflow

1. **Detect the environment.** Run `scripts/detect.sh` to summarize: `markitdown` CLI presence and version, `markitdown-mcp` presence, installed extras (PDF / DOCX / PPTX / XLSX / audio / YouTube / Azure backends), `exiftool` availability (improves image/audio metadata), and any MCP config file mentioning a `markitdown` server.
2. **Pick the surface.** Decide MCP vs CLI vs Python using the operating principles above. If the user wants to *trigger* a conversion right now from an agent, prefer MCP. If they're writing a script, prefer CLI. If they need Azure / LLM captions / plugins, use Python.
3. **Pick the install profile.** Map the user's source formats to extras using `references/formats.md`. Reach for `[all]` unless the user has a reason not to (e.g. minimal container, license-sensitive deps).
4. **Convert.** Use patterns from:
   - `references/cli.md` — flags, stdin/stdout, batching with shell loops, hints (`-x` / `-m` / `-c`), Azure flags, `--keep-data-uris`, plugin enablement.
   - `references/python-api.md` — `MarkItDown(...)` constructor options, `convert` vs `convert_local` / `convert_stream` / `convert_uri` / `convert_response`, `StreamInfo` hints, `DocumentConverterResult` (`.markdown` / `.text_content`), exceptions.
   - `references/mcp-server.md` — install, STDIO vs `--http` transports, OpenCode / Claude Desktop config snippets, Docker, plugin gating, debugging with the MCP Inspector.
5. **For scanned PDFs, complex layouts, audio, or video — escalate to Azure.** See `references/azure-backends.md` for endpoint setup, the `-d`/`--use-cu` flag wiring, and the `cu_file_types` cost-control knob.
6. **For richer image / slide extraction — pass an LLM.** Construct `MarkItDown(llm_client=<openai-compatible>, llm_model="gpt-4o")`. Active for **images** and **PPTX**. See `references/python-api.md`.
7. **Verify the output.** Open the produced Markdown and check: headings preserved, tables intact (especially XLSX/CSV), no `data:` URI explosion in HTML output (or `--keep-data-uris` if intentional), no `[No speech detected]` placeholder on audio (means transcription failed), no empty file (PDF often means scanned — escalate to OCR).
8. **For batch jobs, wrap with a shell loop or a one-instance Python script.** MarkItDown has no built-in `--batch` flag. Use `scripts/batch-convert.sh` for a glob → directory loop, or `references/python-api.md` for a reusable-instance pattern.

## Common task playbooks

- **"Convert this PDF to markdown."** → `markitdown report.pdf -o report.md`. If the result is empty or whitespace-only, the PDF is scanned; rerun with `markitdown report.pdf -d -e "<docintel-endpoint>"` or hand it to the `markitdown-ocr` plugin.
- **"Ingest a YouTube transcript."** → Ensure `pip install 'markitdown[youtube-transcription]==0.1.6'`, then `markitdown 'https://www.youtube.com/watch?v=…' -o talk.md`. The MCP server's `convert_to_markdown` tool also handles YouTube URLs directly.
- **"Scrape this Wikipedia / news page."** → Pass the URL to the CLI (`markitdown https://en.wikipedia.org/wiki/...`) or MCP. MarkItDown has dedicated `WikipediaConverter` and `RssConverter` paths; for arbitrary pages it falls back to HTML → Markdown via `markdownify`.
- **"Convert a folder of PDFs to .md files."** → `scripts/batch-convert.sh ./pdfs ./out '*.pdf'`. Or POSIX loop: `for f in *.pdf; do markitdown "$f" -o "${f%.pdf}.md"; done`.
- **"Pipe stdin into markitdown."** → `curl https://example.com/file.pdf | markitdown -x pdf > out.md`. Always pass `-x` (and/or `-m`) when the source has no filename hint — Magika can guess wrong on heavily-stripped binaries.
- **"Wire up `markitdown-mcp` to OpenCode."** → `pip install 'markitdown-mcp==0.0.1a4'`, then add an entry to `opencode.json` / `~/.config/opencode/opencode.json` (snippet in `references/mcp-server.md`). Restart the harness. Verify in OpenCode by inspecting the `mcp` tool list for `convert_to_markdown`.
- **"OCR a scanned PDF."** → Set up Azure Document Intelligence (`pip install 'markitdown[az-doc-intel]==0.1.6'`, provision an Azure resource), then `markitdown scan.pdf -d -e "https://<resource>.cognitiveservices.azure.com/"`. See `references/azure-backends.md`.
- **"Caption all images in a slide deck."** → Python only: `MarkItDown(llm_client=OpenAI(), llm_model="gpt-4o").convert("deck.pptx")`. Without `llm_client`, PPTX text is extracted but slide images are not captioned.
- **"Process an Outlook `.msg` export."** → `pip install 'markitdown[outlook]==0.1.6'`, then `markitdown email.msg`. Headers, body, and attachment names are preserved.
- **"Process a `.zip` of mixed assets."** → MarkItDown recurses into the archive and concatenates per-file Markdown sections. Guard against zip bombs in untrusted input. See `references/formats.md`.

## Resources

- `scripts/detect.sh` — print MarkItDown CLI / MCP presence, installed extras, `exiftool` discovery, and MCP config hints in common locations. Never prints secrets.
- `scripts/batch-convert.sh` — glob-to-directory batch converter using one persistent CLI invocation per file.
- `references/install.md` — `pip install 'markitdown[all]==0.1.6'` and per-extra breakdown; external tools (`exiftool`); source/dev install; Python version requirements.
- `references/cli.md` — every CLI flag with examples, stdin/stdout, hints, Azure flags, `--keep-data-uris`, plugin gating, shell-loop batching, common pitfalls.
- `references/python-api.md` — `MarkItDown(...)` constructor options, `convert*` method variants, `StreamInfo` hints, custom converters / plugins, exceptions, instance reuse.
- `references/mcp-server.md` — `markitdown-mcp` install, STDIO vs HTTP/SSE, OpenCode / Claude Desktop config, Docker, plugin gating with `MARKITDOWN_ENABLE_PLUGINS`, MCP Inspector debugging, CLI ↔ MCP feature gap.
- `references/formats.md` — exhaustive per-format guide: which extra unlocks it, expected quality, gotchas, recommended escalation path (e.g. scanned PDF → Azure DI).
- `references/azure-backends.md` — Azure Document Intelligence vs Content Understanding setup, custom analyzers, YAML front-matter output, `cu_file_types` cost control, when each is the right call.
- `references/security.md` — `convert()` is permissive; pick the narrower variant for untrusted input; MCP has no auth (bind localhost only); `data:` URI handling; zip-bomb caveats; Azure credential handling.
