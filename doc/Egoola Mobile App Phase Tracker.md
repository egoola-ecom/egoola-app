# Egoola Mobile App — Phase Tracker

This is a living document. Every time a step's status changes, update it here.
Statuses used: **Not Started**, **Completed**, **Skipped**.

Scope: `egoola-app` (the buyer mobile app) only, built with static/mock data —
no backend/API calls yet. Based on an inspection of the production web app
(`webapp`) and the project's `Egoola Rebuild Phase Tracker.docx`, reorganized
for a mobile-app-only, mock-data-only build.

Each phase gets its own plain-English write-up in `description_phase_{N}.md`,
written after that phase is completed.

---

## Phase 0 — App Shell & Navigation Foundation

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Expand the router into a 4-tab app shell (Home, Message, Cart, My Egoola) using `go_router`'s `StatefulShellRoute` | Completed |
| 2 | Build the bottom navigation bar widget, matching production's 5 visual buttons (Home / Message / Category / Cart / My Egoola) | Completed |
| 3 | Build the Category drawer (bottom sheet) opened from the Category button | Completed |
| 4 | Add the Products ↔ Services mode toggle (segmented control) and its state provider | Completed |
| 5 | Add placeholder screens for Message, Cart, and My Egoola tabs | Completed |
| 6 | Reconcile the existing landing-page sections into the Home tab inside the new shell | Completed |
| 7 | Extend the mock-data layer with stub models/repositories for Cart, Orders, Chat, Notifications, Reviews | Completed |
| 8 | Write `description_phase_0.md` | Completed |

> **Note (added during Phase 1):** a side-by-side check against the live
> production mobile site found that Home's hero banner, headline, search
> box, CTA buttons, and the Products/Services switch — all carried over
> from an earlier, pre-webapp-inspection round of work — did not match the
> real site at all. That content was replaced in Phase 1. See
> `description_phase_1.md` for the full list of fixes.

---

## Phase 1 — Browse & Discovery

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Inspect the live production mobile site (egoola.com) and the webapp source side by side with Phase 0's Home tab; list every mismatch | Completed |
| 2 | Rebuild Home section-by-section to match production: move the persistent top bar into the app shell, add the district/thana filters, promo banner, grand-category icon row, search bar, category grid, and the Top Seller/Buyer (or New Arrivals/Globals) strip | Completed |
| 3 | Remove the invented hero banner, headline, CTA buttons, "How it works," and promo sections that didn't exist in production | Completed |
| 4 | Rewrite the footer and the "My Egoola" tab to use production's real copy instead of invented content | Completed |
| 5 | Build the category listing screen (reused by every category tile and the Category drawer) | Completed |
| 6 | Build the search results screen | Completed |
| 7 | Build the shared product-detail screen that adapts to all 5 product types | Completed |
| 8 | Build the service-detail screen (freelance gigs) | Completed |
| 9 | Redesign the listing card and category tile to match production's real visual style (seller avatar, Like/Order/Share row, neutral category cells) | Completed |
| 10 | Test on the Android emulator page-by-page against the live production site; fix layout overflows found during testing | Completed |
| 11 | Write `description_phase_1.md` | Completed |

---

