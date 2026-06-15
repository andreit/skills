# Looking up docs

Workspace MCP and Google APIs both ship faster than any single snapshot — fetch the docs before answering anything non-trivial.

## Authoritative sources (truth ranking)

When sources disagree, trust them in this order:

1. **The running MCP server's own tool list** — `workspace-mcp --cli list --json`. Authoritative for *what is callable on this install*.
2. **GitHub README** — `https://github.com/taylorwilsdon/google_workspace_mcp` (main branch `README.md`). Authoritative for *what the project currently does*. The marketing site sometimes lags by a release.
3. **`workspacemcp.com/<service>` per-service pages** — e.g. `/gmail`, `/google-drive`, `/google-calendar`, …, `/google-search`. Authoritative for *recommended usage and tool descriptions*.
4. **`workspacemcp.com/docs`** — comprehensive reference for tool parameters. May trail the README on newly added tools.
5. **`workspacemcp.com/quick-start`**, **`/guides`**, **`/guides/claude-connectors`** — install + client connection guides.
6. **Google developer docs** for API semantics (query syntax, scopes, RFC 3339, A1 notation, indexing rules).

## Workspace MCP doc URLs

```
https://workspacemcp.com/                       # homepage
https://workspacemcp.com/quick-start            # 5-min install
https://workspacemcp.com/docs                   # full reference (TOC at top)
https://workspacemcp.com/docs#authentication
https://workspacemcp.com/docs#server-modes
https://workspacemcp.com/guides
https://workspacemcp.com/guides/claude-connectors
https://workspacemcp.com/workspace-mcp-cloud    # managed hosting
https://workspacemcp.com/gmail
https://workspacemcp.com/google-drive
https://workspacemcp.com/google-calendar
https://workspacemcp.com/google-tasks
https://workspacemcp.com/google-docs
https://workspacemcp.com/google-chat
https://workspacemcp.com/google-sheets
https://workspacemcp.com/google-slides
https://workspacemcp.com/google-forms
https://workspacemcp.com/google-contacts
https://workspacemcp.com/google-apps-script
https://workspacemcp.com/google-search
```

GitHub:

```
https://github.com/taylorwilsdon/google_workspace_mcp
https://github.com/taylorwilsdon/google_workspace_mcp/blob/main/README.md
https://github.com/taylorwilsdon/google_workspace_mcp/releases
```

## Google developer docs (per service)

```
# Gmail
https://developers.google.com/gmail/api/guides
https://developers.google.com/gmail/api/guides/sending
https://support.google.com/mail/answer/7190        # search operators
https://developers.google.com/gmail/api/reference/quota

# Drive
https://developers.google.com/drive/api/guides
https://developers.google.com/drive/api/guides/search-files
https://developers.google.com/drive/api/guides/ref-search-terms
https://developers.google.com/drive/api/guides/mime-types
https://developers.google.com/drive/api/guides/manage-sharing
https://developers.google.com/drive/api/guides/limits

# Calendar
https://developers.google.com/calendar/api/guides/overview
https://developers.google.com/calendar/api/concepts/events-calendars
https://developers.google.com/calendar/api/guides/create-events
https://developers.google.com/calendar/api/guides/recurringevents

# Tasks
https://developers.google.com/tasks/reference/rest

# Docs
https://developers.google.com/docs/api/concepts/structure
https://developers.google.com/docs/api/how-tos/best-practices
https://developers.google.com/docs/api/how-tos/format-text

# Sheets
https://developers.google.com/sheets/api/guides/concepts
https://developers.google.com/sheets/api/guides/values

# Slides
https://developers.google.com/slides/api/guides/overview
https://developers.google.com/slides/api/concepts/page-elements

# Forms
https://developers.google.com/forms/api/guides
https://developers.google.com/forms/api/reference/rest

# Chat
https://developers.google.com/chat/api/guides/v1/spaces
https://developers.google.com/chat/api/guides/message-formats
https://developers.google.com/chat/api/guides/v1/messages/create

# People / Contacts
https://developers.google.com/people/api/rest
https://developers.google.com/people/api/rest/v1/contactGroups

# Apps Script
https://developers.google.com/apps-script/api/concepts
https://developers.google.com/apps-script/guides/services

# Custom Search (Programmable Search Engine)
https://developers.google.com/custom-search/v1/overview
https://developers.google.com/custom-search/v1/using_rest
https://programmablesearchengine.google.com/controlpanel/all

# OAuth & scopes
https://developers.google.com/identity/protocols/oauth2
https://developers.google.com/identity/protocols/oauth2/scopes
https://developers.google.com/identity/protocols/oauth2/service-account
```

## Workflow

1. **Identify the tool family.** "Gmail" → `references/gmail.md` first, then `https://workspacemcp.com/gmail`, then the README, then Google's Gmail API docs.
2. **Confirm the tool exists in the running server.** `workspace-mcp --cli list --json | jq '.[].name' | grep <pattern>`. If it isn't there, check tier (`--tool-tier`), `--read-only`, `--permissions`, and the README — the marketing site sometimes shows tools your installed version lacks.
3. **Read the parameter shape.** Get it from `--cli list --json` (authoritative for your version) or `workspacemcp.com/docs#<service>` (usually richer prose).
4. **Cross-check semantics with Google.** For tricky bits — query operators, recurrence rules, A1 notation, doc indices — defer to the Google developer docs above.
5. **Cite the source in the answer.** Link to the canonical page so the user can audit.

## What to *not* trust

- Cached LLM training data on Google Workspace tool names — the API surface evolves frequently (e.g. Forms got a public API in 2022, Tasks scopes shifted in 2023, Chat added user-app calling in 2024–25).
- Old StackOverflow answers using deprecated patterns (`google-api-python-client` v1, OAuth 2.0 OOB redirect, Sources API for Drive uploads).
- The exact tool list in `workspacemcp.com/docs` when it disagrees with the GitHub README — README wins.

## Quick reference: where each piece of information lives

| Question | Source |
|---|---|
| "What tools does this install expose?" | `workspace-mcp --cli list --json` |
| "What does parameter X do on tool Y?" | `workspacemcp.com/docs#<service>` |
| "Is there a new tool for Z?" | GitHub README + `--cli list --json` |
| "What OAuth scope does Y require?" | `workspacemcp.com/<service>` "OAuth Scopes" block, or Google's scope index |
| "Why is my Gmail search returning nothing?" | https://support.google.com/mail/answer/7190 |
| "Why is my Drive query returning nothing?" | https://developers.google.com/drive/api/guides/ref-search-terms |
| "What's the right RRULE for the second Tuesday?" | https://developers.google.com/calendar/api/guides/recurringevents |
| "Why is my Docs edit off by one?" | https://developers.google.com/docs/api/concepts/structure (segment + 1-based indexing) |
| "What MIME type does a Google Form use?" | `application/vnd.google-apps.form` — https://developers.google.com/drive/api/guides/mime-types |
| "What quota am I bumping into?" | Each API has its own `…/limits` or `…/quota` page above. |
