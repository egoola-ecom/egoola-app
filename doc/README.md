# Landing Page — A Beginner-Friendly Walkthrough

This guide explains the buyer app's landing page (`HomeScreen`) widget by
widget, in plain language. It's written for someone learning Flutter for the
first time through this project — so before diving into the specific
widgets, the first section explains the general Flutter ideas you'll see
repeated everywhere below. If a word feels unfamiliar later in the doc,
it's probably explained in that first section or in the glossary at the very
end.

---

## Part 1 — Flutter basics you need before reading further

### Everything on screen is a "widget"

In Flutter, there's no separate idea of "HTML" vs "CSS" vs "JavaScript
component." Text, buttons, images, spacing, colors, even an invisible
box used only to create a gap — all of it is a **widget**. A screen is
just one giant widget made of hundreds of small widgets nested inside each
other, like Lego bricks snapped together.

Every widget is a Dart **class**. Every widget has a method called
**`build()`**. Flutter calls `build()` whenever it needs to draw (or redraw)
that widget, and inside `build()` you describe what it should look like —
by returning *more* widgets. That's why Flutter code looks like deeply
nested trees of `Widget(child: Widget(child: Widget(...)))`.

### The two kinds of widgets you'll see in this app

- **`StatelessWidget`** — a widget that never changes on its own. You give
  it some data when you create it, it draws that data, and it stays exactly
  like that until something *outside* it rebuilds it with different data.
  Most widgets in this app are this kind — e.g. `SectionHeader` just shows
  whatever title text you pass in; it has no memory of its own.
- **`StatefulWidget`** — a widget that *can* change while the app is
  running, because it keeps a small piece of private memory called
  "state." The only example in this landing page is the little heart
  (favorite) icon on a listing card — it remembers whether you've tapped it,
  so it can flip between an outline heart and a filled-in red heart.

### The layout widgets — how things are arranged on screen

Think of these as your arrangement tools:

| Widget | What it does | Everyday analogy |
|---|---|---|
| `Column` | Stacks its children **vertically** (top to bottom) | A vertical stack of boxes |
| `Row` | Stacks its children **horizontally** (left to right) | Books side by side on a shelf |
| `ListView` | Like a `Column`/`Row`, but **scrollable**, and fine with very long lists | An infinitely-tall column you can scroll through |
| `GridView` | Arranges children in a grid (rows *and* columns), scrollable | A photo gallery grid |
| `SizedBox` | An invisible box with a fixed width/height | An empty spacer, or a box that pins something to an exact size |
| `Padding` | Adds empty space *around* a widget | CSS `margin`/`padding` |
| `Stack` | Layers widgets **on top of** each other instead of beside each other | Sticky notes piled on a desk |
| `Expanded` | Inside a `Row`/`Column`, says "give this child all the leftover space" | A flexible spring that fills the gap |

You'll see all of these used constantly below — once you can read this
table, you can already guess what most layout code in this project does.

### Riverpod — how this app manages and fetches data

Riverpod is a separate package (not built into Flutter itself) this app
uses to hold data that:
1. Doesn't belong to just one single widget, and
2. Might take time to arrive (like data from a server).

Here are the four pieces you'll keep running into:

- **`Provider`** — imagine a small vending machine that always has exactly
  one thing in it (an object, a value, a service). A widget doesn't create
  that thing itself — it just asks the `Provider` for it. This app's
  `catalogRepositoryProvider` is one: it hands out "the object that knows
  how to fetch categories and listings."
- **`FutureProvider`** — a `Provider` whose value isn't ready immediately —
  it has to be *fetched* first (in real life: an API call over the
  internet; in this app: a fake 400-millisecond delay to imitate that).
  While it's fetching, it reports "still loading." Once it's done, it
  reports either the real data, or an error if something went wrong.
- **`ConsumerWidget`** — a special version of `StatelessWidget` that's
  allowed to read from Providers. A plain `StatelessWidget` cannot do this
  — it has no way to "ask the vending machine" for anything.
- **`WidgetRef ref`** — every `ConsumerWidget.build(context, ref)` is handed
  this `ref` object. It's your remote control for talking to Providers.
  **`ref.watch(someProvider)`** means: *"give me this Provider's current
  value right now, and automatically re-run my `build()` again later if
  that value ever changes."*

