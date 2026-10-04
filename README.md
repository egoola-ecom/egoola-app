# egoola-app

The **buyer-facing mobile app** for Egoola, built with Flutter (Android + iOS). This is one of four repos in the Egoola rebuild:

| Repo | Stack | Purpose |
|---|---|---|
| `egoola-server` | Django + DRF + PostgreSQL | REST API (`/api/v1/`), auth, business logic |
| `egoola-web` | Next.js | Public site, buyer, seller, admin web |
| **`egoola-app`** | **Flutter** | **Buyer mobile app (this repo)** |
| `egoola-seller` | Flutter | Seller mobile app |

The UI is meant to closely mirror the current mobile-responsive website — this is a rebuild, not a redesign.

---

## Tech stack (why each package is here)

| Package | Role |
|---|---|
| `flutter_riverpod` | State management & dependency injection. Every service/repo is exposed as a `Provider` and read with `ref.watch`/`ref.read`. |
| `go_router` | Declarative routing + deep links. All routes are registered in one place. |
| `dio` | HTTP client used to call `egoola-server`'s API. |
| `retrofit` + `retrofit_generator` | Generates typed API client classes on top of `dio` from annotated interfaces (avoids hand-written request boilerplate). |
| `flutter_secure_storage` | Encrypted on-device storage for JWT access/refresh tokens. |
| `cached_network_image` | Product image loading + disk/memory caching. |
| `firebase_core` + `firebase_messaging` | Push notifications. |
| `json_annotation` + `json_serializable` | Generates `fromJson`/`toJson` for API models. |
| `build_runner` | Runs the `retrofit_generator`/`json_serializable` code generators (`dart run build_runner build`). |
| `intl` | Date/number/currency formatting. |
| `flutter_lints` | Static analysis rules (`flutter analyze`). |

---

## Folder structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   │   └── env.dart
│   ├── network/
│   │   └── dio_client.dart
│   ├── storage/
│   │   └── secure_storage_service.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── router/
│   │   └── app_router.dart
│   └── widgets/            (shared/reusable UI widgets — empty so far)
└── features/
    ├── auth/
    ├── catalog/
    ├── cart/
    ├── orders/
    ├── bidding/
    ├── inquiries/
    ├── messaging/
    ├── engagement/
    ├── notifications/
    └── profile/
        ├── data/           (API calls, DTOs, repositories — talks to egoola-server)
        ├── domain/         (models, business logic, interfaces — no Flutter imports)
        └── presentation/   (screens, widgets, Riverpod state for this feature)
```

This is a **feature-first** structure: instead of grouping by type (`all screens/`, `all models/`), each feature owns its own `data`/`domain`/`presentation` slice. The feature names map 1:1 to `egoola-server`'s Django apps, so "where does X live" is always the same answer on both sides of the stack.

Each feature folder is currently empty except `.gitkeep` (keeps the folder tracked in git) — they'll be filled in as each Phase Tracker item is implemented. `home/` is the only feature with real code so far, since it holds the temporary placeholder screen.

### Root-level files

| File | Purpose |
|---|---|
| `lib/main.dart` | App entry point. Wraps the whole app in `ProviderScope` (Riverpod's root) and calls `runApp`. Keep this minimal — no logic belongs here. |
| `lib/app.dart` | Defines `EgoolaApp`, the root widget. Builds `MaterialApp.router`, wires in the theme (`AppTheme.light`) and the router (`appRouterProvider`). This is the one place that assembles "the app" from its pieces. |

### `lib/core/` — app-wide infrastructure (not feature-specific)

| File | Purpose |
|---|---|
| `constants/env.dart` | Central place for environment/config values. Currently just `Env.apiBaseUrl`, read from a `--dart-define=API_BASE_URL=...` build flag, defaulting to `http://localhost:8000/api/v1`. Add other environment flags here (not scattered through the code) as they're needed. |
| `network/dio_client.dart` | Configures the shared `Dio` HTTP client (`dioProvider`): base URL, timeouts, and an `AuthInterceptor` that automatically attaches `Authorization: Bearer <token>` to every request using the stored JWT. All feature `data/` repositories should call the API through this client, not create their own `Dio` instance. |
| `storage/secure_storage_service.dart` | Wraps `flutter_secure_storage` behind `SecureStorageService` (`saveTokens`, `accessToken`, `refreshToken`, `clearTokens`). This is the only place JWTs are persisted — never store tokens any other way. |
| `theme/app_theme.dart` | `AppTheme.light` — the app's Material 3 `ThemeData`. Currently a placeholder seed color; **must be replaced** to match the real Egoola site's colors/typography once that's reviewed. |
| `router/app_router.dart` | `appRouterProvider` — the single `GoRouter` instance and the full list of app routes. New screens get a new `GoRoute` entry here, not ad-hoc `Navigator.push` calls. |
| `widgets/` | Shared widgets reused across multiple features (buttons, loaders, empty states, etc.). Empty for now. |

