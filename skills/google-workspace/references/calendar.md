# Calendar

Source: `gcalendar/calendar_tools.py`. Per-service page: https://workspacemcp.com/google-calendar. Reference: https://workspacemcp.com/docs#google-calendar. Service key: `calendar`.

## Tool catalog

| Tool | Tier | Purpose |
|---|---|---|
| `list_calendars` | Core | List calendars accessible to the authenticated user. |
| `get_events` | Core | Events for one calendar + time window. |
| `manage_event` | Core | `create` / `update` / `delete` (consolidated). |
| `create_calendar` | Extended (README) | Create a new secondary calendar. |
| `query_freebusy` | Extended (README) | Free/busy across multiple calendars. |
| `manage_out_of_office` | Extended (README) | Create/list/update/delete OOO events. |
| `manage_focus_time` | Extended (README) | Create/list/update/delete Focus Time events. |

README-listed tools may not be in older versions. Confirm with `--cli list --json`.

## OAuth scopes

- `readonly` → `calendar.readonly`
- `full` → `calendar` (includes `calendar.events`)

`calendar.events` alone cannot create/delete calendars themselves (only events). Use full `calendar` for OOO, focus time, and calendar creation.

## Time format — RFC 3339, always with timezone

Calendar API rejects ambiguous timestamps. Examples:

| Use case | Format |
|---|---|
| Specific time in user's TZ | `2026-06-15T14:30:00-07:00` (PDT) |
| Specific time in UTC | `2026-06-15T21:30:00Z` |
| All-day event start/end | `2026-06-15` (date only) |
| Recurring all-day | `2026-06-15` with `RRULE`. End is the day *after* the last day. |

For all-day events, the end date is **exclusive** — a one-day event on June 15 has `start.date = 2026-06-15` and `end.date = 2026-06-16`.

Resolve "next Tuesday at 2pm" carefully:

1. What's the user's timezone? (Ask if unclear.)
2. Is DST in effect? (PDT = `-07:00`, PST = `-08:00`.)
3. State the resolved datetime back to the user before sending.

## Calendar IDs

- `"primary"` — the authenticated user's main calendar.
- Email-style: `you@example.com` for personal secondary calendars.
- Group-style: `c_abc123xyz@group.calendar.google.com` for shared calendars.
- Discover via `list_calendars`.

## Event shape (used inside `manage_event`)

```json
{
  "summary": "Q3 review with Alice",
  "description": "Walkthrough of OKRs",
  "location": "Zoom: https://zoom.us/j/123",
  "start": { "dateTime": "2026-06-16T14:00:00-07:00", "timeZone": "America/Los_Angeles" },
  "end":   { "dateTime": "2026-06-16T15:00:00-07:00", "timeZone": "America/Los_Angeles" },
  "attendees": [
    { "email": "alice@example.com" },
    { "email": "bob@example.com", "optional": true }
  ],
  "reminders": {
    "useDefault": false,
    "overrides": [{ "method": "popup", "minutes": 10 }]
  },
  "conferenceData": {
    "createRequest": {
      "requestId": "<unique-string>",
      "conferenceSolutionKey": { "type": "hangoutsMeet" }
    }
  }
}
```

Notes:
- Adding `conferenceData` auto-creates a Google Meet link. The MCP version may pass this through `manage_event` `action="create"` — confirm with `--cli list`.
- Email invitations are sent automatically when `attendees` is non-empty. **This is broadcast** — confirm with the user before creating.
- `sendUpdates` (`"all"` / `"externalOnly"` / `"none"`) controls whether attendees get email; the MCP may default to `"all"`.

## Recurring events — RRULE

Pass `recurrence` as an array of RFC 5545 lines.

| Pattern | RRULE |
|---|---|
| Daily | `RRULE:FREQ=DAILY` |
| Every weekday | `RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR` |
| Weekly on Tuesday | `RRULE:FREQ=WEEKLY;BYDAY=TU` |
| Bi-weekly on Mon/Wed | `RRULE:FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE` |
| Monthly, 15th | `RRULE:FREQ=MONTHLY;BYMONTHDAY=15` |
| Monthly, second Tuesday | `RRULE:FREQ=MONTHLY;BYDAY=2TU` |
| Yearly | `RRULE:FREQ=YEARLY` |
| Until a date | `RRULE:FREQ=WEEKLY;BYDAY=TU;UNTIL=20261231T235959Z` |
| Count occurrences | `RRULE:FREQ=DAILY;COUNT=10` |

Reference: https://developers.google.com/calendar/api/guides/recurringevents.

To skip an instance or modify one in a series, use the instance's specific event ID (returned in `get_events` as `id` with a suffix like `_20260616T210000Z`).

## Freebusy queries

`query_freebusy` (README) returns busy windows across multiple calendars within a `time_min`/`time_max` window. Use this to find common availability before proposing a meeting time.

Native API shape:

```json
{
  "timeMin": "2026-06-16T00:00:00-07:00",
  "timeMax": "2026-06-16T23:59:59-07:00",
  "timeZone": "America/Los_Angeles",
  "items": [
    { "id": "alice@example.com" },
    { "id": "bob@example.com" }
  ]
}
```

## Out of office / focus time (README)

`manage_out_of_office` and `manage_focus_time` create the corresponding event types. OOO blocks declines meeting invites with an auto-message; focus time blocks signal "do not disturb" but don't auto-decline.

## Common pitfalls

- **Wrong timezone on `start.dateTime`.** Without an offset, the API rejects or interprets in UTC. Always include `+HH:MM` / `-HH:MM` or `Z`.
- **All-day end date is exclusive.** `2026-06-15` → `2026-06-15` is zero-length; use `2026-06-16` as end.
- **Adding attendees broadcasts email.** Cannot be undone via API. Confirm before creating.
- **Updating a recurring event** can affect "this instance" or "this and future" or "all" — the `manage_event` "update" semantics depend on the event ID you pass (master ID vs instance ID). Test on a non-production calendar first.
- **`primary` is per-user.** When you're using DWD impersonation, `primary` resolves to the impersonated user's calendar.
- **`sendUpdates` default** matters. Without specifying, attendees may or may not be emailed — check the MCP's default in your version with a test event first.

## Common mistakes when resolving relative dates

- "Next Tuesday" — if today is Tuesday, does that mean today or 7 days from now? Ask.
- "This Friday" — same ambiguity.
- "Tomorrow at 9am" — what timezone? Ask if not stated.
- "End of the week" — Friday? Sunday? Per locale.

When in doubt: state the resolved datetime and timezone back to the user before sending invites.

## Useful upstream links

- API overview: https://developers.google.com/calendar/api/guides/overview
- Events concepts: https://developers.google.com/calendar/api/concepts/events-calendars
- Create events: https://developers.google.com/calendar/api/guides/create-events
- Recurring: https://developers.google.com/calendar/api/guides/recurringevents
- RRULE spec: https://datatracker.ietf.org/doc/html/rfc5545
- Quotas: https://developers.google.com/calendar/api/guides/quota
