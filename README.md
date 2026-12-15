# Notice 101

A single-screen student notice board built with Flutter as a mock-only assessment project. Students can browse bilingual notices, distinguish unread items without relying on colour alone, filter by read status or category, expand notices in place with immediate optimistic read updates, and recover cleanly from simulated save failures.

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Architecture](#architecture)
- [Getting Started](#getting-started)
- [Mock API & Verification Controls](#mock-api--verification-controls)
- [Optimistic Updates & Persistence](#optimistic-updates--persistence)
- [Localization & Theming](#localization--theming)
- [Testing & Quality Checks](#testing--quality-checks)
- [Verification Evidence](#verification-evidence)
- [Key Decisions, Scope & Limitations](#key-decisions-scope--limitations)
- [AI Usage Disclosure](#ai-usage-disclosure)

---

## Features

### Core Functionality
- **Bilingual Notice Feed**: 12 fictional notices in English and Bangla (`assets/data/notices.json`).
- **Non-Colour-Only Unread Cues**: Unread notices stand out with a leading dot, a `New` label, bolder typography, and tinted surface; read notices fade back visually.
- **In-Place Expansion**: Tapping a notice expands its full body in place (no separate detail route) and marks it read optimistically.
- **Filtering & Derived Count**: Toggleable **All** and **Unread** filter chips with an immediate unread count derived from the canonical list.
- **Mark All Read**: App-bar action marks all unread notices read optimistically.
- **Rollback & Retry**: Failed saves restore the exact previous read state and show a friendly Snackbar with a working **Retry** action.
- **Concurrency & Double-Tap Protection**: Per-notice in-flight locking prevents duplicate save requests while allowing independent unread notices to be opened.
- **Local Persistence**: Read/unread overrides survive full app restarts via `SharedPreferences`.
- **UI States**: Pull-to-refresh, 5-second skeleton loading placeholders, general empty state, `"You're all caught up"` unread-empty state, and a retryable error state.

### Bonus Features
- **Category Filter Chips**: Filter by `Classes`, `General`, or `Exams`.
- **Swipe to Toggle Read/Unread**: Horizontal swipe gestures with an **Undo** Snackbar.
- **Attachment Chip**: Displays an attachment chip when a notice includes a link.

---

## Tech Stack

| Layer / Concern | Package / Tool | Notes |
|---|---|---|
| Framework | Flutter `3.47.8` / Dart `3.13.7` | Material 3 |
| State Management | `flutter_riverpod` | `StateNotifierProvider` + immutable `NoticeState` |
| Routing | `go_router` | Single `/notices` route (in-place expansion) |
| Networking (Mock) | `dio` | In-process `HttpClientAdapter` backed by local JSON |
| Localization | `easy_localization` | English (`en`) & Bangla (`bn`) |
| Local Storage | `shared_preferences` | Persists notice read/unread overrides by ID |
| Codegen (Declared) | `riverpod_annotation`, `freezed`, `build_runner` | Declared in `pubspec.yaml`; see [Known Limitations](#known-limitations) |

---

## Architecture

The project uses a **feature-first Clean Architecture** layout under `lib/`:

```text
lib/
├── main.dart                                      # App bootstrap (ProviderScope + EasyLocalization)
├── app/
│   ├── app.dart                                   # MaterialApp.router, theme & locale wiring
│   ├── providers.dart                             # Composition root (DI wiring)
│   ├── router.dart                                # Single-screen GoRouter configuration
│   └── theme/
│       ├── app_colors.dart                        # Palette tokens (#0891B2, #E6F6FA, #0F2530, #E5484D)
│       ├── app_spacing.dart                       # Centralised spacing & padding constants
│       └── app_theme.dart                         # Light & dark ThemeData
├── core/
│   ├── debug/
│   │   └── debug_failure_controller.dart          # Deterministic one-shot failure flags
│   ├── localization/
│   │   └── localization_config.dart               # Supported locales & asset path
│   └── storage/
│       ├── read_state_storage.dart                # Persistence abstraction
│       └── shared_preferences_read_state_storage.dart
└── features/
    └── notices/
        ├── data/
        │   ├── datasources/mock_notice_api.dart   # Dio HttpClientAdapter mock API
        │   ├── models/notice_dto.dart             # JSON <-> Domain DTO
        │   └── repositories/notice_repository_impl.dart
        ├── domain/
        │   ├── entities/                          # Notice, NoticeFilter, NoticeFailure / NoticeResult
        │   ├── repositories/notice_repository.dart
        │   └── usecases/
        └── presentation/
            ├── controllers/notice_controller.dart # State transitions, optimistic rollback, retry
            ├── pages/notices_page.dart            # Single-screen UI
            ├── providers/notice_providers.dart    # Presentation-only controller provider
            └── widgets/                           # Card, filters, skeletons, empty/error states, badge
```

### Dependency Rules
- **Domain** has zero imports from Flutter UI, Dio, storage plugins, or the data layer.
- **Presentation** depends only on domain abstractions and `noticeControllerProvider`—never on data-layer classes.
- **Composition Root** (`lib/app/providers.dart`) wires concrete data and storage implementations into the repository contract.

---

## Getting Started

### Prerequisites
- Flutter SDK `3.47.8` (stable) or compatible
- Dart SDK `3.13.7` or compatible
- Android SDK (emulator/device) or Windows desktop toolchain

### Installation & Run

```powershell
# Install dependencies
flutter pub get

# Run static analysis and formatting check
flutter analyze
dart format --output=none --set-exit-if-changed .

# Run all automated tests
flutter test

# Launch on Android emulator or Windows
flutter run -d emulator-5554
flutter run -d windows

# Build debug APK
flutter build apk --debug
```

### Code Generation Note
There are currently no generated `.g.dart` or `.freezed.dart` files in the repository. Running `dart run build_runner build --delete-conflicting-outputs` with the locked generator versions fails on Dart 3.13 (`Missing implementation of visitDotShorthandPropertyAccess`).

---

## Mock API & Verification Controls

`MockNoticeApi` wraps a `Dio` instance with an in-process `_MockNoticeHttpAdapter` reading `assets/data/notices.json`. No real network calls or API keys are used.

| Endpoint | Response Shape | Behavior |
|---|---|---|
| `GET /notices` | `{ "server_time": "...", "notices": [...] }` | Returns all 12 notices (5s delay) |
| `GET /notices?filter=unread` | `{ "server_time": "...", "notices": [...] }` | Returns only notices with `is_read == false` (5s delay) |
| `POST /notices/{id}/read` | `{ "id": "...", "is_read": true }` | Marks one notice read (500ms delay) |
| `POST /notices/read-all` | `{ "updated": <count> }` | Marks all unread notices read (500ms delay) |

### Deterministic Debug Controls
In debug builds (`kDebugMode`), **long-press the `Notice 101` app-bar title** to open the assessment verification dialog:
- **Fail next load once** — triggers a one-shot `LoadFailure` on the next fetch, then resets automatically.
- **Fail next save once** — triggers a one-shot `SaveFailure` on the next mark-read / mark-all / swipe action, then resets automatically.
- **Reload with 5-second delay** — reloads the list so loading skeletons can be inspected.
- **Show empty state** — displays the general empty state deterministically.

---

## Optimistic Updates & Persistence

### Optimistic Rollback Flow
- **Mark One Read**: Snapshots the notice's previous `isRead` flag, updates the UI and unread badge immediately, calls the repository, persists locally **only on success**, and restores the prior flag + shows a Retry Snackbar on failure.
- **Mark All Read**: Snapshots all notice flags, marks every notice read immediately (count drops to `0`), calls the repository, persists **only on success**, and restores the exact snapshot + shows a Retry Snackbar on failure.

### Local Persistence
`SharedPreferencesReadStateStorage` stores a JSON map of `{ "<noticeId>": <bool> }` under the `notice101_read_ids` key (with backward compatibility for legacy JSON string arrays).
- On first repository access, persisted overrides are merged onto the bundled JSON fixture.
- Failed saves never write to `SharedPreferences`.
- Missing, malformed, or obsolete entries are safely ignored.

---

## Localization & Theming

- **Languages**: Tap the translate icon (`Icons.translate`) in the app bar to switch between **English (`en`)** and **Bangla (`bn`)**. UI labels load from `assets/translations/en.json` and `assets/translations/bn.json`, while notice titles and bodies switch between `title_en`/`title_bn` and `body_en`/`body_bn`.
- **Themes**: Tap the theme icon in the app bar to toggle between **Light** and **Dark** modes. All colours and spacing are centralized in `lib/app/theme/`.

---

## Testing & Quality Checks

The test suite contains **77 automated tests** across all layers:

| Test File | Scope |
|---|---|
| `test/core/storage/shared_preferences_read_state_storage_test.dart` | Read/unread persistence, legacy format, corrupt JSON handling |
| `test/features/notices/data/datasources/mock_notice_api_test.dart` | 12-notice schema validation, unread filter, one-shot failures, delays |
| `test/features/notices/data/repositories/notice_repository_impl_test.dart` | Storage merge, save-only-on-success persistence, failure mapping |
| `test/features/notices/domain/entities/notice_test.dart` | Immutability, equality, `copyWith`, locale field selection |
| `test/features/notices/domain/entities/notice_dto_test.dart` | JSON decoding and domain mapping |
| `test/features/notices/presentation/controllers/notice_controller_test.dart` | Load/refresh, filters, optimistic mark-one/mark-all, rollback, retry, swipe undo, locking |
| `test/features/notices/presentation/pages/notices_page_test.dart` | Skeletons, tap-to-expand, filters, empty/error states, rollback Snackbar, Bangla & dark mode |

---

## Verification Evidence

Live captures from the Android emulator (`emulator-5554`) and audit logs are stored under `docs/`:

- **Audit & Verification Reports**: [docs/VERIFICATION.md](docs/VERIFICATION.md) · [docs/FINAL_AUDIT.md](docs/FINAL_AUDIT.md)
- **Screen Recording**: [docs/recording/notice-101-demo.mp4](docs/recording/notice-101-demo.mp4)
- **Screenshots**:
  - [01-notices.png](docs/screenshots/01-notices.png) — Notices list & unread badge
  - [02-notice-expanded.png](docs/screenshots/02-notice-expanded.png) — In-place expansion & immediate count update
  - [03-save-failed-rollback.png](docs/screenshots/03-save-failed-rollback.png) — Optimistic rollback & Retry Snackbar
  - [04-loading.png](docs/screenshots/04-loading.png) — Skeleton loading state (5s delay)
  - [05-empty.png](docs/screenshots/05-empty.png) — General empty state
  - [06-error.png](docs/screenshots/06-error.png) — Load error state with Retry
  - [07-unread-empty.png](docs/screenshots/07-unread-empty.png) — `"You're all caught up"` unread-empty state
  - [08-bangla.png](docs/screenshots/08-bangla.png) — Bangla localization
  - [09-dark-mode.png](docs/screenshots/09-dark-mode.png) — Dark theme

---

## Key Decisions, Scope & Limitations

### Key Decisions
- **In-Process Dio Adapter**: `MockNoticeApi` uses a custom `Dio` `HttpClientAdapter` so all 4 REST endpoints and JSON contracts are exercised without external network dependencies.
- **Composition Root**: Moving concrete data/storage providers to `lib/app/providers.dart` keeps `features/notices/presentation/` completely decoupled from `data/`.
- **Separate Read/Write Delays**: Loads use a 5-second delay to make skeleton placeholders verifiable, while saves use a 500 ms delay so optimistic interactions and double-tap guards remain responsive.

### Deliberately Cut Scope
- **Real Backend & Connectivity Transport**: The assessment requires mock data only; no real server or API keys exist.
- **Persisted Theme & Locale Preferences**: Theme and language reset to defaults on cold restart (read flags are persisted).

### Known Limitations
- **Code Generation**: The locked `riverpod_generator` / `freezed` toolchain crashes on Dart `3.13.7` (`visitDotShorthandPropertyAccess`), so providers and immutable entities/state are hand-written.
- **Offline Testing**: Because the mock API runs in-process via `HttpClientAdapter`, toggling airplane mode does not interrupt requests; the deterministic debug failure switch is used to verify error and rollback states.

### Future Improvements
- Upgrade `riverpod_generator` and `freezed` to Dart 3.13-compatible versions and migrate hand-written models/providers to codegen.
- Persist selected theme mode and locale in `SharedPreferences`.
- Make the attachment chip launch external URLs via `url_launcher`.
- Add CI workflow checks for `dart format`, `flutter analyze`, `flutter test`, and `flutter build apk --debug`.

---

## AI Usage Disclosure

All prompts used during the development of this project are recorded chronologically in [docs/AI_PROMPTS.md](docs/AI_PROMPTS.md).
