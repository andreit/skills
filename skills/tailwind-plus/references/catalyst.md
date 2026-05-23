# Catalyst UI Kit

Typed React primitives at `<root>/ui-kit/catalyst-ui-kit/typescript/`. Each file is a single, composable component.

## Components shipped

`alert`, `auth-layout`, `avatar`, `badge`, `button`, `checkbox`, `combobox`, `description-list`, `dialog`, `divider`, `dropdown`, `fieldset`, `heading`, `input`, `link`, `listbox`, `navbar`, `pagination`, `radio`, `select`, `sidebar-layout`, `sidebar`, `stacked-layout`, `switch`, `table`, `text`, `textarea`.

## Install

```sh
npm install @headlessui/react motion clsx
npm install tailwindcss@latest    # v4 required
```

No `tailwind.config.js` needed; Catalyst styles itself via Tailwind v4 utilities.

## Adoption pattern

1. Copy the entire `typescript/` folder into your project, typically `app/components/ui/` or `components/ui/`. Don't cherry-pick — files import each other (e.g. `dialog` uses `text`, `button` is used everywhere).
2. Optionally rewrite imports to use a path alias (`@/components/ui/button`) for cleanliness.
3. Import components like any local module:

```tsx
import { Button } from '@/components/ui/button'
import { Field, FieldGroup, Label } from '@/components/ui/fieldset'
import { Input } from '@/components/ui/input'

export default function NewProjectForm() {
  return (
    <form>
      <FieldGroup>
        <Field>
          <Label>Project name</Label>
          <Input name="name" />
        </Field>
        <Button type="submit" color="indigo">Create</Button>
      </FieldGroup>
    </form>
  )
}
```

## Client vs server in Next.js App Router

Anything using Headless UI portals or interactive state needs `'use client'`:

- Client-only: `dialog`, `dropdown`, `combobox`, `listbox`, `select` (when it uses Headless), `switch`, `sidebar-layout`, `stacked-layout`, `sidebar` (when state-driven), `navbar` (with mobile menu).
- Server-safe (no hooks/state): `badge`, `text`, `heading`, `divider`, `description-list`, `table`, `link`, `pagination` (links only), `button` (as `<a>`).

Catalyst files already include the `'use client'` directive where needed — keep it.

## Common props pattern

Catalyst leans on `clsx` for class merging and typed `color` / `variant` props:

```tsx
<Button color="indigo" />
<Button outline />
<Button plain />
<Badge color="green">Active</Badge>
```

Read the source file before adding props — there is no public docs page beyond the inline TypeScript.

## Composing with UI Blocks

- Use a Catalyst `sidebar-layout` as the shell, then drop UI Blocks `application-ui-v4/page-examples` content into the main slot.
- Replace ad-hoc `<button>` in UI Blocks with Catalyst's `<Button>` when consistency matters across an app.
- Keep marketing pages on UI Blocks alone — Catalyst's design language is for application chrome, not landing pages.
