# Egoola Buyer App — Documentation Index

`egoola-app` is a Flutter rebuild of Egoola's production mobile web app,
scoped to the **buyer** experience and built entirely against **mock, in-memory
data** — there is no backend/API integration yet. The guiding rule for every
phase has been the same: match the real site's flow, navigation, labels, and
copy as closely as possible, and only keep the underlying *data* simple.

Production's own source (the sibling `webapp` Laravel repo) is the source of
truth whenever a screen's exact fields, copy, or flow order mattered and
couldn't be confirmed by browsing the live site directly (most screens behind
production's login wall).

## Where to start

- **[Egoola Mobile App Phase Tracker.md](Egoola%20Mobile%20App%20Phase%20Tracker.md)**
  — the living checklist of every phase and step, with status. Start here to
  see what's built and what's left.
- Each phase has its own write-up, written after that phase was completed,
  going into the "what/why/how" of that phase's screens in plain language:

  | Phase | Covers | Doc |
  |---|---|---|
  | 0 | App shell, 4-tab navigation, category drawer, Products/Services toggle | [description_phase_0.md](description_phase_0.md) |
  | 1 | Home/browse/discovery, search, product & service detail screens | [description_phase_1.md](description_phase_1.md) |
  | 2 | Cart, Favourites/Wishlist, Checkout, order confirmation | [description_phase_2.md](description_phase_2.md) |
  | 3 | Hire (service order) and the public Projects board | [description_phase_3.md](description_phase_3.md) |
  | 4 | Orders (goods/services), Messaging, Notifications | [description_phase_4.md](description_phase_4.md) |
  | 5 | Sign up/in, forgot/change password, edit profile, Become a Seller, leave a review | [description_phase_5.md](description_phase_5.md) |
  | 6 | Polish pass: loading/empty/error-state consistency, responsiveness review | [description_phase_6.md](description_phase_6.md) |
  | 7 | Seller-role cleanup (buyer-only, for good) and a renewed page-by-page Buyer alignment pass against production | [description_phase_7.md](description_phase_7.md) |
  | 8 | Back navigation audit — every chrome-free pushed screen gets a working way back | [description_phase_8.md](description_phase_8.md) |
  | 9 | Mobile-web parity pass: layout/spacing fixes, category hierarchy + two-pane navigator, bottom nav restructure | [description_phase_9.md](description_phase_9.md) |

## Architecture at a glance

Every feature under `lib/features/<feature>/` follows the same three-layer
shape, so once you've read one feature you can navigate any other:

```
<feature>/
  domain/         Plain Dart classes describing the data (no Flutter imports)
  data/           An abstract *Repository (the contract) + a Mock*Repository
                  (the in-memory implementation) + Riverpod providers
  presentation/   Screens and widgets — ConsumerWidgets that watch providers
```

- **State management:** Riverpod. Synchronous local state (cart, auth,
  favourites, orders) uses `Notifier`; data that's modeled as "fetched" uses
  `FutureProvider` wrapped in `AsyncValue` and handled with `.when(loading:
  data: error:)`.
- **Navigation:** `go_router`'s `StatefulShellRoute.indexedStack` gives the
  four bottom-nav tabs (Home, Message, Cart, My Egoola) independent
  navigation stacks, matching how production keeps each section's back
  behavior separate.
- **Swapping mock data for a real API later:** every screen only ever depends
  on a feature's abstract `*Repository`, never on its `Mock*Repository`
  directly — so introducing `egoola-server` later means writing one
  `Api*Repository` per feature and changing the one provider line that
  decides which implementation is active.
- **Loading placeholders:** every loading state is a fixed-size "skeleton"
  built from [`SkeletonBox`](../lib/core/widgets/skeleton_box.dart) in the
  same shape as its loaded content (see `ListingCardSkeleton`,
  `CategoryTileSkeleton`, `DetailScreenSkeleton`), so the screen never resizes
  or jumps when real data arrives — see `description_phase_6.md` for the
  full pass that made this consistent across every screen.
- **Empty/error states:** every list screen uses the shared
  [`EmptyState`](../lib/core/widgets/empty_state.dart) widget with copy taken
  from production's own "nothing here" messages where production has one
  (e.g. Cart's "Woops ...! Product Cart is Empty."), or in-house copy that
  matches that tone where production has none.

## Known, deliberate simplifications

Each phase doc calls out its own simplifications in detail; the two that cut
across the whole app are:

- **No backend.** Every repository is a `Mock*Repository` holding
  hand-written seed data in memory — nothing persists across app restarts.
- **No seller role.** This is a buyer-only app — the seller side is a
  separate app entirely. Flows that are purely a seller's action in
  production (posting a listing, applying to a Project) are left out rather
  than stubbed — see `description_phase_7.md` for the cleanup that removed
  the last traces of seller-flavored UI.