### `AsyncValue` and `.when(...)` — handling "still loading" gracefully

A `FutureProvider` doesn't hand you the raw list of categories directly —
it wraps it in something called an `AsyncValue`, which can be in exactly
one of three states at any moment:

1. **`loading`** — the fetch hasn't finished yet.
2. **`data`** — the fetch succeeded; here's the real value.
3. **`error`** — the fetch failed; here's what went wrong.

`.when(loading: ..., data: (value) => ..., error: (err, stack) => ...)` is
the standard way to say, in one place, *"here's exactly what to draw for
each of those three situations."* You'll see this pattern in every section
below that shows real data.

With those ideas in hand, the rest of this document should read much more
like plain English.

---

## Part 2 — The big picture

**[`HomeScreen`](../lib/features/home/presentation/home_screen.dart)** is
the entire landing page. Its `build()` method is short on purpose — its
only job is to list the sections, in order, inside a `ListView` (so the
whole page scrolls). It doesn't hold any data itself; it just says "draw
these seven things, one after another":

```
HomeScreen
 ├─ HeroSection            (the green banner at the top)
 ├─ CategoriesSection      ──► CategoryTile / CategoryTileSkeleton
 ├─ FeaturedSection        ──► ListingCard / ListingCardSkeleton
 ├─ TrendingSection        ──► ListingCard / ListingCardSkeleton
 ├─ HowItWorksSection      (the 4-step "Search → Compare → ..." explainer)
 ├─ PromoCtaSection        (the "Have a skill or shop to offer?" banner)
 └─ AppFooter              (the dark footer at the very bottom)
```

Each of those seven names is its own widget, living in its own file, so
each piece of the page can be read (and changed) on its own without
scrolling through one giant file.

---

## Part 3 — Each section, explained

Three of the seven sections show real (mock) data and are `ConsumerWidget`s
— they use Riverpod to fetch and watch data, as explained in Part 1. The
other four are plain `StatelessWidget`s with content that's simply written
directly into the code (no fetching involved).

### `HeroSection` — the green banner
**[hero_section.dart](../lib/features/home/presentation/widgets/hero_section.dart)**

This is everything inside the green rounded box at the top: the "Egoola"
logo text, the notification/orders icon buttons, the tagline, the search
box, the "Delivering to Dhaka" location chip, and the two big buttons
("Browse Services" / "Become a Seller"). It's a plain `StatelessWidget` —
none of this content comes from a Provider, it's simply typed directly into
the widget. None of the buttons are wired to real screens yet, so tapping
any of them just pops up a small "coming soon" message (a `SnackBar`).

### `CategoriesSection` — the row of category icons
**[categories_section.dart](../lib/features/home/presentation/widgets/categories_section.dart)**

This is a `ConsumerWidget`, so it's allowed to use `ref.watch(...)`. It
watches `categoriesProvider`. Depending on that `AsyncValue`'s state:
- **loading** → it draws several `CategoryTileSkeleton` widgets (gray
  pulsing placeholders, so the user sees *something* immediately).
- **data** → it loops over the real list of categories and draws one
  `CategoryTile` per category.
- **error** → it shows a plain "Could not load categories." message.

The whole row sits inside a `SizedBox` with a fixed height, and scrolls
sideways (`ListView` with `scrollDirection: Axis.horizontal`) so any number
of categories fits without needing multiple rows.

### `FeaturedSection` — the "Featured Services" row
**[featured_section.dart](../lib/features/home/presentation/widgets/featured_section.dart)**

Same idea as `CategoriesSection`, but it watches `featuredListingsProvider`
instead, and draws `ListingCard` widgets (or `ListingCardSkeleton`s while
loading) in a horizontally-scrolling row.

### `TrendingSection` — the "Trending Near You" grid
**[trending_section.dart](../lib/features/home/presentation/widgets/trending_section.dart)**

Watches `trendingListingsProvider`. It uses the *exact same* `ListingCard`
widget as `FeaturedSection` — the only difference is the container around
it: instead of one scrolling row, this one arranges cards into a
two-row `GridView` that scrolls sideways. Same card, different arrangement.

