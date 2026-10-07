# Phase 7 — Seller Cleanup & Buyer Alignment

## What this phase does

Two things, in sequence:

1. **Seller Cleanup.** Removes every trace of seller-role functionality from
   this app — it's buyer-only, and the seller side will be its own separate
   app. Buyer-facing *information about* sellers (names, avatars, ratings,
   shop identity on listings) is untouched; only seller *workflows* — things
   a seller would do, not a buyer viewing a seller — were removed.
2. **Buyer App Alignment.** With cleanup done, re-inspected the live
   production mobile site (egoola.com) and compared it page-by-page against
   this app's current Buyer experience, fixing everything that had drifted
   from an earlier phase's implementation or was missing outright.

## Why we need it

The project has always been scoped to a buyer-only mock app with a
production mobile site as its source of truth. Two kinds of drift build up
over time: scope drift (bits of seller-shaped UI that shouldn't exist in a
buyer-only app) and fidelity drift (mock category data, menu content, and
auth gates that were approximated in an earlier phase and never re-checked
against production). This phase addresses both in one pass.

## How it works

### 1. Seller Cleanup

Auditing the whole `lib/` tree for seller-role code turned up a smaller
surface than expected: **this app never had an actual seller dashboard,
listing-creation form, or seller order-management screen.** What existed
instead:

- **A self-contained "Become a Seller" status flow** — a form
  (`become_seller_screen.dart`, now deleted) that re-confirmed the buyer's
  password and moved a `SellerStatus` field on `AppUser` to `pendingReview`.
  Nothing else in the app ever read that field to unlock a seller screen or
  tab — it was purely cosmetic (a status line in the My Egoola menu). Removed
  entirely: the screen, its route (`/profile/become-seller`), the
  `SellerStatus` enum and `AppUser.sellerStatus` field, and
  `applyToBecomeSeller` from `AuthRepository`/`MockAuthRepository`/`AuthNotifier`.
- **Two dead-end stub buttons** that gestured at seller actions without
  backing them with any real flow:
  - The bottom nav's 4th icon, which showed "Post" with a
    `"Posting a listing needs a seller account..."` SnackBar whenever the app
    was in Services mode. Production's real "Post" button creates a
    *seller's* service listing (`/service/create`) — a pure seller action
    with no buyer equivalent — so rather than keep a dead stub, that slot is
    now always "Cart" regardless of marketplace mode. Cart is the one real
    buyer action that position can perform.
  - The Projects board's per-card "Apply" button, which showed
    `"Please Register as a Seller then you can apply service"`. Applying to a
    buyer-posted project is literally the seller's bidding action
    (`BidController` in production) — removed from the card entirely rather
    than kept as an inert stub. The rest of the card (title, category,
    description, price, posted date) is buyer-facing content and stays.
- **One menu item reconsidered and kept**: "How To Sell Service" in the My
  Egoola → Tutorial section was initially removed as seller-flavored, then
  restored after confirming (via production's own DOM) that it's a plain,
  inert tutorial/help link shown to every guest — the same no-op stub as its
  two siblings ("How To Create Account", "How To Get Service"). It's static
  content about selling, not a seller action, so removing it would have been
  an unforced deviation from "production's mobile version is the source of
  truth."

No domain model other than `AppUser` needed changes — Listings, Orders,
Chat, Reviews, and Projects already only carried buyer-facing *display* of
seller info (name, avatar, rating), which all stays.

### 2. Buyer App Alignment

With cleanup done, re-browsed egoola.com's live mobile site end-to-end and
found four concrete mismatches, all fixed:

- **Service category list was incomplete.** An earlier phase seeded only the
  first 12 of production's 22 real service categories
  (`mock_catalog_repository.dart`). The remaining 10 — Video & Animation,
  Digital Marketing, Music & Audio, Beauty & Salon, Education & Training,
  Delivery Service, Job Service, Print & Press, Others, Travel Agency — are
  now seeded too, with matching icons added to `category_tile.dart`.
- **Product category list was entirely invented.** The previous 9 product
  categories (Electrical & Electronics, Home & Furniture, Vehicles & Parts,
  Pets & Animals, Hobbies & Sports, Business & Industry, Books & Stationary,
  Beauty & Fashion, Hardware & Tools) don't exist anywhere in production.
  Replaced with production's real 13-category Retail Shop grid (Women's &
  Girl's Fashion, Health & Beauty, Watches/Bags/Jewellery, Men's & Boys'
  Fashion, Mother & Baby, Electronics Devices, TV & Home Appliances,
  Electronic Accessories, Groceries, Home & Lifestyle, Books, Sports &
  Outdoors, Automotive & Motorbike). The 9 seeded product listings were
  remapped to these real categories (a couple — the used motorcycle and the
  "pet" listing — didn't fit any real category under the old invented
  scheme's logic either, so those two listings' content was adjusted to
  genuinely fit a real category: the motorcycle now sits under the new
  Automotive & Motorbike category, and the implausible "Persian Cat Kitten"
  listing became a Mother & Baby item). This is still one shared category
  list reused across all 5 Products sub-sections (Used Mall, Village
  Product, Retail Shop, Wholesale Shop, Brand Wall) rather than five
  distinct catalogs — see Known simplifications below.
