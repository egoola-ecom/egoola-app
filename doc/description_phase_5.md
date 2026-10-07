# Phase 5 — Account & Profile

## What this phase does

This phase gives the buyer app its first concept of "being signed in" at
all. Every previous phase — Cart, Checkout, Orders, Favourites, Messaging,
Notifications, Projects — worked without any account because there wasn't
one yet; a guest could do everything. Phase 5 adds:

1. **Sign Up** — production's real two-step flow (verify an identifier,
   then fill in buyer information), adapted into one screen with an
   internal step instead of two separate routes.
2. **Sign In** — email/phone + password, with "Stay Signed In" and a link
   into Forgot Password.
3. **Forgot Password** — production's real phone-OTP-reset branch and its
   real email-link branch, both modeled.
4. **Change Password** — a standalone screen for an already-signed-in buyer.
5. **Edit Profile** ("Contact Information") — the one block of production's
   edit-profile page that actually applies to a buyer.
6. **Become a Seller** — production's real "Seller Information" form, which
   re-confirms the buyer's existing password and moves the account into a
   pending-review state.
7. **Leave a Review** — a star-rating + comment dialog on a *completed*
   order, matching production's real per-order review gate, with the
   submitted review now actually rendering on the service's own detail
   page instead of a placeholder sentence.

Everything else in the app keeps working exactly as it did for a guest —
this phase adds an account on top, it doesn't wall anything off behind one
(see Known Simplifications).

## Why we need it

Every one of production's account-related pages sits behind its own
pre-login routes or behind the login wall itself, so none of it could be
checked by browsing the live mobile site the way Phase 1's Home tab was.
The only way to get the real field names, flow order, and copy was to read
the Laravel source directly: `app/Http/Controllers/Auth/*`,
`app/Http/Livewire/VerifyController.php`, `UserController`,
`ProfileController`, `SellerBuyerController`, and `ReviewController`, plus
the Blade views they render.

That reading turned up a handful of things worth calling out before the
per-feature detail below, because each one changed what got built:

- **Registration is gated behind a separate verification step.** You can't
  reach `/register` in production at all until `/verify` has already
  succeeded — `RegistersUsers::showRegistrationForm()` redirects you back
  if you try. The "Sign up" flow here reproduces that gate, just inside one
  screen instead of two routes.
- **There's no real OTP delivery in a mock build.** Production sends a
  real SMS/email with a 6-digit code. This app obviously can't, so the
  generated code is surfaced directly in the confirmation message instead
  — clearly labeled "(Demo code: …)" so it reads as an authored stand-in,
  never as if it were copied from production's own UI text.
- **Editing a buyer's profile is much narrower than editing a seller's.**
  `editProfile.blade.php` wraps the name/avatar/password fields and the
  "About Myself"/skills/experience fields in `@if ($user->userInfo->section
  == 1)` and `@if (session('service'))` — both seller-only. A buyer only
  ever sees the "Contact Information" block. Building a combined
  name+avatar+password+contact edit screen would have been inventing a
  buyer capability production doesn't give them.
- **"Become a Seller" has no explainer page.** `SellerBuyerController`
  goes straight from the menu tap to a full "Seller Information" form —
  there's no marketing copy, no "why sell on Egoola" screen first. And the
  password field on that form isn't a new seller password; it re-confirms
  the buyer's *existing* account password as a security check before
  flipping `section` to seller.
- **A review always ties to one specific completed order.**
  `ReviewController::store` hard-requires a matching `Billing` row (for a
  product) or `ServiceOrder` row (for a service) owned by the current user
  before it will accept a review at all — there's no freeform "review any
  listing" entry point anywhere in production.

## How it works

### Sign Up

Reached from "My Egoola" → **Sign up** (guest only). Production's real
flow is two pages: `/verify` (Livewire component, heading **"Sign up"**,
a *"Number / Email"* field, a terms checkbox) sends a 6-digit code and only
then unlocks `/register` (heading **"Buyer Information"**, step indicator
**"1 Verification / 2 Information / Complete"**). This app keeps both
steps' exact labels, order, and copy, but as one `SignUpScreen` with an
internal `_step` (0 = Verification, 1 = Information) instead of two
routes — see Known Simplifications for why.

