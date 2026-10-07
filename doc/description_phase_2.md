# Phase 2 — Cart, Wishlist & Checkout

## What this phase does

This phase turns the "Add To Cart", "Favourit", and "Start Order" buttons that
Phase 1 left as placeholder snackbars ("arrives in Phase 2") into the real
thing: a working cart, a working favourites list, and a working checkout
that ends with a real order. Nothing about Phase 1's browsing experience
changes — this phase is additive, giving the buyer somewhere to go once
they've found something they want.

## Why we need it

The project's phase plan calls this "Cart, Wishlist & Checkout," and the
instruction for every phase is the same: match the real Egoola mobile site
as closely as possible, using mock data, without inventing our own design.
Production's cart, checkout, and favourites pages sit behind a login wall,
so unlike Phase 1's browsing screens they couldn't be checked against the
live mobile site directly. Instead, this phase was built by reading the
actual production source for these pages — `cart.blade.php`,
`checkout.blade.php`, `favourit.blade.php`, and their controllers — so the
field names, the page order, and the real copy ("Woops ...! Product Cart is
Empty.", "Thank You For Buying") all come from the real app, not from
guessing what a cart "should" look like.

## How it works

### Cart

Tapping **Add To Cart** on a product's detail screen (or **Start Order**,
which adds the item and jumps straight to checkout) stores it in the cart.
The Cart tab shows one row per product: a thumbnail, the title, the price, a
**+ / −** quantity stepper, and a trash-icon remove button — the mobile
shape of production's cart table (image / details / price / quantity /
total / delete columns). A totals bar pinned to the bottom shows the **Cart
Total** and a **Check Out** button. Adding the same product twice doesn't
create a second row — it increases that row's quantity, matching how
production's own cart behaves.

One deliberate difference from production: its quantity stepper only
recalculates the total after a separate **"Update Cart"** button is pressed.
Here, the total updates the instant you tap + or −, which is simpler for the
buyer and doesn't change the page's shape, so there's no separate "Update
Cart" button to press.

### Favourites

The heart icon — on every listing card, and the **Favourit** button on a
product's detail page — adds or removes that listing from the buyer's
favourites. A new **Favourites** screen (opened from "My Egoola" →
**Favourite**) shows every favourited listing using the exact same card
used everywhere else in the app, so un-hearting a card there removes it
immediately. When nothing is favourited, it shows production's own empty
message: **"Woops ...! Favourit Not Found."**

### Checkout

Tapping **Check Out** (or **Start Order**) opens **Delivery Address** — a
single-page form, matching production's own single-step checkout: Contact
Name, Address, Address in details (optional), Country/Region (fixed to
Bangladesh), District, Thana, Zip/Postal code, and Mobile Phone, each
required field validated before it can be submitted. There's no
payment-method picker here, because production doesn't have one either —
its plain checkout is a "request the order" flow (effectively
cash-on-delivery); an online-payment step only exists on the separate Hire
flow built in Phase 3.

Submitting creates one order per cart line, clears the cart, and shows a
confirmation screen — "**Thank You For Buying** / Your order has been placed
successfully." — with a **Back To Home** button.

## Complete user flow

1. The buyer browses as in Phase 1 and opens a product's detail screen.
2. They tap **Add To Cart** (keeps browsing) or **Start Order** (jumps
   straight to checkout with that item already added).
3. On the Cart tab, they review what's in the cart, adjust quantities with
   the +/− stepper, remove anything they don't want, and see the running
   total update live.
4. Tapping **Check Out** opens the Delivery Address form. Filling it in and
   tapping **Submit** creates the order(s), empties the cart, and shows the
   confirmation screen; **Cancel** goes back to the cart instead.
5. Tapping **Back To Home** on the confirmation screen returns to Home.
6. Separately, the buyer can tap the heart on any listing card, or the
   **Favourit** button on a product's detail page, to save it; "My Egoola" →
   **Favourite** lists everything saved this way, and un-hearting a listing
   removes it from that list immediately.

---

## Screen-by-screen map: what you see → which widget draws it

### Cart screen

