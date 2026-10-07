# Phase 0 — App Shell & Navigation Foundation

## What this phase does

This phase builds the "frame" of the app — the part that stays on screen no
matter where you are inside the app. Think of it like the frame of a house:
before you decide what furniture goes in each room, you build the walls,
the doors, and the hallway that connects every room together.

Specifically, this phase adds:

- A **bottom navigation bar** with 5 buttons: **Home**, **Message**,
  **Category**, **Cart**, and **My Egoola** — the same 5 buttons the real
  Egoola website shows on a phone.
- A **Category menu** that slides up from the bottom of the screen when you
  tap the Category button.
- A **Products / Services switch** at the top of the Home screen, because
  Egoola is really two marketplaces in one app: one for buying physical
  products, and one for hiring services (like a plumber or a tutor).
- Empty "starter" screens for Message, Cart, and My Egoola, so every button
  on the bottom bar actually takes you somewhere, even though those screens
  don't do much yet.

## Why we need it

Every screen we build after this phase — the cart, the checkout, the chat
with a seller, the order history — needs somewhere to "live" inside the
app, and a consistent way for the user to get back to it. If we built
individual screens first without this frame, we would have to go back and
rewire navigation every single time, and the risk of the app feeling
inconsistent (different screens behaving differently) would be much higher.

Building the frame first, and empty rooms behind each door, means every
later phase is just a matter of "filling in" one screen at a time, without
ever touching how the user gets there.

## How it works

Flutter (the toolkit this app is built with) calls everything you see on
screen a **widget** — a button is a widget, a block of text is a widget, an
entire screen is a widget made up of many smaller widgets. The app is one
big tree of these widgets, nested inside each other like Russian dolls.
Further down, this document shows that exact tree for every screen built in
this phase, so you can match anything you see on screen to the one widget
responsible for it.

For navigation (moving between screens), the app uses a tool called
**go_router**. You can think of go_router as a map of the app: it lists
every "address" (we call them routes) and which screen should be shown at
that address. For example, the address `/cart` shows the Cart screen.

This phase introduces a special kind of go_router setup called a
**"shell"**. A shell is a screen that wraps around other screens — in our
case, it's the bottom navigation bar. No matter which of the 4 main tabs
you're on (Home, Message, Cart, My Egoola), the bottom bar itself never
disappears or rebuilds; only the content above it changes. This is exactly
how the bottom bar behaves on the real Egoola website and in most apps you
already use.

The **Category** button is a little different on purpose, to match the real
site: tapping it doesn't take you to a new full screen. Instead it slides a
panel up from the bottom, floating on top of whatever tab you're already
on, and sliding back down when you tap a category or dismiss it. That's why
it's not one of the 4 "tabs" — it's a shortcut that can be opened from
anywhere.

## Complete user flow

1. The buyer opens the app and lands on the **Home** tab — this reuses the
   landing page sections (banner, categories, featured listings, trending
   listings, etc.) that were already built earlier.
2. Near the top of Home, the buyer sees a **Products / Services** switch.
   Tapping it changes which marketplace they're browsing (what it actually
   changes on screen comes in the next phase — for now it just remembers
   the choice).
3. At the bottom of the screen, the buyer sees 5 icons. Tapping **Message**
   or **Cart** or **My Egoola** switches to that tab, which currently shows
   a simple "nothing here yet" message explaining which later phase will
   fill it in.
4. Tapping **Category** slides up a panel listing all categories. Tapping a
   category closes the panel and shows a short "coming soon" message,
   since the actual category page is built in the next phase.
5. Switching tabs and switching back brings the buyer right back to where
   they left off on that tab — nothing resets.

---

## Screen-by-screen map: what you see → which widget draws it

This is the part to come back to whenever something on screen looks wrong.
Each screenshot below has numbered red boxes. Find the box nearest the
problem, look up its number in the table underneath, and that row tells you
the exact widget and file to open.

### Home tab