Step 0: typing an identifier and checking the terms box, then tapping
**Send Code** generates a 6-digit code and shows either production's real
phone copy (*"OTP Send Successfully. OTP will expire in 3 minutes"*) or
email copy (*"Please check email for verification code."*), each with a
demo code appended. Entering that code and tapping **Verify** checks it;
a mismatch shows production's own *"The OTP does not match"*; a match
advances to step 1. **Resend Verify Code** and **Change** do exactly what
their labels say.

Step 1 shows the real "Buyer Information" field set: Username (read-only,
the verified identifier), Full name, Mobile number, Country (locked
Bangladesh), District/Thana (the same dependent dropdowns Checkout uses,
pulled out into a shared `DistrictThanaFields` widget this phase), Address,
Password (min 8, matching production's own hint text), Confirm Password,
and a Profile Image picker stubbed with a snackbar (no `image_picker`
dependency in this app yet). Tapping **Submit** validates, calls
`AuthRepository.register(...)` (which auto-signs-in the new account, same
as production), and returns to the Profile tab already showing the signed-
in state.

### Sign In

Reached from "My Egoola" → **Sign in**, or from Sign Up's "Already have an
Account?" link. Matches `login.blade.php` field-for-field: **Account**
(*"Phone Number or Email"*, since production stores a phone number in the
same `email` column), **Password**, a **Stay Signed In** checkbox (cosmetic
here — there's no cross-launch persistence to opt into in an in-memory mock
app), **Forget Password?**, **Sign In**, and a **Need an Account? Sign Up**
footer. A failed login shows production's own exact message: *"These
credentials do not match our records."* A seeded demo account
(`demo@egoola.com` / `password123`) exists purely so Sign In has something
to log into without registering first.

### Forgot Password

Reached from Sign In's **Forget Password?** link. Production branches
entirely on what's typed into one field at `/password/email`: a phone
number gets a real OTP → reset-code → new-password mini-flow; an email
address falls through to Laravel's stock *"We have emailed your password
reset link!"* flash and stops there (there's no real mailbox to click
through to in a mock build, so that's also where this screen's email
branch ends — a deliberate, honest stopping point, not a missed feature).
The phone branch's three steps (identifier, OTP, new password) are kept
as one screen's internal steps, same reasoning as Sign Up, with each
step's heading, body copy, and button text taken directly from
`passwords/{email,code,resetPhone}.blade.php`.

### Change Password

Reached from "My Egoola" → **Change Password** (signed-in only). Three
fields — Old Password, New Password, Confirm New Password — exactly
matching `/password/change`'s placeholders. The three real flash messages
are reproduced verbatim depending on outcome: *"The password you entered
is incorrect!"*, *"Passwords must be same!"*, *"Password change
successfully!"*.

### Edit Profile

Reached from "My Egoola" → **Edit Profile** (signed-in only). This is
`editProfile.blade.php`'s "Contact Information" block and nothing else —
see Why We Need It above for why the name/avatar/password fields aren't
here. The fields are **Your User ID** (disabled), **Your Facebook
Address**, **Your Whatsapp Address**, **Your Email Address** (bound to a
field production itself names `wechat` internally — a real copy-paste
mislabel in the Laravel source, kept here because only the *label* is
user-visible), **Your Phone Number** (required, 11+ digits, matching
`contact.phone`'s real validation), and **Your Skype Address**. Saving
calls `AuthRepository.updateContactInfo(...)` and shows production's own
flash, *"Profile Update Success"*.

### Become a Seller

Reached from "My Egoola" → the row that reads **Become a Seller** while
the signed-in buyer's `sellerStatus` is `none`. The form is "Seller
Information": User Account (disabled), Full name, Mobile number, Country
(locked), District/Thana, Address, **Password** (hint *"Please enter your
password"* — re-confirming the existing account password, not setting a
new one), Profile Image, and Upload NID Image (Front Side / Back Side) —
the latter three all stubbed with an explanatory snackbar, since there's
no image-picker or file-upload capability anywhere in this app yet.
Submitting checks the password against the signed-in account
(`"Incorrect Password"` on a mismatch, matching production exactly) and,
on success, moves `sellerStatus` to `pendingReview`.

Production's own `review` tinyint (0 under review / 1 approved / 2
disapproved) has no admin side in this buyer-only app, so there's no way to
ever move a pending application to approved or disapproved here —
`SellerStatus.approved`/`.disapproved` exist in the model (with production's
real admin-notification copy attached, for whenever a future phase adds
that side) but are currently unreachable, the same kind of deliberate,
labeled gap as `OrderStatus.accepted`/`.completed` back in Phase 4. Once
pending, the "Become a Seller" row itself turns into a disabled-looking
status line instead, so the applied state is visible without inventing a
confirmation screen production doesn't have.

