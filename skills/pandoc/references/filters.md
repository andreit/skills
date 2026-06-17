# Filters

Filters transform the **Pandoc AST** between reading and writing. They run after the reader parses the input and before the writer emits the output:

```
INPUT --reader--> AST --filter1--> AST --filter2--> AST --writer--> OUTPUT
```

Pandoc supports two flavors:

| Type | Flag | Runtime | Speed | Portability |
|---|---|---|---|---|
| **Lua filter** | `-L SCRIPT`, `--lua-filter=SCRIPT` | Embedded Lua 5.4 | Fast (no JSON marshaling) | Just needs pandoc |
| **JSON filter** | `-F PROGRAM`, `--filter=PROGRAM` | Any external program (Python, Haskell, Node, Ruby, …) | Slower (JSON over pipes) | Needs the language runtime + library |

**Prefer Lua filters.** They run in pandoc's embedded interpreter — no external runtime, no JSON serialization overhead, and they ship as a single `.lua` file.

## Running filters

```sh
# Lua filter
pandoc -L mytransform.lua in.md -o out.html

# JSON filter (executable)
pandoc -F ./caps.py in.md -o out.html

# Multiple filters: applied in command-line order
pandoc -L first.lua -F ./second.py -L third.lua in.md -o out.html

# With citeproc interleaved
pandoc -L preprocess.lua --citeproc -L postprocess.lua in.md -o out.html
```

In a defaults file:
```yaml
filters:
  - normalize.lua             # auto-detected as Lua by .lua extension
  - citeproc                  # built-in citeproc
  - postprocess.lua
  - {type: json, path: special-tool}    # explicit JSON filter
```

## Filter lookup order

- **JSON filter:** specified path → `$DATADIR/filters/` → `$PATH` (executable only).
- **Lua filter:** specified path → `$DATADIR/filters/`.

So dropping a Lua filter at `~/.local/share/pandoc/filters/mytransform.lua` lets you reference it by name only.

## Lua filter basics

Filters are tables mapping pandoc element names to functions. Each function receives an element and returns either `nil` (no change), a replacement element of the same type, or a list of replacements.

```lua
-- mytransform.lua

-- The simplest form: top-level functions match element names.
function Strong(elem)
  return pandoc.SmallCaps(elem.content)
end

-- Equivalently, return a filter table:
return {
  Strong = function(elem)
    return pandoc.SmallCaps(elem.content)
  end,
}
```

## Common AST types (cheat sheet)

```
Pandoc { meta, blocks }
Meta   { ... }                  # MetaInlines, MetaBlocks, MetaString, MetaList, MetaMap, MetaBool

Block types:
  Para, Plain, BlockQuote, Header, BulletList, OrderedList, DefinitionList,
  CodeBlock, RawBlock, LineBlock, HorizontalRule, Div, Figure, Table

Inline types:
  Str, Emph, Strong, Strikeout, Superscript, Subscript, SmallCaps, Quoted,
  Cite, Code, Space, SoftBreak, LineBreak, Math, RawInline, Link, Image,
  Note, Span
```

Each element has fields documented at <https://pandoc.org/lua-filters.html>. Constructors live in the `pandoc` module: `pandoc.Str("foo")`, `pandoc.Header(2, content, attr)`, `pandoc.Image(caption, src, title, attr)`, etc.

## Global variables in Lua filters

```lua
FORMAT                  -- the target writer (e.g. "html5", "latex"); branch on it
PANDOC_VERSION          -- {3, 10}; use tostring() for a string
PANDOC_API_VERSION      -- {1, 24, …}
PANDOC_READER_OPTIONS   -- table
PANDOC_WRITER_OPTIONS   -- table
PANDOC_STATE            -- shared state across readers/writers
PANDOC_SCRIPT_FILE      -- this filter's path; use for finding sibling files

pandoc                  -- the main module
lpeg, re                -- PEG parsing libs
```

## Traversal order

Default is **typewise**: Inlines → Inlines filter → Blocks → Blocks filter → Meta → Pandoc.

