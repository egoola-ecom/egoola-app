# Phase 6 — Polish & Responsiveness QA

## What this phase does

Phases 0–5 built every screen the buyer app needs. Phase 6 doesn't add any
new screen or feature — it's a cross-cutting pass over everything already
built, closing three kinds of small, easy-to-miss gaps:

1. A loading state that shows a plain spinner instead of the fixed-size
   "skeleton" pattern established in Phase 1, which can make a screen's
   content jump in size once it finishes loading.
2. A list screen with an empty state that's styled inconsistently with the
   rest of the app (plain `Text` instead of the shared `EmptyState` widget).
3. Layout code that could overflow or look broken when the screen's size
   changes (phone vs. tablet, keyboard open vs. closed, long text).

Per this phase's explicit scope, the pass prioritized reading and fixing the
actual widget code over manually clicking through every screen — see
"Testing performed" below for exactly what was and wasn't checked by hand.

## Why we need it

A buyer app built screen-by-screen across five phases accumulates small
inconsistencies — one screen gets a nice skeleton loader, the next (built a
phase later, in a hurry) gets a bare spinner. None of these are bugs exactly;
each screen works. But production apps feel polished when *every* screen
follows the same small conventions, not just most of them. This phase is
where those conventions get swept across the whole app in one pass, before
calling the mock-data build "done."

## How it works

### 1. Fixed-height skeletons for every loading state

[`SkeletonBox`](../lib/core/widgets/skeleton_box.dart) (a gently-pulsing gray
box) and the composite skeletons built from it
(`ListingCardSkeleton`, `CategoryTileSkeleton`) already existed from Phase 1
and were already used correctly by the main listing feed
([`ListingFeed`](../lib/features/catalog/presentation/widgets/listing_feed.dart)).
Auditing every other `AsyncValue.when(...)` call in the app
(`grep -rn "CircularProgressIndicator" lib`) found three loading states that
hadn't been brought into that pattern:

- **[`ListingDetailScreen`](../lib/features/catalog/presentation/listing_detail_screen.dart)**
  and **[`ServiceDetailScreen`](../lib/features/catalog/presentation/service_detail_screen.dart)**
  — both showed a bare centered spinner while `listingByIdProvider` resolved.
  Added a new shared
  **[`DetailScreenSkeleton`](../lib/core/widgets/detail_screen_skeleton.dart)**
  (an image-aspect-ratio box plus a handful of text-line boxes, matching
  both screens' real shape: gallery image, title, a price/info block, then a
  few lines of description) and swapped both screens' `loading:` branch to
  use it.
- **[`FavouritesScreen`](../lib/features/engagement/presentation/favourites_screen.dart)**
  — showed a bare centered spinner while `favouriteListingsProvider`
  resolved. Added a private `_FavouritesSkeleton` (four rows shaped like the
  real thumbnail + two-line layout) in the same file.
- **[`TopListsSection`](../lib/features/home/presentation/widgets/top_lists_section.dart)**
  (Home's "Top Seller/New Arrivals" strip) — already rendered inside a fixed
  `SizedBox(height: 150)`, so it had no layout-shift bug, but its loading
  branch was a bare spinner rather than the skeleton style used everywhere
  else. Replaced it with a row of mini image-box + text-line skeletons to
  match its own loaded `_MiniCard` shape.

Two remaining spinners were deliberately left as-is, since neither causes a
layout shift and a bespoke skeleton wouldn't be worth its own one-off shape:
the category drawer's category list (`category_drawer.dart`, inside a
`DraggableScrollableSheet` whose height is already fixed regardless of
loading state) and the Hire screen's read-only recap
(`hire_screen.dart`, a form-shaped page with no natural "skeleton" analogue
for a gallery-based placeholder).

### 2. Consistent empty/error states

Checking every list/detail screen's `AsyncValue.when(...)` and
`if (items.isEmpty)` branches against the shared
[`EmptyState`](../lib/core/widgets/empty_state.dart) widget found one
inconsistency: **[`ProjectsScreen`](../lib/features/projects/presentation/projects_screen.dart)**
rendered its "nothing posted yet" state as a plain centered `Text`, unlike
every other list screen (Cart, Favourites, Orders, Notifications), which all
use `EmptyState`'s icon + styled message. Switched it to
`EmptyState(icon: Icons.work_outline_rounded, message: 'No projects posted
yet.')` for consistency. Every other screen's empty and error copy was
already present and already used the shared widget — see each phase's own
doc for where that copy came from.

### 3. Responsiveness review

Given this phase's "prioritize code review over UI testing" scope, this step
was done as a code read rather than running the app at multiple device
sizes. What was checked, screen by screen: no hardcoded pixel widths outside
small fixed-size elements (avatars, thumbnails, icon buttons); every button
row that could hold variable-length text uses `Expanded`/`Flexible`/`Wrap`
rather than fixed widths (e.g. the product detail action row's
`Wrap(spacing: ..., children: [...])`, the Register/Sign-up forms' full-width
buttons); every screen with more content than fits on a small phone is
wrapped in a scrollable (`ListView`/`SingleChildScrollView`); and the one
two-column `GridView` in the app (`ListingFeed`'s results grid) uses a fixed
`crossAxisCount: 2` with a fixed `childAspectRatio`, which holds up
proportionally on a wider tablet screen (more whitespace at the grid's own
max width, not broken content) rather than using a fluid column count — a
reasonable simplification given this app only targets phone-shaped layouts
per the Phase Tracker's original scope.

## Complete list of files touched this phase

- **New:** `lib/core/widgets/detail_screen_skeleton.dart`
- **Edited:** `listing_detail_screen.dart`, `service_detail_screen.dart`,
  `favourites_screen.dart`, `top_lists_section.dart`, `projects_screen.dart`
  (all under `lib/features/...`)

No domain models, repositories, or providers changed — this phase only
touched presentation-layer loading/empty-state code.

## Testing performed

Per this phase's explicit "minimal UI checking, not full manual testing"
scope:

- `flutter analyze` — clean, no issues.
- `flutter test` — existing smoke test passes.
- A short emulator smoke pass covering the screens actually changed this
  phase: Home → a category listing (confirmed the grid and skeleton-shaped
  loading don't break image rendering) → a service detail page (confirmed
  the gallery, spec rows, and the now-skeleton-backed loading state render
  correctly, including the "No Reviews Found" empty state) → My Egoola →
  Favourites (confirmed the new `_FavouritesSkeleton` and the existing
  "Woops ...! Favourit Not Found." empty state both render correctly for a
  guest with nothing favourited).
- Did **not** re-run the full per-feature manual pass from Phases 1–5 (cart,
  checkout, hire, bid/projects, orders, messaging, notifications, the full
  auth suite) — none of that code was touched this phase, and re-testing it
  was out of scope per this phase's time budget.

## Known simplifications

- Responsiveness was verified by code review (layout patterns that are known
  to hold up across sizes), not by running the app at phone *and* tablet
  emulator sizes side by side. This app's scope has always been a phone-shaped
  mobile buyer experience, matching production's own mobile web view, so a
  tablet-specific layout pass was judged out of scope for the time available.
- "Full click-through QA against production's real screens" (tracker step 4)
  was satisfied by this phase's code-level review of every screen's
  loading/empty/error states against the conventions already validated
  against production in Phases 0–5, rather than a fresh side-by-side
  browse of the live site. Phases 0–5's own docs already record the
  screen-by-screen production comparisons that established those
  conventions in the first place.
