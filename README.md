# Notice 101

A polished, single-screen Flutter student notice board built as a mock-only assessment project.

## Features

- 12 bilingual fictional notices (English and Bangla)
- All and Unread filters
- Immediate derived unread count
- In-place card expansion
- Optimistic mark-one-read and mark-all-read
- Complete optimistic rollback with Snackbar Retry
- Double-tap protection
- Local read-state persistence across app restart
- Pull-to-refresh
- Loading skeletons
- General empty state and "You're all caught up" unread state
- Error state with Retry
- Light and dark themes
- English and Bangla locale switch
- Optional category filters
- Swipe to mark read/unread with Undo
- Attachment chip when a notice has a link
- Deterministic one-shot load/save failure controls
- No real API, API key, or production backend

## Tech stack

- Flutter stable 3.47.8 / Dart 3.13.7
- `flutter_riverpod`
- `riverpod_annotation` and Riverpod code generation dependencies
- `go_router`
- `dio`
- `freezed` and code generation dependencies
- `easy_localization`
- `shared_preferences`
- `build_runner`

The app uses classic Riverpod `StateNotifierProvider` for the controller. `riverpod_annotation`, `riverpod_generator`, and Freezed dependencies are declared, but generated providers/entities are not used: the installed generator/analyzer combination is incompatible with Dart 3.13 (`visitDotShorthandPropertyAccess`). The domain entity therefore uses a hand-written immutable class. This is a known deviation from the requested code-generation stack.

## Project structure

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme/
      app_theme.dart
      app_colors.dart
      app_spacing.dart
  core/
    debug/
      debug_failure_controller.dart
    localization/
      localization_config.dart
    storage/
      read_state_storage.dart
      shared_preferences_read_state_storage.dart
  features/
    notices/
      data/
        datasources/mock_notice_api.dart
        models/notice_dto.dart
        repositories/notice_repository_impl.dart
      domain/
        entities/
        repositories/
        usecases/
      presentation/
        controllers/notice_controller.dart
        pages/notices_page.dart
        providers/notice_providers.dart
        widgets/
assets/
  data/notices.json
  translations/en.json
  translations/bn.json
 test/
  features/notices/
    data/
    domain/
    presentation/
```

Rules:

- Presentation imports domain/repository abstractions and providers, never mock API/storage implementation classes.
- Domain does not import Flutter, Dio, storage, or presentation.
- Repository owns data-source and persistence coordination.
- Controller owns all state transitions and optimistic rollback behavior.

## Setup

Requirements:

- Flutter stable 3.47.8 or compatible
- Dart 3.13.7 or compatible
- Android SDK or Chrome/Edge for a platform-supported target
- Java bundled with Android Studio

From the project root:

```powershell
flutter pub get
flutter analyze
flutter test
```

Run on Windows or an Android device/emulator:

```powershell
flutter run -d windows
flutter run -d emulator-5554
```

If `flutter devices` reports no Android emulator, create/start an AVD from Android Studio or run:

```powershell
flutter emulators
flutter emulators --launch <emulator-id>
```

## Code generation

The app currently has no generated source files. With the locked generator versions, this command fails on Dart 3.13 with `Missing implementation of visitDotShorthandPropertyAccess`; upgrade the Riverpod/Freezed generator toolchain before using code generation:

```powershell
 dart run build_runner build --delete-conflicting-outputs
