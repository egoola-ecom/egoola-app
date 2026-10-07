# Phase 8 — Back Navigation Audit

## What this phase does

Audits every screen in the app that isn't a bottom-nav tab root for a working
way back to where the user came from, and fixes every one that had none.

## Why we need it

Production is a browser-based mobile site. A number of its pages — category
listing, single product/service, Hire, Checkout, Favourites, and every
auth/profile form — render with no page header bar at all; the phone
browser's own back button is how a visitor leaves them. This app has no
browser chrome around it, so those same chrome-free screens were genuine dead
ends: once pushed, there was nothing on screen to tap to go back (only the
OS-level back gesture, which most users don't think to reach for inside an
app). A user reported this directly after tapping a service category (e.g.
"Repair Service") and finding no way back, which prompted auditing every
other screen for the same gap rather than just the one reported.

## How it works

An audit of `lib/core/router/app_router.dart` found every route nested inside
the shell (reached via `context.push`, not `goBranch`) and checked whether
its screen had a working way back. 13 screens had none at all — a bare
`Scaffold(body: ...)` with no `AppBar` and no other back control:

- `lib/features/catalog/presentation/listing_detail_screen.dart`
- `lib/features/catalog/presentation/service_detail_screen.dart`
- `lib/features/hiring/presentation/hire_screen.dart`
- `lib/features/notifications/presentation/notifications_screen.dart`
- `lib/features/engagement/presentation/favourites_screen.dart`
- `lib/features/orders/presentation/orders_screen.dart`
- `lib/features/projects/presentation/projects_screen.dart`
- `lib/features/projects/presentation/post_project_screen.dart`
- `lib/features/auth/presentation/sign_up_screen.dart`
- `lib/features/auth/presentation/sign_in_screen.dart`
- `lib/features/auth/presentation/forgot_password_screen.dart`
- `lib/features/auth/presentation/change_password_screen.dart`
- `lib/features/profile/presentation/edit_profile_screen.dart`

Plus `lib/features/cart/presentation/checkout_screen.dart`, which technically
had a way out (a "Cancel" button at the bottom of the form that calls
`context.pop()`), but nothing resembling a back affordance near the top of
the screen — fixed for consistency with every other screen in this pass.

Each of these screens, and two already fixed earlier this session
(`category_listing_screen.dart`, `product_section_screen.dart` — the
original user-reported case), now has a real `Scaffold.appBar: AppBar(...)`.
Because every one of these routes is reached via `context.push` onto its
branch's own `Navigator`, adding an `AppBar` is enough — Flutter supplies the
back arrow automatically since there's something on the stack to pop.

Three screens already had a centered title `Text` as the first thing in
their body, acting as a makeshift page header (`NotificationsScreen`,
`OrdersScreen`, `ProjectsScreen`). Rather than stack a second, redundant
header below the new `AppBar`, their existing title (and, for
`NotificationsScreen`, its "Mark as all read" action; for `OrdersScreen`, its
`TabBar`) moved into the `AppBar` itself. Every other screen's existing
in-body title text was left exactly where it was — the `AppBar` added above
it carries only the back arrow, no title, to avoid restructuring screens that
didn't need it.

Two screens already had their own working back control and needed no change:
`search_screen.dart` (a back icon inside its search field's `prefixIcon`) and
`messaging/presentation/conversation_screen.dart` (a back icon in its own
header row). `orders/presentation/order_success_screen.dart` is also
unchanged — it's an intentionally chrome-free terminal page with its own
"Back To Home" button, not a dead end.

## Complete list of files touched this phase

**Edited (added `appBar: AppBar(...)`, or restructured an existing in-body
header into one):**
- `lib/features/catalog/presentation/listing_detail_screen.dart`
- `lib/features/catalog/presentation/service_detail_screen.dart`
- `lib/features/hiring/presentation/hire_screen.dart`
- `lib/features/notifications/presentation/notifications_screen.dart`
- `lib/features/engagement/presentation/favourites_screen.dart`
- `lib/features/orders/presentation/orders_screen.dart`
- `lib/features/projects/presentation/projects_screen.dart`
- `lib/features/projects/presentation/post_project_screen.dart`
- `lib/features/auth/presentation/sign_up_screen.dart`
- `lib/features/auth/presentation/sign_in_screen.dart`
- `lib/features/auth/presentation/forgot_password_screen.dart`
- `lib/features/auth/presentation/change_password_screen.dart`
- `lib/features/profile/presentation/edit_profile_screen.dart`
- `lib/features/cart/presentation/checkout_screen.dart`

(`category_listing_screen.dart` and `product_section_screen.dart` were fixed
earlier in this same session, prompted by the original user report.)

## Testing performed

- `flutter analyze` — clean after every edit batch, final state: no issues.
- `flutter test` — existing smoke test passes.
- Full emulator pass covering every fixed screen as both a guest and signed
  in (using the seeded `demo@egoola.com` account): category listing,
  product-section, product detail, service detail, Hire, Sign In, Sign Up,
  Forgot Password, Projects, Post a Project, Edit Profile, Change Password,
  My Orders, Notifications, and Favourites all show a working back arrow
  that returns to the previous screen; the guest→Sign-In redirects added in
  Phase 7 still work correctly on top of this.

## Known simplifications

- None of these fixes change any layout, copy, or flow beyond adding a back
  button — a deliberate departure from "match production exactly" on these
  specific screens, since production's reliance on the mobile browser's own
  back button has no equivalent in a native app shell with no browser chrome.
