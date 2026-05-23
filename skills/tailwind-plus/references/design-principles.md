# Tailwind Plus design principles

What makes a UI look like it belongs in the Tailwind Plus family. Use as a checklist when adapting blocks or filling gaps the library doesn't cover.

## Typography

- Sans default: system / Inter-like. Templates often pin a custom display face (`font-display`) for headings.
- Scale: `text-sm` body, `text-base` for emphasized body, `text-xl` to `text-2xl` for section eyebrows, `text-4xl` → `text-6xl` for hero headlines (`sm:text-5xl lg:text-7xl` pattern).
- Headline tracking: `tracking-tight` on `text-4xl+`, occasionally `tracking-tighter` on hero h1.
- Line-height: `leading-tight` on display sizes, `leading-7` on body, `leading-6` on small UI text.
- Weight: `font-semibold` for headings (not `font-bold`); `font-medium` for buttons and emphasized inline text.

## Color

- Neutrals: `gray-50 / 100 / 200 / 500 / 600 / 700 / 900 / 950` carry most of the design. Avoid the unused shades between unless the source block uses them.
- Brand: a single primary (`indigo` is the Plus default but swap freely — `blue`, `violet`, `emerald`, `rose` all work). Use shade `600` for solid CTAs on light, `500` on dark; hover one shade darker on light, lighter on dark.
- Borders: `border-gray-200` on light, `border-white/10` on dark surfaces.
- Rings: focus rings use `focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-<brand>-600`.

## Spacing and radius

- Section vertical padding: `py-24 sm:py-32` for marketing, `py-12 sm:py-16` for application sections.
- Inner container: `mx-auto max-w-7xl px-6 lg:px-8` (occasionally `max-w-2xl` for narrow prose sections, `max-w-3xl` for forms).
- Card padding: `p-6` to `p-8`. Tables: `px-6 py-4` cells.
- Radius: `rounded-md` for buttons and inputs, `rounded-xl` to `rounded-3xl` for cards and panels, `rounded-full` for avatars and pills.

## Shadow and depth

- Elevation: `shadow-sm` (resting), `shadow-md` (hover), `shadow-xl` to `shadow-2xl` (modals, popovers).
- Avoid combining shadow with heavy border — Plus picks one.
- Glass surfaces: `bg-white/10 backdrop-blur-sm ring-1 ring-white/10` on dark; rarely used on light.

## Motion

- Use `transition` + a short duration (`duration-150` / `duration-200`) on interactive states (`hover:`, `data-[state=open]:`).
- Headless UI `Transition` blocks: ease `ease-out` enter, `ease-in` leave; `duration-200` / `duration-150`; opacity + translate combo for menus, opacity + scale for dialogs.
- Catalyst uses `motion` for nuanced enter/exit; don't replace with raw CSS keyframes.

## Iconography

- Heroicons only. 24/outline for navigation and large affordances. 20/solid for inline-with-text.
- Icon size mirrors text: `size-5` next to `text-base`, `size-4` next to `text-sm`, `size-6` for nav.
- Aria: decorative icons get `aria-hidden="true"`; meaningful icons get `aria-label`.

## Accessibility

- Every interactive element has a visible focus state (`focus-visible:outline-*`).
- Images carry `alt`; decorative images use `alt=""`.
- Mobile menus and dialogs come from Headless UI, which handles focus traps — don't replace with raw `<div>`s.
- Color is never the only signal: badges, alerts, and status dots pair icon + label.

## When extending the design

If you have to invent a component the library doesn't ship:

1. Pick the closest neighbor (e.g. a new "filter chip" should crib from `application-ui-v4/elements/badges` plus a Headless UI `Disclosure`).
2. Re-use the spacing, radius, and color tokens above.
3. Match the keyboard and focus behavior of nearby Catalyst primitives.
4. Don't introduce new font weights, radii, or shadow steps that aren't already in the library.
