# Adobe integrations

Docs: `https://help.myportfolio.com/hc/en-us/categories/360002363734-Adobe-Integrations`

## Behance

- The Behance integration can surface your Behance projects on your Portfolio and
  keep them in sync.
- You can set a **default import Collection** for projects pulled from Behance.
- Sharing/updating flows sync content between Behance and Portfolio.
- The integration can be disabled; a Behance-sourced page can be deleted in
  Portfolio (deleting a page is destructive — see `destructive-ops.md`).
- Note: posting *to* Behance or Behance-only analytics are **out of scope** for
  this skill (no Portfolio site involved).

## Adobe Lightroom

- Connect Lightroom to import albums as pages, or use Lightroom images inside
  Image modules and Photo Grids.
- Albums can be **re-imported** to pick up changes.
- If albums don't appear, re-check the Lightroom connection and album sharing
  settings (troubleshooting article in the docs).

## Adobe Stock

- Sell Adobe Stock content on your Portfolio and share Adobe Stock collections.

## Adobe Fonts

- Use **Adobe Fonts** for site typography. Selected fonts become available as the
  site-wide font (see `design-and-theme.md`).

## Notes for writing instructions

- Integrations authenticate through the user's already-signed-in Adobe session.
  Never ask for Adobe credentials; if an integration prompts for a separate
  sign-in/authorization, tell the user to complete it in their browser.
- After importing, have the user check the imported pages/images in the editor and
  in Preview before any publish.
