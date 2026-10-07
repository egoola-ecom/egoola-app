# Phase 9 — Mobile-Web Parity Pass

## What this phase does

Fixes a batch of layout, spacing, and navigation gaps found by testing a
release build on a physical phone and comparing it directly against
production's mobile site (`www.egoola.com`), plus adds one feature
production has that this app never built: subcategory browsing.

## Why we need it

`flutter analyze` and the emulator smoke tests from earlier phases can't
catch "this text gets cut off on a real device" or "this font is too big for
this row" — those only show up by actually looking at the two side by side.
Comparing live caught several concrete mismatches:

- Text getting clipped (District/Thana hints, the 5 product-type labels)
  instead of fitting the way production's does.
- Rows overlapping instead of sitting side by side (the product-type icons;
  the "{N} Available" / "Short By" row on every listing feed).
- Spacing that didn't match production's tighter mobile layout (the hero
  banner's proportions, the category grid's gaps, header-to-content spacing
  on the category and service-detail screens).
- A whole missing flow: production's category grid has a two-level Grand →
  Parent hierarchy with its own left/right picker UI; this app's categories
  were always a single flat list.
- The bottom nav didn't match production's: it showed Cart where production
  shows Post, and had no Cart icon anywhere else once that slot was fixed.

## How it works

### Text truncation and overlap

- **District/Thana dropdowns** (`widgets/location_filter_row.dart`): the
  dropdown's own padding, icon, and font size left too little room for
  "Select Current District" at the field width this app uses. Tightened the
  container padding (12→8px), shrank the dropdown's arrow icon, and reduced
  hint/item font size (13→11.5px) until the full hint text fits without an
  ellipsis.
- **Product-type row** (`widgets/grand_category_icons_row.dart`): each of
  the 5 items (Used Mall, Village Product, …) sized itself to its own label
  with no shared width, so on a real device the labels could run into each
  other. Wrapped each item in `Expanded` so all 5 get an equal, non-colliding
  share of the row, and let 2-word labels wrap onto a second line
  (`maxLines: 2`, centered, 10.5→9.5px) instead of clipping.
- **"{N} Available" / "Short By" row** (`widgets/listing_feed.dart`), shared
  by Home's feed, category listings, and search results: neither side had a
  width limit, so a long category name or a long sort selection (e.g.
  "Price: Low to High") could overflow into the other. Gave the count side
  `Expanded` with an ellipsis, and the sort dropdown a `selectedItemBuilder`
  that shows a shorter label ("Price: Low-High") once selected while the
  dropdown menu itself still spells it out in full.

### Spacing and visuals

- **Hero banner** (`widgets/promo_banner_section.dart`): production's mobile
  banner image is 1400×400 (measured directly from the live site, aspect
  ratio 3.5) — much shorter relative to its width than this app's previous
  16:7 (≈2.3) placeholder. Changed both the loading skeleton and the real
  banner to `aspectRatio: 3.5`.
- **Category grid** (`widgets/categories_section.dart`,
  `widgets/category_tile.dart`): production's tiles sit on `#F7F7F7` with
  real gaps between them (`col-3 p-1`); this app's tiles were almost
  touching (2px gaps) on a slightly darker `#F2F3F2`. Matched the color and
  widened the gaps to 8–10px. The "show more" chevron also became a small
  floating circular button (white, elevation 2) instead of a full-width
  `IconButton` row, closer to production's own floating chevron.
- **Branding** (`core/widgets/app_shell.dart`): restyled the top-bar
  wordmark as a two-tone "e" + "goola" (green/black, bold) with a leaf icon,
  closer to production's actual logo's look, until a real logo image is
  provided — at which point this should become an `Image`, not more text
  styling.
- **Header-to-content spacing** (every bare-`AppBar` screen added in Phase
  8): set `toolbarHeight: 40` (down from the default 56) on all of them —
  category listing, service/listing detail, Hire, Favourites, Checkout, the
  4 auth screens, Edit/Change Password, and Post a Project — so the back
  button bar takes up less vertical space before the page's own content
  starts, matching production's tighter mobile spacing without removing the
  back button Phase 8 added.

### Category hierarchy + two-pane navigator (the new feature)

Production's real category data is a 3-level tree (`GrandCategory` →
`ParentCategory` → `ChildCategory`, confirmed in `webapp/app/Model/`), and
its category browser (`common/productCategory.blade.php`) is a two-pane
picker: a left column of sibling categories, and a right column showing
whichever one is selected's children — confirmed live via the page's own
`menuFunc()` JS, which AJAX-swaps the right column when a different left-side
category is tapped. This app's `ServiceCategory` had no hierarchy at all —
every category was a leaf.

- **`domain/service_category.dart`**: added an optional `parentId` — `null`
  for a top-level (grand) category, or the owning category's `id` for a
  subcategory.
- **`data/mock_catalog_repository.dart`**: added a `_serviceChildCategories`
  list giving 6 of the 22 existing service categories (Repair, Cleaning,
  Installations, Art & Design, Health Care, IT & Tech) 2–3 subcategories
  each — enough to exercise the new picker without hand-seeding all 22
  real child lists, which the mock-data-only scope doesn't call for. The
  rest stay leaf categories on purpose, same as several of production's own
  grand categories (e.g. "Travel Agency") — tapping those still skips
  straight to the listing feed. Added `childrenOf`, `hasChildren`, and
  `siblingsOf` static helpers (mirroring the existing `findCategory`/
  `kindOfCategory` pattern) that the UI calls synchronously, since this is
  all static in-memory data.
