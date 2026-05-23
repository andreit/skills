# Dependencies and Tailwind v4 notes

## Required npm packages

Minimum for any React UI Blocks file:

```sh
npm install @headlessui/react @heroicons/react clsx
```

Catalyst additionally needs:

```sh
npm install motion
```

Templates declare their own `package.json` — run `npm install` inside the template directory rather than hand-picking packages.

## Tailwind CSS v4

Tailwind Plus v4 assets assume Tailwind CSS **v4**. Key differences from v3:

- No `tailwind.config.js` needed. Theming lives in CSS via `@theme { … }` and the `@import "tailwindcss";` directive.
- Dark mode uses the `dark:` variant by default; `not-dark:` is a built-in inverse variant used in some Plus blocks.
- Arbitrary color syntax is `bg-[--brand]` or `text-[oklch(…)]`.
- Container queries are first-class: `@container` and `@sm:`, `@md:` variants.

If the user's project is on v3, either upgrade (recommended) or be prepared to rewrite `not-dark:` and `@theme` constructs by hand.

## Heroicons sizes

Plus blocks import from two paths and they are not interchangeable:

```ts
import { Bars3Icon } from '@heroicons/react/24/outline'   // 24×24, outline style
import { ChevronRightIcon } from '@heroicons/react/20/solid' // 20×20, solid style
```

Outline icons are used for primary nav and large affordances; solid 20s are used inline with text. Keep the size the file picked — switching sizes throws off vertical alignment.

## Headless UI

UI Blocks and Catalyst both target `@headlessui/react` v2+. Common imports:

```ts
import {
  Dialog, DialogPanel, DialogTitle,
  Menu, MenuButton, MenuItem, MenuItems,
  Disclosure, DisclosureButton, DisclosurePanel,
  Listbox, ListboxButton, ListboxOption, ListboxOptions,
  Combobox, ComboboxInput, ComboboxOption, ComboboxOptions,
  Popover, PopoverButton, PopoverPanel,
  Transition, TransitionChild,
} from '@headlessui/react'
```

Headless UI components require `'use client'` in Next.js App Router.

## Optional / template-specific

- `framer-motion` → being replaced by `motion` in newer Plus releases. If a file imports `motion/react`, install `motion`.
- `next-mdx-remote`, `@mdx-js/loader`, `remark-gfm`, `rehype-prism-plus` — only when a template uses MDX.
- `algoliasearch` — Protocol's search.
