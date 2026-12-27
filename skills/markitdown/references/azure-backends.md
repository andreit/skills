# Azure backends — Document Intelligence & Content Understanding

MarkItDown ships two opt-in Azure integrations. Both are cost-bearing cloud calls; route only what needs them and budget accordingly.

| Backend | What it is | When to use |
|---|---|---|
| **Document Intelligence** (`[az-doc-intel]`) | Azure's layout & OCR service. Reads scans, complex layouts, multi-page PDFs, structured fields. | Scanned PDFs, complex tables, multi-column scientific PDFs, forms |
| **Content Understanding** (`[az-content-understanding]`) | Multimodal — documents, images, **audio**, **video**. Auto-routes per file type. Supports custom field-extraction analyzers. | Video, multi-speaker audio, structured field extraction (invoices, receipts), anything multimedia |

You can register both on the same `MarkItDown` instance, but use `cu_file_types=` to keep them from competing.

## Document Intelligence

### Install

```sh
pip install 'markitdown[az-doc-intel]==0.1.10'
```

### Provision (one-time)

1. In the Azure portal, create a **Document Intelligence** (formerly Form Recognizer) resource.
2. Note the **endpoint** (`https://<resource>.cognitiveservices.azure.com/`).
3. Authentication: either Entra ID (recommended) via `azure-identity`, or API key via environment variable / `AzureKeyCredential`.

### CLI

```sh
markitdown scan.pdf -d -e "https://<resource>.cognitiveservices.azure.com/" -o out.md
```

The `-d` / `--use-docintel` flag registers the `DocumentIntelligenceConverter` at the top of the converter stack, so it intercepts every supported file type for that invocation.

### Python

```python
from azure.identity import DefaultAzureCredential
from markitdown import MarkItDown

md = MarkItDown(
    docintel_endpoint="https://<resource>.cognitiveservices.azure.com/",
    docintel_credential=DefaultAzureCredential(),
    docintel_file_types=["pdf"],         # optional — limit which types route here
    docintel_api_version="2024-11-30",   # optional — pin the API version
)
print(md.convert("scan.pdf").markdown)
```

If `docintel_credential` is omitted, MarkItDown falls back to `DefaultAzureCredential()` (Entra ID via env / managed identity / Azure CLI).

### Cost control

Doc Intelligence is billed per page. To avoid paying for every conversion in a mixed pipeline:

- In Python, pass `docintel_file_types=["pdf"]` (or any subset) so only those formats hit the cloud.
- In the CLI, run the Azure-backed conversion only for the subset of files that need it (a `find ... | xargs` pipeline targeting `*.pdf`).
- For a mixed batch, instantiate two `MarkItDown` objects: one with Doc Intelligence wired up (for scans), one without (for everything else).

## Content Understanding

### Install

```sh
pip install 'markitdown[az-content-understanding]==0.1.10'
```

### Provision (one-time)

1. In the Azure portal, create a **Content Understanding** resource.
2. Note the **endpoint**.
3. (Optional) Build a custom analyzer in the Content Understanding studio for structured field extraction (invoices, receipts, contracts).

### CLI

```sh
# Default: auto-routes by file type
markitdown report.pdf    --use-cu --cu-endpoint "https://<endpoint>"
markitdown meeting.mp4   --use-cu --cu-endpoint "https://<endpoint>"
markitdown call.wav      --use-cu --cu-endpoint "https://<endpoint>"

# Specific analyzer
markitdown invoice.pdf   --use-cu --cu-endpoint "..." --cu-analyzer my-invoice-analyzer

# Restrict to specific types (others go through built-ins)
markitdown bundle/       --use-cu --cu-endpoint "..." --cu-file-types pdf,jpeg,mp4
```

`-d` and `--use-cu` are mutually exclusive on a single invocation.

### Python

```python
from azure.identity import DefaultAzureCredential
from markitdown import MarkItDown
from markitdown.converters import ContentUnderstandingFileType

md = MarkItDown(
    cu_endpoint="https://<endpoint>",
    cu_credential=DefaultAzureCredential(),
    cu_analyzer_id=None,                 # None = auto-route
    cu_file_types=[                      # restrict to these types only
        ContentUnderstandingFileType.PDF,
        ContentUnderstandingFileType.MP4,
    ],
)
print(md.convert("report.pdf").markdown)
print(md.convert("meeting.mp4").markdown)
```

### Auto-routing

When `cu_analyzer_id` is `None`, Content Understanding picks a prebuilt analyzer based on the file type:

| File type | Prebuilt analyzer |
|---|---|
| Documents (PDF, DOCX, etc.) | `prebuilt-documentSearch` |
| Images | `prebuilt-documentSearch` |
| Audio | `prebuilt-audioSearch` |
| Video | `prebuilt-videoSearch` |

### Custom analyzers and YAML front-matter

A custom analyzer extracts specific fields you define (line items on an invoice, names on a contract, etc.). MarkItDown emits the extracted fields as **YAML front-matter** at the top of the resulting Markdown:

```markdown
---
invoice_number: INV-2026-001
total: 1234.56
vendor: Acme Inc
---

# Invoice content as Markdown...
```

Downstream RAG / agent code can parse the front-matter without re-running an extraction model.

## Picking between the two

| Need | Recommendation |
|---|---|
| Scanned PDFs | Document Intelligence (cheaper per page, faster) |
| Complex tables / layout | Either; DI is the established choice |
| Video | Content Understanding (only option) |
| Multi-speaker audio | Content Understanding |
| Structured field extraction (invoices, receipts) | Content Understanding with custom analyzer |
| Mixed multimedia pipeline | Content Understanding with `cu_file_types=` |

## Credentials

- **`DefaultAzureCredential()`** (recommended): tries env vars → managed identity → Azure CLI → VS Code → etc.
- **API key**: pass `AzureKeyCredential("<key>")` as `docintel_credential` / `cu_credential`.
- **Never commit endpoints or keys.** Use env vars (`AZURE_DOCINTEL_ENDPOINT`, etc.) and a secrets vault.

## Troubleshooting

- **`UnauthorizedError`** — credential is missing or expired. With `DefaultAzureCredential`, run `az login` and try again.
- **`ResourceNotFoundError`** — endpoint URL is wrong, or the resource was deleted.
- **`InvalidArgumentError`** on `--cu-analyzer` — analyzer ID doesn't exist in your CU resource; create it in the studio first.
- **Bills are higher than expected** — pass `docintel_file_types` / `cu_file_types` to keep cheap formats out of the cloud path.