### Leave a Review

Reached from **My Orders**, on any order whose status is `completed` —
tapping the new **Give Review** button opens a dialog titled "Give Review"
with 5 tappable stars and a required comment field (placeholder text and
label kept exactly as production wrote them, "Somthing" typo included,
since it's real user-visible copy, not something this codebase introduced).
Submitting validates both are filled in, stores the review, and shows
whichever of production's two real success strings applies — *"Product
Review success"* for a goods order, *"Review Successfully done"* for a
service order. The order row then shows the submitted star rating in
place of the button, matching production's own behavior of hiding the
button and showing the rating once a review exists for that order.

Two things had to be added purely to make this feature reachable at all,
since nothing else in this buyer-only app can ever move an order to
`completed` on its own: `MockOrderRepository` now seeds one seeded
`completed` goods order and one seeded `completed` service order (the
`OrderStatus` enum's own doc comment from Phase 4 already anticipated this
exact need). And the submitted review is no longer a dead end — the
service detail screen's "Reviews" section (previously a stub reading "*N*
review(s) — shown here in a later phase") now renders real submitted
reviews for that listing, or production's own *"No Reviews Found"* when
there aren't any yet.

## Complete user flow

1. A guest opens "My Egoola", taps **Sign up**, verifies a phone or email
   with the demo OTP code shown on screen, fills in Buyer Information, and
   is immediately signed in — the tab now shows their name instead of
   "Guest User" and a full Account menu (Edit Profile, Change Password, My
   Orders, Favourite, Sign Out, Become a Seller).
2. They tap **Edit Profile**, fill in a phone number and optionally the
   other contact fields, and save — *"Profile Update Success"*.
3. They tap **Change Password**, change it successfully — *"Password
   change successfully!"* — or get rejected with the exact real error if
   the old password doesn't match.
4. They tap **Become a Seller**, fill in the Seller Information form,
   confirm their password, and submit — the menu row now reads **Seller
   Application: Pending Review** instead of a tappable form link.
5. They open **My Orders**, find one of the two seeded completed orders,
   tap **Give Review**, pick a star rating and write a comment, and submit
   — the button is replaced by the rating, and opening that listing's
   detail page now shows the review itself under "Reviews".
6. They tap **Sign Out** — back to "Guest User" and the guest menu, with
   everything else in the app (Cart, Favourites, Orders, Messaging,
   Notifications, Projects) still working exactly as it did before signing
   in, since none of it was ever gated behind an account.
7. Separately: from Sign In, tapping **Forget Password?**, entering a
   phone number, and completing the OTP + new-password steps returns them
   to Sign In with the new password already active.

## Screen-by-screen map: what you see → which widget draws it

### Sign Up (`/profile/sign-up`)

| What you see | Widget | File |
|---|---|---|
| Step indicator ("1 Verification / 2 Information / Complete") | `_StepIndicator` | [sign_up_screen.dart](../lib/features/auth/presentation/sign_up_screen.dart) |
| Identifier field, terms checkbox, Send Code / Verify | `_buildVerifyStep` | [sign_up_screen.dart](../lib/features/auth/presentation/sign_up_screen.dart) |
| Buyer Information form (name, mobile, District/Thana, address, password) | `_buildRegisterStep` | [sign_up_screen.dart](../lib/features/auth/presentation/sign_up_screen.dart) |
| District/Thana dependent dropdowns | `DistrictThanaFields` | [district_thana_fields.dart](../lib/core/widgets/district_thana_fields.dart) |

### Sign In (`/profile/sign-in`)

| What you see | Widget | File |
|---|---|---|
| Account/Password fields, Stay Signed In, Forget Password?, Sign In, Sign Up footer | `SignInScreen` | [sign_in_screen.dart](../lib/features/auth/presentation/sign_in_screen.dart) |

### Forgot Password (`/profile/forgot-password`)

| What you see | Widget | File |
|---|---|---|
| Identifier entry step | `_buildIdentifierStep` | [forgot_password_screen.dart](../lib/features/auth/presentation/forgot_password_screen.dart) |
| OTP entry step | `_buildCodeStep` | [forgot_password_screen.dart](../lib/features/auth/presentation/forgot_password_screen.dart) |
| New password step | `_buildNewPasswordStep` | [forgot_password_screen.dart](../lib/features/auth/presentation/forgot_password_screen.dart) |

### Change Password (`/profile/change-password`)

| What you see | Widget | File |
|---|---|---|
| Old/New/Confirm password fields, Submit | `ChangePasswordScreen` | [change_password_screen.dart](../lib/features/auth/presentation/change_password_screen.dart) |

### Edit Profile (`/profile/edit`)

| What you see | Widget | File |
|---|---|---|
| Contact Information form | `EditProfileScreen` | [edit_profile_screen.dart](../lib/features/profile/presentation/edit_profile_screen.dart) |

### Become a Seller (`/profile/become-seller`)

| What you see | Widget | File |
|---|---|---|
| Seller Information form | `BecomeSellerScreen` | [become_seller_screen.dart](../lib/features/profile/presentation/become_seller_screen.dart) |
| Pending/approved/disapproved status message (once applied) | `_statusMessage` branch | [become_seller_screen.dart](../lib/features/profile/presentation/become_seller_screen.dart) |

### My Egoola / Profile (`/profile`)

| What you see | Widget | File |
|---|---|---|
| Guest vs. signed-in Account section | `_guestItems` / `_signedInItems` | [profile_screen.dart](../lib/features/profile/presentation/profile_screen.dart) |
| "Seller Application: …" status row | `ListTile` with `_sellerStatusLabel` | [profile_screen.dart](../lib/features/profile/presentation/profile_screen.dart) |

### Give Review dialog (opened from `/profile/orders`)

| What you see | Widget | File |
|---|---|---|
| 5-star picker, comment field, Cancel/Submit | `_GiveReviewDialog` | [give_review_dialog.dart](../lib/features/orders/presentation/widgets/give_review_dialog.dart) |
| Submitted rating shown in place of the button | `_OrderCard`'s `reviewRating` branch | [orders_screen.dart](../lib/features/orders/presentation/orders_screen.dart) |

### Reviews section (service detail, `/service/:listingId`)

| What you see | Widget | File |
|---|---|---|
| Real submitted review rows / "No Reviews Found" | `_ReviewRow` | [service_detail_screen.dart](../lib/features/catalog/presentation/service_detail_screen.dart) |

## The widget trees

**Sign Up (`/profile/sign-up`):**

```
SignUpScreen                               features/auth/presentation/sign_up_screen.dart
└─ Scaffold
   └─ Column
      ├─ Text ("Sign up")
      ├─ _StepIndicator
      └─ step 0: identifier field, terms checkbox, Send Code/Verify
         step 1: Form(Username, Full name, Mobile, Country, DistrictThanaFields,
                       Address, Password, Confirm Password, Choose Photo, Submit)
```

**Forgot Password (`/profile/forgot-password`):**

```
ForgotPasswordScreen                       features/auth/presentation/forgot_password_screen.dart
└─ Scaffold
   └─ Column
      ├─ Text ("Forget Password" / "Reset Password")
      └─ step 0: identifier field, Reset Password
         step 1: OTP field, Submit
         step 2: disabled identifier, New/Confirm Password, Change Password
```

**Give Review dialog:**

```
_GiveReviewDialog                          features/orders/presentation/widgets/give_review_dialog.dart
└─ AlertDialog
   ├─ Row of 5 star IconButtons
   ├─ TextField ("Write Somthing About This Product *")
   └─ actions: Cancel, Submit
```

## Routes

| Path | Screen | Opened from |
|---|---|---|
| `/profile/sign-up` | `SignUpScreen` | "Sign up" on My Egoola, "Need an Account?" on Sign In |
| `/profile/sign-in` | `SignInScreen` | "Sign in" on My Egoola, "Already have an Account?" on Sign Up |
| `/profile/forgot-password` | `ForgotPasswordScreen` | "Forget Password?" on Sign In |
| `/profile/change-password` | `ChangePasswordScreen` | "Change Password" on My Egoola (signed in) |
| `/profile/edit` | `EditProfileScreen` | "Edit Profile" on My Egoola (signed in) |
| `/profile/become-seller` | `BecomeSellerScreen` | "Become a Seller" row on My Egoola (signed in, not yet applied) |

All six are nested under the Profile branch (`/profile`), alongside
Favourites/Orders/Projects from earlier phases — the same reasoning as
before: each one's production equivalent extends `frontEnd.master` (or
`frontEnd.profile.master`, which itself extends `frontEnd.master`), so the
shared top bar and bottom nav stay visible underneath them too; confirmed
by reading `@extends` directly in every relevant Blade file rather than
guessing. `SignUpScreen` and `SignInScreen` both navigate onward with
`context.go('/profile')` rather than `.go('/')` or a plain `.pop()` — see
How The Different Parts Are Connected below for why that specific choice
mattered. See [app_router.dart](../lib/core/router/app_router.dart).