- **Guest "My Egoola" menu had one extra item.** Production's guest Account
  panel (confirmed by reading the live page's own DOM) shows exactly Switch
  To Projects / Sign in / Sign up / Favourite — no "My Orders" for a signed-out
  visitor (Orders requires an account either way). The app's `_guestItems`
  list included "My Orders"; removed.
- **Four screens let a guest in that production turns away.** Reading
  production's nav markup directly (`href="/login"` on the Messages,
  Notification, and Orders icons when signed out, plus `/favourit` itself
  redirecting to `/login` for a guest session) confirmed all four require an
  account. This app let a guest open all four freely. Added a login check at
  each entry point — the bottom nav's Message tab, the top bar's notification
  bell, and the My Egoola menu's Favourite row (My Orders was already
  signed-in-only after the previous fix) — that sends a guest to Sign In
  instead, matching production's behavior.

Everything else checked (Home layout, the 5 fixed Products grand-category
icons, the Top Seller/Buyer vs New Arrivals/Globals labeling, the Projects
board's own layout and copy, the Sign Up screen's fields) already matched
production from earlier phases' work — no changes needed there.

## Complete list of files touched this phase

**Deleted:**
- `lib/features/profile/presentation/become_seller_screen.dart`

**Edited:**
- `lib/core/router/app_router.dart` — removed the `become-seller` route/import
- `lib/core/widgets/app_shell.dart` — removed the Post stub; 4th nav icon is
  now always Cart; added guest→Sign In redirects on the Message tab and the
  notification bell
- `lib/features/auth/domain/app_user.dart` — removed `SellerStatus` enum and
  `sellerStatus` field
- `lib/features/auth/data/auth_repository.dart`,
  `mock_auth_repository.dart`, `auth_providers.dart` — removed
  `applyToBecomeSeller`
- `lib/features/profile/presentation/profile_screen.dart` — removed the
  seller-status menu row and `_sellerStatusLabel`; removed "My Orders" from
  the guest menu; added a guest→Sign In redirect on Favourite
- `lib/features/projects/presentation/projects_screen.dart` — removed the
  per-card "Apply" button and its stub message
- `lib/features/catalog/data/mock_catalog_repository.dart` — completed the
  service category list (12 → 22); replaced the product category list with
  production's real Retail Shop taxonomy (9 invented → 13 real); remapped 9
  product listings to the new category ids, adjusting two listings' content
  to fit a real category
- `lib/features/catalog/presentation/widgets/category_tile.dart` — added
  icons for every new category key
- `lib/core/widgets/district_thana_fields.dart`,
  `form_field_label.dart` — updated doc comments that referenced the removed
  Become a Seller screen

## Testing performed

- `flutter analyze` — clean after every edit batch, final state: no issues.
- `flutter test` — existing smoke test passes.
- `dart format --set-exit-if-changed` was run to check for drift, but found
  71 pre-existing files (none touched this phase) already outside its
  formatting rules — a pre-existing project style choice, not something this
  phase introduced, so left alone.
- Full emulator smoke pass covering every screen this phase touched: Home's
  full 22-item service category grid (collapsed and expanded), the Products
  category grid for Retail Shop (all 13 categories, collapsed and expanded),
  every remapped product listing's card and detail page (confirmed
  `findCategory` resolves correctly post-remap, e.g. the motorcycle listing
  now shows "Category: Automotive & Motorbike" with no crash), the bottom
  nav showing Cart in both marketplace modes, the My Egoola guest menu
  (confirmed no "Become a Seller" row, no "My Orders", "How To Sell Service"
  present), the guest Favourite/Message/Notification redirect-to-Sign-In
  behavior, and the Projects board (cards render cleanly with no Apply
  button or leftover seller copy).
- Final `grep` sweep across `lib/` for `seller`/`Seller`/`become-seller`-style
  strings turned up zero remaining workflow references — the only hits left
  are legitimate buyer-facing seller *display* (names, avatars, "Top Seller"
  labels, chat/notification copy), all intentionally kept.

## Known simplifications

- **One shared product category list across all 5 Products sub-sections.**
  Production's Used Mall, Village Product, Retail Shop, Wholesale Shop, and
  Brand Wall sections each have their own distinct category taxonomy; this
  app models Products as one flat catalog using Retail Shop's (the most
  generic of the 5) category list for all of them. This was already a
  documented simplification from an earlier phase (`ProductSectionScreen`'s
  own doc comment) and remains one — building five separate category sets
  and catalogs would be a materially larger feature than this phase's scope
  of fixing drift and removing seller code.
- **No redirect-back-after-login.** The new guest→Sign In redirects (Message,
  Notifications, Favourite) always land on the Sign In screen itself, not
  back on the page the guest was trying to reach after they sign in —
  production's own session-based redirect-back isn't modeled by this app's
  simpler mock auth state. Matches this app's existing Sign In/Sign Up flow
  design from Phase 5, which has the same property for every other entry
  point into auth.
