# Phase 4 — Orders, Messaging & Notifications

## What this phase does

This phase gives the buyer a place to look back, instead of only ever
looking forward. Three features, all previously stubbed out:

1. **My Orders** — everything the buyer has bought (Phase 2's checkout) or
   hired (Phase 3's Hire flow), with a way to cancel before a seller
   accepts. Phase 0 built the `OrderRepository`/`ordersProvider` plumbing and
   Phase 2/3 were already writing into it; this phase is what finally reads
   that history back out onto a screen.
2. **Messaging** — the Message tab, empty since Phase 0, now shows real
   conversations with sellers, with a working composer, read receipts, and
   unread badges.
3. **Notifications** — the bell icon in the shared top bar, previously a
   literal "Notifications arrive in Phase 4" snackbar, now opens a real
   notification feed with an unread badge and a mark-all-read action.

## Why we need it

Production keeps a buyer's order history, chat threads, and notifications
behind the login wall, split across many separate pages — three pages per
order type (Pending/Complete/Cancel, for both Products and Services
separately), a two-pane desktop chat inbox, a notification feed with its
own bell dropdown. None of it is reachable by browsing the live mobile site
without an account, so the only way to learn the real field names, status
values, and exact copy was to read the actual Laravel source directly:
`UserProductController`, `UserServiceController`, `DelivaryController`,
`MessageController`, `NotificationController`, and the Blade views they
render, all in `webapp/`.

That reading turned up something worth calling out before the per-feature
detail below: **production's own buyer order pages are simpler than they
look from the outside.** There's no order-detail page at all (every "View"
button links straight back to the item's own listing page), no confirmation
dialog before cancelling (every Cancel button is a plain form that submits
immediately), and no visual status-progress tracker anywhere — just plain
text status lines and a handful of real, sometimes slightly awkwardly
worded, strings. This phase's screens match that simplicity rather than
building something more elaborate production doesn't actually have.

## How it works

### My Orders

Reached from "My Egoola" → **My Orders** (a new entry added to the
Account section, the same way Favourite and Switch To Projects were added
in earlier phases for screens that needed a reachable entry point).
Production splits this into six separate pages — Product
Pending/Complete/Cancel and Service Pending/Complete/Cancel, reached from
different sidebar sections entirely. This app keeps all of that same
buyer-visible content on one screen with two tabs, **Products** and
**Services** — exactly the shape the Phase Tracker's own plan called for
("goods tab + services tab") — rather than building six separate pages a
mobile buyer has no real reason to navigate between one at a time.

Each order is one card, newest first, showing:

- a thumbnail and the product/service title
- for goods: **quantity × unit price = total** (e.g. "2 × BDT 3800 ৳ = BDT
  7600 ৳"), matching production's own Qty/Price/Total columns; for
  services, just the order price, matching production's single "Order
  Price" column there
- the order date, `dd/mm/yyyy`, matching production's own date format on
  these pages
- a status line, copied verbatim from whichever of production's three real
  pages that order would appear on:

  | Status | Goods copy | Services copy |
  |---|---|---|
  | Placed | "Please wait for accept order" | "Order is pending" |
  | Accepted | "Please Wait for Received Product" | "Please Wait for Delivery" |
  | Completed | "Delivery Success" | "Received Success" |
  | Cancelled | "The Order was cancel" | "The Order was cancel" |

- a **View** button, and — only while the order is still Placed, matching
  production exactly — a red **Cancel** button

A buyer in this app can only ever trigger two of those four states:
**Placed**, the moment checkout or Hire creates the order, and
**Cancelled**, by tapping Cancel. *Accepted* and *Completed* both require a
seller to act, and this is a buyer-only, seller-less app with no one to
play that part. Both states still exist in the `OrderStatus` enum and the
table above — not dead code, but the real values this app's eventual seed
data can use to show a fuller, more realistic order history later, the same
way mock listings already carry variety a buyer's own actions don't
generate.

Tapping **Cancel** takes effect immediately, with no confirmation step —
matching production's own buyer cancel actions
(`UserProductController::userCancelOrder`,
`UserServiceController::cancel`), neither of which has a confirmation
dialog in the real source, just an instant status flip and a flash message.
The flash text itself differs by kind, matching two different real strings
rather than one invented one: **"Order canceled successfully"** for a
product order, **"Successfully Canceled"** for a service order.

Tapping **View** does *not* open a custom order-detail screen, because
production doesn't have one. Every order row's "View" button in the real
site links straight back to that item's own public listing or service
page. This screen does the same — `context.go('/listing/:id')` for goods,
`context.go('/service/:id')` for services — reusing Phase 1's existing
detail screens rather than building a redundant one. `.go` rather than
`.push` is deliberate here: `/listing/:id`
and `/service/:id` are nested under the Home tab's own branch, and pushing
into another branch's nested route from Orders (which lives on the Profile
branch) risks the same go_router `StatefulShellRoute` cross-branch quirk
already documented and fixed on the Cart screen's "Start Order" button —
`.go` sidesteps it by forcing a full route-tree resolution instead of a
same-branch push.

### Messaging

Reached from the Message tab in the bottom nav. Production's own mobile
bottom-nav "Message" button, once signed in, links straight to
`chatHold.blade.php` ("Chat History") — not to the two-pane desktop inbox
(`message.blade.php`) — so that's the screen a buyer actually lands on,
and this app matches it: a heading that reads **"Chat History"** when there
are conversations, or production's own real (slightly ungrammatical)
empty-state text, **"Your have no chat history,"** when there are none.

Each row in the list, though, borrows its *content* from
`message.blade.php`'s own sidebar instead of `chatHold`'s — avatar, the
other participant's name, a truncated last-message preview, a relative-ish
timestamp, and an unread-count badge. `chatHold`'s own version of this same
row has its timestamp and message preview commented out in the real
source, which reads as an abandoned, half-finished bit of markup rather
than a deliberate "Chat History shows less than the full inbox" design
choice — so the richer, fully-rendered version of the row is used here
instead.

Tapping a thread opens a single-column conversation screen — the mobile
equivalent of the right-hand pane in production's two-pane desktop layout,
since there's no room for both panes side by side on a phone. It has a
small header (back arrow, the other participant's avatar and name,
in place of the two-pane layout's single "Messaging" page title, which
wouldn't make sense repeated per-conversation on mobile), a scrolling
column of message bubbles — sent messages right-aligned in green, received
messages left-aligned in grey, each with a `MMM d / h:mm a` timestamp — and
a composer: an attachment icon (stubbed; production's real attachment flow
needs a backend this app doesn't have), a "Type a message" field, and a
**Send** button. That button is deliberately a labeled button, not an
icon — production's own composer literally has the word "Send" on it, not
just a paper-plane glyph (a paper-plane *icon-only* send button does exist
in production's source, but inside the dead, commented-out Livewire
component — the one actually rendered today uses the text button).

Opening a conversation immediately marks it read and clears its unread
badge, mirroring `MessageController::index` flipping the other
participant's messages to seen the instant the buyer opens that thread.
Sending a message appends it to the conversation, clears the composer, and
bumps that thread back to the top of Chat History — mirroring production
touching the chat's `updated_at` on every new message, which is what makes
an active conversation resort to the top of the real inbox too.

Nothing in this buyer-only app can ever start a brand new conversation on
its own initiative — reading `ServiceController::chat`, the route behind
production's own "message a seller" icon, found that it doesn't open a chat
UI at all; it just redirects back to the listing page, which looks like an
unfinished feature in production itself. The "Contact Now" / "Contact
Supplier" buttons on the two detail screens reflect that honestly: tapping
them shows *"Starting a new chat isn't available yet — open an existing
one from Chat History"* rather than silently failing or claiming a feature
that isn't really there. Two example conversations are seeded so the
feature isn't permanently empty regardless — the same reasoning Phase 1
used to seed the Projects board, since nothing else in this app's scope
could ever populate Messaging on its own.

### Notifications

Reached by tapping the bell icon in the shared top bar, which now does
exactly what production's own bell does: shows a plain numeric unread-count
badge — hidden entirely at zero, with no "99+" cap, matching
`Auth::user()->unreadNotifications->count()` rendered with no extra
formatting — and navigates straight to a full **All Notifications** list.
Production's bell behaves the same way on mobile; the dropdown preview
that exists in its source is a separate, desktop-only element.

The list itself, a **"Mark as all read"** link sitting at the top, and each
row's thumbnail + bold title fragment + plain message text + relative
timestamp are all copied from `notifications.blade.php` and the real
`App\Notifications\*` classes' exact `msg` strings — for example *"Seller
is accept your order"*, *"project is bid by the seller"*, *"the project is
completed, please check and pay the payment."* Production has no leading
icon-per-notification-type system at all; every row's thumbnail is simply
the related listing's photo or the other person's avatar, which is what
this screen does too, rather than inventing a bell/cart/chat icon scheme
production doesn't have.

Production itself has no "nothing here" copy anywhere in the notifications
feature — not on the full page, not in its dropdown. That's a genuine gap
in the real source, not a deliberate omission worth preserving, so this
screen's empty state is an authored addition instead, written in this
app's existing "Woops ...!" house style (already used by Cart and
Favourites) rather than invented from nothing or left blank.

Like Messaging, nothing in this app can generate a real notification on its
own — every real type originates from a seller or admin action this app
has no role to perform — so a handful are seeded using production's real
copy and types, standing in for the kind of history a buyer would
accumulate over time.

## Complete user flow

1. The buyer checks out (Phase 2) or hires a service (Phase 3). That order
   now appears under "My Egoola" → **My Orders**, on the Products or
   Services tab depending on which it was, with status "Please wait for
   accept order" / "Order is pending".
2. They can tap **View** at any time to reopen that item's own listing
   page, or — only while it's still pending — tap **Cancel** to cancel it
   immediately, with a flash message confirming it and the status line
   flipping to "The Order was cancel".
3. A seller messages them about something (seeded for this phase, since
   the app has no seller role to generate a real one); an unread badge
   appears on the Message tab. The buyer opens **Chat History**, taps the
   thread (its badge clears on open), reads the conversation, types a
   reply, and taps **Send** — their reply appears immediately and the
   thread moves back to the top of the list.
4. Separately, an unread badge appears on the bell icon. The buyer taps it,
   reviews **All Notifications**, taps an individual row to mark just that
   one read, or taps **Mark as all read** to clear every badge at once with
   one confirming flash message.

## Screen-by-screen map: what you see → which widget draws it

### My Orders (`/profile/orders`)

| What you see | Widget | File |
|---|---|---|
| "My Orders" heading + Products/Services tab bar | `TabBar` inside `OrdersScreen` | [orders_screen.dart](../lib/features/orders/presentation/orders_screen.dart) |
| One order card (thumbnail, title, qty/price/total, date, status, View, Cancel) | `_OrderCard` | [orders_screen.dart](../lib/features/orders/presentation/orders_screen.dart) |
| Empty-tab state ("You have no pending Product" / "You did not any order.") | `EmptyState` | [empty_state.dart](../lib/core/widgets/empty_state.dart) |

### Chat History (`/messages`)

| What you see | Widget | File |
|---|---|---|
| "Chat History" / "Your have no chat history" heading | `Text` inside `MessagesScreen` | [messages_screen.dart](../lib/features/messaging/presentation/messages_screen.dart) |
| One thread row (avatar, name, preview, timestamp, unread badge) | `_ThreadRow` | [messages_screen.dart](../lib/features/messaging/presentation/messages_screen.dart) |

### Conversation screen (`/messages/:threadId`)

| What you see | Widget | File |
|---|---|---|
| Back arrow + participant avatar/name header | `Row` inside `ConversationScreen` | [conversation_screen.dart](../lib/features/messaging/presentation/conversation_screen.dart) |
| Message bubbles (sent/received, with timestamp) | `_MessageBubble` | [conversation_screen.dart](../lib/features/messaging/presentation/conversation_screen.dart) |
| Attachment icon, "Type a message" field, Send button | `Row` (composer) inside `ConversationScreen` | [conversation_screen.dart](../lib/features/messaging/presentation/conversation_screen.dart) |

### All Notifications (`/notifications`)

| What you see | Widget | File |
|---|---|---|
| "All Notifications" heading + "Mark as all read" | `Row` inside `NotificationsScreen` | [notifications_screen.dart](../lib/features/notifications/presentation/notifications_screen.dart) |
| One notification row (thumbnail, bold title + message, timestamp, unread dot) | `_NotificationRow` | [notifications_screen.dart](../lib/features/notifications/presentation/notifications_screen.dart) |
| Empty state ("Woops ...! No Notifications Found.") | `EmptyState` | [empty_state.dart](../lib/core/widgets/empty_state.dart) |

### Shared chrome

| What you see | Widget | File |
|---|---|---|
| Bell icon + unread-count badge | `Stack` inside `_TopBar` | [app_shell.dart](../lib/core/widgets/app_shell.dart) |
| Message tab icon + unread-count badge | `Stack` inside `_NavButton` | [app_shell.dart](../lib/core/widgets/app_shell.dart) |
| "My Orders" row on the My Egoola tab | `ListTile` inside `ProfileScreen` | [profile_screen.dart](../lib/features/profile/presentation/profile_screen.dart) |

## The widget trees

**My Orders (`/profile/orders`):**

```
OrdersScreen                               features/orders/presentation/orders_screen.dart
└─ DefaultTabController(length: 2)
   └─ Scaffold
      └─ Column
         ├─ Text ("My Orders")
         ├─ TabBar (Products, Services)
         └─ Expanded
            └─ TabBarView
               ├─ _OrderList (goods)    → EmptyState | ListView.separated of _OrderCard
               └─ _OrderList (services) → EmptyState | ListView.separated of _OrderCard
```

**Chat History (`/messages`):**

```
MessagesScreen                             features/messaging/presentation/messages_screen.dart
└─ Scaffold
   └─ Column
      ├─ Text ("Chat History" / "Your have no chat history")
      └─ Expanded
         └─ ListView.separated of _ThreadRow
```

**Conversation (`/messages/:threadId`):**

```
ConversationScreen                         features/messaging/presentation/conversation_screen.dart
└─ Scaffold
   └─ Column
      ├─ Row (back arrow, avatar, participant name)
      ├─ Divider
      ├─ Expanded
      │  └─ ListView.builder (reverse: true) of _MessageBubble
      ├─ Divider
      └─ Row (attachment icon, TextField, "Send" TextButton)
```

**All Notifications (`/notifications`):**

```
NotificationsScreen                        features/notifications/presentation/notifications_screen.dart
└─ Scaffold
   └─ Column
      ├─ Row (Text "All Notifications", TextButton "Mark as all read")
      └─ Expanded
         └─ EmptyState | ListView.separated of _NotificationRow
```

## Routes

| Path | Screen | Opened from |
|---|---|---|
| `/profile/orders` | `OrdersScreen` | "My Orders" on the My Egoola tab |
| `/messages/:threadId` | `ConversationScreen` | Tapping a thread on the Message tab |
| `/notifications` | `NotificationsScreen` | The bell icon in the shared top bar |

`/profile/orders` is nested under the Profile branch, next to Favourites
and Projects. `/messages/:threadId` is nested directly under the Message
branch's own root (`/messages`), so opening and closing a conversation is a
same-branch push/pop with no special handling needed. `/notifications` is
nested under the Home branch but reached with `context.go(...)` rather than
`context.push(...)`, since the bell is reachable from every tab and a
same-branch push isn't guaranteed — the same go_router
`StatefulShellRoute` cross-branch-push quirk documented on
`listing_detail_screen.dart`'s "Start Order" button applies here too. See
[app_router.dart](../lib/core/router/app_router.dart).

## How the different parts are connected

- `Order` gained two fields this phase was the first to actually need:
  `listingId` (so "View" can reopen the real listing/service page) and
  `quantity` (so a goods order can show Qty × Price = Total the way
  production's own table does, instead of a single pre-multiplied line
  total the way Phase 2's checkout originally stored it). `OrderStatus` was
  narrowed from Phase 0's six guessed values down to the four values
  production's real `delivary`/`accept` fields actually use — this is the
  phase that settles what an order's real status model looks like, the same
  way Phase 1 settled Home's real layout after Phase 0's guess.
- `ChatRepository` and `NotificationRepository` were converted from Phase
  0's `Future`-returning stubs to the same synchronous, locally-mutated
  shape every other buyer-owned feature in this app already uses — cart,
  favourites, orders, projects. Phase 0 guessed these two would need an
  async "loading" state the way a real network fetch would; since there's
  no backend anywhere in this app, that guess never actually applied, the
  same kind of correction Phase 1 made to Home's content.
- `chatThreadsProvider` (a `NotifierProvider`) and `chatMessagesProvider` (a
  `NotifierProvider.family`, keyed by thread id) mirror the
  `cartItemsProvider`/`ordersProvider` pattern exactly: a plain in-memory
  list a buyer's own actions mutate directly, with no network round-trip to
  wait on.
- `unreadMessageCountProvider` and `unreadNotificationCountProvider` are
  both small derived `Provider`s computed from the underlying thread/
  notification lists (`fold`ing unread counts, filtering unread flags) —
  neither is separate state that has to be kept in sync by hand; they
  update automatically whenever the lists they're derived from change.
- The bottom nav's Message icon and the top bar's bell icon both gained a
  small numeric badge built the same way — a `Stack` with a `Positioned`
  count bubble, hidden entirely when the count is zero, matching
  production's own "no badge at all below one" behavior rather than
  showing an empty "0".

## Testing performed

- `flutter analyze` — no issues.
- `flutter test` — the existing widget test still passes.
- Full manual walkthrough on the Android emulator (Pixel, API 35):
  - Confirmed the bell badge and Message-tab badge both show the correct
    seeded unread counts on first launch, and both disappear once
    everything is read — no stale badge left behind either way.
  - Opened **All Notifications**, checked every seeded row's thumbnail,
    bold title fragment, message text, and relative timestamp, tapped
    **Mark as all read**, and confirmed every unread dot cleared along with
    the flash text "All mark as read" and the bell badge disappearing.
  - Opened **Chat History**, opened the unread thread, confirmed its badge
    cleared the instant the conversation opened, typed and sent a new
    message, and confirmed it appeared immediately as an outgoing green
    bubble with a correct timestamp, the composer cleared, and the thread
    moved back to the top of Chat History with the new message as its
    preview.
  - Added a product to the cart from its detail screen and completed the
    full Checkout flow (Contact Name, Address, cascading District → Thana
    selection, Zip, Mobile Phone), then confirmed the new order appeared on
    **My Orders**'s Products tab with the correct quantity, unit price, and
    computed total (an order placed with quantity 2 correctly showed "2 ×
    BDT 3800 ৳ = BDT 7600 ৳").
  - Tapped **View** on that order and confirmed it reopened the real
    listing detail page rather than a separate order-detail screen; went
    back to My Orders (branch state preserved the tab and scroll position
    correctly) and tapped **Cancel**, confirming the status line flipped to
    "The Order was cancel", the Cancel button disappeared, and the flash
    message read exactly "Order canceled successfully".
  - Confirmed both the Products and Services tabs show the correct,
    production-matching empty-state copy ("You have no pending Product" /
    "You did not any order.") before any order of that kind exists.

## Known simplifications (mock-data-era, documented on purpose)

- Products and Services orders live on two tabs of one screen instead of
  production's six separate pages — the Phase Tracker's own plan for this
  phase, and a reasonable one given there's no equivalent of a multi-page
  sidebar in a mobile app.
- There's no order-detail screen, because production doesn't have one
  either — "View" reopens the listing/service page, matching the real site
  exactly rather than inventing a screen to fill the gap.
- `OrderStatus.accepted` and `OrderStatus.completed` exist in the model and
  the status-copy table but can't currently be reached by any buyer action,
  since both require a seller this app doesn't model. They're there for
  future mock/seed data to use, not dead code left over from a guess.
- Chat and notifications are both seeded with a handful of realistic
  examples rather than starting empty, since — unlike Cart or Orders —
  nothing in this buyer-only app could ever populate them through normal
  use. The seeded content, copy, and types are all taken directly from
  production's real source, not invented.
- "Contact Now" (service detail) and "Contact Supplier" (product detail)
  show a snackbar explaining that starting a *new* conversation isn't
  available yet, rather than opening one — production's own equivalent
  entry point, `ServiceController::chat`, turns out not to open a real chat
  either; it just redirects back to the listing page. Wiring these buttons
  up to actually create a new thread would mean building "find-or-create a
  conversation for this seller," which is a reasonable next increment for
  this feature but wasn't part of this phase's scope.
- Message attachments (the paperclip icon) are stubbed with a snackbar
  rather than built, the same way Share was stubbed in earlier phases —
  both need a backend this mock app doesn't have.
- No annotated screenshots are included in this phase's screen-by-screen
  map (unlike Phases 1–2's `doc/images/phase{N}/` galleries) — the tables
  above list the same information in text form, and screenshots can be
  captured and added later the same way those were.
