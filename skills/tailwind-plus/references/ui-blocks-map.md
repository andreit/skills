# UI Blocks — category map

Paths are relative to `<root>/ui-blocks/`. All React variants live under `<library>/react/`. Each leaf directory contains numbered `.jsx` design variants — list them all before picking.

Use `scripts/list.sh marketing|application-ui|ecommerce` for the live tree, and `scripts/find.sh <keyword>` to locate a specific block.

## marketing-v4/react/

- `elements/`
  - `banners/`, `flyout-menus/`, `headers/`
- `sections/`
  - `bento-grids/`, `blog-sections/`, `contact-sections/`, `content-sections/`, `cta-sections/`, `faq-sections/`, `feature-sections/`, `footers/`, `header/`, `heroes/`, `logo-clouds/`, `newsletter-sections/`, `pricing/`, `stats-sections/`, `team-sections/`, `testimonials/`
- `feedback/`
  - `404-pages/`
- `page-examples/`
  - `about-pages/`, `landing-pages/`, `pricing-pages/`

## application-ui-v4/react/

- `application-shells/`
  - `multi-column/`, `sidebar/`, `stacked/`
- `data-display/`
  - `calendars/`, `description-lists/`, `stats/`
- `elements/`
  - `avatars/`, `badges/`, `button-groups/`, `buttons/`, `dropdowns/`
- `feedback/`
  - `alerts/`, `empty-states/`
- `forms/`
  - `action-panels/`, `checkboxes/`, `comboboxes/`, `form-layouts/`, `input-groups/`, `radio-groups/`, `select-menus/`, `sign-in-forms/`, `textareas/`, `toggles/`
- `headings/`
  - `card-headings/`, `page-headings/`, `section-headings/`
- `layout/`
  - `cards/`, `containers/`, `dividers/`, `list-containers/`, `media-objects/`
- `lists/`
  - `feeds/`, `grid-lists/`, `stacked-lists/`, `tables/`
- `navigation/`
  - `breadcrumbs/`, `command-palettes/`, `navbars/`, `pagination/`, `progress-bars/`, `sidebar-navigation/`, `tabs/`, `vertical-navigation/`
- `overlays/`
  - `drawers/`, `modal-dialogs/`, `notifications/`
- `page-examples/`
  - `detail-screens/`, `home-screens/`, `settings-screens/`

## ecommerce-v4/react/

- `components/`
  - `category-filters/`, `category-previews/`, `checkout-forms/`, `incentives/`, `order-history/`, `order-summaries/`, `product-features/`, `product-lists/`, `product-overviews/`, `product-quickviews/`, `promo-sections/`, `reviews/`, `shopping-carts/`, `store-navigation/`
- `page-examples/`
  - `category-pages/`, `checkout-pages/`, `order-detail-pages/`, `order-history-pages/`, `product-pages/`, `shopping-cart-pages/`, `storefront-pages/`

## Picking a variant

Variants are numbered, not ranked. To choose:

1. Run `scripts/find.sh <topic>` to list all options.
2. Open each `.jsx` and skim the JSX root: hero variants differ wildly in layout (centered vs split vs angled image vs phone mockup).
3. Match the user's brand vibe (bold / minimal / dark / illustrated) and screen real estate.
4. Prefer variants with the **fewest fixed images** when the user lacks assets — `01-simple-centered.jsx` for heroes is a good starting point.
