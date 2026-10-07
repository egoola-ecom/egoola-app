# Phase 1 — Browse & Discovery

## What this phase does

This phase does two things at once:

1. **Fixes Home.** Phase 0 reused a landing page that had actually been
   designed earlier in the project, inspired by Egoola's marketing website
   (egoola.com's "pretty" homepage) rather than the real mobile app. Once
   this project switched to "copy the real mobile site exactly," that
   landing page turned out to be wrong in almost every section — wrong
   hero banner, a search box that doesn't exist on the real page, a
   Products/Services switch shown where the real site hides it, an
   invented footer, and more. This phase replaces all of it with sections
   that match the real, live mobile site, screen-shotted and checked
   side-by-side.
2. **Adds Browse & Discovery.** With Home now accurate, this phase adds
   the screens a buyer needs to actually find something: tapping into a
   category, searching, and opening a single listing to read its full
   details — for both of Egoola's two marketplaces (Services and
   Products).

## Why we need it

The project's instruction for this stage was explicit: *the app must match
the real Egoola mobile website exactly — same pages, same layout, same
navigation, same behavior — using mock data, with no redesigning and no
new ideas of our own.* Phase 0's Home tab did not meet that bar, because it
was built before the real mobile site had been inspected at all. Rather
than let that inaccurate foundation carry forward into every later phase,
this phase stops and corrects it first, then builds the next real piece of
the app (browsing and opening a listing) on top of the corrected version.

## How it works — and what changed from Phase 0

Here is the direct comparison, section by section. "Before" is what Phase 0
built; "After" is what the real production site actually shows there, and
what this phase changed it to.

| Section | Before (Phase 0) | After (Phase 1 — matches production) |
|---|---|---|
| Top bar | Drawn separately inside Home with a search icon and a cart icon | Moved onto the app shell itself (`AppShell`) so it's the *same* "egoola" logo + bell bar on every single screen — Home, Message, Cart, My Egoola, a listing's detail page, all of them — exactly like the real site, which draws this bar once around every page rather than per-page |
| Hero area | A green gradient banner with a headline ("Find trusted services & products near you"), a search box, a location row, and two CTA buttons | Removed entirely — none of this exists on the real site. Replaced with the real first section: a District/Thana filter row |
| Products/Services switch | A visible segmented button ("Products \| Services") sitting under the hero | Removed from view — the real site hides this control on mobile (its CSS is literally `display: none` there). Moving between the two marketplaces instead happens by tapping one of the 5 grand-category icons, exactly like production |
| Promotional banner | Didn't exist | Added — a single promo banner (pink "Beauty & Salon" for Services, green "Old Goods Buy & Sell" for Products), matching the real site's banner slot |
| Grand-category icons (Used Mall, Village Product, Retail Shop, Wholesale Shop, Brand Wall) | Didn't exist | Added as an always-visible row, matching production |
| Search box | Inside the hero, placeholder "Search services or products" | Moved to its own section below the grand-category icons, placeholder changed to "What are you looking for ...", matching production's wording and placement exactly |
| Category list | A horizontal scrolling rail of 10 made-up categories with colorful icon tiles | Replaced with a 4-column grid of the real category names (12 for Services, matching the real list exactly: Repair Service, Cleaning Service, Installations Service, Art & Design, Rent Service, Health Care, Engineering Service, Legal & Law, IT & Tech, Online Applications, Information & Consultancy, Writing & Translation), using plain gray cells instead of rainbow-tinted ones, with a "show more" arrow, matching production |
| "Featured"/"Trending" sections | Two made-up section names with generic cards | Replaced with "Top Seller" / "Top Buyer" (Services mode) or "New Arrivals" / "Globals" (Products mode) — the real section names, in the real two-column layout |
| Main listing feed | Didn't exist as a real grid | Added: the "*N* Services/Products Available" counter, a "Short By" sort dropdown, and a 2-column grid of listing cards — matching production |
| "How it works" / seller promo sections | Existed, made up | Removed entirely — neither exists on the real site |
| Listing card | Image, title, seller name, rating, price, one heart icon overlaying the photo | Redesigned to match production: seller avatar + name row, title, star rating, price, then a **Like / Order / Share** row directly on the card |
| Footer | Invented company blurb and link groups ("Company", "Legal", "For Sellers") | Rewritten to use the real footer word-for-word: "EGOOLA LIMITED", the "EASY I HELPFUL I BEING" tagline, the real social icons, the real "OUR SERVICES" and "OUR QUICK LINK" link columns, and the real copyright line |
| "My Egoola" tab content | An invented menu (Profile, My Orders, Favourites, Notifications, Become a Seller, Login) | Rewritten to match the real slide-in panel's content: a "Guest User" header, then **Account** (Sign in, Sign up, Favourite), **Tutorial** (How To Create Account, How To Get Service, How To Sell Service), and **Help & Support** (Help, About Us, Terms & Conditions) |