![Home screen annotated](images/phase0/home_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Top row: "Egoola" logo/title, notification bell, cart icon | `Row` + `_HeroIconButton` inside `HeroSection` | [hero_section.dart](../lib/features/home/presentation/widgets/hero_section.dart) |
| 2 | Headline "Find trusted services & products near you" | `Text` inside `HeroSection` | [hero_section.dart](../lib/features/home/presentation/widgets/hero_section.dart) |
| 3 | White search box | `TextField` inside `HeroSection` | [hero_section.dart](../lib/features/home/presentation/widgets/hero_section.dart) |
| 4 | "Delivering to Dhaka" row | `InkWell` + `Row` inside `HeroSection` | [hero_section.dart](../lib/features/home/presentation/widgets/hero_section.dart) |
| 5 | "Browse Services" / "Become a Seller" buttons | `Row` of `ElevatedButton`/`OutlinedButton` inside `HeroSection` | [hero_section.dart](../lib/features/home/presentation/widgets/hero_section.dart) |
| 6 | "Products / Services" switch | `MarketplaceToggle` (`SegmentedButton`) | [marketplace_toggle.dart](../lib/features/home/presentation/widgets/marketplace_toggle.dart) |
| 7 | "Browse Categories" title + subtitle | `SectionHeader` inside `CategoriesSection` | [section_header.dart](../lib/core/widgets/section_header.dart) · [categories_section.dart](../lib/features/home/presentation/widgets/categories_section.dart) |
| 8 | Row of category icons (Repair, Cleaning, …) | `CategoryTile` (or `CategoryTileSkeleton` while loading) inside `CategoriesSection` | [category_tile.dart](../lib/features/catalog/presentation/widgets/category_tile.dart) · [categories_section.dart](../lib/features/home/presentation/widgets/categories_section.dart) |
| 9 | "Featured Services" title, subtitle, "See all" | `SectionHeader` inside `FeaturedSection` | [section_header.dart](../lib/core/widgets/section_header.dart) · [featured_section.dart](../lib/features/home/presentation/widgets/featured_section.dart) |
| 10 | Row of featured listing cards | `ListingCard` (or `ListingCardSkeleton` while loading) inside `FeaturedSection` | [listing_card.dart](../lib/features/catalog/presentation/widgets/listing_card.dart) · [featured_section.dart](../lib/features/home/presentation/widgets/featured_section.dart) |
| 11 | Bottom navigation bar (all 5 tabs) | `AppShell`'s `_NavButton` row | [app_shell.dart](../lib/core/widgets/app_shell.dart) |

Further down the same Home tab (not visible in this screenshot without
scrolling) sit `TrendingSection`, `HowItWorksSection`, `PromoCtaSection`,
and `AppFooter` — one file each, same folder as the sections above.

### Category drawer (opens from the bottom-nav "Category" button)

![Category drawer annotated](images/phase0/category_drawer_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | "Browse Categories" sheet title | `Text` inside `_CategoryDrawerSheet` | [category_drawer.dart](../lib/features/catalog/presentation/widgets/category_drawer.dart) |
| 2 | The scrolling list of category rows (Repair, Cleaning, Art & Design, …) | `_CategoryRow` (built from `ListTile`) inside `_CategoryDrawerSheet` | [category_drawer.dart](../lib/features/catalog/presentation/widgets/category_drawer.dart) |

### Message tab

![Message screen annotated](images/phase0/message_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | "Message" title bar | `AppBar` inside `MessagesScreen` | [messages_screen.dart](../lib/features/messaging/presentation/messages_screen.dart) |
| 2 | Speech-bubble icon + "No conversations yet" text | `EmptyState` | [empty_state.dart](../lib/core/widgets/empty_state.dart) |
| 3 | Bottom navigation bar | `AppShell`'s `_NavButton` row | [app_shell.dart](../lib/core/widgets/app_shell.dart) |

### Cart tab

![Cart screen annotated](images/phase0/cart_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | "Cart" title bar | `AppBar` inside `CartScreen` | [cart_screen.dart](../lib/features/cart/presentation/cart_screen.dart) |
| 2 | Cart icon + "Your cart is empty" text | `EmptyState` | [empty_state.dart](../lib/core/widgets/empty_state.dart) |
| 3 | Bottom navigation bar | `AppShell`'s `_NavButton` row | [app_shell.dart](../lib/core/widgets/app_shell.dart) |

### My Egoola tab

![My Egoola screen annotated](images/phase0/profile_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | "My Egoola" title bar | `AppBar` inside `ProfileScreen` | [profile_screen.dart](../lib/features/profile/presentation/profile_screen.dart) |
| 2 | The menu list (Profile, My Orders, Favourites, Notifications, Become a Seller, Login/Register) | `ListTile` rows built from `_menuItems` inside `ProfileScreen` | [profile_screen.dart](../lib/features/profile/presentation/profile_screen.dart) |
| 3 | Bottom navigation bar | `AppShell`'s `_NavButton` row | [app_shell.dart](../lib/core/widgets/app_shell.dart) |

---

## The widget trees

A widget tree is just the "Russian doll" nesting written out as a list —
each line lives inside the line above it. The numbers in brackets match the
numbered boxes in the screenshots above.

Every screen below is itself nested inside `AppShell`, so start there:

```
AppShell                                   core/widgets/app_shell.dart
├─ body → whichever tab is currently open (see the 4 trees below)
└─ bottomNavigationBar
   └─ Row
      ├─ _NavButton "Home"                 → goBranch(0)            [box 11 / 3]
      ├─ _NavButton "Message"              → goBranch(1)            [box 11 / 3]
      ├─ _NavButton "Category"             → showCategoryDrawer()   [box 11 / 3]
      ├─ _NavButton "Cart"                 → goBranch(2)            [box 11 / 3]
      └─ _NavButton "My Egoola"            → goBranch(3)            [box 11 / 3]
```

**Home tab:**

```
HomeScreen                                 features/home/presentation/home_screen.dart
└─ Scaffold
   └─ SafeArea
      └─ ListView
         ├─ HeroSection                    widgets/hero_section.dart
         │  └─ DecoratedBox (green background)
         │     └─ ResponsiveCenter         core/widgets/responsive_center.dart
         │        └─ Column
         │           ├─ Row (logo, bell, cart icons)        [box 1]
         │           ├─ Text (headline)                     [box 2]
         │           ├─ Material → TextField (search box)   [box 3]
         │           ├─ InkWell (location row)               [box 4]
         │           └─ Row (CTA buttons)                    [box 5]
         ├─ MarketplaceToggle              widgets/marketplace_toggle.dart   [box 6]
         │  └─ ResponsiveCenter → SegmentedButton<MarketplaceMode>
         ├─ CategoriesSection              widgets/categories_section.dart
         │  ├─ ResponsiveCenter → SectionHeader              [box 7]
         │  └─ ResponsiveCenter → SizedBox → ListView.separated
         │     └─ CategoryTile (×N) / CategoryTileSkeleton   [box 8]
         ├─ FeaturedSection                widgets/featured_section.dart
         │  ├─ ResponsiveCenter → SectionHeader              [box 9]
         │  └─ SizedBox → ListView.separated
         │     └─ ListingCard (×N) / ListingCardSkeleton     [box 10]
         ├─ TrendingSection                widgets/trending_section.dart (below the fold)
         ├─ HowItWorksSection              widgets/how_it_works_section.dart (below the fold)
         ├─ PromoCtaSection                widgets/promo_cta_section.dart (below the fold)
         └─ AppFooter                      widgets/app_footer.dart (below the fold)
```

**Category drawer:**

```
showCategoryDrawer()                       features/catalog/presentation/widgets/category_drawer.dart
└─ _CategoryDrawerSheet
   └─ DraggableScrollableSheet
      └─ Column
         ├─ Text "Browse Categories"                         [box 1]
         ├─ Divider
         └─ Expanded → categoriesAsync.when(...)
            └─ ListView.separated
               └─ _CategoryRow (×N) → ListTile                [box 2]
```

**Message tab:**

```
MessagesScreen                             features/messaging/presentation/messages_screen.dart
└─ Scaffold
   ├─ AppBar "Message"                                        [box 1]
   └─ body → chatThreadsProvider.when(...)
      └─ EmptyState (icon + "No conversations yet")           [box 2]
```

**Cart tab:**

```
CartScreen                                 features/cart/presentation/cart_screen.dart
└─ Scaffold
   ├─ AppBar "Cart"                                            [box 1]
   └─ body → cartItemsProvider.when(...)
      └─ EmptyState (icon + "Your cart is empty")              [box 2]
```

**My Egoola tab:**

```
ProfileScreen                              features/profile/presentation/profile_screen.dart
└─ Scaffold
   ├─ AppBar "My Egoola"                                       [box 1]
   └─ body → ListView.separated
      └─ ListTile (×6: Profile, My Orders, Favourites,
                   Notifications, Become a Seller, Login/Register)   [box 2]
```

### How to use this when something breaks

1. Take a screenshot (or look at the device) and find which numbered region
   on the matching screen above is closest to the problem.
2. Look that number up in that screen's table to get the widget name and
   file.
3. Open that file. The widget tree for that screen shows you exactly which
   parent widgets wrap it, so you know what else might be affecting its
   size, color, or position (padding from a parent `Padding`, a color from
   a parent `DecoratedBox`, and so on).
4. If the problem is about data (wrong text, missing item, "stuck
   loading") rather than layout, check the **"How the different parts are
   connected"** section below — it explains which provider feeds that
   widget.

---

## Components/widgets used

| Name | What it is | What it's for |
|---|---|---|
| `AppShell` | A widget that wraps every tab | Draws the bottom navigation bar and decides what happens when each button is tapped |
| `AppRouter` (`app_router.dart`) | The app's "map" of addresses | Tells go_router which screen belongs to which address, and groups 4 of them behind `AppShell` |
| `HomeScreen` | The Home tab's screen | Shows the banner, the new Products/Services switch, and the existing catalog sections |
| `MarketplaceToggle` | The Products/Services switch | Lets the buyer pick which marketplace they're browsing |
| `MessagesScreen` | The Message tab's screen | Will later show the buyer's conversations with sellers; for now shows an empty-state message |
| `CartScreen` | The Cart tab's screen | Will later show items the buyer added to their cart; for now shows an empty-state message |
| `ProfileScreen` | The "My Egoola" tab's screen | A menu listing Profile, My Orders, Favourites, Notifications, Become a Seller, and Login — each one says which future phase builds it |
| `showCategoryDrawer` (in `category_drawer.dart`) | The sliding category panel | Lists every category so the buyer can jump into one |
| `EmptyState` | A small reusable "nothing here yet" message with an icon | Used by every screen above that doesn't have real content yet, so they all look and feel the same |
| `PlaceholderScreen` | A reusable "this isn't built yet" screen | A shortcut for screens that need nothing but a title and an `EmptyState` |

## How the different parts are connected

- `main.dart` starts the app and hands control to `app.dart`.
- `app.dart` asks `AppRouter` for the map of addresses and routes, and
  builds the app around it.
- `AppRouter` groups the Home, Message, Cart, and My Egoola screens
  together behind one `AppShell`. This means `AppShell`'s bottom bar is
  always there, and only the screen above it changes as the buyer taps
  between tabs.
- `AppShell`'s bottom bar has 5 buttons. Four of them (Home, Message, Cart,
  My Egoola) tell go_router to switch to that tab. The fifth (Category)
  doesn't touch go_router at all — it just opens `showCategoryDrawer` on
  top of the current tab.
- `MessagesScreen` and `CartScreen` ask a **provider** for their data (an
  empty list, for now). A provider is just a named "supplier" of data that
  a screen can ask for — think of it like a vending machine: the screen
  presses a button (reads the provider) and gets back whatever that
  provider currently holds, without needing to know how it's made. Later
  phases change what the vending machine hands out — the screen itself
  won't need to change at all.
  - `MessagesScreen` reads `chatThreadsProvider` → `ChatRepository` →
    `MockChatRepository` (file: `features/messaging/data/`).
  - `CartScreen` reads `cartItemsProvider` → `CartRepository` →
    `MockCartRepository` (file: `features/cart/data/`).
  - The Category drawer reads `categoriesProvider`, the same one
    `CategoriesSection` on Home already uses (file:
    `features/catalog/data/catalog_providers.dart`).
- The Products/Services switch also uses a provider (`marketplaceModeProvider`)
  to remember the buyer's current choice, so any screen in the app can
  check "is the buyer browsing Products or Services right now?" without
  passing that information around by hand.

## Important implementation details

- **No real data yet.** Message, Cart, My Orders, Notifications, and
  Reviews all have an empty "supplier" (provider) behind them for now —
  they return nothing, on purpose, so every screen already knows how to
  show an empty state correctly before any real data exists. Filling these
  in is each later phase's job, not something that needs to be revisited
  here.
- **Each tab remembers its own place.** Because of how the shell is set up,
  switching from Home to Cart and back to Home does not reset Home's
  scroll position — this matches how most phone apps behave, and avoids a
  common annoyance where switching tabs "resets" whatever you were doing.
- **The Category button is intentionally not a tab.** On the real website,
  tapping Category doesn't take you to a separate page — it overlays a
  panel on top of whatever you're looking at. We kept that exact behavior
  instead of turning it into a 5th full-screen tab, to stay close to the
  real app's feel.
- **The existing landing-page sections were reused, not rebuilt.** The
  Hero banner, Categories rail, Featured listings, Trending listings, "How
  it works," and Footer sections were all built in an earlier round of
  work and are simply placed inside the new Home tab — nothing about them
  needed to change for this phase.
- **The screenshots above are from a Pixel-sized Android emulator.** On a
  different screen size the exact pixel positions of each numbered box
  will shift slightly, but the same widgets, in the same order, still draw
  each part — the tables and trees above don't change.
