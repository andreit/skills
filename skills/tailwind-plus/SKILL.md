---
name: tailwind-plus
description: Use when building, composing, or restyling React or Next.js UIs with Tailwind CSS and the user has a local Tailwind Plus asset library (UI Blocks, UI Kit / Catalyst, or Tailwind Plus templates) — including tasks like "build a marketing landing page with Tailwind Plus", "use a Catalyst form", "add a pricing section from UI Blocks", or "scaffold from the Salient/Spotlight/Protocol template". Do not use for plain Tailwind questions with no Plus assets, for non-React stacks, or for unrelated design systems (shadcn, MUI, Chakra, etc.).
license: MIT
metadata:
  category: web-stack
  version: 1.0.0
---

# Tailwind Plus

Compose production-quality React / Next.js UIs from a locally-licensed Tailwind Plus library: **UI Blocks**, the **Catalyst UI Kit**, and full-page **Templates**. Tailwind Plus is licensed source code — copy components into the user's project, then adapt them. Never invent imports or component names; always read the source file first.

## When to use

- Concrete triggers:
  - User asks for a "Tailwind Plus", "UI Blocks", "Catalyst", "Studio/Salient/Spotlight/Protocol/Syntax/Primer/Commit/Compass/Keynote/Pocket/Radiant/Transmit" component, section, or template.
  - User wants to assemble a page (hero, pricing, CTA, feature, footer, application shell, checkout, product page, etc.) and has a Tailwind Plus directory available.
  - User asks to restyle or convert existing markup to match Tailwind Plus patterns.
- Anti-triggers (do **not** use):
  - Plain Tailwind utility questions with no Plus assets involved.
  - Non-React stacks (Svelte, raw HTML-only requests with no Plus context, etc.). Vue and HTML variants exist in UI Blocks but this skill optimizes for React/Next.js.
  - Other component libraries (shadcn/ui, Radix-only, MUI, Chakra, daisyUI).

## Inputs

Ask the user once, near the start, for the local Tailwind Plus root path if not obvious from context. Common defaults to try in order:

1. `$TAILWIND_PLUS_ROOT` env var.
2. `~/Projects/tailwind-plus`.
3. `~/tailwind-plus`.
4. Anything passed as `--root <path>` to the helper scripts.

Expected layout under that root:

```
<root>/
  ui-blocks/{application-ui,ecommerce,marketing}-v4/{react,vue,html}/...
  ui-kit/catalyst-ui-kit/{typescript,javascript}/
  templates/tailwind-plus-<name>/<name>-{js,ts}/
```

## Workflow

1. **Resolve the root.** Run `scripts/resolve-root.sh` (prints the detected path or fails). Pass `--root` to override.
2. **Pick the right surface** using `references/surfaces.md`:
   - Reusable section or element → **UI Blocks** (`ui-blocks/*-v4/react/...`).
   - Application chrome, forms, tables, dialogs, primitives → **Catalyst UI Kit** (`ui-kit/catalyst-ui-kit/typescript/`).
   - Full marketing or docs site scaffold → **Templates** (`templates/tailwind-plus-<name>/`).
3. **Discover candidates.** Use `scripts/find.sh <keyword>` (e.g. `scripts/find.sh hero`, `scripts/find.sh pricing`, `scripts/find.sh checkout`). It greps file names across UI Blocks and Catalyst and prints absolute paths. Numbered files (`01-…`, `02-…`) are design variants — list all of them before choosing.
4. **Read the source before writing code.** Open each candidate file in full. Note exact imports (`@headlessui/react`, `@heroicons/react/24/outline`, `@heroicons/react/20/solid`, `clsx`, `motion`), default export shape, and any `'use client'` directive.
5. **Confirm dependencies.** See `references/dependencies.md`. Typical install for React UI Blocks + Catalyst:
   ```sh
   npm install @headlessui/react @heroicons/react clsx
   # Catalyst additionally needs:
   npm install motion
   ```
   Tailwind CSS v4 is required. The Plus assets assume v4 syntax (`@theme`, no `tailwind.config.js` required, `not-dark:` variant, etc.).
6. **Copy, don't transclude.** Copy the chosen file(s) into the user's project (e.g. `app/components/marketing/Hero.tsx` or `components/ui/<name>.tsx` for Catalyst). Rename the default export from `Example` to something semantic. Preserve `'use client'` where present.
7. **Wire into Next.js.** For App Router, keep components as server components unless they use state, effects, portals, or Headless UI overlays — those require `'use client'`. Catalyst's `dialog`, `dropdown`, `combobox`, `listbox`, `sidebar-layout`, `stacked-layout`, etc. are client-only.
8. **Replace placeholders.** Swap `tailwindcss.com/plus-assets/...` image URLs, "Your Company" copy, `href="#"` anchors, and lorem text for the user's real content. Keep alt text accurate.
9. **Compose, don't re-style.** When stacking sections, keep each block's outer `bg-*` / `py-*` rhythm intact; don't add wrapping containers that fight the block's own spacing. See `references/composition.md`.
10. **Dark mode.** Plus v4 blocks already include `dark:` variants. Don't strip them. If the project is light-only, prefer setting the root scheme rather than removing classes — see `references/dark-mode.md`.
11. **Templates.** If the user wants a whole site (Salient, Spotlight, Protocol, Studio, Syntax, etc.), prefer scaffolding *from* the template directory rather than copying piecemeal. Read `references/templates.md` for the per-template map (purpose, stack, key routes).
12. **Verify.** After edits, run `npm run lint` / `tsc --noEmit` / `next build` as available. Catalyst components are typed; preserve prop types when extending.

## Resources

- `scripts/resolve-root.sh` — locate the Tailwind Plus root directory.
- `scripts/find.sh` — search UI Blocks + Catalyst by filename keyword.
- `scripts/list.sh` — print the catalog tree for a given surface.
- `references/surfaces.md` — when to use UI Blocks vs Catalyst vs Templates.
- `references/ui-blocks-map.md` — directory map of marketing / application-ui / ecommerce categories.
- `references/catalyst.md` — Catalyst component list, install, and composition patterns.
- `references/templates.md` — per-template summary (Salient, Spotlight, Protocol, Studio, Syntax, Primer, Commit, Compass, Keynote, Pocket, Radiant, Transmit).
- `references/dependencies.md` — npm packages, Tailwind v4 notes, Heroicons sizes.
- `references/composition.md` — stacking sections, container rhythm, spacing.
- `references/dark-mode.md` — keeping or removing `dark:` variants safely.
- `references/design-principles.md` — typography scale, spacing, color, motion defaults used across Plus.
