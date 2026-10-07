# Phase 3 — Services: Hire & Bidding

## What this phase does

This phase wires up what a buyer can actually do with a service listing
beyond just reading about it. It adds two things:

1. **Hire** — tapping **Service Order** on a service's detail screen opens
   a read-only recap of that gig's terms, followed by a payment-method
   choice. Picking a method places a real order (the same `ordersProvider`
   Phase 2's checkout writes into) and shows a confirmation screen.
2. **Projects** — a second, completely separate way for a buyer to get
   services done: instead of accepting one seller's listed price, the buyer
   posts their own need (title, location, category, schedule, budget,
   description) to a public board, and any seller can apply. This app has
   no seller role, so it models the buyer-facing half of that board — seeing
   other posted projects, and posting your own — not the applying half.

Both started life as a single idea, "let a buyer propose their own terms,"
but turned out to map onto two different, unrelated real production
features once the actual source was read — see **Why we need it** and the
correction noted in the Phase Tracker.

## Why we need it

Production has a real **Hire** concept (`hire.blade.php`, `HireController`,
`ServiceOrderController`): a buyer accepting a specific seller's gig at its
listed terms and choosing how to pay. This phase's first draft also
invented a per-listing "Place a Bid Instead" button, reasoning that if a
buyer could hire at the listed price, they should also be able to counter
with their own — a plausible-sounding feature that turns out not to exist
in production at all.

Reading `SellerBuyerController` and `BidController` directly (rather than
guessing from the Hire page alone) corrected this: production's real
bidding model is a **public Projects board** (`route('switchuser',
'Projects')`) — a buyer posts a need, and it's *sellers*, not buyers, who
bid on it by applying. The "Place a Bid Instead" button and its `Bid`
domain model, `BidRepository`, and `BidScreen` were removed once this was
discovered, and replaced with the real thing: a Projects board a buyer can
browse and post to. This is exactly the kind of correction the project's
standing instruction calls for — match the real site, don't invent a
plausible-sounding feature it doesn't actually have — and it's documented
here (and in the Phase Tracker) rather than quietly dropped, since an
earlier pass's mistake is still useful context for later phases.

## How it works

### Hire

Tapping **Service Order** on a service's detail screen opens **Hire The
Seller** — a read-only recap of the gig's own terms: Service Title, Hire
For (Fixed Price, matching this app's seller-posted-gig data), Service
Budget, Total Amount, and Service Description, each rendered as a disabled-
looking label/value pair rather than an editable field. This mirrors
production's own Hire page, which shows an *already-accepted bid's* terms
as disabled fields — this app has no separate bid to recap, so it recaps
the gig's own listed terms instead, which is the closest real equivalent
available without a seller role.

Below the recap is **Select Your Payment Method**. Unlike a typical
checkout, there's no separate "Confirm" button — tapping a payment tile *is*
the confirm action, exactly like production. Only two tiles are offered,
**Cash on Delivery** and **Bkash**, because those are the only two payment
options actually live in production's own markup; Nagad, Rocket, Upay,
card, and bank tiles exist in the real page's source but are commented out
there, which in practice means disabled. Tapping either tile creates one
`Order` (`OrderKind.service`, status `placed`) and navigates to a shared
**"Hired Successfully"** confirmation screen.

### Projects

Reached from "My Egoola" → **Switch To Projects**, this is a plain,
guest-browsable feed of buyer-posted needs — production's own board shows
it to anyone, logged in or not, which is why this app doesn't gate it
behind any login state either. Each card shows the project's title, an
**Urgent** tag when set, its category and location (thana, district), a
3-line description preview, the computed total price (with "total"
appended for hourly projects, so "BDT 2,400 total" reads differently from a
flat "BDT 2,400"), how long ago it was posted, and an **Apply** button.

Production renders that Apply button identically for every viewer, buyer or
guest — it's only *after* tapping it, inside `BidController`, that
production turns away anyone without a seller account with a flash message:
**"Please Register as a Seller then you can apply service."** Since this
app has no seller role for anyone to ever have, there's no point round-
tripping through a bid form the buyer could never actually submit — tapping
**Apply** here shows that exact flash message immediately instead.

A floating **Post a Project** button opens **Post Your Project**, modeled
directly on `postService.blade.php`'s real buyer-facing form:

- **Project Title** (free text, pre-filled with `"Need "` the way
  production's own placeholder/default text does)
- **District** and **Thana** (the same cascading dropdown pair used
  elsewhere in this app — picking a District unlocks and resets Thana)
- **Category** (populated from the same services category list Home and
  category-browsing use, independent of whichever marketplace mode the
  buyer happened to be in before opening this form — posting a project is
  always a Services-side action in production, `ServiceGrand::orderBy
  ('name')`, regardless of what the buyer was last browsing)
- **Start time** / **End time** — each opens the platform's native date
  picker followed immediately by a time picker, combining into one
  `DateTime`
- **Hire For** — Fixed Price or Hourly Rate, a `RadioGroup` that swaps the
  amount field below it: a single "Price (BDT)" field for Fixed Price, or a
  "BDT / hr" field plus a "Total hour" field for Hourly Rate
- **Total Amount** — read-only, computed live as the price (Fixed) or
  price × hours (Hourly) changes, exactly like `Project.totalAmount`
- **Project Description** — validated to between 30 and 300 characters,
  matching the helper text shown under the field
- **Mark as Urgent** — a plain checkbox, shown as the red "Urgent" tag on
  the card once posted
- **Post** — submits the form

Submitting runs through the same two-stage validation production's own
form implies: first, the `Form`'s own field-level validators (Title
required, a valid amount, description length); then a second check for the
fields that don't carry a visible red asterisk but are still required —
District/Thana/Category and Start/End time — each showing its own
SnackBar message (**"Please select a District, Thana, and Category."**,
**"Please select a Start and End time."**) rather than silently failing or
submitting incomplete data. A valid submission adds the project to the
shared `projectsProvider` list (marked `postedByMe: true`, distinguishing it
from the seeded mock projects standing in for other buyers), shows
**"Service Post Success"**, and returns to the Projects board, where the new
post now appears at the top.

## Complete user flow

1. The buyer opens a service's detail screen, same as Phase 1.
2. They tap **Service Order**: they review the read-only recap of the
   gig's terms, pick **Cash on Delivery** or **Bkash**, and are immediately
   taken to **"Hired Successfully"**, with a new service order now sitting
   in their order history.
3. Separately — not from a service's detail screen at all — the buyer can
   tap "My Egoola" → **Switch To Projects** to browse what other buyers have
   posted needing a seller.
4. Tapping **Apply** on any project immediately shows **"Please Register as
   a Seller then you can apply service"**, since applying is a seller-only
   action this app doesn't model for anyone.
5. Tapping **Post a Project** opens the posting form. Filling in every
   field and tapping **Post** validates everything, shows **"Service Post
   Success"**, and the buyer's own new post appears at the top of the
   board, tagged **Urgent** if they checked that box.

## Screen-by-screen map: what you see → which widget draws it

### Hire screen (`/hire/:listingId`)

| What you see | Widget | File |
|---|---|---|
| Seller avatar + name | `Row` + `CircleAvatar` inside `HireScreen` | [hire_screen.dart](../lib/features/hiring/presentation/hire_screen.dart) |
| Read-only recap: Service Title, Hire For, Service Budget, Total Amount, Service Description | `_ReadOnlyField` (×5) | [hire_screen.dart](../lib/features/hiring/presentation/hire_screen.dart) |
| "Select Your Payment Method" + the two tiles | `_PaymentTile` (×2) | [hire_screen.dart](../lib/features/hiring/presentation/hire_screen.dart) |

### Projects board (`/profile/projects`)

| What you see | Widget | File |
|---|---|---|
| "Projects" heading | `Text` inside `ProjectsScreen` | [projects_screen.dart](../lib/features/projects/presentation/projects_screen.dart) |
| One project card (title, Urgent tag, category/location, description, total, posted-ago, Apply) | `_ProjectCard` | [projects_screen.dart](../lib/features/projects/presentation/projects_screen.dart) |
| "Post a Project" floating button | `FloatingActionButton.extended` inside `ProjectsScreen` | [projects_screen.dart](../lib/features/projects/presentation/projects_screen.dart) |

### Post Your Project form (`/profile/projects/post`)

| What you see | Widget | File |
|---|---|---|
| Project Title field | `TextFormField` inside `PostProjectScreen` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| District / Thana dropdowns | `_Dropdown` (×2) | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| Category dropdown | `_Dropdown` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| Start time / End time pickers | `_DateField` (×2) | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| "Hire For" Fixed Price / Hourly Rate toggle | `RadioGroup<ProjectPriceType>` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| Price/rate + Total hour fields | `TextFormField` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| Total Amount (computed, read-only) | `InputDecorator` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| Project Description | `TextFormField` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| Mark as Urgent checkbox | `CheckboxListTile` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |
| Post button | `ElevatedButton` | [post_project_screen.dart](../lib/features/projects/presentation/post_project_screen.dart) |

## The widget trees

**Hire (`/hire/:listingId`, `/hire/:listingId/success`):**

```
HireScreen                                 features/hiring/presentation/hire_screen.dart
└─ Scaffold
   └─ SingleChildScrollView
      └─ Column
         ├─ Row (seller avatar + name)
         ├─ Container (read-only recap: Title, Hire For, Budget, Total, Description)
         └─ Row (Cash on Delivery, Bkash payment tiles)
```

**Projects board (`/profile/projects`):**

```
ProjectsScreen                             features/projects/presentation/projects_screen.dart
└─ Scaffold
   ├─ Column
   │  ├─ Text ("Projects")
   │  └─ Expanded
   │     └─ ListView.separated of _ProjectCard
   └─ FloatingActionButton.extended ("Post a Project")
```

**Post Your Project (`/profile/projects/post`):**

```
PostProjectScreen                          features/projects/presentation/post_project_screen.dart
└─ Scaffold
   └─ SingleChildScrollView
      └─ Form
         ├─ TextFormField (Project Title)
         ├─ _Dropdown × 2 (District, Thana)
         ├─ _Dropdown (Category)
         ├─ _DateField × 2 (Start time, End time)
         ├─ RadioGroup<ProjectPriceType> (Fixed Price / Hourly Rate)
         ├─ TextFormField (Price/rate) [+ TextFormField (Total hour) if Hourly]
         ├─ InputDecorator (Total Amount, read-only)
         ├─ TextFormField (Project Description)
         ├─ CheckboxListTile (Mark as Urgent)
         └─ ElevatedButton ("Post")
```

## Routes

| Path | Screen | Opened from |
|---|---|---|
| `/hire/:listingId` | `HireScreen` | "Service Order" on a service's detail screen |
| `/hire/:listingId/success` | `OrderSuccessScreen` | Picking a payment method on the Hire screen |
| `/profile/projects` | `ProjectsScreen` | "My Egoola" → Switch To Projects |
| `/profile/projects/post` | `PostProjectScreen` | "Post a Project" on the Projects board |

All four are nested inside the shell (Hire under the Home branch, Projects
and its post form under the Profile branch) rather than declared as
standalone top-level routes, so `AppShell`'s top bar and bottom nav stay
visible throughout — confirmed correct by reading the Blade source directly
rather than guessing: `hire.blade.php` and `postService.blade.php` both
`@extends('frontEnd.master')`, the same shared layout as every other page,
with no indication either hides the surrounding chrome. See
[app_router.dart](../lib/core/router/app_router.dart).

## How the different parts are connected

- `HireScreen` doesn't have its own repository — hiring a service writes
  directly into `ordersProvider`, the same Notifier Phase 2's checkout
  writes into, using `OrderKind.service` where checkout uses
  `OrderKind.goods`. Both flows feed the same order history, which Phase 4
  builds the screens for.
- `projectsProvider` (a `NotifierProvider`, same shape as `cartItemsProvider`
  and `ordersProvider`) holds the Projects board as a plain synchronous
  list via `ProjectRepository`/`MockProjectRepository`. Unlike the cart or
  order history, this list is seeded with a couple of other buyers' posts
  on startup — production's board is a shared, public feed that would never
  realistically start out completely empty for a new visitor, the same
  reasoning Phase 1 used for seeding mock listings.
- `projectCategoriesProvider` deliberately ignores `marketplaceModeProvider`
  and always asks `CatalogRepository` for the Services category list,
  matching production's own `ServiceGrand::orderBy('name')` — posting a
  project is always a Services-side action regardless of which marketplace
  the buyer was last browsing.
- `Project.totalAmount` and `PostProjectScreen`'s own `_totalAmount` getter
  both implement the same rule: the flat amount for Fixed Price, or
  amount × hours for Hourly Rate — one on the posted model, one on the
  in-progress form, so the number shown while filling out the form matches
  exactly what the card will show once posted.
- Both `HireScreen` and `ProjectsScreen`/`PostProjectScreen` read listings
  and categories through the same `listingByIdProvider`/`catalogRepositoryProvider`
  Phase 1 built — there's no separate "hire data" or "projects data" fetch
  layer.

## Testing performed

- `flutter analyze` — no issues.
- `flutter test` — the existing widget test still passes.
- Full manual walkthrough on the Android emulator (Pixel, API 35):
  - Opened a service, tapped **Service Order**, confirmed the read-only
    recap matched that service's real title, price, and description, tapped
    **Cash on Delivery**, and confirmed **"Hired Successfully"** appeared
    with a new service order now present.
  - Opened the Projects board from "My Egoola" → Switch To Projects and
    confirmed both seeded mock projects render correctly (title, category,
    location, description, computed total, posted-ago text).
  - Tapped **Apply** on a seeded project and confirmed the exact production
    flash message **"Please Register as a Seller then you can apply
    service"** appears, with no form ever shown.
  - Opened **Post a Project** and worked through the full form: confirmed
    District → Thana cascading (Thana stays disabled until a District is
    chosen, and resets if the District changes), confirmed the Category
    dropdown lists the real service category names, confirmed choosing
    **Hourly Rate** swaps in the BDT/hr + Total hour fields and the
    computed Total Amount updates live as either value changes, and typed a
    description within the 30–300 character range.
  - Confirmed submit-time validation: leaving Start/End time empty and
    tapping **Post** shows **"Please select a Start and End time."** instead
    of submitting; filling in both and resubmitting adds the post and shows
    **"Service Post Success"**, with the new post appearing at the top of
    the board, tagged **Urgent** when that box was checked.
  - Confirmed the Favourites screen's service rows route to this same Hire
    screen (`context.push('/hire/:listingId')`), not to a separate flow.
- **Correction found and acted on during this phase:** the first pass built
  a "Place a Bid Instead" button and a `Bid`/`BidScreen`/`BidRepository`
  that don't exist in production. Reading `SellerBuyerController` and
  `BidController` directly (rather than guessing from the Hire page alone)
  showed production's real bidding model is the public Projects board
  described above — the invented Bid feature was removed and replaced with
  it. See the Phase Tracker's note on this phase for the full record.

## Known simplifications (mock-data-era, documented on purpose)

- This app has no seller role at all, so the Projects board only ever shows
  its buyer-facing half — browsing what's posted and posting your own.
  Nothing here lets anyone actually apply to a project, since that's a
  seller-only action in production.
- Hire's payment-method tiles are Cash on Delivery and Bkash only, matching
  which tiles are actually live (not commented out) in production's own
  markup — Nagad, Rocket, Upay, card, and bank are left out for the same
  reason.
- The Post Project form's Start/End date pickers use Flutter's built-in
  `showDatePicker`/`showTimePicker` dialogs rather than production's
  flatpickr calendar widget — same information collected, a standard
  platform picker instead of a custom one.
- `postService.blade.php`'s Sub-Category field and image/video upload are
  left out of the posting form — sub-categories aren't modeled in this
  app's mock category data yet, and there's no backend to upload media to.
- The Projects board is seeded with two other buyers' posts so it isn't
  empty on first run, the same reasoning Phase 1 used for seeding mock
  listings; a buyer's own posts (`postedByMe: true`) are kept separate in
  the model from that seeded content, even though both render identically
  on the board today.
