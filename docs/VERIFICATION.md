# Notice 101 — Verification Status

## Automated verification

- Device available: Pixel 7-class Android emulator (`sdk gphone16k x86 64`, Android 17, API 37)
- `flutter analyze`: passed with no issues.
- `flutter test`: passed, 56 tests.
- Emulator launch: successful.
- Debug app launch: not completed because Android Gradle Kotlin incremental-cache compilation failed for `shared_preferences_android` across the Windows `C:` package cache and project `D:` root.
- `flutter build apk --debug`: executed and failed at `:shared_preferences_android:compileDebugKotlin`; no APK was produced.

## Runtime verification limitation

No screenshots or recording are marked as manually verified until the app successfully launches on the emulator and each state is captured live.

The emulator and the app's debug build process were both tested. The remaining blocker is environmental/build-time, not a unit-test failure:

- Known failure: `:shared_preferences_android:compileDebugKotlin`
- Symptom: `Could not close incremental caches`
- Cause reported by Kotlin: cache inputs are rooted in `C:\Users\MT\AppData\Local\Pub\Cache` while the project root is `D:\notice101`
- Windows developer symlink support may also be required when plugins are built

## Evidence paths required

Create and verify these live files before marking Phase 9 complete:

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

Do not replace missing evidence with screenshots of unit tests or mock/staged HTML.
