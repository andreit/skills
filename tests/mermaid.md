# Tests: mermaid

## Should trigger

- "Draw a Mermaid flowchart of our authentication flow."
- "Sketch a sequence diagram of the checkout API calls between browser, gateway, Stripe, and our database."
- "Model our users / orders / products tables as a Mermaid ER diagram."
- "Diagram the state machine for our order lifecycle."
- "Show me a class diagram of our domain model."
- "Draw a Gantt chart of our Q3 roadmap."
- "Visualize the user journey from signup through first-value moment."
- "Create a Mermaid pie chart of Q3 revenue split by segment."
- "Add a Mermaid mindmap to the README that covers all our services."
- "Give me a Mermaid timeline of major company milestones."
- "Draw a 2×2 priority matrix (Eisenhower) as a Mermaid quadrantChart."
- "Diagram our Git branching strategy with Mermaid gitGraph."
- "Fix this broken Mermaid block: `flowchart LR\n A[Payment (USD): $100?] --> B`"
- "Why does this Mermaid diagram render on GitHub but not on Notion?"
- "Render this .mmd file to an SVG."
- "Render every Mermaid block in this README to PNG images in a `./diagrams/` folder."
- "Set up mermaid-cli in our GitHub Actions to auto-render diagrams on commit."
- "Wire up the Mermaid MCP server for our agent."
- "Match our brand colors in this Mermaid flowchart (primary: #0ea5e9)."
- "Add a title and accessibility description to this Mermaid diagram."
- "Escape the parentheses in this Mermaid label so it renders."
- "Convert this deprecated `%%{init: ...}%%` directive to frontmatter config."
- "Why does the state diagram look wrong? I have `stateDiagram` at the top."
- "How do I add clickable links to nodes in a Mermaid flowchart?"
- "Use ELK layout for this Mermaid flowchart because dagre is placing things badly."
- "Render this Mermaid diagram to a PDF so I can attach it to the SOW."
- "Embed a Mermaid diagram in a Slack post (which doesn't render Mermaid natively)."
- "Draw an architecture diagram of our cloud services in Mermaid."
- "Convert this PlantUML sequence diagram to Mermaid." (Mermaid target, migration task.)
- "Add a Mermaid diagram to this Docusaurus page."
- "Add a Mermaid diagram to this MkDocs Material page."
- "Validate this .mmd file before I commit it."
- "Style this Mermaid flowchart with a hand-drawn look."
- "Use themeVariables to make the sequence diagram match our dark UI."
- "Why does `style A fill:#f00` do nothing in my sequence diagram?"
- "How do I do a line break in a Mermaid node label?"
- "The Mermaid diagram in my README says 'end' is a syntax error — help."
- "Add a Mermaid architecture-beta diagram for our Kubernetes cluster."
- "Render this Mermaid block to a mermaid.ink URL I can share in an email."

## Should NOT trigger

- "Draw this as a PlantUML sequence diagram." (User explicitly named PlantUML.)
- "Sketch this in D2." (Different diagram DSL.)
- "Write a Structurizr DSL model of our system." (Structurizr, not Mermaid.)
- "Convert this GraphViz DOT file to SVG." (GraphViz/DOT, not Mermaid.)
- "Open this in draw.io and add a swim lane." (Draw.io / diagrams.net, GUI-based.)
- "Sketch this in Excalidraw." (Freehand drawing tool.)
- "Draw this in tldraw." (Freehand drawing tool.)
- "Design this system in Lucidchart." (Commercial GUI tool.)
- "Make an ASCII box-and-arrow diagram." (Text art, not Mermaid.)
- "Chart this data in D3." (Data viz library.)
- "Plot this with matplotlib." (Python plotting.)
- "Create a Vega-Lite chart." (Chart language.)
- "Render this SVG bigger." (Image manipulation, not diagramming.)
- "Convert this PDF diagram into an editable file." (PDF extraction task.)
- "Sketch a network topology in Visio." (MS Visio, not Mermaid.)
- "Draw a Kanban board in Notion." (User asked for Notion's built-in kanban, not a diagram.)
- "Screenshot this Figma frame." (Figma export.)
- "Lint my Markdown files." (Markdown linting, not diagramming.)
- "Format this Markdown with Prettier." (Formatting.)
- "How do I add a table to Markdown?" (Basic Markdown authoring.)
- "Convert this Markdown to PDF." (Document conversion → prefer pandoc / markitdown skills.)
- "Convert this diagram image to text with OCR." (OCR task.)
- "Compare Mermaid vs PlantUML for our team." (Discussion / comparison, not a diagramming task; may benefit from mermaid context but doesn't need the workflow.)