### `HowItWorksSection`, `PromoCtaSection`, `AppFooter`
**[how_it_works_section.dart](../lib/features/home/presentation/widgets/how_it_works_section.dart)**,
**[promo_cta_section.dart](../lib/features/home/presentation/widgets/promo_cta_section.dart)**,
**[app_footer.dart](../lib/features/home/presentation/widgets/app_footer.dart)**

All three are plain `StatelessWidget`s with hand-written content (the four
steps, the banner text, the footer links). None of them talk to a Provider
— there's simply no async data involved, so there's nothing to watch or
wait for.

---

## Part 4 — Following one piece of data from start to finish

This is the same journey for Categories, Featured, and Trending — just
swap the names. Here it is spelled out step by step for Categories:

**Step 1 — the data starts out as a plain list, written by hand.**
**[`MockCatalogRepository`](../lib/features/catalog/data/mock_catalog_repository.dart)**
is just a Dart class holding a hard-coded list of `ServiceCategory`
objects (10 of them: Repair, Cleaning, Art & Design, ...). Its method
`fetchCategories()` waits 400 milliseconds (to *pretend* it's calling a
real server) and then returns that list.

**Step 2 — it promises to follow a contract.**
**[`CatalogRepository`](../lib/features/catalog/data/catalog_repository.dart)**
is an *abstract class* — think of it as a contract/checklist, not a real
object. It says "anything that wants to supply catalog data MUST have a
`fetchCategories()` method." `MockCatalogRepository` is one thing that
fulfills that contract. Later, a real `ApiCatalogRepository` (that
actually calls `egoola-server` over the internet) could fulfill the exact
same contract — and nothing else in the app would need to change, because
everything else only ever talks to the *contract*, never to
`MockCatalogRepository` by name.

**Step 3 — a Provider hands out whichever repository we're using.**
**[`catalogRepositoryProvider`](../lib/features/catalog/data/catalog_providers.dart)**
is the one line in the whole app that decides "we're using
`MockCatalogRepository` right now." Swapping mock data for a real API
later means changing this one line.

**Step 4 — a `FutureProvider` wraps the fetch in loading/data/error.**
**`categoriesProvider`** calls `catalogRepositoryProvider`'s
`fetchCategories()` and wraps the result as an `AsyncValue` (loading →
data, or loading → error).

**Step 5 — the section widget watches it and reacts.**
`CategoriesSection.build()` calls `ref.watch(categoriesProvider)` and uses
`.when(...)` to decide what to draw right now.

**Step 6 — each item becomes one small widget on screen.**
For every `ServiceCategory` in the list, `CategoriesSection` creates one
`CategoryTile(category: ...)` — the actual icon + label the user taps.

```
MockCatalogRepository  →  CatalogRepository  →  catalogRepositoryProvider
        (the data)          (the contract)         (which one we're using)
                                                            │
                                                            ▼
                                                  categoriesProvider
                                            (adds loading/data/error wrapper)
                                                            │
                                              ref.watch(categoriesProvider)
                                                            ▼
                                                   CategoriesSection
                                                    (decides what to draw)
                                                            │
                                              one CategoryTile per category
                                                            ▼
                                              what you actually see on screen
```

The section widget is the *only* thing in this chain that knows Riverpod
exists. `CategoryTile` itself is completely "dumb" — it just takes one
`ServiceCategory` object and draws it. It has no idea where that object
came from, and it doesn't need to.

---

## Part 5 — The small, reusable pieces

These are the widgets at the very bottom of the tree — the ones that
actually draw pixels, rather than arranging other widgets.

