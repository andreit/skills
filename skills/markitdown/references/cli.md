# MarkItDown CLI

The `markitdown` command-line tool is installed alongside the `markitdown` Python package. It is the right choice for one-shot conversions, shell scripts, and CI pipelines. For agent invocations from an MCP-capable harness, prefer `markitdown-mcp` (see `mcp-server.md`).

## Synopsis

```
markitdown [OPTIONS] [FILENAME]
```

If `FILENAME` is omitted, MarkItDown reads from **stdin** and writes Markdown to **stdout**.

## Flags

| Short | Long | Purpose |
|---|---|---|
| | `[FILENAME]` | Positional; if absent, read from stdin |
| `-v` | `--version` | Print version |
| `-o FILE` | `--output FILE` | Write Markdown to `FILE` (default: stdout) |
| `-x EXT` | `--extension EXT` | Hint about extension (e.g. `pdf`, `docx`). Useful when reading from stdin or when the filename lies |
| `-m MIME` | `--mime-type MIME` | Hint about MIME type (e.g. `application/pdf`) |
| `-c CHARSET` | `--charset CHARSET` | Hint about charset (e.g. `UTF-8`) |
| `-d` | `--use-docintel` | Use Azure Document Intelligence (requires `-e`) |
| `-e URL` | `--endpoint URL` | Document Intelligence endpoint URL |
| | `--use-cu` / `--use-content-understanding` | Use Azure Content Understanding (requires `--cu-endpoint`) |
| | `--cu-endpoint URL` | Content Understanding endpoint URL |
| | `--cu-analyzer ID` | Specific Content Understanding analyzer (default: auto-route by file type) |
| | `--cu-file-types LIST` | Comma-separated file types (e.g. `pdf,jpeg,mp4`) restricted to CU |
| `-p` | `--use-plugins` | Enable third-party plugins (discovered via the `markitdown.plugin` entry-point group) |
| | `--list-plugins` | List installed plugins and exit |
| | `--keep-data-uris` | Preserve base64 `data:` URIs in output (default: truncated for token economy) |

`-d` and `--use-cu` are **mutually exclusive**.

## Common invocations

```sh
# File → stdout
markitdown document.pdf

# File → file
markitdown document.pdf -o document.md
markitdown document.pdf > document.md      # equivalent for stdout sinks

# stdin → stdout
cat document.pdf | markitdown
markitdown < document.pdf

# stdin with format hint (preferred when piping opaque blobs)
cat blob.bin | markitdown -x pdf
curl -s https://example.com/file.pdf | markitdown -m application/pdf -c utf-8

# Azure Document Intelligence (OCR / complex layouts)
markitdown scan.pdf -d -e "https://<resource>.cognitiveservices.azure.com/" -o out.md

# Azure Content Understanding (incl. video)
markitdown meeting.mp4 --use-cu --cu-endpoint "https://<endpoint>"
markitdown invoice.pdf --use-cu --cu-endpoint "..." --cu-analyzer my-invoice-analyzer

# Restrict CU to specific file types for cost control
markitdown bundle/ --use-cu --cu-endpoint "..." --cu-file-types pdf,jpeg

# Plugins
markitdown --list-plugins
markitdown -p scan.pdf            # uses markitdown-ocr if installed

# Keep base64 image data in HTML conversions
markitdown page.html --keep-data-uris -o page.md
```

## Batching

There is **no built-in batch flag.** Wrap with the shell or use the bundled `scripts/batch-convert.sh`.

```sh
# Naive shell loop
for f in *.pdf; do markitdown "$f" -o "${f%.pdf}.md"; done

# find + xargs (parallel-safe with -P)
find . -type f -name '*.pdf' -print0 \
  | xargs -0 -P 4 -I{} sh -c 'markitdown "$1" -o "${1%.pdf}.md"' _ {}

# Mixed extensions
for f in inputs/*; do
  base="${f##*/}"
  markitdown "$f" -o "out/${base%.*}.md"
done
```

For batches in the hundreds-of-thousands, use the Python API and reuse one `MarkItDown` instance — see `python-api.md`.

## Format detection

MarkItDown combines three signals:

1. **Filename extension** (if a path was passed).
2. **Hints** from `-x`, `-m`, `-c`.
3. **Magika** — Google's ML classifier — run on the actual stream content.

When reading from stdin **without** a hint, only Magika is consulted. Magika is excellent but not infallible; for trimmed or non-standard binaries, pass `-x` to short-circuit.

## URI support via the CLI

Pass an `http:`, `https:`, `file:`, or `data:` URI in place of the filename: `markitdown https://example.com/page -o page.md`. There is no `--url` flag.

## Exit codes

- `0` — success.
- Non-zero with a Python traceback printed to stderr — `UnsupportedFormatException`, `FileConversionException`, or `MissingDependencyException`. The message names a missing extra: a file format's extra appears inside `FileConversionException`, an Azure one as a bare `MissingDependencyException`.
- `0` even when the audio or YouTube extra is missing: the output just has no transcript.

## Tips for agents

- **Always pass `-o` when writing files** rather than redirecting; the CLI can then write the file directly without buffering full output through the shell.
- **Hint stdin formats.** Especially for content fetched live (curl, S3), the absence of a filename means Magika is the only signal — and binary truncation can defeat it.
- **Quote filenames with spaces.** `markitdown "My File.pdf" -o "My File.md"`.
- **Don't ship `--keep-data-uris` blindly.** A page full of inlined base64 images becomes a multi-megabyte Markdown file, which defeats the point of using MarkItDown for token economy.