One thing was deliberately **not** changed to match production: the
bottom-nav **Category** button. While checking the real site's code, it
turned out that button is simply broken there — its tap handler is wired
up incorrectly and the panel it's supposed to open is a permanently empty
element, so tapping it on the real site does nothing at all. That's a bug
in production, not a design choice, so Phase 0's working sliding category
list was kept as-is rather than being made to replicate the bug.

### How browsing works

Finding something to buy or hire always follows the same shape, in both
marketplaces:

1. The buyer sees a **category** (either by scrolling Home's category
   grid, or by opening the Category drawer from the bottom nav).
2. Tapping a category opens the **category listing screen** — the same
   district/thana filters, the same "*N* Available" counter and sort
   dropdown, and the same 2-column card grid as Home, just pre-filtered to
   that one category.
3. Tapping a card — on Home, in a category, or in search results — opens
   that listing's **detail screen**. Services and Products get two
   different detail screens (see below), because production's own pages
   for them are laid out differently.
4. The buyer can also skip straight to step 3 by typing into the
   **search box**, which opens a dedicated search screen using that exact
   same card grid, filtered by whatever they typed.

### Two detail screens, because production has two shapes

- **Service detail** (`ServiceDetailScreen`): title, "Posted was: …", the
  seller's name with a "Contact Now" button, the price, Category/
  Sub-Category and District/Thana, a star rating, a "Service Description"
  paragraph, a green "Service Order" button, and a Reviews section at the
  bottom.
- **Product detail** (`ListingDetailScreen`): a "Product Information"
  label, a photo gallery with tappable thumbnails, the title, a shaded
  price box, Category/Sub Category, District/Thana, Payment Terms, a
  "Product Description" paragraph, and then Favourit/Share/Add To
  Cart/Start Order/Contact Supplier actions. This **one** screen handles
  all 5 product types (Used Mall, Village Product, Retail Shop, Wholesale
  Shop, Brand Wall) by reading whichever listing it's given — production
  draws nearly-identical markup for all five from 5 separate Blade
  templates; this app does the same job with one shared screen instead of
  five near-duplicate ones.

## Complete user flow