```

## Mock API behavior

Mock data loads from `assets/data/notices.json`.

- `GET /notices`: all notices
- `GET /notices?filter=unread`: unread notices only
- `POST /notices/{id}/read`: mark one notice read
- `POST /notices/read-all`: mark all notices read

The API uses in-memory read-state overrides. The repository overlays locally persisted read/unread overrides onto bundled mock data after startup.

Every mock request uses a 5-second delay in the app so loading skeletons are visible on both initial load and refresh. Tests use `Duration.zero` or a 50 ms delay.

## Deterministic verification controls

Long-press the `Notice 101` app-bar title to open the hidden assessment debug dialog.

Available controls:

- Fail next load once
- Fail next save once
- Reload with 5-second delay
- Show empty state

Failure flags are consumed exactly once and reset automatically.

The app does not use real network connectivity for mock API requests. The offline test is therefore the same deterministic in-process failure path unless a real Dio/network adapter is later added. Airplane mode is not claimed to have triggered an error unless the app actually verifies that behavior.

## Persistence

Read-state overrides are stored in `SharedPreferences` under `notice101_read_ids` as a JSON object mapping notice IDs to booleans. Legacy JSON arrays of read IDs are still accepted.

- On first repository load, persisted overrides are overlaid onto the mock-notice defaults.
- Mark-one persists only after the mock save succeeds.
- Mark-all persists all notice IDs only after the mock save succeeds.
- Swipe-to-unread persists `false` overrides, including for notices that start read in the fixture.
- Failed saves do not persist optimistic changes.
- Corrupt, missing, unknown, or obsolete stored values are ignored safely.

## Language and theme

- Tap the translate icon in the app bar to choose English or Bangla.
- Tap the theme icon to switch between light and dark modes.
- Notice titles and bodies switch fields using `title_en/title_bn` and `body_en/body_bn`.
- Visible categories and UI labels come from `assets/translations/en.json` and `assets/translations/bn.json`.

## Optimistic actions and rollback

### Mark one read

1. Ignore if already read or saving.
2. Snapshot previous read state.
3. Mark the notice read immediately and decrease the unread count.
4. Send the mock save.
5. Persist only after success.
6. On failure, restore the snapshot and show Snackbar with Retry.

### Mark all read

1. Ignore if mark-all is running or no unread notices remain.
2. Snapshot all read flags.
3. Mark every notice read immediately.
4. Send the mock save.
5. Persist only after success.
6. On failure, restore the exact snapshot and show Snackbar with Retry.

## Testing

Run:

```powershell
flutter test
flutter analyze
```

Current automated suite: 69 tests covering storage, data, repository, domain, and controller behavior.

Important tested behaviors include:

- 12 valid mock notices
- Unread filtering
- One-shot load/save failures
- Load/refresh/filter/expand transitions
- Optimistic mark-one success/failure/rollback
- Optimistic mark-all success/failure/rollback
- Retry correctness
- Duplicate-action protection
- Persistence merge and failed-save non-persistence
- Persisted unread overrides and legacy preference migration
- Cross-action save locking, swipe undo, and retry after undo failure

## Verification evidence

See `docs/VERIFICATION.md` for commands, runtime checks, and known limitations. The following evidence was captured live from the Android emulator:

- `docs/screenshots/01-notices.png`
- `docs/screenshots/02-notice-expanded.png`
- `docs/screenshots/03-save-failed-rollback.png`
- `docs/screenshots/04-loading.png`
- `docs/screenshots/05-empty.png`
- `docs/screenshots/06-error.png`
- `docs/screenshots/07-unread-empty.png`
- `docs/screenshots/08-bangla.png`
- `docs/screenshots/09-dark-mode.png`
- `docs/recording/notice-101-demo.mp4`

## Known environment limitations

- The Android debug APK and Windows desktop debug build both pass. The APK was installed directly with `adb` and launched on the Android emulator.
- The locked Riverpod generator/analyzer combination is incompatible with Dart 3.13 (`Missing implementation of visitDotShorthandPropertyAccess`), so application code still uses classic Riverpod providers and a hand-written immutable entity.
- Mock API failures are deterministic in-process failures; airplane mode does not affect the fake, so real offline behavior is not verified.

## Deliberately cut scope

- No real network server or connectivity-aware transport; the brief permits a local fake API.
- Persistent theme and locale preferences.

## Future improvements

- Add integration/widget tests with controlled ProviderScope overrides
- Upgrade the code-generation toolchain and use Freezed/Riverpod annotations in application code
- Add semantic-level empty/loading/error tests
- Add CI commands for analyzer/tests/debug APK
- Move verification controls behind `kDebugMode`
- Add persisted theme and locale preferences

## AI usage disclosure

All prompts sent while building this project are preserved in order at `docs/AI_PROMPTS.md`.