## Phase 2 — Cart, Wishlist & Checkout

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Inspect production's cart, checkout, and favourites source (`cart.blade.php`, `checkout.blade.php`, `favourit.blade.php`, their controllers) to learn the real field names, flow, and copy, since these pages sit behind a login wall and can't be checked live | Completed |
| 2 | Build the real `CartRepository`/`CartNotifier` (mock, in-memory) with add/remove/update-quantity, replacing the Phase 0 stub that always returned an empty list | Completed |
| 3 | Rebuild the Cart screen: a line-item list (image, title, price, +/- quantity stepper, line total, remove) plus a totals bar with the real "Woops ...! Product Cart is Empty." empty-state copy | Completed |
| 4 | Build the Favourites/Wishlist feature (`FavouritesRepository`/`FavouritesNotifier`) and screen, and wire the heart icon on every listing card and both detail screens to it | Completed |
| 5 | Build the Checkout screen (Delivery Address form matching production's real fields: Contact Name, Address, District, Thana, Zip, Mobile Phone — no payment-method step, matching production) | Completed |
| 6 | Build the shared order-confirmation screen and the real `OrderRepository`/`OrdersNotifier` that checkout writes to | Completed |
| 7 | Wire Add To Cart, Favourit, and Start Order on the product detail screen to the real providers (previously "arrives in Phase 2" stubs) | Completed |
| 8 | Test on the Android emulator: add/remove/update cart items, checkout validation, favouriting/unfavouriting, and the full checkout → confirmation → cart-cleared flow; fix a layout bug found along the way (see below) | Completed |
| 9 | Write `description_phase_2.md` | Completed |

> **Bug found and fixed during this phase's testing:** the Cart screen's totals bar was built with `Scaffold.bottomNavigationBar`, but `CartScreen` lives *inside* `AppShell`'s own `Scaffold` (in the `Expanded` area next to the real bottom nav), not as its own full screen. A `bottomNavigationBar` sizes itself against its own Scaffold, and nesting one inside another Scaffold's constrained body made both the cart line item and the totals bar render in the wrong place entirely. Fixed by rewriting the screen as a plain `Column` (an `Expanded` list plus the totals bar as a normal trailing widget) — see `description_phase_2.md` for the full explanation.

---

## Phase 3 — Services: Hire & Bidding

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Inspect production's Hire and Bid source (`hire.blade.php`, `bidForService.blade.php`, their controllers) to learn the real fields, flow, and copy | Completed |
| 2 | Decide how Hire/Bid map onto a buyer-only app, since production's versions assume a seller role this app doesn't have (documented in `description_phase_3.md`) | Completed |
| 3 | Build the `Bid` domain model and the `BidRepository`/`BidsNotifier` (mock, in-memory) | Completed |
| 4 | Build the Hire screen: a read-only recap of the service's terms plus "Select Your Payment Method" (Cash on Delivery / Bkash, matching production exactly, including which methods are actually live there) | Completed |
| 5 | Build the Bid screen: read-only project summary, then an editable Start/End date-time, Fixed Price/Hourly Rate, auto-computed Total Amount, and a validated project description, submitted with "Apply" | Completed |
| 6 | Wire both "Service Order" (Hire) and "Place a Bid Instead" (Bid) CTAs on the service-detail screen | Completed |
| 7 | Test on the Android emulator: the full Hire flow (payment method → order created → confirmation) and the full Bid flow (date pickers, price-type toggle, validation, submission → confirmation) | Completed |
| 8 | Write `description_phase_3.md` | Completed |

> **Note (added after this phase's own testing):** steps 3, 5, and 6 as
> originally built invented a per-listing "Place a Bid Instead" button and
> `Bid`/`BidScreen`/`BidRepository` that don't exist in production — a buyer
> proposing their own terms on a specific seller's gig isn't a real feature
> there. Reading `SellerBuyerController` and `BidController` directly showed
> production's actual bidding model is a public **Projects** board: a buyer
> posts a need, and only a seller can "Apply" to it. That invented Bid
> screen was removed and replaced with the real thing — a public,
> guest-browsable Projects board plus a "Post a Project" form, reachable
> from "My Egoola" → **Switch To Projects** rather than from a service's
> detail screen. The service-detail screen now only has the one real CTA,
> **Service Order** (Hire). See `description_phase_3.md` for the full
> reasoning.

---

## Phase 4 — Orders, Messaging & Notifications

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Build the Orders screen (goods tab + services tab) | Completed |
| 2 | Build order-detail and cancel-order screens | Completed (see note below — adapted, not built as separate screens) |
| 3 | Build the Message list screen | Completed |
| 4 | Build the conversation (chat) screen | Completed |
| 5 | Build the Notifications screen | Completed |
| 6 | Write `description_phase_4.md` | Completed |

> **Note on step 2:** reading production's real buyer order source
> (`UserProductController`, `UserServiceController`, `DelivaryController` and
> their Blade views) found there is no order-detail page or cancel-confirmation
> screen anywhere in production — "View" on every order row links straight
> back to that item's own public listing/service page, and every "Cancel"
> button is a plain form that submits immediately, no confirmation step. So
> step 2 was satisfied by building the order row itself (image, qty × price =
> total, order date, status line) as the detail, "View" reusing the existing
> listing/service detail screens, and "Cancel" as an inline same-screen
> action — not by inventing screens production doesn't have. See
> `description_phase_4.md` for the full reasoning.

---

## Phase 5 — Account & Profile

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Build Login / Register / OTP / Forgot-password screens (mock auth state) | Completed |
| 2 | Build the Profile view and edit-profile screens | Completed |
| 3 | Build the leave-a-review screen | Completed |
| 4 | Build the "Become a Seller" informational screen | Completed (see note below — production has no explainer screen, only a form) |
| 5 | Write `description_phase_5.md` | Completed |

> **Note on step 4:** reading `SellerBuyerController::become_a_seller` found
> production has no marketing/informational page at all — tapping "Become a
> Seller" goes straight to a "Seller Information" form that re-confirms the
> buyer's existing password rather than asking for a new one, and submitting
> it redirects silently back to the profile page with no confirmation
> screen. Step 4 was satisfied by building that real form, not an invented
> explainer screen. See `description_phase_5.md` for the full reasoning.

---

## Phase 6 — Polish & Responsiveness QA

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Apply the fixed-height skeleton/no-layout-shift pattern to every loading state added since Phase 1 | Completed |
| 2 | Add/verify empty states and error states for every list and detail screen | Completed |
| 3 | Check responsiveness across phone and tablet sizes for every screen | Completed (code-review pass, not a manual per-screen click-through — see note below) |
| 4 | Full click-through QA against the production app's real screens | Completed (scoped to a code-level consistency review plus primary-path smoke testing, per this phase's time budget — see note below) |
| 5 | Write the final `description_phase_6.md` and update `doc/README.md` to tie all phases together | Completed |

> **Note on steps 3 and 4:** this phase was scoped, by explicit instruction, to
> prioritize code implementation and review over manual UI testing ("don't
> spend time on full UI testing or detailed manual testing... do minimal UI
> checking to confirm the feature is working and rendering correctly").
> Responsiveness was verified by reading every screen's layout code for
> patterns that survive different screen sizes (`Expanded`/`Flexible`,
> `Wrap`, scrollable containers, no hardcoded pixel widths outside small
> fixed-size thumbnails/avatars) rather than by running the app at multiple
> device sizes. Production click-through QA was scoped to a review of every
> screen's loading/empty/error-state code against the patterns established in
> Phases 0–5, plus a minimal smoke pass on the emulator (Home → category
> listing → service detail → reviews → My Egoola → Favourites) to confirm
> nothing introduced this phase broke rendering. See `description_phase_6.md`
> for the full list of gaps found and fixed.

---

## Phase 7 — Seller Cleanup & Buyer Alignment

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Audit the whole app for seller-role workflows/state and remove them, keeping buyer-facing seller info (names, avatars, ratings, shop identity) intact | Completed |
| 2 | Re-inspect the live production mobile site and compare it page-by-page against the current Buyer experience | Completed |
| 3 | Fix every concrete mismatch found (category taxonomy, nav, menu content, auth gating) | Completed |
| 4 | Implement anything materially missing from the Buyer experience that production has | Completed |
| 5 | Re-verify: `flutter analyze`/`flutter test` clean, emulator smoke pass on every changed screen, final sweep for leftover seller references | Completed |
| 6 | Write `description_phase_7.md` and update the tracker/README | Completed |

> **Why this phase exists:** this app was always meant to split into a buyer
> app and a separate seller app. This phase removes every trace of the
> seller *workflow* this buyer app never should have had (even though no
> actual seller dashboard existed — see `description_phase_7.md`), then uses
> that same pass as an opportunity to re-compare the Buyer experience against
> production and fix drift that had crept in: an incomplete service-category
> list (12 of 22 real categories), a product-category list that was entirely
> invented rather than taken from production, a guest "My Egoola" menu item
> production doesn't show, and four screens (Messages, Notifications,
> Favourites, Orders) that should redirect a guest to Sign In but didn't. See
> `description_phase_7.md` for the full list and reasoning.

## Phase 8 — Back Navigation Audit

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Audit every route reached via `context.push` (i.e. every screen that isn't a bottom-nav tab root) for a working way back | Completed |
| 2 | Add a real `AppBar` with a back button to every screen found with no way back at all | Completed |
| 3 | Re-verify: `flutter analyze`/`flutter test` clean, emulator smoke pass on every fixed screen (guest and signed-in) | Completed |
| 4 | Update the tracker/README | Completed |

> **Why this phase exists:** production is a browser-based mobile site, so
> several of its pages (category listing, product/service detail, Hire,
> Checkout, Favourites, and every auth/profile form) render with no page
> header at all — the browser's own back button is how a visitor leaves
> them. This Flutter app has no browser chrome, so those same chrome-free
> screens were genuine dead ends once pushed: 13 screens had no back button
> and no other way out. Fixed by giving each of them a real `AppBar` with
> Flutter's automatic back button (three — Notifications, My Orders,
> Projects — had their in-body title folded into the new AppBar instead of
> stacking a redundant second header). See `description_phase_8.md` for the
> full list of screens and reasoning.

## Phase 9 — Mobile-Web Parity Pass (UI polish + category hierarchy + nav restructure)

**Phase status:** Completed

| # | Step | Status |
|---|------|--------|
| 1 | Fix overlapping/truncated text on Home: District/Thana hint truncation, the 5 product-type icons' labels colliding | Completed |
| 2 | Match production's mobile hero-banner proportions and category-grid spacing/background/expand-arrow | Completed |
| 3 | Fix the "{N} Available" / "Short By" row overlapping on every listing feed (Home, category listing, search) | Completed |
| 4 | Tighten header-to-content spacing on the category listing and service detail screens | Completed |
| 5 | Add production's Grand → Parent category hierarchy to the mock data, and a two-pane category navigator screen for any category with subcategories | Completed |
| 6 | Restructure the bottom nav to match production (Home / Message / Category / Post / My Egoola) and move Cart into the top bar next to Notifications | Completed |
| 7 | Re-verify: `flutter analyze` clean, emulator smoke pass on every changed screen | Completed |
| 8 | Write `description_phase_9.md` and update the tracker/README | Completed |

> **Why this phase exists:** the user sideloaded a release build onto a
> physical phone and compared it directly against production's mobile site,
> finding a batch of layout and navigation gaps a flat `flutter analyze`/test
> pass can't catch — text truncation, overlapping rows, oversized spacing,
> and one missing feature (subcategory browsing) that production has and
> this app never built. See `description_phase_9.md` for the full list and
> the reasoning behind each fix, including the one deliberate exception to
> "Post" mapping to production's seller-only create-listing page: this app
> has no seller role, so "Post" opens Post a Project instead.
