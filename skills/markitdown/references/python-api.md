# MarkItDown Python API

Use the Python API when you need features the CLI and MCP server do not expose:

- Azure Document Intelligence / Content Understanding integration
- LLM-based image captions (images + PPTX)
- Custom converters or plugin registration
- Reusing one instance across many conversions (cheap)
- Streaming binary blobs with explicit `StreamInfo` hints
- Catching specific exception types programmatically

## Imports

```python
from markitdown import (
    MarkItDown,                  # the only class you usually need
    DocumentConverter,           # base class for custom converters
    DocumentConverterResult,     # result type
    StreamInfo,                  # mime/ext/charset hint
    MarkItDownException,
    MissingDependencyException,
    FileConversionException,
    UnsupportedFormatException,
    FailedConversionAttempt,
    PRIORITY_SPECIFIC_FILE_FORMAT,   # 0.0
    PRIORITY_GENERIC_FILE_FORMAT,    # 10.0
    __version__,
)
```

## The simplest path

```python
from markitdown import MarkItDown

md = MarkItDown()                       # default: builtins enabled, plugins disabled
result = md.convert("report.pdf")
print(result.markdown)                  # preferred attribute
# result.text_content is a legacy alias for the same string
```

`DocumentConverterResult` exposes:

- `.markdown: str` — the Markdown output (preferred).
- `.text_content: str` — legacy alias.
- `.title: str | None` — title if the converter extracted one.

## Constructor options

```python
MarkItDown(
    *,
    enable_builtins=None,            # default True
    enable_plugins=None,             # default False
    requests_session=None,           # supply your own requests.Session (cookies, retries, proxies)
    llm_client=None,                 # OpenAI-compatible client for image / slide captions
    llm_model=None,                  # a vision-capable model
    llm_prompt=None,                 # override the default caption prompt
    exiftool_path=None,              # path to exiftool; auto-discovered if None
    style_map=None,                  # Mammoth style map string for DOCX
    docintel_endpoint=None,          # Azure Document Intelligence endpoint
    docintel_credential=None,        # azure-identity credential
    docintel_file_types=None,        # list of types to route to Doc Intelligence
    docintel_api_version=None,
    cu_endpoint=None,                # Azure Content Understanding endpoint
    cu_credential=None,
    cu_analyzer_id=None,
    cu_file_types=None,              # list of ContentUnderstandingFileType to route to CU
)
```

## Conversion methods

The generic `convert(source, *, stream_info=None, **kwargs)` dispatches by source type:

| Source | Dispatches to | Notes |
|---|---|---|
| `str` starting with `http:` / `https:` / `file:` / `data:` | `convert_uri()` | Fetches over the network for HTTP(S) |
| Other `str` or `pathlib.Path` | `convert_local()` | Local path |
| `requests.Response` | `convert_response()` | Use when you already did the fetch |
| Binary stream with `.read()` (not text mode) | `convert_stream()` | Pass `StreamInfo` for accurate detection |

**Always prefer the narrower variants in security-sensitive code** (see `security.md`):

```python
md.convert_local(path, *, stream_info=None, **kwargs)
md.convert_stream(stream, *, stream_info=None, **kwargs)
md.convert_uri(uri, *, stream_info=None, mock_url=None, **kwargs)   # file: / data: / http(s):
md.convert_url(url, ...)                                            # alias for convert_uri (deprecated)
md.convert_response(response, *, stream_info=None, **kwargs)
```

When MarkItDown fetches HTTP itself, it sets a Markdown-aware `Accept` header:
`text/markdown, text/html;q=0.9, text/plain;q=0.8, */*;q=0.1`. Sites that serve Markdown variants (Cloudflare, certain docs hosts) will return Markdown directly.

## `StreamInfo` hints

```python
from markitdown import StreamInfo

info = StreamInfo(
    extension=".pdf",                # include the leading dot
    mimetype="application/pdf",
    charset="utf-8",
    filename="report.pdf",
    local_path=None,
    url=None,
)
with open("blob.bin", "rb") as fh:
    md.convert_stream(fh, stream_info=info)
```

Hints are **additive** — Magika still runs on the actual stream content; MarkItDown evaluates multiple guesses in order. Pass `StreamInfo` whenever you know the format and can't put it in the filename.

## Reuse one instance

`MarkItDown()` instantiation loads Magika and (optionally) wires up an HTTP session. For batches, build once:

```python
from markitdown import MarkItDown
from pathlib import Path

md = MarkItDown()
for path in Path("inputs").glob("*.pdf"):
    out = Path("out") / f"{path.stem}.md"
    out.write_text(md.convert_local(path).markdown, encoding="utf-8")
```

## Azure Document Intelligence

```python
from markitdown import MarkItDown
md = MarkItDown(docintel_endpoint="https://<resource>.cognitiveservices.azure.com/")
print(md.convert("scanned.pdf").markdown)
```

The Doc Intelligence converter is registered at the top of the stack and intercepts supported types automatically. See `azure-backends.md`.

## Azure Content Understanding

```python
from markitdown import MarkItDown
from markitdown.converters import ContentUnderstandingFileType

md = MarkItDown(cu_endpoint="https://<endpoint>")
print(md.convert("report.pdf").markdown)    # auto-routes to prebuilt-documentSearch
print(md.convert("meeting.mp4").markdown)   # auto-routes to prebuilt-videoSearch
print(md.convert("call.wav").markdown)      # auto-routes to prebuilt-audioSearch

# Cost control: only route PDFs to CU
md = MarkItDown(
    cu_endpoint="https://<endpoint>",
    cu_file_types=[ContentUnderstandingFileType.PDF],
)
```

Custom analyzers emit **YAML front-matter** with extracted fields:

```python
md = MarkItDown(
    cu_endpoint="https://<endpoint>",
    cu_analyzer_id="my-invoice-analyzer",
)
```

## LLM image captions

```python
from openai import OpenAI
from markitdown import MarkItDown

md = MarkItDown(
    llm_client=OpenAI(),                            # any OpenAI-compatible client
    llm_model="<vision-capable model>",
    llm_prompt="Write a detailed caption for this image.",   # optional
)
print(md.convert("diagram.png").markdown)
```

Active for **images** (`.jpg`, `.jpeg`, `.png`) and **PowerPoint** (slide-embedded images). Other formats ignore `llm_client`. The converter base64-encodes the image, sends a vision request, and appends a `# Description:` block after the EXIF/metadata section.

For images inside PDFs / DOCX / XLSX, install the [`markitdown-ocr` plugin](https://github.com/microsoft/markitdown/tree/main/packages/markitdown-ocr): `pip install 'markitdown-ocr==0.1.3'` and pass `enable_plugins=True` to `MarkItDown(...)`.

## Custom converters

```python
from markitdown import MarkItDown, DocumentConverter, DocumentConverterResult, StreamInfo

class MyConverter(DocumentConverter):
    def accepts(self, file_stream, stream_info: StreamInfo, **kwargs) -> bool:
        return stream_info.extension == ".myext"

    def convert(self, file_stream, stream_info: StreamInfo, **kwargs) -> DocumentConverterResult:
        text = file_stream.read().decode("utf-8")
        return DocumentConverterResult(markdown=f"# Custom\n\n{text}")

md = MarkItDown()
md.register_converter(MyConverter(), priority=0.0)   # lower = higher priority
```

Plugin packages export a `markitdown.plugin` entry point and are loaded when `enable_plugins=True` (Python), `--use-plugins` (CLI), or `MARKITDOWN_ENABLE_PLUGINS=true` (MCP).

## Exceptions

| Exception | Meaning |
|---|---|
| `UnsupportedFormatException` | No converter accepted the stream |
| `FileConversionException` | At least one converter accepted but all failed; inspect `.attempts` for per-converter tracebacks |
| `MissingDependencyException` | The extra a converter needs is not installed (e.g. PDF without `[pdf]`). `convert*()` reports it inside `FileConversionException.attempts`; `MarkItDown(docintel_endpoint=...)` and `MarkItDown(cu_endpoint=...)` raise it directly. Missing audio and YouTube extras raise nothing and leave out the transcript |
| `MarkItDownException` | Base class for all of the above |
| `FailedConversionAttempt` | One entry inside `FileConversionException.attempts` |

```python
from markitdown import (
    FileConversionException,
    MarkItDown,
    MissingDependencyException,
    UnsupportedFormatException,
)

md = MarkItDown()
try:
    result = md.convert("scan.pdf")
except FileConversionException as e:
    if any(issubclass(a.exc_info[0], MissingDependencyException) for a in e.attempts or []):
        print("install with: pip install 'markitdown[pdf]==0.1.10'")
    else:
        raise
except UnsupportedFormatException:
    print("unsupported file type")
```