![Cart annotated](images/phase2/cart_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Thumbnail, title, price, +/− quantity stepper | `CartItemTile` | [cart_item_tile.dart](../lib/features/cart/presentation/widgets/cart_item_tile.dart) |
| 2 | Remove button + line total | `CartItemTile` | [cart_item_tile.dart](../lib/features/cart/presentation/widgets/cart_item_tile.dart) |
| 3 | Cart Total + "Check Out" | `CartScreen` (totals bar) | [cart_screen.dart](../lib/features/cart/presentation/cart_screen.dart) |

### Checkout screen

![Checkout annotated](images/phase2/checkout_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Contact Name field | `TextFormField` inside `CheckoutScreen` | [checkout_screen.dart](../lib/features/cart/presentation/checkout_screen.dart) |
| 2 | District / Thana dropdowns | `_Dropdown` inside `CheckoutScreen` | [checkout_screen.dart](../lib/features/cart/presentation/checkout_screen.dart) |
| 3 | Zip / Mobile Phone fields | `TextFormField` inside `CheckoutScreen` | [checkout_screen.dart](../lib/features/cart/presentation/checkout_screen.dart) |
| 4 | Submit / Cancel buttons | `ElevatedButton` / `OutlinedButton` | [checkout_screen.dart](../lib/features/cart/presentation/checkout_screen.dart) |

### Order confirmation screen

![Order success annotated](images/phase2/order_success_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | Green check icon + "Thank You For Buying" + subtitle | `OrderSuccessScreen` | [order_success_screen.dart](../lib/features/orders/presentation/order_success_screen.dart) |
| 2 | "Back To Home" button | `OrderSuccessScreen` | [order_success_screen.dart](../lib/features/orders/presentation/order_success_screen.dart) |

### Favourites screen

![Favourites annotated](images/phase2/favourites_annotated.png)

| # | What you see | Widget | File |
|---|---|---|---|
| 1 | The favourited listing (same card used everywhere else) | `FavouritesScreen` → `ListingCard` | [favourites_screen.dart](../lib/features/engagement/presentation/favourites_screen.dart) · [listing_card.dart](../lib/features/catalog/presentation/widgets/listing_card.dart) |

---

## The widget trees

**Cart tab (`/cart`):**

```
CartScreen                                 features/cart/presentation/cart_screen.dart
└─ Scaffold
   └─ Column
      ├─ Expanded
      │  └─ ListView of CartItemTile                            [box 1/2]
      └─ Container (totals bar)                                 [box 3]
         └─ Row (Cart Total + Check Out button)
```

**Checkout (`/checkout`):**

```
CheckoutScreen                             features/cart/presentation/checkout_screen.dart
└─ Scaffold (AppBar: "Delivery Address")
   └─ Form
      ├─ TextFormField × 5 (Name, Address, Address details, Zip, Mobile)  [box 1/3]
      ├─ _Dropdown (Country — fixed, disabled)
      ├─ _Dropdown × 2 (District, Thana)                                 [box 2]
      └─ Row (Submit, Cancel)                                            [box 4]
```

**Order confirmation (`/checkout/success`, `/hire/:listingId/success`):**

```
OrderSuccessScreen                         features/orders/presentation/order_success_screen.dart
└─ Scaffold
   └─ Column (check icon, title, subtitle, "Back To Home")               [box 1/2]
```

**Favourites (`/favourites`):**

```
FavouritesScreen                           features/engagement/presentation/favourites_screen.dart
└─ Scaffold (AppBar: "Favourites")
   └─ GridView of ListingCard                                            [box 1]
```

---

## Routes

Checkout, order confirmation, and Favourites sit **outside** `AppShell`'s
`StatefulShellRoute` as plain top-level routes, unlike Phase 1's
category/search/detail screens, which were nested inside the Home branch to
keep the shared top bar and bottom nav visible. These couldn't be checked
against production directly (login wall), so rather than guess whether
production's own top bar/bottom nav stay visible there too, this app uses
the standard pattern most checkout/offer flows follow: a focused full-screen
page with its own back arrow and no bottom tabs. See
[app_router.dart](../lib/core/router/app_router.dart).

| Path | Screen | Opened from |
|---|---|---|
| `/checkout` | `CheckoutScreen` | Cart's "Check Out" button, or "Start Order" on a product |
| `/checkout/success` | `OrderSuccessScreen` | Submitting the checkout form |
| `/favourites` | `FavouritesScreen` | "My Egoola" → Favourite |

## How the different parts are connected

- `cartItemsProvider` (a `NotifierProvider`) holds the cart's line items as
  a plain, synchronous list — not an `AsyncValue`, because it's local state
  being mutated directly (add/remove/update quantity), not something
  fetched over a network. `cartSubtotalProvider`, `deliveryCostProvider`,
  and `cartGrandTotalProvider` are small derived `Provider`s built on top of
  it.
- `deliveryCostProvider` mirrors production's own delivery-cost rule: a flat
  fee per **distinct seller** in the cart (`CheckoutController::cost()`),
  not a per-item or per-weight charge.
- `favouritesProvider` works the same way for the buyer's favourited listing
  ids; `favouriteListingsProvider` hydrates those ids into full `Listing`
  objects by asking `CatalogRepository` for each one, which is what the
  Favourites screen actually watches.
- `ordersProvider` is the same pattern again — Phase 0 only ever returned an
  empty list; this phase is the first thing to actually call `addOrder`.
  Checkout creates one `Order` per cart line (`OrderKind.goods`); Phase 3's
  Hire flow creates one with `OrderKind.service`. Phase 4 will build the
  screens that read this list back out.
- `ListingCard`'s heart icon reads and writes `favouritesProvider` directly,
  which is why liking a card on Home, un-liking the same listing from the
  Favourites screen, and the star icon on a product's detail page all stay
  in sync — they all point at the same provider.

## Testing performed

- `flutter analyze` — no issues.
- `flutter test` — the existing widget test still passes.
- Full manual walkthrough on the Android emulator (Pixel, API 35):
  - Added a product to the cart from its detail screen, confirmed the
    snackbar and the Cart tab both reflected it.
  - Used the +/− stepper to change quantity and confirmed the line total
    and Cart Total both updated live.
  - Removed an item and confirmed the empty-cart state ("Woops ...! Product
    Cart is Empty.") appeared.
  - Ran the Checkout form with missing required fields and confirmed each
    one shows its own inline error ("Zip / Postal code is required", etc.);
    confirmed the District → Thana dependency (Thana stays disabled until a
    District is picked, and resets when the District changes).
  - Submitted a complete Checkout form and confirmed: the order confirmation
    screen appeared with the real "Thank You For Buying" copy, and the cart
    was empty afterward.
  - Used "Start Order" directly from a product detail screen (skipping
    "Add To Cart") and confirmed it added the item and opened Checkout in
    one step.
  - Favourited a listing from its card's heart icon, confirmed it appeared
    on the Favourites screen, then un-liked it from the Favourites screen's
    own card and confirmed it disappeared immediately (same provider, both
    directions).
- **Bug found and fixed during this testing pass:** the Cart screen's
  totals bar, originally built with `Scaffold.bottomNavigationBar`, rendered
  in completely the wrong place — floating mid-screen instead of pinned to
  the bottom, with the cart line item not visible at all. The cause:
  `CartScreen` is not a true top-level screen — it lives inside `AppShell`'s
  own `Scaffold`, in the `Expanded` area next to the *real* bottom
  navigation bar. A `bottomNavigationBar` sizes itself against its own
  Scaffold's bounds, and nesting one inside another Scaffold's constrained
  body produced a broken layout. Fixed by rewriting `CartScreen` as a plain
  `Column` — an `Expanded` list above a normal trailing widget for the
  totals bar — which doesn't depend on owning the real screen edge at all.

## Known simplifications (mock-data-era, documented on purpose)

- Production's cart page hides the product title on narrow screens (a
  responsive class, `nonesm`, confirmed in its CSS at `max-width: 768px`),
  leaving only the thumbnail visible. That's judged to be an unintentional
  side effect of a desktop-first table layout rather than a deliberate
  design choice — similar to the broken Category button found in Phase 1 —
  so the title is kept visible here, since being able to read what's in
  your cart is essential, not a cut corner.
- Production's checkout page does hide its order-summary sidebar on mobile
  (`nonemd`, confirmed at `max-width: 991px` — a whole column, not a stray
  element), which looks like a genuine, if minimal, mobile design decision
  rather than a bug. This app matches that: no running total is shown
  during checkout itself, since the buyer already saw it on the Cart screen
  moments before.
- The delivery cost (flat fee per distinct seller) is computed and attached
  to the created order, but — matching the point above — isn't displayed on
  the checkout form itself.
- Checkout's District/Thana fields reuse the same mock districts list and
  3-item Thana placeholder introduced in Phase 1; they don't yet filter
  anything.
- Production's favourites page is a table with a type-specific "Quantity"
  column and an inline "add to cart" action per row; this app instead shows
  favourited listings in the same grid-of-cards used everywhere else in the
  app, since that's already the established, single source of truth for
  how a listing is presented here, and a heart tap already handles
  removing a favourite.
