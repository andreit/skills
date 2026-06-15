# Custom Search (Programmable Search Engine)

Source: `gsearch/search_tools.py`. Per-service page: https://workspacemcp.com/google-search. Reference: https://workspacemcp.com/docs#google-search. Service key: `search`.

This is **not** general Google Search — it's the Programmable Search Engine (formerly Custom Search Engine, CSE). You must configure an engine in the console first.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `search_custom` | Core | Run a query against a configured PSE. |
| `get_search_engine_info` | Complete | Engine metadata. |

## OAuth scope

- `cse` — query Programmable Search Engines

## Prerequisites — one-time setup

1. **Create a Programmable Search Engine**: https://programmablesearchengine.google.com/controlpanel/create.
   - Either "Search the entire web" (general) or a specific site list.
   - Note the **Search Engine ID** (looks like `017643444788157684527:6ivsjbpxpqw`).
2. **Get an API key**:
   - https://console.cloud.google.com/apis/credentials
   - Create an API key (restrict it to the Custom Search API).
3. **Enable the Custom Search API** in the same GCP project: https://console.cloud.google.com/apis/library/customsearch.googleapis.com.
4. **Configure env vars**:
   ```sh
   export GOOGLE_PSE_API_KEY="AIzaSy..."
   export GOOGLE_PSE_ENGINE_ID="017643444788157684527:6ivsjbpxpqw"
   ```
5. Restart Workspace MCP so it picks up the env vars.

## Query shape

```json
{
  "q": "stripe payment intent best practices",
  "num": 10,
  "start": 1,
  "safe": "off",
  "language": "lang_en",
  "country": "countryUS"
}
```

### Common parameters

| Param | Purpose |
|---|---|
| `q` | Query string. Required. |
| `num` | Results per page (1–10, default 10). Capped by API. |
| `start` | 1-based offset for pagination. Default 1. Max 91 (so max 100 results total). |
| `safe` | `"off"` (default) or `"active"`. |
| `search_type` | `"image"` to return image results instead of web. |
| `site_search` | Single domain to include/exclude. |
| `site_search_filter` | `"e"` exclude / `"i"` include the `site_search` domain. |
| `date_restrict` | `d5` past 5 days, `w2` past 2 weeks, `m3` past 3 months, `y1` past year. |
| `file_type` | Restrict to file type (e.g. `pdf`, `doc`, `xls`). |
| `language` | `lang_en`, `lang_es`, `lang_zh-CN`, etc. |
| `country` | `countryUS`, `countryGB`, etc. |
| `sites` | List of domains (e.g. `["example.com", "docs.example.com"]`). Some MCP versions accept this for multi-domain restriction. |

Full reference: https://developers.google.com/custom-search/v1/reference/rest/v1/cse/list.

## Result shape

Each result includes:

```json
{
  "kind": "customsearch#result",
  "title": "...",
  "link": "https://...",
  "displayLink": "example.com",
  "snippet": "...",
  "htmlSnippet": "...",
  "pagemap": { ... }   // microformats, OG tags, images
}
```

`pagemap` contains structured data extracted from the page (Open Graph, schema.org). Useful for rich results.

## Pagination

```json
// page 1
{ "q": "...", "num": 10, "start": 1 }
// page 2
{ "q": "...", "num": 10, "start": 11 }
// ...
// max page (start <= 91 means up to 100 results total)
{ "q": "...", "num": 10, "start": 91 }
```

API hard cap: 100 results per query.

## Quotas & cost

- **Free tier**: 100 queries per day. Beyond that, all queries fail with 429.
- **Paid**: $5 per 1,000 queries up to 10,000/day. Enable billing in GCP to unlock.
- Quotas are per-API-key, not per-engine.

Reference: https://developers.google.com/custom-search/v1/overview#pricing.

## Engine configuration tips

- **For agent web search**: enable "Search the entire web" in the engine settings. Then `site_search` lets you scope per-query.
- **For docs-only search**: configure the engine with a site list of docs domains (e.g. `docs.stripe.com`, `developers.google.com`). The engine then only returns hits from those.
- **For image search**: pass `search_type="image"`. The engine must have image search enabled.
- Engine settings can be tuned (relevance, refinements) at https://programmablesearchengine.google.com/controlpanel/all.

## Common pitfalls

- **`GOOGLE_PSE_API_KEY` and `GOOGLE_PSE_ENGINE_ID` must both be set** — `search_custom` returns an unhelpful error otherwise.
- **Hitting 100 results cap** — there's no way around it. For broader search, split queries (different date windows, different sub-domains).
- **`num` capped at 10**. To get 100 results you make 10 paginated calls.
- **`start` is 1-based**. The first result is `start=1`, not `start=0`.
- **`safe="active"` filters explicit content** but doesn't replace human review for sensitive workflows.
- **PSE is not Google Discover or News**. For real-time news, you need different APIs.
- **Engine modifications take time to propagate** (sometimes hours). After changing the engine config, results may not update immediately.

## Useful upstream links

- Overview: https://developers.google.com/custom-search/v1/overview
- REST list method: https://developers.google.com/custom-search/v1/reference/rest/v1/cse/list
- Engine console: https://programmablesearchengine.google.com/controlpanel/all
- Pricing: https://developers.google.com/custom-search/v1/overview#pricing