| Widget | Lives in | What it draws |
|---|---|---|
| [`CategoryTile`](../lib/features/catalog/presentation/widgets/category_tile.dart) | `catalog/presentation/widgets/` | One category: a colored square with an icon inside, plus the category name underneath. The icon and color are looked up from the category's `iconKey` text (e.g. `"repair"` → wrench icon, blue tint) using a small lookup table inside the file. |
| [`CategoryTileSkeleton`](../lib/features/catalog/presentation/widgets/category_tile.dart) | same file | The "loading" stand-in for `CategoryTile` — same size and shape, but built from plain gray `SkeletonBox`es instead of a real icon/text. Shown only while data is still loading. |
| [`ListingCard`](../lib/features/catalog/presentation/widgets/listing_card.dart) | `catalog/presentation/widgets/` | One listing: photo, a tap-able heart/favorite icon (this is the one `StatefulWidget` in the bunch — it remembers if you tapped it), title, seller's name, star rating, review count, and price. Used by both `FeaturedSection` and `TrendingSection`. |
| [`ListingCardSkeleton`](../lib/features/catalog/presentation/widgets/listing_card.dart) | same file | The "loading" stand-in for `ListingCard`, built with the same padding/sizes so it takes up exactly the same space as the real card. |
| [`SkeletonBox`](../lib/core/widgets/skeleton_box.dart) | `core/widgets/` | The simplest widget in the app: one gently-pulsing gray rectangle. `CategoryTileSkeleton` and `ListingCardSkeleton` are just a few `SkeletonBox`es arranged to look like the real widget's outline. |
| [`SectionHeader`](../lib/core/widgets/section_header.dart) | `core/widgets/` | The "Title" + small gray subtitle + optional green "See all" button, reused at the top of Categories, Featured, and Trending so they all look consistent. |
| [`ResponsiveCenter`](../lib/core/widgets/responsive_center.dart) | `core/widgets/` | Keeps content from stretching edge-to-edge on a wide tablet/desktop screen — it centers its child and caps its width. Every section uses this so the page looks good at any screen size. |
| [`AppNetworkImage`](../lib/core/widgets/app_network_image.dart) | `core/widgets/` | Loads a listing's photo from the internet, shows a plain gray box while it's downloading, and shows a small "broken image" icon instead of crashing if the download fails. |

---

## Part 6 — The data itself (no Flutter involved at all)

These two files describe *what a category/listing looks like as data* —
they contain zero Flutter code (no `Widget`, no `build()`, nothing):

- [`ServiceCategory`](../lib/features/catalog/domain/service_category.dart)
  — `{ id, name, iconKey }`
- [`Listing`](../lib/features/catalog/domain/listing.dart) — `{ id, title,
  sellerName, imageUrl, price, rating, reviewCount, isFeatured, isTrending }`

This is intentional: these classes describe *data*, not *screens*, so they
would look exactly the same whether the data came from this app's mock
list or from a real JSON response returned by `egoola-server`.

---

## Part 7 — Why the loading placeholders are a fixed size

You might notice `CategoriesSection`, `FeaturedSection`, and
`TrendingSection` all reserve an exact pixel height for their content
(via a `SizedBox`) *before* they even know how much data is coming. This
is on purpose: the skeleton widgets are built to be the same size as the
real content, so the moment loading finishes and real data replaces the
skeletons, nothing on the page changes size or jumps around. It's a small
detail, but it's the difference between a page that feels stable and one
that visibly "jumps" while it loads.

---

## Glossary — quick lookup for terms used above

| Term | Meaning |
|---|---|
| **Widget** | Any piece of UI in Flutter — text, a button, spacing, a whole screen. Everything is a widget. |
| **`build()`** | The method every widget has, where you describe what it should look like (by returning more widgets). |
| **`StatelessWidget`** | A widget with no memory of its own — same input always draws the same output. |
| **`StatefulWidget`** | A widget that can remember something and redraw itself when that something changes. |
| **`Column` / `Row`** | Stack widgets vertically / horizontally. |
| **`ListView` / `GridView`** | A scrollable list / a scrollable grid. |
| **`SizedBox`** | An invisible box used to force a size or add empty space. |
| **`Provider`** | An object that hands out one piece of data/service to whichever widget asks for it. |
| **`FutureProvider`** | A `Provider` whose value takes time to arrive, and reports loading/data/error while it does. |
| **`ConsumerWidget`** | A widget allowed to read from Providers (via `ref`). |
| **`ref.watch(...)`** | "Give me this Provider's value, and rebuild me automatically if it changes." |
| **`AsyncValue`** | A wrapper around a value that can be `loading`, `data`, or `error`. |
| **`.when(...)`** | The way you say what to draw for each of `loading` / `data` / `error`. |
| **Repository** | A class whose job is to fetch data from *somewhere* (mock data here, a real API later) and hand it back in a consistent shape. |
| **Abstract class / interface** | A contract that says "anything claiming to be this must have these methods" — without providing the actual implementation itself. |
| **Skeleton (UI term)** | A gray placeholder shape shown while real content is still loading. |
