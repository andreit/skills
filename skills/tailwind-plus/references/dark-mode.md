# Dark mode in Tailwind Plus v4

Plus v4 blocks ship with `dark:` variants on virtually every color utility, plus paired light/dark image swaps using the `not-dark:` variant:

```tsx
<img src="…?color=indigo&shade=600" className="h-8 w-auto dark:hidden" />
<img src="…?color=indigo&shade=500" className="h-8 w-auto not-dark:hidden" />
```

## If the project supports dark mode

Keep all `dark:` classes. Ensure the root scheme is set:

```html
<html class="dark"> <!-- or class strategy via next-themes -->
```

With Tailwind v4, the default dark mode trigger is the `prefers-color-scheme` media query. To opt into class-based switching, add to `globals.css`:

```css
@custom-variant dark (&:where(.dark, .dark *));
```

## If the project is light-only

Don't strip `dark:` utilities — it's a lot of churn and easy to miss one. Instead:

1. Confirm there is no `class="dark"` on `<html>` or `<body>`.
2. Force the light scheme in CSS:

   ```css
   :root { color-scheme: light; }
   ```

3. Make sure no system-preference logic flips the class.

The `dark:` utilities then never match and the design stays light.

## If the project is dark-only

Set `class="dark"` on `<html>` and add `color-scheme: dark` to `:root`. For the `not-dark:hidden` image fallbacks, leave them — they correctly hide the light logo.

## Auditing a copied block

After copying a block:

1. Search the file for `dark:` — that's the dark-mode surface.
2. Search for `not-dark:` — those are inverse-only utilities (mostly image swaps).
3. Search for hard-coded hex colors — there shouldn't be any. If you find one, replace with a Tailwind utility before shipping.