- **New screen, `presentation/category_navigation_screen.dart`**: a left
  column (`siblingsOf` the entry category — all top-level categories if
  entering at the grand level, or the fellow children under one parent if
  entering deeper) and a right column (`childrenOf` whichever left item is
  currently selected). Tapping a left item just updates the selection and
  re-renders the right column in place. Tapping a right item that itself has
  children pushes another instance of this same screen one level deeper (its
  children become the new left column); tapping one with no children opens
  the listing feed directly. If a left-side selection happens to have no
  children at all (e.g. tapping "Travel Agency" while this screen is open),
  the right column shows a small "no further subcategories" message with a
  button straight to its listings, instead of silently going blank.
- **Every entry point** — the Home category grid, the Category bottom-sheet
  drawer, and (transitively) the bottom-nav Category button that opens that
  drawer — now checks `MockCatalogRepository.hasChildren(id)` before
  deciding where to push: `/category-nav/:id` (this new screen) if it has
  children, `/category/:id` (the existing listing feed) if it doesn't. This
  matches the requirement that a leaf category opens the listing page
  directly regardless of which entry point was used.

### Bottom nav restructure

Production's bottom nav is always Home / Message / Category / Post / My
Egoola — Cart isn't there; it's an icon in the top bar next to the
notification bell (`core/widgets/app_shell.dart`):

- Cart is still a real `StatefulShellRoute` branch (branch index 2, same as
  before — Checkout still nests under it, and switching to it still
  preserves its own scroll/navigation state), it's just reached by tapping
  the new cart icon in `_TopBar` (`navigationShell.goBranch(2)`) instead of a
  bottom-nav button. The icon carries the same red count badge the
  notification bell already had, driven by `cartItemsProvider.length`.
- The bottom nav's 4th button is now "Post" instead of "Cart". Production's
  own "Post" opens a *seller's* create-a-listing form — this app
  deliberately has no seller role at all (Phase 7 removed the last of it, on
  purpose, since selling is being split into its own separate app), so
  "Post" here opens the one posting flow a buyer actually has instead: Post
  a Project (`/profile/projects/post`), reusing the exact screen the
  Projects board's own "Post a Project" button already opens. This is a
  deliberate interpretation, not a literal copy of production's target,
  because the literal target doesn't exist in a buyer-only app.

## Complete list of files touched this phase

**Edited:**
- `lib/features/catalog/presentation/widgets/location_filter_row.dart` — dropdown truncation fix
- `lib/features/home/presentation/widgets/grand_category_icons_row.dart` — product-type row overlap fix
- `lib/features/catalog/presentation/widgets/listing_feed.dart` — count/sort row overlap fix
- `lib/features/home/presentation/widgets/promo_banner_section.dart` — banner aspect ratio
- `lib/features/home/presentation/widgets/categories_section.dart` — grid spacing + arrow button; now branches on `hasChildren`
- `lib/features/catalog/presentation/widgets/category_tile.dart` — tile background color; exposed `iconForCategory`
- `lib/features/catalog/presentation/widgets/category_drawer.dart` — now branches on `hasChildren`
- `lib/core/widgets/app_shell.dart` — branding, bottom nav restructure, header cart icon
- `lib/features/catalog/presentation/category_listing_screen.dart` — `toolbarHeight: 40`
- `lib/features/catalog/presentation/service_detail_screen.dart` — `toolbarHeight: 40`
- `lib/features/catalog/presentation/listing_detail_screen.dart` — `toolbarHeight: 40`
- `lib/features/hiring/presentation/hire_screen.dart` — `toolbarHeight: 40`
- `lib/features/engagement/presentation/favourites_screen.dart` — `toolbarHeight: 40`
- `lib/features/cart/presentation/checkout_screen.dart` — `toolbarHeight: 40`
- `lib/features/projects/presentation/post_project_screen.dart` — `toolbarHeight: 40`
- `lib/features/profile/presentation/edit_profile_screen.dart` — `toolbarHeight: 40`
- `lib/features/auth/presentation/{sign_up_screen,sign_in_screen,forgot_password_screen,change_password_screen}.dart` — `toolbarHeight: 40`
- `lib/features/catalog/domain/service_category.dart` — added `parentId`
- `lib/features/catalog/data/mock_catalog_repository.dart` — child-category seed data + hierarchy helpers
- `lib/features/catalog/data/catalog_providers.dart` — `categorySiblingsProvider`, `categoryChildrenProvider`
- `lib/core/router/app_router.dart` — `/category-nav/:categoryId` route

**New:**
- `lib/features/catalog/presentation/category_navigation_screen.dart` — the two-pane subcategory picker

## Testing performed

- `flutter analyze` — clean.
- Emulator pass: Home (banner, product-type row, category grid, listing
  feed header) in both portrait states; tapping a leaf category (e.g.
  "Travel Agency") goes straight to its listing feed; tapping a category
  with subcategories (e.g. "Repair Service") opens the two-pane picker,
  switching the left selection updates the right column live, tapping a
  subcategory opens its listing feed; the Category bottom-sheet drawer
  follows the same branching; the header cart icon opens the Cart tab and
  shows the right badge count; the bottom nav's Post button opens Post a
  Project; back navigation (Phase 8) still works on every changed screen.

## Known simplifications

- Only 6 of the 22 service categories were given subcategories, and no
  product category was — enough to exercise the picker and the leaf/no-leaf
  branching correctly without hand-authoring a full 3-level tree no other
  part of this mock-data app needs.
- The real Egoola logo image wasn't available this phase; the top bar uses a
  styled text/icon placeholder instead, to be swapped for an `Image` once
  the asset is provided.
- "Post" opens Post a Project rather than production's literal seller
  create-listing target, since that target doesn't exist in this buyer-only
  app — see "Bottom nav restructure" above.