Switch to **topdown** (depth-first from root) by setting `traverse`:
```lua
local filter = {
  traverse = 'topdown',
  Note = function(n)
    -- return n, false  -- stops descending into n's children
    return n, false
  end,
}
return filter
```

## Useful filter recipes

### Renumber all headings by -1

```lua
function Header(el)
  if el.level > 1 then
    el.level = el.level - 1
    return el
  end
end
```

### Drop all footnotes

```lua
function Note(el)
  return {}
end
```

### Replace placeholders from metadata

```lua
local vars = {}

local function get_vars(meta)
  for k, v in pairs(meta) do
    if pandoc.utils.type(v) == 'Inlines' then
      vars["%" .. k .. "%"] = {table.unpack(v)}
    end
  end
end

local function replace(el)
  if vars[el.text] then
    return pandoc.Span(vars[el.text])
  end
end

function Pandoc(doc)
  return doc:walk { Meta = get_vars }:walk { Str = replace }
end
```

Markdown:
```
---
name: Samuel Q. Smith
---

Hello, %name%.
```

### Format-conditional rendering

```lua
if FORMAT:match 'latex' then
  function Image(el)
    return {
      pandoc.RawInline('latex', '\\begin{center}'),
      el,
      pandoc.RawInline('latex', '\\end{center}'),
    }
  end
elseif FORMAT:match 'html' then
  function Image(el)
    el.attributes.style = 'margin: auto; display: block;'
    return el
  end
end
```

### Inject "TODO" badges

```lua
function Span(el)
  if el.classes:includes('todo') then
    el.attributes['style'] = 'background: yellow; padding: 0 4px;'
    return el
  end
end
```

### Word count (and exit)

```lua
local words = 0
function Str(el)
  if el.text:match("%P") then words = words + 1 end
end
function Pandoc(doc)
  doc.blocks:walk { Str = Str }
  print(words .. " words in body")
  os.exit(0)
end
```

### Run external command on code blocks (graphviz, mermaid, etc.)

```lua
function CodeBlock(block)
  if block.classes[1] == "dot" then
    local svg = pandoc.pipe("dot", {"-Tsvg"}, block.text)
    return pandoc.RawBlock("html", svg)
  end
end
```

### Number figures and tables

```lua
local fig_n, tbl_n = 0, 0

function Figure(fig)
  fig_n = fig_n + 1
  local prefix = pandoc.Inlines{ pandoc.Strong("Figure " .. fig_n .. ". ") }
  -- Caption.long is a Blocks list; prepend the prefix to the first block.
  if fig.caption.long and #fig.caption.long > 0 then
    local b = fig.caption.long[1]
    b.content = prefix:extend(b.content or pandoc.Inlines{})
  end
  return fig
end

function Table(tbl)
  tbl_n = tbl_n + 1
  -- similar logic for table captions
  return tbl
end
```

## Common Lua filter pitfalls

1. **Forgetting to `return el`.** A function that modifies the element in place without returning it leaves the document unchanged.
   ```lua
   -- WRONG
   function Str(el)
     el.text = el.text:upper()
   end

   -- RIGHT
   function Str(el)
     el.text = el.text:upper()
     return el
   end
   ```

2. **Lua's `string` library is not Unicode-aware.** `string.upper` only uppercases ASCII; `[☃]` matches bytes, not the snowman codepoint. Use `pandoc.text.upper(s)` (Unicode-aware) instead.

3. **Locale-dependent patterns.** `%p` and friends depend on the runtime locale. Add `os.setlocale('C')` at the top of the filter for reproducible behavior.

4. **Returning a single value when a list is expected.** `Inlines` and `Blocks` filter functions must return `nil` or a list of the same type — not a single element.

5. **Filter functions for `Inlines`/`Blocks` are called on every list in the AST.** If you only want to act once, gate on `Pandoc` instead.

## JSON filters (for non-Lua languages)

A JSON filter is any program that:
1. Reads pandoc-AST JSON from stdin.
2. Writes modified AST JSON to stdout.
3. Receives the target format as `argv[1]`.

