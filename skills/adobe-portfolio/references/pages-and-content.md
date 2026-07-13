# Pages & content

Docs: `https://help.myportfolio.com/hc/en-us/categories/360002319433-Pages-Content`

## Page types

- **Page** — the core content page: images, text, video, photo grids, embeds,
  custom layouts. Used for projects, contact info, bios, mission statements.
- **Welcome page** — a single-page website (landing/event page). **Hides site
  navigation on that page.** Good for one-page presences.
- **Lightroom album** — creates a Page populated from a Lightroom album's images.
- **Collection** — a grouping of Pages (see `editor-navigation.md`).
- **Link** — a nav entry that points to an external URL (not a content page).

## Creating & managing pages

- **Create:** use the editor's Add/New Page control, then choose the page type.
- **Manage:** rename, change URL/slug, duplicate, password-protect, delete, and
  reorder pages from the page list. Deleting a page is destructive — see
  `destructive-ops.md`.
- **Duplicate:** reuse a page's layout as a starting point.
- **Reorder:** drag pages in the list; reorder modules by dragging within the
  page. Have the user verify the new order visually (or in Preview).
- **Password-protect** individual pages, or set a site-wide password (see
  `settings-seo-analytics.md`).
- **Page info:** each page has a title and description that can also surface on
  the Collection preview and in search results.

## Content modules

Add modules from the page's insert/add control. Core modules:

- **Image** — single image; supports alt text (set it for SEO/accessibility).
- **Text** — rich-text block. **Not Markdown.** Prep copy with the `markitdown`
  skill, paste as plain text, then apply headings/bold/links/lists via the
  module's formatting toolbar.
- **Photo Grid** — responsive multi-image grid; upload from computer or Lightroom.
  The most common way to show visual work.
- **Video** — hosted/embedded video (e.g. YouTube/Vimeo).
- **Audio** — embedded audio.
- **Lightroom** — pull images from a connected Lightroom account.
- **Button** — a call-to-action button linking somewhere (also used for download
  links and email links).
- **Embed / slideshow** — embed external media; slideshows can be built with
  embeds.

## Layout helpers

- **Side by side:** place modules next to each other (columns) rather than
  stacked, by dragging one module beside another.
- **Reordering content:** drag modules to change vertical order.
- **Page headers:** add and edit a header area at the top of a page.
- **Cover image:** set the image that represents the page on its Collection;
  overlay, aspect ratio, columns, and spacing are theme/collection-level (see
  `design-and-theme.md`).

## Content-prep handoff (Markdown → Portfolio)

1. Use the `markitdown` skill to convert/clean source material into tidy Markdown.
2. Strip to the text you want; Portfolio's Text module won't render Markdown
   syntax.
3. Paste plain text into the Text module and format via the toolbar.
4. For images referenced in the Markdown, upload them into Image/Photo Grid
   modules separately.

## Other content

- **Email links**, **download links**, **looping GIFs**, and **MailChimp** signup
  embeds are supported; add via Button/Text/Embed modules as appropriate.
