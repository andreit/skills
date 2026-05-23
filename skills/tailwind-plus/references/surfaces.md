# Choosing the right Tailwind Plus surface

Three surfaces, three jobs. Use this decision tree before opening files.

## UI Blocks — copy-paste sections and elements

Use when you need a **single section** or **small element** to drop into an existing page: a hero, a pricing table, a CTA, a feature grid, a footer, a navbar, an empty state, a stats strip, a 404 page, etc.

- Path: `ui-blocks/{marketing,application-ui,ecommerce}-v4/react/`
- Granularity: one `.jsx` file per design variant (numbered `01-…`, `02-…`).
- Best for: marketing pages, app dashboards, e-commerce flows.
- See `ui-blocks-map.md` for the full category map.

Sub-libraries:

| Library          | What it covers                                                                |
|------------------|-------------------------------------------------------------------------------|
| `marketing-v4`   | Heroes, pricing, CTAs, features, FAQs, footers, blog, contact, testimonials.  |
| `application-ui-v4` | App shells, forms, tables, lists, modals, dropdowns, navigation, headings.|
| `ecommerce-v4`   | Product overviews, category filters, carts, checkout, reviews, storefronts.   |

Each also ships full `page-examples/` — composed multi-section pages worth reading as references even when you only need parts.

## Catalyst UI Kit — typed React primitives

Use when you need **reusable, themable primitives** in an application: buttons, inputs, dialogs, dropdowns, tables, sidebar layouts.

- Path: `ui-kit/catalyst-ui-kit/typescript/` (or `…/javascript/`).
- Granularity: one component per file with a stable export API (`<Button>`, `<Input>`, `<Dialog>`).
- Style: opinionated, dark-mode-aware, depends on `@headlessui/react`, `motion`, `clsx`.
- See `catalyst.md` for the component list and composition patterns.

Catalyst is **not** a section library — for a hero or pricing block, reach for UI Blocks instead.

## Templates — full Next.js sites

Use when the user wants to **scaffold a whole project**: a SaaS landing site, a docs site, a blog, a podcast, a course page.

- Path: `templates/tailwind-plus-<name>/<name>-{js,ts}/`
- Each is a runnable Next.js app with its own components, MDX content, and theme.
- See `templates.md` for which template fits which use case.

## Quick chooser

| User intent                                          | Surface                                |
|------------------------------------------------------|----------------------------------------|
| "Add a hero / pricing / CTA section to my page"      | UI Blocks (marketing)                  |
| "Build a settings page with tabs and a form"         | UI Blocks (application-ui) + Catalyst  |
| "I need a checkout flow"                             | UI Blocks (ecommerce)                  |
| "Give me a typed Button / Input / Dialog component"  | Catalyst                               |
| "Scaffold a SaaS landing site / docs site / blog"    | Templates                              |
| "App shell with sidebar and dropdown user menu"      | Catalyst sidebar-layout + UI Blocks    |