Equivalent invocations:
```sh
pandoc --filter ./caps.py -t latex in.md -o out.tex

# is equivalent to:
pandoc in.md -t json | ./caps.py latex | pandoc -f json -t latex -o out.tex
```

### Python example (using `pandocfilters`)

```python
#!/usr/bin/env python3
# caps.py
"""Convert level-2+ headings to emphasized paragraphs."""
from pandocfilters import toJSONFilter, Emph, Para

def behead(key, value, format, meta):
    if key == 'Header' and value[0] >= 2:
        return Para([Emph(value[2])])

if __name__ == '__main__':
    toJSONFilter(behead)
```

Make executable and run:
```sh
chmod +x caps.py
pandoc -F ./caps.py in.md -o out.html
```

Install the helper: `pip install 'pandocfilters==1.5.1'` (or `pip install 'panflute==2.3.1'` for a more Pythonic API).

### Supported interpreters by extension

When the filter file is not executable, pandoc tries an interpreter based on extension:

| Extension | Interpreter |
|---|---|
| `.py` | `python` |
| `.hs` | `runhaskell` |
| `.pl` | `perl` |
| `.rb` | `ruby` |
| `.php` | `php` |
| `.js` | `node` |
| `.r` | `Rscript` |

### Environment variables in JSON filters

Pandoc sets these before invoking a JSON filter:

| Variable | Contents |
|---|---|
| `PANDOC_VERSION` | e.g. `3.10` |
| `PANDOC_READER_OPTIONS` | JSON object with reader settings (`columns`, `extensions`, `track-changes`, `standalone`, etc.) |

## When to write a JSON filter instead of a Lua filter

- You already have substantial logic in Python/R/etc. and don't want to port it.
- You need ML or numerical libraries (Pandas, NumPy, scikit-learn, etc.).
- You need to call language-specific tools (R for `ggplot2` rendering, Python for `matplotlib`).

For everything else, a Lua filter is faster, simpler to ship, and has no external runtime requirement.

## Existing third-party filters worth knowing

| Filter | Purpose |
|---|---|
| [`pandoc-crossref`](https://lierdakil.github.io/pandoc-crossref/) | Numbered cross-references for figures, tables, equations, sections, listings. |
| [`pandoc-include`](https://github.com/DCsunset/pandoc-include) | `!include file.md` directives. |
| [`pandoc-citeproc`](https://github.com/jgm/pandoc-citeproc) | Standalone citeproc binary (now built into pandoc as `--citeproc`). |
| [`pandoc-fignos`](https://github.com/tomduck/pandoc-fignos), [`pandoc-eqnos`](https://github.com/tomduck/pandoc-eqnos), [`pandoc-tablenos`](https://github.com/tomduck/pandoc-tablenos) | Per-element numbering. |
| [`pandoc-plot`](https://github.com/LaurentRDC/pandoc-plot) | Render matplotlib/plotly/gnuplot/etc. code blocks as images. |
| [`pandoc-mermaid`](https://github.com/raghur/mermaid-filter) | Render mermaid code blocks. |
| [`pandoc-acro`](https://github.com/kprussing/pandoc-acro) | Acronyms with the LaTeX `acro` package. |
| [`panflute`](https://github.com/sergiocorreia/panflute) | Pythonic JSON-filter framework. |

Browse more: <https://github.com/jgm/pandoc/wiki/Pandoc-Filters>.

## Debugging filters

```sh
# Dump the AST before filtering
pandoc in.md -t native | less
pandoc in.md -t json   | jq .

# Run the filter manually to see its raw output
pandoc in.md -t json | ./myfilter html | jq .

# Verbose pandoc logs
pandoc -L mytransform.lua --verbose in.md -o out.html

# Lua filter debugging: print to stderr
function Str(el)
  io.stderr:write("Str: " .. el.text .. "\n")
  return el
end
```

For step-debugging Lua filters, see the [pandoc-lua-logging](https://github.com/wlupton/pandoc-lua-logging) module and [ZeroBrane Studio + mobdebug](https://studio.zerobrane.com/doc-remote-debugging).