## How the different parts are connected

- **`AuthRepository`/`MockAuthRepository`/`authProvider`** bundle every
  mutation production spreads across half a dozen controllers
  (`register`, `login`, `logout`, `sendVerificationCode`/
  `checkVerificationCode`, `resetPassword`, `changePassword`,
  `updateContactInfo`, `applyToBecomeSeller`) into one `Notifier<AppUser?>`
  — `null` for a guest, an `AppUser` once signed in — the same
  locally-mutated-state shape every other buyer-owned feature in this app
  already uses (Cart, Orders, Chat, Notifications, Reviews).
  `isLoggedInProvider` is a small derived `Provider<bool>` for anything
  that only needs to know yes/no.
- **A real, reproducible bug was found and fixed during this phase's own
  testing**: `BecomeSellerScreen` initially pre-filled its Thana/PS
  dropdown from the signed-in user's real stored thana (e.g. "Mirpur"),
  but that dropdown's `items` list is still the same placeholder
  `['Thana 1', 'Thana 2', 'Thana 3']` Checkout and Sign Up use (there's no
  real per-district thana dataset in this mock app) — passing a `value`
  that isn't in `items` crashes `DropdownButtonFormField` outright. Fixed
  by leaving that field unprefilled so the buyer picks fresh, the same way
  Checkout and Sign Up's own District/Thana fields already start empty.
