# Tests: pandoc

## Should trigger

- "Convert this Markdown file to PDF using Pandoc with custom margins."
- "Convert a DOCX into Markdown, extracting the images."
- "Convert HTML into Markdown without all the div/span clutter."
- "Render my paper.md to a styled PDF with xelatex and EB Garamond."
- "Build an EPUB 3 from a folder of Markdown chapters with a cover image."
- "Convert this Markdown to a PPTX matching our deck template."
- "Render my Markdown as reveal.js slides with incremental bullets."
- "Build beamer slides from my talk.md."
- "Set up Pandoc to render citations from refs.bib with the IEEE CSL style."
- "Convert a `.bib` file to CSL JSON."
- "How do I use `--reference-doc` to make Pandoc match our house DOCX style?"
- "Convert this LaTeX paper to DOCX with citations."
- "Switch the Pandoc PDF engine to tectonic so I don't need a TeX install."
- "Switch to weasyprint so I can render this Markdown to PDF without LaTeX."
- "Write a Lua filter for Pandoc that demotes every heading by one level."
- "Write a Pandoc Lua filter that strips footnotes."
- "Set up a Pandoc defaults YAML so I can rebuild this manuscript with one command."
- "Run Pandoc on untrusted user-supplied Markdown safely."
- "Set up `pandoc-server` to serve conversions over HTTP."
- "Convert this Org-mode file to Markdown."
- "Generate a tagged / accessible PDF from Markdown."
- "Render this Markdown to DocBook XML."
- "Why is `pandoc paper.md -o paper.pdf` failing with a missing LaTeX package?"
- "How do I get Pandoc to handle Chinese characters in PDF output?"
- "Generate a reference DOCX so I can edit the heading styles."
- "Convert MediaWiki markup to Markdown."
- "Convert reStructuredText to AsciiDoc."
- "Convert ipynb to PDF including all the matplotlib figures."
- "Build a multi-format publishing pipeline that emits HTML, EPUB, and PDF from the same Markdown source."
- "Strip raw HTML from my Markdown output via a Pandoc Lua filter."
- "Configure Pandoc to insert a TOC and number sections in DOCX."
- "Pipe an HTML page from curl into Pandoc and convert to Markdown."
- "Use `pandoc --citeproc` with a CSL style from Zotero."
- "Add a custom syntax highlighting theme to Pandoc."
- "Render this Markdown to a self-contained HTML file with embedded images."
- "Convert a folder of `.md` files to `.docx` with one shell loop."
- "Why does my Pandoc PDF have the wrong fonts for Hebrew?"
- "Run Pandoc inside a sandbox so it can't read arbitrary files from an `\\input{}` directive."

## Should NOT trigger

- "Convert this PDF to Markdown." (Pandoc cannot read PDF; route to MarkItDown/Marker/Docling.)
- "Extract text from a PDF using OCR." (No OCR in Pandoc; use Tesseract or Azure Document Intelligence.)
- "Convert this DOCX to Markdown using MarkItDown." (Different tool; user explicitly named MarkItDown.)
- "Use Marker to parse this scientific PDF." (Different tool.)
- "Use Docling to extract tables from PDFs." (Different tool.)
- "Use LlamaParse to chunk this PDF for LlamaIndex." (Different stack.)
- "Render this Markdown with MkDocs." (Static site generator, not Pandoc.)
- "Build a Hugo site from these Markdown files." (Static site generator.)
- "Convert this `.doc` file to text with antiword." (User named antiword specifically — pandoc skill not needed unless they then want pandoc post-processing.)
- "Convert DOCX to PDF with LibreOffice in headless mode." (User chose LibreOffice; not Pandoc.)
- "Lint this Markdown file with markdownlint." (Linting, not conversion.)
- "Render Markdown to HTML in the browser with `marked.js`." (Different tool.)
- "Format this Markdown with Prettier." (Formatting, not conversion.)
- "Render React components to Markdown." (Unrelated.)
- "Write a Markdown style guide for our team." (Authoring, not conversion.)
- "Convert this audio file to text with Whisper." (ASR, not Pandoc.)
- "Set up Quarto to build a website from `.qmd` files." (Different tool; Quarto uses Pandoc internally but the user chose Quarto.)
- "Generate a PDF from a Confluence page." (Confluence-specific export; not Pandoc.)
- "Open this PDF in Word and save as DOCX." (Manual workflow; not Pandoc.)
- "Compare Pandoc and Marker for parsing scientific PDFs." (Discussion / comparison, not a conversion task.)