1. The buyer opens the app and lands on **Home**, which defaults to the
   **Services** marketplace (matching production's own default).
2. They see the district/thana filters, a promo banner, the 5
   grand-category icons, the search bar, the category grid, "Top
   Seller"/"Top Buyer", and the listing feed, in that order.
3. Tapping any of the 5 grand-category icons (Used Mall, Village Product,
   Retail Shop, Wholesale Shop, Brand Wall) switches Home into the
   **Products** marketplace — the banner, the category grid, and the feed
   all swap to product data, and the section labels change to "New
   Arrivals"/"Globals".
4. Tapping a category tile (on Home or in the Category drawer) opens that
   category's listing screen, filtered to just that category.
5. Tapping the search bar opens the search screen; typing a word and
   submitting shows every listing whose title contains it.
6. Tapping any card — on Home, in a category, or in search — opens that
   listing's detail screen (service or product, matching its type).
7. From a detail screen, the buyer can tap Like, Order/Start Order, Share,
   Add To Cart, Contact Now/Contact Supplier, or Service Order — every one
   of these shows a short "this arrives in Phase N" message for now, since
   the actual cart/order/chat logic behind them is built in later phases.
8. The bottom nav, the top bar, and the Category drawer behave exactly as
   they did in Phase 0, and are still reachable from every screen above.

---

## Screen-by-screen map: what you see → which widget draws it

### Home — top section (Services mode)

![Home top annotated](images/phase1/home_top_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Persistent top bar ("egoola" + bell) | `_TopBar` inside `AppShell` | [app_shell.dart](../lib/core/widgets/app_shell.dart) |
| 2 | District / Thana dropdowns | `LocationFilterRow` | [location_filter_row.dart](../lib/features/catalog/presentation/widgets/location_filter_row.dart) |
| 3 | Promo banner | `PromoBannerSection` | [promo_banner_section.dart](../lib/features/home/presentation/widgets/promo_banner_section.dart) |
| 4 | 5 grand-category icons | `GrandCategoryIconsRow` | [grand_category_icons_row.dart](../lib/features/home/presentation/widgets/grand_category_icons_row.dart) |
| 5 | "What are you looking for …" search box | `SearchBarSection` | [search_bar_section.dart](../lib/features/home/presentation/widgets/search_bar_section.dart) |
| 6 | Category grid (first rows shown) | `CategoriesSection` → `CategoryTile` | [categories_section.dart](../lib/features/home/presentation/widgets/categories_section.dart) · [category_tile.dart](../lib/features/catalog/presentation/widgets/category_tile.dart) |

### Home — feed section (scrolled down)

![Home feed annotated](images/phase1/home_feed_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 7 | Rest of the category grid + "show more" chevron | `CategoriesSection` | [categories_section.dart](../lib/features/home/presentation/widgets/categories_section.dart) |
| 8 | "Top Seller" / "Top Buyer" strip | `TopListsSection` | [top_lists_section.dart](../lib/features/home/presentation/widgets/top_lists_section.dart) |
| 9 | "*N* Services Available" + "Short By" | `ListingFeed` (header part) | [listing_feed.dart](../lib/features/catalog/presentation/widgets/listing_feed.dart) |
| 10 | The listing card grid | `ListingFeed` → `ListingCard` | [listing_feed.dart](../lib/features/catalog/presentation/widgets/listing_feed.dart) · [listing_card.dart](../lib/features/catalog/presentation/widgets/listing_card.dart) |

Tapping any of the 5 grand-category icons swaps the whole page (banner,
category grid, and feed) into **Products** mode — same widgets, different
data, via the `marketplaceModeProvider` described below.

### Service detail screen

![Service detail annotated](images/phase1/service_detail_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Persistent top bar | `_TopBar` inside `AppShell` | [app_shell.dart](../lib/core/widgets/app_shell.dart) |
| 2 | Title + "Posted was: …" | `Text` widgets inside `ServiceDetailScreen` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |
| 3 | Seller row + "Contact Now" | `Row` + `OutlinedButton` inside `ServiceDetailScreen` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |
| 4 | Price | `Text` inside `ServiceDetailScreen` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |
| 5 | Category/Sub-Category + District/Thana | `DetailSpecRow` (×2) | [detail_spec_row.dart](../lib/features/catalog/presentation/widgets/detail_spec_row.dart) |
| 6 | Star rating + review count | `Row` of `Icon`s inside `ServiceDetailScreen` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |
| 7 | "Service Description" + text | `Text` widgets inside `ServiceDetailScreen` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |
| 8 | "Service Order" button | `ElevatedButton` inside `ServiceDetailScreen` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |
| 9 | Reviews section | `Container` + `Text` inside `ServiceDetailScreen` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |

### Product detail screen

![Product detail annotated](images/phase1/product_detail_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Photo gallery + tappable thumbnails | `DetailImageGallery` | [detail_image_gallery.dart](../lib/features/catalog/presentation/widgets/detail_image_gallery.dart) |
| 2 | Title | `Text` inside `ListingDetailScreen` | [listing_detail_screen.dart](../lib/features/catalog/presentation/listing_detail_screen.dart) |
| 3 | Price box | `Container` + `Row` inside `ListingDetailScreen` | [listing_detail_screen.dart](../lib/features/catalog/presentation/listing_detail_screen.dart) |
| 4 | Category/Sub Category, District/Thana, Payment Terms | `DetailSpecRow` (×3) | [detail_spec_row.dart](../lib/features/catalog/presentation/widgets/detail_spec_row.dart) |
| 5 | "Product Description" + text | `Text` widgets inside `ListingDetailScreen` | [listing_detail_screen.dart](../lib/features/catalog/presentation/listing_detail_screen.dart) |
| 6 | Favourit / Share / Add To Cart / Start Order / Contact Supplier | `OutlinedButton`/`ElevatedButton` row inside `ListingDetailScreen` | [listing_detail_screen.dart](../lib/features/catalog/presentation/listing_detail_screen.dart) |

### Category listing screen

![Category listing annotated](images/phase1/category_listing_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | District / Thana dropdowns (same widget as Home) | `LocationFilterRow` | [location_filter_row.dart](../lib/features/catalog/presentation/widgets/location_filter_row.dart) |
| 2 | "*N* Products Available" + "Short By" | `ListingFeed` (header part) | [listing_feed.dart](../lib/features/catalog/presentation/widgets/listing_feed.dart) |
| 3 | Filtered listing card(s) | `ListingFeed` → `ListingCard` | [listing_feed.dart](../lib/features/catalog/presentation/widgets/listing_feed.dart) · [listing_card.dart](../lib/features/catalog/presentation/widgets/listing_card.dart) |

### Search screen

![Search results annotated](images/phase1/search_results_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Search text field | `TextField` inside `SearchScreen` | [search_screen.dart](../lib/features/catalog/presentation/search_screen.dart) |
| 2 | "*N* Results Available" + "Short By" | `ListingFeed` (header part, reused) | [listing_feed.dart](../lib/features/catalog/presentation/widgets/listing_feed.dart) |
| 3 | Matching listing card(s) | `ListingFeed` → `ListingCard` | [listing_feed.dart](../lib/features/catalog/presentation/widgets/listing_feed.dart) · [listing_card.dart](../lib/features/catalog/presentation/widgets/listing_card.dart) |

---

## The widget trees

**Home tab (`/`):**

```
HomeScreen                                 features/home/presentation/home_screen.dart
└─ Scaffold
   └─ ListView
      ├─ LocationFilterRow            catalog/presentation/widgets/location_filter_row.dart   [box 2]
      ├─ PromoBannerSection           home/presentation/widgets/promo_banner_section.dart      [box 3]
      ├─ GrandCategoryIconsRow        home/presentation/widgets/grand_category_icons_row.dart  [box 4]
      ├─ SearchBarSection             home/presentation/widgets/search_bar_section.dart        [box 5]
      ├─ CategoriesSection            home/presentation/widgets/categories_section.dart         [box 6/7]
      │  └─ GridView of CategoryTile / CategoryTileSkeleton
      ├─ TopListsSection              home/presentation/widgets/top_lists_section.dart          [box 8]
      │  └─ 2× _TopListColumn → horizontal ListView of _MiniCard
      ├─ ListingFeed                  catalog/presentation/widgets/listing_feed.dart            [box 9/10]
      │  └─ GridView of ListingCard / ListingCardSkeleton
      └─ AppFooter                    home/presentation/widgets/app_footer.dart
```

**Service detail (`/service/:listingId`):**

```
ServiceDetailScreen                        features/catalog/presentation/service_detail_screen.dart
└─ Scaffold
   └─ ListView
      ├─ DetailImageGallery
      └─ Column
         ├─ Text (title) + Text ("Posted was")                 [box 2]
         ├─ Row (seller avatar, name, "Contact Now")           [box 3]
         ├─ Text (price)                                       [box 4]
         ├─ DetailSpecRow (Category / Sub-Category)            [box 5]
         ├─ DetailSpecRow (District / Thana)                   [box 5]
         ├─ Row of star Icons + review count                   [box 6]
         ├─ Text ("Service Description") + Text (description)  [box 7]
         ├─ ElevatedButton ("Service Order")                   [box 8]
         └─ Container (Reviews)                                [box 9]
```

**Product detail (`/listing/:listingId`):**

```
ListingDetailScreen                        features/catalog/presentation/listing_detail_screen.dart
└─ Scaffold
   └─ ListView
      ├─ Text ("Product Information")
      ├─ DetailImageGallery                                    [box 1]
      └─ Column
         ├─ Text (title)                                       [box 2]
         ├─ Container (price box)                               [box 3]
         ├─ DetailSpecRow (Category / Sub Category)             [box 4]
         ├─ DetailSpecRow (District / Thana)                    [box 4]
         ├─ DetailSpecRow (Payment Terms)                       [box 4]
         ├─ Text ("Product Description") + Text (description)   [box 5]
         └─ Wrap/Row of action buttons                          [box 6]
```

**Category listing (`/category/:categoryId`):**

```
CategoryListingScreen                      features/catalog/presentation/category_listing_screen.dart
└─ Scaffold
   └─ ListView
      ├─ LocationFilterRow                                      [box 1]
      └─ ListingFeed (filtered by categoryId)                   [box 2/3]
```

**Search (`/search`):**

```
SearchScreen                               features/catalog/presentation/search_screen.dart
└─ Scaffold
   └─ Column
      ├─ TextField (search box)                                 [box 1]
      └─ ListingFeed (filtered by query)                        [box 2/3]
```

---

## Routes

All four new screens are nested *under* Home's own route (`/`) rather than
declared as separate top-level routes. That keeps them inside the same
branch navigator Home lives in, so `AppShell`'s top bar and bottom nav stay
visible the whole time — exactly like production, where the bottom nav is
still there on a single-listing page.

| Path | Screen | Opened from |
|---|---|---|
| `/` | `HomeScreen` | App launch, Home tab |
| `/category/:categoryId` | `CategoryListingScreen` | A category tile on Home, or a row in the Category drawer |
| `/search` or `/search?q=...` | `SearchScreen` | Home's search bar |
| `/listing/:listingId` | `ListingDetailScreen` | A product card (Home, category, or search) |
| `/service/:listingId` | `ServiceDetailScreen` | A service card (Home, category, or search) |

## How the different parts are connected

- `marketplaceModeProvider` (unchanged mechanism from Phase 0, now actually
  used) decides whether `ListingKind.service` or `ListingKind.product` data
  loads everywhere on Home. Tapping a grand-category icon is the only way
  to set it to Products; opening Home fresh resets it to Services, matching
  production's own default.
- `categoriesProvider`, `grandCategoriesProvider`, `bannersProvider`, and
  `listingsProvider` all read that same mode and ask `CatalogRepository`
  (still `MockCatalogRepository` for now) for the matching data.
- `categoryListingsProvider(categoryId)` and `searchResultsProvider(query)`
  are **family** providers — think of them as a vending machine with a
  slot for a parameter: ask for `categoryListingsProvider('repair')` and
  you get repair listings; ask for a different category id and you get a
  different list, without the screen needing to know how filtering works.
- `listingByIdProvider(id)` is what both detail screens use to load the one
  listing they're showing, by its id from the route.
- `ListingFeed` is intentionally the *same* widget used by Home, the
  category screen, and search — it doesn't know or care where its data
  came from, only that it was handed an `AsyncValue<List<Listing>>` and a
  label to show next to "Available". This is why Home's feed, a category's
  feed, and search results all look and sort identically.

## Testing performed

- `flutter analyze` — no issues.
- `flutter test` — the existing widget test passes (updated to look for
  the lowercase "egoola" wordmark now used in the shared top bar).
- Full manual walkthrough on the Android emulator (Pixel, API 35), compared
  screen-by-screen against the live `egoola.com` mobile site (375-wide
  viewport) and against the relevant Blade templates in `webapp`:
  - Home in Services mode — banner, grand-category icons, category grid,
    Top Seller/Buyer, feed, footer.
  - Switching to Products mode via a grand-category icon — banner,
    category grid, and New Arrivals/Globals all correctly swapped.
  - Category drawer → category listing screen, for both a Services
    category and a Products category.
  - Search, typing a query and confirming only matching listings return.
  - Opening a service listing from the feed → full `ServiceDetailScreen`.
  - Opening a product listing from the feed → full `ListingDetailScreen`,
    including tapping a thumbnail to change the main photo.
  - Back navigation from every pushed screen correctly returns to Home
    with its scroll position intact.
  - Message and My Egoola tabs re-checked against the shared top bar.
- **Bugs found and fixed during this testing pass** (none of these made it
  to a final build): a category-tile text overflow in the 4-column grid
  (tile padding/icon size reduced), a listing-card grid-height overflow
  (card's `childAspectRatio` adjusted), and a Like/Order/Share row
  overflowing its card's width by a fraction of a pixel (icon/font sizes
  and padding tightened, each action wrapped in `Flexible`).

## Known simplifications (mock-data-era, documented on purpose)

- The grand-category icon row highlights *all 5 icons* when Products mode
  is active, rather than only the one actually tapped — the app tracks
  "Products vs. Services," not "which of the 5 sections," since Phase 1's
  mock data doesn't model that extra distinction yet.
- The District/Thana filters are visual only; picking a district doesn't
  yet filter the listings shown (production itself resolves this through a
  real API call, which doesn't exist yet in this project).
- The Thana dropdown's options are a fixed 3-item placeholder list rather
  than the real per-district thana list.
- Product-specific spec fields production shows (Brand, Model, Color,
  Quantity, Purchase Date, Using Time) are not modeled — only Category,
  Sub Category, District, Thana, and Payment Terms are shown, since mock
  data for all those extra fields wasn't needed to prove the page layout.
- The promo banner is a solid gradient with text instead of a real
  photographic banner image, since banner images are admin-uploaded content
  with no backend to upload them to yet.
- "You may also like" (the related-products list on a product page) is
  left out on purpose — production itself hides it on mobile screens
  (a `d-none d-md-block` class), so leaving it out matches the real mobile
  page rather than being a cut corner.
