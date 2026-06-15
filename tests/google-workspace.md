# Tests: google-workspace

## Should trigger

- "Find unread emails from the last 7 days and summarize the top 10."
- "Search Gmail for messages from alice@example.com with attachments older than 90 days."
- "Draft a reply to the latest message from Alice using Workspace MCP."
- "Send the Q3 report PDF to engineering@example.com via Gmail."
- "Create a Google Doc titled 'Roadmap Q4' from this Markdown content."
- "Convert this DOCX file into a Google Doc."
- "Export the Q3 OKR doc to PDF and put it in the Reports folder."
- "Build a status spreadsheet with columns Name, Status, Date — populate the first three rows."
- "Add conditional formatting to highlight cells in 'Sheet1!E2:E100' less than 50 in red."
- "Why is my `modify_sheet_values` writing to the wrong tab in a multi-sheet workbook?"
- "Schedule a meeting with Alice and Bob next Tuesday at 2pm PT in Google Calendar."
- "List my Google Calendars and show the next 10 events on the primary one."
- "Create a recurring weekly standup on Tuesdays at 10am for the next 12 weeks."
- "Set my Out of Office for next week with a custom decline message."
- "Find free time between me and bob@example.com on Thursday."
- "Share the /Marketing folder in Drive with growth@example.com as commenter."
- "Make this Drive file public-link-readable."
- "Why isn't my Drive search returning anything? I used `from:alice` like in Gmail."
- "Build a Slides deck with three slides — title, agenda, conclusion."
- "Render slide 2 of presentation X as a thumbnail so I can verify the layout."
- "Create a Google Form with three short-answer questions for collecting feedback."
- "List today's responses to the customer-survey form."
- "Add a task to my @default list to 'Review draft' due Friday."
- "Move all completed tasks in 'Work' to the 'Archive' list, then clear completed."
- "Post a 'deploy starting' message in the eng-on-call Chat space."
- "Search Chat for messages mentioning 'incident' in the last week."
- "Create a contact for Alice Johnson with email and phone, add her to the Engineering group."
- "Bulk-import 50 contacts from this CSV."
- "Write an Apps Script that syncs a Sheet to a Calendar weekly."
- "Run my `syncToCalendar` Apps Script function in dev_mode."
- "Set up a Programmable Search Engine for docs.stripe.com and query it for 'webhook signature'."
- "Install the Workspace MCP server with `uvx workspace-mcp` and connect it to OpenCode."
- "I'm getting `403 Insufficient Permission` on `send_gmail_message`. What's wrong?"
- "Walk me through the OAuth 2.1 multi-user setup for hosting workspace-mcp behind nginx."
- "Why does my Docs `modify_doc_text` insert text in the wrong place?"
- "Detect what Workspace MCP setup is already in this project."

## Should NOT trigger

- "Set up Microsoft Outlook calendar sync with our scheduling tool." (different stack)
- "Send a message in Slack to the #engineering channel." (different stack)
- "Create a Notion database for tracking OKRs." (different stack)
- "Configure IMAP for our self-hosted mail server." (generic email protocol, no Google)
- "Parse this iCalendar (.ics) file in Python." (generic CalDAV/iCalendar, no Google)
- "Set up Microsoft Graph API for OneDrive integration." (different stack)
- "What's the best vCard library for Ruby?" (generic contacts, no Google)
- "Help me debug a Cloud Run deployment." (GCP infrastructure unrelated to Workspace)
- "Set up BigQuery streaming inserts from Pub/Sub." (GCP data unrelated to Workspace)
- "How do I use Google Maps Places API?" (Google but not Workspace)
- "Write a YouTube Data API client to enumerate channel videos." (Google but not Workspace)
- "Compare Airtable to Smartsheet for project tracking." (no Google Workspace)
- "Set up Zapier to forward Typeform responses to Slack." (no Google Workspace context)
