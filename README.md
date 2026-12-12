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

Classic Riverpod `StateNotifierProvider` is used for the main controller. The domain entities use immutable Dart classes with `copyWith`, equality, and hash codes rather than generated Freezed classes because the installed Freezed 2.x generator does not generate compatible custom methods under the installed Dart 3.13 toolchain.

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

Although generated code is not required for the final entity implementation, run code generation safely with:

```powershell
 dart run build_runner build --delete-conflicting-outputs
```

## Mock API behavior

Mock data loads from `assets/data/notices.json`.

- `GET /notices`: all notices
- `GET /notices?filter=unread`: unread notices only
- `POST /notices/{id}/read`: mark one notice read
- `POST /notices/read-all`: mark all notices read

The API uses an in-memory read set. The repository overlays locally persisted read IDs onto bundled mock data after startup.

Normal verification delay: 5 seconds. Tests use `Duration.zero` or a 50 ms delay.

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

Read IDs are stored in `SharedPreferences` under `notice101_read_ids` as a JSON string array.

- On first repository load, persisted IDs are overlaid onto mock-notice defaults.
- Mark-one persists only after the mock save succeeds.
- Mark-all persists all notice IDs only after the mock save succeeds.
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

Current automated suite: 56 tests covering data, repository, domain, and controller behavior.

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

## Verification evidence

See `docs/VERIFICATION.md` for truthful runtime-verification status.

Planned evidence paths:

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

- A Pixel 7-class emulator launches successfully.
- Android app build can fail on this machine due to a Kotlin incremental-cache bug in `shared_preferences_android`, where cache paths span `C:` and `D:` roots.
- Windows plugin symlink support may require Developer Mode.
- These environment issues must be resolved before manual screenshots and recording can be produced on the emulator.

## Deliberately cut scope

- Optional category filter chips
- Optional swipe-to-mark-read/unread with undo
- Optional attachment chip

Required behaviors and reliability are prioritized first.

## Future improvements

- Add integration/widget tests with controlled ProviderScope overrides
- Add `Dio` adapter for the mock API instead of an in-process fake
- Replace classic providers with fully generated Riverpod annotations after upgrading to a compatible generator/SDK combination
- Add semantic-level empty/loading/error tests
- Add CI commands for analyzer/tests/debug APK
- Move verification controls behind `kDebugMode`
- Add persisted theme and locale preferences
- Add optional category/attachment/swipe features

## AI usage disclosure

All prompts sent while building this project are preserved in order at `docs/AI_PROMPTS.md`.
