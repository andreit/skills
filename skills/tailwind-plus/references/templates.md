# Tailwind Plus Templates

Full Next.js apps at `<root>/templates/tailwind-plus-<name>/<name>-{js,ts}/`. Each is a runnable site with its own theme, MDX content, and components. Prefer `-ts` variants for new work.

## Template catalog

| Template   | Stack             | Best for                                        |
|------------|-------------------|-------------------------------------------------|
| **Salient**   | Next.js, MDX    | Classic SaaS marketing site (hero, features, pricing, testimonials). |
| **Spotlight** | Next.js, MDX    | Personal site + blog with about/projects/uses sections.              |
| **Protocol**  | Next.js, MDX    | API reference / developer docs (sidebar nav, code samples, search).  |
| **Studio**    | Next.js, MDX    | Design / dev agency portfolio with case studies.                     |
| **Syntax**    | Next.js, MDX    | Documentation site for libraries or products.                        |
| **Primer**    | Next.js, MDX    | Course / ebook landing + reading experience.                         |
| **Commit**    | Next.js         | Open-source project / changelog site.                                |
| **Compass**   | Next.js         | Tutorial or learning-path site.                                      |
| **Keynote**   | Next.js         | Conference / event site with schedule and speakers.                  |
| **Pocket**    | Next.js         | Mobile-app landing site.                                             |
| **Radiant**   | Next.js         | Bold SaaS marketing site with rich illustrations.                    |
| **Transmit**  | Next.js         | Podcast site with episode list and player.                           |

(`oatmeal-olive-instrument` is a Tailwind UI experimental scaffold — ignore unless the user asks for it by name.)

## Adoption pattern

For a brand-new project: copy the entire `<template>-ts/` directory and rename. Then:

```sh
cd <copied-dir>
npm install
npm run dev
```

For pulling pieces into an existing project: copy `app/`, `components/`, and `tailwind.css` selectively. Templates use MDX heavily — if the user's project doesn't already have MDX configured, either add `@next/mdx` or replace `.mdx` content with TSX.

## Customization order of operations

1. **Brand tokens.** Most templates expose colors and fonts in `app/globals.css` (`@theme { … }`) or `tailwind.css`. Change there, not in component files.
2. **Logo & favicon.** Replace `public/logo.svg` and the `<head>` icon refs.
3. **Copy and routes.** MDX content lives under `app/` or `content/` depending on template. Routes follow Next.js App Router conventions.
4. **Components.** Only edit the React components after the brand layer is dialed in — otherwise you fight cascading color/font changes.

## Gotchas

- Templates pin Tailwind v4 and React 19; do **not** downgrade.
- Some templates use `next-mdx-remote` vs the built-in MDX loader — check `next.config.mjs` before adding plugins.
- Spotlight and Protocol both implement custom search; Protocol's is more elaborate (Algolia-ready).
- Studio includes a `<ContactForm>` that posts to a server action — replace the handler with your real endpoint.
