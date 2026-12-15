# Notice 101 — Verification Status

## Automated and build verification

- Flutter stable 3.47.8 / Dart 3.13.7.
- `flutter analyze`: passed with no issues.
- `flutter test`: passed, 77 tests (69 unit tests + 8 widget tests).
- `dart format --output=none --set-exit-if-changed .`: passed.
- `flutter build apk --debug`: passed; output is `build/app/outputs/flutter-apk/app-debug.apk`.
- `flutter build windows --debug`: passed; output is `build/windows/x64/runner/Debug/notice101.exe`.
- Android debug APK installed directly with `adb` and launched on `emulator-5554` (Android 17 / API 37).

## Live runtime evidence

These are captures from the running Android emulator, not mock or staged images:

- `docs/screenshots/01-notices.png`
- `docs/screenshots/02-notice-expanded.png`
- `docs/screenshots/03-save-failed-rollback.png`
- `docs/screenshots/04-loading.png`
- `docs/screenshots/05-empty.png`
- `docs/screenshots/06-error.png`
- `docs/screenshots/07-unread-empty.png`
- `docs/screenshots/08-bangla.png`
- `docs/screenshots/09-dark-mode.png`
- `docs/recording/notice-101-demo.mp4` — live emulator walkthrough; duration verified as 41.0 seconds (11 seconds longer than the 30-second target).

The captures cover the notice list, expanded card, optimistic-save rollback, loading, general empty, load error/retry, unread-empty, Bangla localization, and dark theme. The recording is genuine emulator output; its duration is slightly over the requested 30 seconds.

## Manual persistence check

Marked all notices read, force-stopped and relaunched the app, waited for the initial load, then selected Unread. The empty unread state remained, confirming the read state was persisted across the process restart.

## Limitations and known gaps

- The mock API is in-process; airplane mode does not interrupt it, so real offline/network behavior was not verified.
- The locked Riverpod generator/analyzer combination crashes on Dart 3.13 (`Missing implementation of visitDotShorthandPropertyAccess`). The app therefore continues to use classic `StateNotifierProvider` and a hand-written immutable entity instead of generated Riverpod/Freezed code.
- The earlier `flutter run` attempt reported Windows plugin symlink support issues. The debug APK itself now builds successfully and was installed/launched directly with `adb`.
- The app uses bundled mock data; this review verifies the implemented app behavior and listed assessment flows, not a production backend.
