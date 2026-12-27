# Security considerations

MarkItDown is a permissive utility designed for trusted workflows. When the input comes from an untrusted source (user upload, agent-fetched URL, multi-tenant pipeline), prefer the narrower API surface and isolate the runtime.

## `convert()` is permissive — pick a narrower variant

The generic `MarkItDown().convert(source)` dispatches by source type and will silently:

- **Fetch HTTP(S) URLs** if `source` looks like one.
- **Read local files** if `source` looks like a path or `file://` URI.
- **Decode `data:` URIs** if `source` starts with `data:`.

For security-sensitive code, never feed `convert()` an attacker-controlled string. Pick the narrowest method:

| You have | Use |
|---|---|
| A trusted local path | `convert_local(path, stream_info=...)` |
| A byte stream you produced | `convert_stream(stream, stream_info=...)` |
| A pre-fetched HTTP response | `convert_response(response, stream_info=...)` |
| A trusted URI (you validate the scheme/host) | `convert_uri(uri, stream_info=...)` |

```python
# DON'T (untrusted string → arbitrary fetch / read)
md.convert(user_supplied_string)

# DO (you control the fetch; you validated the URL)
import requests
resp = requests.get(validated_url, timeout=10)
resp.raise_for_status()
md.convert_response(resp)
```

## SSRF risk on HTTP URIs

`convert()`, `convert_uri()`, the CLI, and the MCP server's `convert_to_markdown(uri)` will fetch any URL the caller hands them — including `http://169.254.169.254/...` (cloud metadata), internal hostnames, and localhost ports. If an agent's prompts are untrusted, the agent can pivot to internal-network resources via MarkItDown.

Mitigations:

- Run the MCP server / Python process in a network namespace that can't reach internal IPs.
- Pre-validate URLs (allowlist hosts, block private CIDR ranges) before passing to MarkItDown.
- Use `convert_response()` with a fetcher you control.

## `file://` URIs and local file access

`convert_uri("file:///path/to/local-file")` can read local files. Anything the process user can read, MarkItDown can read. If you accept URIs from an untrusted caller:

- Strip / reject `file://` schemes.
- Or run the process as a least-privileged user with a chroot / container that doesn't expose sensitive paths.

## `data:` URIs

`data:` URIs are decoded according to their MIME type. Treat the decoded bytes as untrusted input — pass through your normal file-validation pipeline (size limits, magic-number checks) before handing to MarkItDown.

By default, `data:` URIs in HTML output are **truncated** for token economy. Don't enable `--keep-data-uris` on untrusted HTML — a hostile page can balloon your output to many megabytes of base64.

## ZIP bombs

The `ZipConverter` recurses into archives. A malicious `.zip` can decompress to gigabytes from a tiny payload (a "zip bomb"). By default MarkItDown raises `ArchiveLimitExceeded` past 32 MiB per member, 128 MiB in total, or a 100:1 compression ratio; `MarkItDown(archive_limits=...)` changes the limits. They don't cover total process memory, so for untrusted input:

- Set process-level memory / disk limits (`ulimit`, cgroups, Docker).
- Run conversion in a subprocess with a timeout and kill-on-OOM.
- Consider rejecting `.zip` outright in tenant-facing pipelines.

## MCP server has **no authentication**

`markitdown-mcp --http` binds to `127.0.0.1` by default. If you change `--host` to bind publicly, anyone who can reach the port can invoke `convert_to_markdown` against any URI — i.e. arbitrary network fetches and local file reads through your machine.

Rules:

- **Default to STDIO** when an agent harness can launch the server locally.
- Never set `--host 0.0.0.0` without fronting it with an auth-bearing reverse proxy.
- Run inside Docker with a constrained mount (`-v /trusted/path:/workdir`) for `file://` isolation.

## Plugin trust

Plugins are arbitrary Python loaded from any package that registers a `markitdown.plugin` entry point. Plugins run with the same privileges as MarkItDown itself.

- Pin plugin packages in `requirements.txt` / `pyproject.toml`.
- Don't enable plugins by default in shared environments.
- Audit any plugin before trusting it — there is no sandboxing.
- The MCP server gates plugins behind `MARKITDOWN_ENABLE_PLUGINS=true`; leave it unset unless you've vetted what's installed.

## Azure credential handling

- Use `DefaultAzureCredential` so credentials flow from env / managed identity / Azure CLI rather than being passed inline.
- Endpoints (`docintel_endpoint`, `cu_endpoint`) are not secrets per se but reveal your Azure resource topology — keep them out of public source.
- API keys (`AzureKeyCredential`) are full-access secrets — store them in a vault, never in source or shell history.

## LLM client handling

When you pass `llm_client=OpenAI(...)` to `MarkItDown(...)`:

- The OpenAI client picks up `OPENAI_API_KEY` from the environment. Keep that out of code.
- Image bytes are base64-encoded and sent to the LLM provider. If the images are sensitive (PHI, PII, IP), confirm your contract with the provider permits it.
- The default caption prompt is generic; for regulated content, pass `llm_prompt=` with explicit guardrails.

## Output sanitization

MarkItDown outputs Markdown derived from the source. If the source contains HTML, scripts, or `javascript:` URLs, those can survive into the Markdown (especially with `--keep-data-uris` or `markdownify`'s default settings).

If the resulting Markdown will be rendered to HTML downstream:

- Sanitize through a Markdown renderer with HTML escaping enabled.
- Don't `dangerouslySetInnerHTML` the converted output.
- Use a CSP that restricts inline scripts.
