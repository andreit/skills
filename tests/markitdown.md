# Tests: markitdown

## Should trigger

- "Convert this PDF to Markdown so I can paste it into an LLM."
- "Extract text from a DOCX and an XLSX into Markdown."
- "Convert a PowerPoint deck into Markdown, including the slide text."
- "Use MarkItDown to ingest a folder of mixed PDFs and Word docs."
- "Build an ingestion pipeline that converts PDFs/HTML/CSV into Markdown chunks for RAG."
- "Ingest a YouTube video's transcript into Markdown."
- "Scrape this Wikipedia page into Markdown."
- "Convert an EPUB book to Markdown."
- "Convert an Outlook `.msg` export to Markdown."
- "OCR this scanned PDF using MarkItDown and Azure Document Intelligence."
- "Caption images embedded in a PowerPoint using MarkItDown and GPT-4o."
- "Install the `markitdown` CLI with PDF and DOCX support."
- "Install `markitdown-mcp` and wire it up to OpenCode."
- "Add the MarkItDown MCP server to my Claude Desktop config."
- "How do I pipe a PDF from stdin into `markitdown`?"
- "Convert a `.zip` of mixed files to a single Markdown stream."
- "Why does `markitdown report.pdf` produce an empty file?"
- "How do I batch-convert 500 PDFs to Markdown?"
- "Process an audio file with MarkItDown — what's the right setup?"
- "I want to use MarkItDown for video — what's the path?"
- "What extras do I need for `pip install markitdown` to handle Excel files?"
- "Set up Azure Content Understanding with MarkItDown for invoice extraction."
- "Write a Python script that uses `MarkItDown()` to convert local files in a loop."
- "Why is `convert_to_markdown` in the MCP server returning nothing for this URL?"
- "Pass an OpenAI client into MarkItDown so it captions images automatically."
- "Add the `markitdown-ocr` plugin to handle scanned PDFs."
- "Convert a Jupyter notebook into Markdown using MarkItDown."

## Should NOT trigger

- "Convert this PDF to Markdown using Pandoc." (different tool)
- "Use Marker / Docling / Unstructured to parse this PDF." (different tool)
- "Render this Markdown file to HTML." (Markdown authoring/output, not ingestion)
- "Lint this Markdown file with markdownlint." (Markdown linting, not conversion)
- "Set up a Pandoc filter to rewrite headings." (Pandoc workflow)
- "Use Playwright to scrape this single-page app and save the DOM." (full-browser scraping)
- "Transcribe this hour-long podcast with Whisper." (production ASR, not MarkItDown)
- "Use LlamaParse to chunk these PDFs for LlamaIndex." (different stack)
- "Compare LangChain and LlamaIndex document loaders." (no MarkItDown context)
- "Use AWS Textract to OCR this scanned form." (different OCR service)
- "Convert this DOCX to HTML using `mammoth` directly." (using a sub-dependency, not MarkItDown)
- "Render a React component to Markdown." (unrelated)
- "Write a Markdown style guide for our team." (authoring)
