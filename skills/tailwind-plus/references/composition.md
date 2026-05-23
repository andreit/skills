# Composition — stacking sections cleanly

Tailwind Plus blocks are self-contained: each owns its background, vertical padding, and inner max-width container. When you stack sections, **don't add a wrapper** that re-applies any of these — you'll get double padding or mis-centered content.

## Page skeleton

```tsx
export default function HomePage() {
  return (
    <>
      <Header />          {/* from marketing/elements/headers — fixed or absolute */}
      <main>
        <Hero />          {/* section with its own bg + py-* */}
        <LogoCloud />
        <FeatureSection />
        <Pricing />
        <CtaSection />
      </main>
      <Footer />
    </>
  )
}
```

No outer `max-w-*` or `px-*` on `<main>` — each block handles its own.

## Background rhythm

Blocks alternate light/dark backgrounds for visual rhythm. When picking variants, mix them so adjacent sections don't share the same `bg-*`:

- Hero on `bg-white` → Logo cloud on `bg-gray-50` → Features on `bg-white` → CTA on `bg-indigo-600`.

If two adjacent blocks share a background, swap one for a variant with a different `bg-*` or add a thin divider.

## Headers and overlap

Some hero variants (e.g. `08-with-phone-mockup`) include their own header with `absolute inset-x-0 top-0`. Don't render a separate site header above those — the hero owns the top of the page. Other hero variants assume a sticky/normal header sits above them.

Read the first 30 lines of the hero file to tell which kind it is.

## Spacing inside a Catalyst app shell

When using Catalyst's `sidebar-layout` or `stacked-layout`, the layout owns padding around `children`. Inside, lead with a heading then stack content with `space-y-*` — don't add another full-page wrapper.

```tsx
<SidebarLayout sidebar={<AppSidebar />} navbar={<AppNavbar />}>
  <Heading>Settings</Heading>
  <Divider className="my-6" />
  <SettingsForm />
</SidebarLayout>
```

## Container queries

Newer Plus blocks use `@container` + `@sm:`, `@lg:` variants instead of viewport breakpoints. If you wrap such a block in a narrow column, it will respond to the **column** width, not the viewport — usually what you want. Don't strip `@container` to "fix" responsiveness; resize the parent instead.