### `lib/features/<name>/`

Every feature (once built out) follows the same three-layer split:

- **`data/`** — talks to the outside world: Retrofit API interfaces, JSON DTOs, repository implementations that call `dioProvider`.
- **`domain/`** — pure Dart: entities/models and business rules. No Flutter or networking imports, so this layer is trivially testable.
- **`presentation/`** — Flutter: screens, widgets, and the Riverpod `Notifier`/`Provider`s that hold UI state for that feature.

`home/presentation/home_screen.dart` is the only real file today — a placeholder `HomeScreen` shown at `/`, standing in until Phase 1 screens replace it.

### Tests

| File | Purpose |
|---|---|
| `test/widget_test.dart` | Smoke test: pumps `EgoolaApp` inside a `ProviderScope` and asserts the app boots and shows "Egoola". Extend this pattern — one test file per feature — as real screens are added. |

### Project config files (root)

| File | Purpose |
|---|---|
| `pubspec.yaml` | Package name, dependencies, dev dependencies, Flutter SDK constraint. Run `flutter pub add <package>` instead of hand-editing when adding a dependency. |
| `pubspec.lock` | Exact resolved dependency versions — committed so builds are reproducible. Don't hand-edit; it's regenerated by `flutter pub get`. |
| `analysis_options.yaml` | Enables `flutter_lints` — the rules `flutter analyze` checks against. |
| `.metadata` | Flutter tooling bookkeeping (which Flutter version/channel created the project). Don't hand-edit. |
| `devtools_options.yaml` | Settings for Flutter DevTools (the profiling/inspector UI). |
| `.github/workflows/ci.yml` | GitHub Actions: on every push/PR to `main`, runs `flutter pub get` → `flutter analyze` → `flutter test`. |
| `android/`, `ios/` | Native platform projects generated by `flutter create`. Only touch these for platform-specific config (permissions, app icons, signing, Firebase config files, `applicationId`/bundle ID). |
| `build/` | Build output (APKs, etc.) — gitignored, safe to delete anytime; regenerated on next build. |

---

## Architecture flow (how a request works, once a feature is built)

```
Screen (presentation)
   → ref.watch(someNotifierProvider)
      → Notifier calls Repository (data)
         → Repository calls a Retrofit API interface, built on dioProvider (core/network)
            → dioProvider attaches JWT via AuthInterceptor, reading it from SecureStorageService (core/storage)
               → egoola-server /api/v1/...
```

---

## Running the app

### Prerequisites (already set up on this machine)
- Flutter SDK: `/usr/local/share/flutter` (v3.47.5) — on `PATH` via `~/.zshrc`
- Android SDK + emulator (`egoola_pixel` AVD) — on `PATH` via `~/.zshrc`
- VS Code with the **Dart** and **Flutter** extensions, `dart.flutterSdkPath` configured
- iOS: **not yet available** — requires installing Xcode from the App Store, then running `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer` and `sudo xcodebuild -runFirstLaunch`

### 1. Start the Android emulator
This environment doesn't have a stable GPU display surface for hardware-accelerated emulation, so always boot it with software rendering:
```bash
emulator -avd egoola_pixel -no-snapshot-load -gpu swiftshader_indirect -no-boot-anim
```
Leave that terminal open — it keeps the emulator alive. Wait for the Android home screen to appear (~30–60s).

### 2. Run from VS Code
1. Open the project: `code /Users/ghl/Github/egoola/egoola-app`
2. Bottom-right status bar → device picker → select the already-running emulator (`sdk gphone64 arm64` / `emulator-5554`). Don't pick "egoola_pixel" from a *launchable* emulators list — that tries to boot a second instance and will conflict with the one already running.
3. Open `lib/main.dart` → click **Run** ▶ above `void main()`, or press **F5**.
4. Once running: save any file to hot-reload, or press `r` / click the lightning-bolt icon in the debug toolbar.

If VS Code was already open when you edited `~/.zshrc`, fully quit (`Cmd+Q`) and reopen it — a reload window isn't enough to pick up new PATH entries, since VS Code resolves its process environment once at launch.

### 3. Run from the terminal (alternative to VS Code)
```bash
flutter run -d emulator-5554
```

### Useful commands
```bash
flutter analyze      # static analysis / lint check
flutter test         # run tests
flutter devices      # list connected devices/emulators
flutter doctor       # diagnose SDK/toolchain issues
flutter pub add <pkg>  # add a dependency (edits pubspec.yaml + fetches it)
dart run build_runner build --delete-conflicting-outputs   # regenerate *.g.dart files after adding/editing @JsonSerializable or Retrofit interfaces
```