- **A real navigation bug was found and fixed**: `StatefulShellRoute`
  gives every branch its own independent navigation stack, and the first
  version of Sign Up/Sign In called `context.go('/')` on success — which
  switches the *active* branch to Home but does nothing to the *Profile*
  branch's own stack. Tapping "My Egoola" again afterward resurfaced the
  stale Sign Up/Sign In screen instead of the now-signed-in profile. Fixed
  by calling `context.go('/profile')` instead — same branch, so `go`
  correctly rebuilds that branch's stack down to just `ProfileScreen`.
  Documented inline in both screens so the same mistake isn't repeated by
  a future cross-branch auth screen.
- **`DistrictThanaFields`** and **`FormFieldLabel`/`SimpleDropdownField`**
  were pulled out of Checkout's originally-private widgets into
  `core/widgets/` this phase, since Sign Up and Become a Seller both needed
  the identical District→Thana dependent-dropdown pattern and field-label
  style — a small, justified shared abstraction now that three screens
  need it, not before.
- **`Review`** gained an `orderId` field this phase, so a submitted review
  can be tied back to the specific order it was left on (matching
  production's own Billing/ServiceOrder-keyed uniqueness check) rather than
  just the listing. **`Order`** gained a nullable `reviewRating`, set by
  `OrdersNotifier.submitReview(...)`, which writes to both
  `OrderRepository.addReview(...)` and `reviewsProvider` in one call —
  mirroring how a single buyer action in production
  (`ReviewController::store`) updates both the review table and that
  order's own "already reviewed" state at once.
- **Two small stale-stub fixes were made in passing**, both directly
  caused by this phase actually shipping accounts: `app_shell.dart`'s
  "Post" nav button used to say *"arrives in Phase 5"*; since Phase 5 adds
  accounts but not a listing-creation form, that promise would have gone
  stale the moment this phase shipped, so it was reworded to state the
  real (still-missing) requirement instead. And `profile_screen.dart`'s
  Tutorial/Help & Support rows, previously tagged `'Phase 5'`, were
  retagged `'a later phase'` since this phase was never going to build
  them and the Phase Tracker has no future phase assigned to them either.

## Testing performed

- `flutter analyze` — no issues, after every round of edits including the
  two bug fixes below.
- `flutter test` — the existing widget test still passes.
- Primary manual walkthrough on the Android emulator (Pixel, API 35),
  covering the golden path of every new screen once rather than every
  button/edge case on each (per this phase's own time budget):
  - Signed up end-to-end as a new buyer (phone/email entry → demo-code
    verification → full Buyer Information form, including the District→
    Thana dependent dropdowns) and confirmed the account was created and
    immediately signed in, with "My Egoola" now showing the real name and
    the full signed-in Account menu.
  - Found and fixed the `context.go('/')` stale-branch-stack bug (see
    above) by re-testing "My Egoola" immediately after a successful sign
    up/sign in.
  - Signed out, then signed back in with the seeded demo account,
    confirming both the success path and — with a mismatched password —
    production's exact *"These credentials do not match our records."*
    failure text.
  - Saved Edit Profile's Contact Information (including triggering the
    "Your Phone Number must be at least 11 digits." and "Please enter a
    valid email address." validators) and confirmed *"Profile Update
    Success"* and the saved values persisting on return to the screen.
  - Changed the password, first with an intentionally wrong old password
    (confirmed *"The password you entered is incorrect!"*), then correctly
    (confirmed *"Password change successfully!"*), and confirmed signing
    in again required the new password.
  - Submitted Become a Seller, found and fixed the Thana-dropdown crash
    bug (see above), then completed the form successfully and confirmed
    the My Egoola row changed to "Seller Application: Pending Review" and
    that tapping it again shows a status message instead of the form.
  - Opened My Orders, confirmed both seeded `completed` orders (one goods,
    one service) show a **Give Review** button, submitted a review on
    each, confirmed the correct kind-specific flash text (*"Product Review
    success"* / *"Review Successfully done"*) and that the button was
    replaced by the submitted star rating, and confirmed the service's
    review appeared correctly on its own detail page's Reviews section
    (reviewer name, stars, comment, date).

## Known simplifications (mock-data-era, documented on purpose)

- Sign Up and Forgot Password are each one screen with an internal step
  instead of production's separate routes (`/verify` → `/register`;
  `/password/email` → `/reset/code` → `/reset/code/change`). Every label,
  heading, and button text is unchanged — only the URL granularity differs,
  and it sidesteps the `StatefulShellRoute` cross-branch-stack issue found
  and fixed elsewhere in this same phase.
- There's no real SMS/email gateway, so every OTP step surfaces its demo
  code directly in the confirmation snackbar, clearly marked "(Demo
  code: …)". Any 6-digit entry that happens to match it will "verify" —
  there's nothing to intercept in a backend-less app.
- Profile Image (Sign Up, Become a Seller) and NID front/back images
  (Become a Seller) are stubbed with an explanatory snackbar rather than a
  real picker, the same honest-stub pattern as Share and message
  attachments in earlier phases — this app has no `image_picker`/upload
  capability yet.
- `SellerStatus.approved` and `.disapproved` exist in the model, with
  production's real admin-notification copy attached, but are currently
  unreachable from anywhere in this buyer-only app — there's no admin side
  to ever set them. Same kind of deliberate, labeled gap as
  `OrderStatus.accepted`/`.completed` from Phase 4.
- "Stay Signed In" on Sign In is cosmetic — there's no cross-launch session
  persistence to opt into or out of in an in-memory mock app; it's shown
  because production shows it, not because it currently does anything.
- Signing in doesn't gate anything that already worked for a guest —
  Cart, Checkout, Favourites, Hire, and Projects all stayed reachable
  without an account before this phase and still are. Production puts a
  real login wall in front of most of these; retroactively adding that
  wall now would mean re-touching and re-testing four already-shipped
  phases' flows, which is out of scope for a phase about adding the
  account *feature* itself rather than enforcing it everywhere.
- Two real, reproducible bugs were found and fixed during this phase's own
  testing (not left as known gaps): the `context.go('/')` stale
  Profile-branch-stack issue, and the Thana-dropdown crash from prefilling
  a value outside its placeholder item list. Both are documented inline in
  the affected files and summarized above.
- No annotated screenshots are included in this phase's screen-by-screen
  map, same as Phase 4 — the tables above carry the same information in
  text form.
