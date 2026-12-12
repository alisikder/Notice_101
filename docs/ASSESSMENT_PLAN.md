# Notice 101 — Flutter Assessment Execution Plan

> **Purpose:** A step-by-step, verification-first implementation plan for the 10 Minute School “Notice 101” Flutter assessment. Use this file as the project execution guide with OpenCode Desktop and free AI models.
>
> **Working rule:** The assessment brief is the source of truth. Do not let an AI agent silently skip requirements, invent APIs, replace the required stack, or claim a test passed without running it.

---

## 1. Assessment outcome

Build a polished, single-screen student notice board. Students can:

- Browse notices and distinguish unread notices without relying on colour alone.
- Filter between **All** and **Unread**.
- See an unread count that updates immediately.
- Expand a notice **in place**; opening it marks it read optimistically.
- Mark all notices read optimistically.
- Recover correctly if either save operation fails: restore the previous unread state and show a friendly snackbar with **Retry**.
- Pull to refresh.
- See loading skeletons, a useful empty state, and an error state with Retry.
- Retain read flags after an app restart.
- Switch between Bangla and English, and light and dark themes.

The app must use mock data only. No real API keys or production backend are needed.

## 2. Exact requirements checklist

### Core functionality — required

- [ ] Fetch notices through a repository backed by a mock API.
- [ ] Support `GET /notices`.
- [ ] Support `GET /notices?filter=unread`.
- [ ] Support `POST /notices/{id}/read`.
- [ ] Support `POST /notices/read-all`.
- [ ] Show All and Unread filter chips.
- [ ] Show unread count.
- [ ] Pull to refresh.
- [ ] Expand the selected notice in the list; do not create a detail route/screen.
- [ ] Mark a notice read immediately when opened.
- [ ] Mark all read.
- [ ] Roll back the optimistic change when a save fails.
- [ ] Prevent duplicate/double-tap save requests.
- [ ] Persist read flags locally across app restarts.
- [ ] Implement Loading, Empty, and Error states.
- [ ] Error state has Retry; retry works after connectivity is restored.
- [ ] Unread filter has a friendly empty message: **“You're all caught up”**.
- [ ] Keep data access out of presentation screens.

### Required stack and architecture

- [ ] Latest stable Flutter and Dart 3 supported by the installed SDK.
- [ ] `flutter_riverpod` and `riverpod_annotation` with code generation.
- [ ] `go_router`.
- [ ] `dio`.
- [ ] `freezed`.
- [ ] `easy_localization`.
- [ ] Feature-first folders: `features/<name>/{data,domain,presentation}`.
- [ ] Screens must not import the data layer.
- [ ] Colours and spacing come from the theme.
- [ ] Light and dark modes.
- [ ] No hard-coded user-facing strings in widgets.

### Deliverables

- [ ] Git repository with at least 3 meaningful commits.
- [ ] `flutter analyze` clean.
- [ ] Dart code formatted.
- [ ] README with run instructions, key decisions, omitted scope, and future improvements.
- [ ] README AI usage log: every prompt used, in order, in a file.
- [ ] Screenshots of every required state on one phone.
- [ ] A 30-second screen recording.

### Optional bonuses — only after all required items pass

- [ ] Category filter chips.
- [ ] Swipe to mark read/unread with Undo.
- [ ] Attachment chip when a notice has a link.

**Priority:** required behaviour and reliability first; visual polish second; bonus features last.

---

## 3. Important ambiguities in the brief — handle deliberately

Do not silently guess where the brief is inconsistent or incomplete.

1. **Mock delay:** the States section (page 2) explicitly asks for a **5-second delay** and says to verify skeletons during those five seconds. The Mock API section (page 3) says “about half a second.” Implement a configurable delay. Use **5 seconds in the assessment verification/debug configuration** so the required loading state can be demonstrated. If you choose a shorter normal demo delay, make the 5-second verification setting easy to enable and document the choice in README.
2. **Starter data count:** the brief says there should be **12 notices**, but the printed JSON example on page 4 contains only **5**. Preserve those five records and add seven clearly fictional records with the same schema. Ensure the complete set includes both English and Bangla text, multiple categories, and both read/unread flags.
3. **Failure behaviour:** the brief requires a small debug switch that makes the **next load or save fail once**. Implement deterministic one-shot failure controls; do not use random errors.
4. **Persistence:** the brief says the mock API keeps read flags in memory and the app also saves them locally. On startup, load the bundled mock notices, then overlay locally persisted read flags by notice ID. This avoids losing changes when the mock API is recreated.
5. **Connectivity testing:** a plain in-process fake API does not inherently fail when the phone goes offline. For a deterministic assessment, use the one-shot debug failure control to verify the error state, and additionally perform the requested offline test if the chosen Dio/mock setup supports it. Explain the distinction in README. Do not claim that airplane mode caused an error unless it actually did.

---

## 4. Recommended implementation decisions

### 4.1 Keep the architecture small and explicit

Use one feature named `notices`, plus a small `core` area for app-wide concerns.

Suggested structure (adapt names only if the generator or current package versions require it):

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
    localization/
      localization_config.dart
    storage/
      read_state_storage.dart
    debug/
      debug_failure_controller.dart
  features/
    notices/
      data/
        datasources/
          mock_notice_api.dart
        models/
          notice_dto.dart
        repositories/
          notice_repository_impl.dart
      domain/
        entities/
          notice.dart
        repositories/
          notice_repository.dart
        usecases/
          get_notices.dart
          mark_notice_read.dart
          mark_all_notices_read.dart
      presentation/
        providers/
          notice_providers.dart
        controllers/
          notice_controller.dart
        pages/
          notices_page.dart
        widgets/
          notice_card.dart
          notice_filters.dart
          notice_skeleton.dart
          notices_empty_state.dart
          notices_error_state.dart
          unread_count_badge.dart
  generated/                 # only if the chosen generators place output here
assets/
  translations/
    en.json
    bn.json
  data/
    notices.json
test/
  features/
    notices/
      data/
      domain/
      presentation/
```

Rules:

- `presentation` depends on domain abstractions/providers, never on `data` classes.
- `domain` must not import Flutter UI, Dio, storage plugins, or generated data-layer classes.
- `data` implements domain repository contracts and owns mock API/storage adapters.
- Keep the mock API deterministic and injectable for tests.
- Avoid adding layers that do not provide a clear benefit.

### 4.2 State model

Represent the screen state explicitly. A practical approach is an immutable state object containing:

- `notices`: the complete canonical list.
- `selectedFilter`: All or Unread.
- `expandedNoticeId`: nullable ID.
- `isLoading`: initial/refresh loading status, or use a sealed AsyncValue-style state.
- `loadError`: nullable user-safe error state.
- `savingNoticeIds`: IDs currently being saved.
- `isSavingAll`: whether mark-all is in progress.
- `pendingFailedAction`: enough information to retry the failed operation.
- `isRefreshing`: distinguish pull-to-refresh from first load.

Use derived values rather than separately mutable copies:

- `visibleNotices` derives from `notices` and `selectedFilter`.
- `unreadCount` derives from all canonical notices, not only the filtered list.
- A notice is unread when `isRead == false`.

Do not maintain two competing sources of truth for read flags.

### 4.3 Optimistic save and rollback contract

For **mark one read**:

1. Ignore the action if that notice is already saving.
2. Snapshot its previous read flag.
3. Immediately set it to read in the in-memory state.
4. The unread badge must decrease immediately.
5. Send the repository save request.
6. On success, persist the updated read flag locally and keep the new state.
7. On failure, restore the snapshot, keep the notice unread, and show a friendly snackbar with Retry.
8. Retry must invoke the failed operation again; it must not merely dismiss the snackbar.

For **mark all read**:

1. Ignore the action if another mark-all operation is running.
2. Snapshot the read flags of all affected notices.
3. Immediately mark all notices read and update the count to zero.
4. Call the repository.
5. On success, persist all updated flags.
6. On failure, restore the complete snapshot and offer Retry.
7. Ensure a failure does not leave a partially updated UI or local store.

Define and test what happens if a user changes filters or opens another notice while a save is pending. Prefer disabling only the conflicting action rather than freezing the whole screen.

### 4.4 Persistence strategy

Use a small storage abstraction for read flags keyed by notice ID. A simple preferences package is sufficient; do not introduce a database for this assessment.

- Store a map/list of `noticeId -> isRead` or, more simply, the set of IDs that have been read.
- On startup, merge saved flags onto the bundled data by ID.
- Handle missing, malformed, or obsolete stored data safely.
- Do not persist the entire notice content unless necessary.
- Persist only after successful repository saves; optimistic UI changes must be rolled back if the save fails.
- Test restart behaviour by force-stopping/relaunching the app.

### 4.5 Mock API strategy

A plain fake class is explicitly acceptable in the brief. It is likely simpler and less brittle than introducing a Dio adapter solely for a local assessment. Still include Dio in the dependency stack and use it if it makes the mock API implementation clearer. Do not build a real network service.

The mock API should:

- Read the local JSON asset containing 12 notices.
- Keep its current read flags in memory.
- Apply the requested unread filter.
- Return the response shapes specified in the brief.
- Apply a configurable delay.
- Expose one-shot `failNextLoad` and `failNextSave` debug controls.
- Consume each failure flag once, then reset it.
- Return typed, predictable failures rather than random exceptions.
- Never expose raw exception text to the user.

API response contract:

```text
GET /notices
200 { "server_time": "...", "notices": [...] }

GET /notices?filter=unread
200 { "server_time": "...", "notices": [...] }

POST /notices/{id}/read
200 { "id": "...", "is_read": true }

POST /notices/read-all
200 { "updated": 12 }
```

The exact timestamp format can be ISO-8601. The `updated` count should be the number of records changed by the operation, or clearly documented if it represents all records.

### 4.6 Localization

- Use `easy_localization` as required.
- Put every visible label, button, snackbar, empty/error message, category label, and accessibility label in `assets/translations/en.json` and `bn.json`.
- Keep notice title/body bilingual in the data records (`title_en`, `title_bn`, `body_en`, `body_bn`).
- Select the correct field based on the current locale.
- Do not translate IDs, category keys, or API field names.
- Check Bangla line wrapping, font fallback, card height, and button clipping on a real/emulated device.
- Provide a visible, understandable language switch if time permits; at minimum ensure both locales can be selected and verified.

### 4.7 Theme and visual direction

Follow the brief’s calm, clear, scannable direction and suggested palette:

- Cyan/teal: `#0891C2` (the brief prints `#0891B2`; use the exact printed value `#0891B2` unless contrast testing suggests a theme-derived shade).
- Pale cyan: `#E6F6FA`.
- Dark text: `#0F2530`.
- Error/accent red: `#E5484D`.

Use the theme for all colours, typography, radii, and spacing. Do not scatter raw colour values through widgets.

Visual requirements:

- Unread notices must be distinguishable by more than colour: use a **New** label, stronger title weight, and/or a leading unread indicator.
- Read notices should be visually quieter, but still legible and accessible.
- Each card shows category and publication time.
- Tapping expands the card in place and reveals the full body.
- Expanded card should not navigate to a new screen.
- Loading uses skeleton cards matching the final card layout.
- Empty state: simple icon/illustration, “No notices yet”, and explanatory text.
- Unread-empty state: “You're all caught up”.
- Error state: clear, non-technical text and Retry.
- Save failure: snackbar with Retry; never show a raw stack trace or Dio exception.
- Provide light and dark themes with adequate contrast.
- Support smaller screens and text scaling without overflow.

---

## 5. Build sequence — do not skip gates

Work in small phases. At the end of each phase, run the stated checks and commit only when the gate passes.

### Phase 0 — Inspect the blank project and environment

**Goal:** Understand the generated Flutter project before changing it.

Tasks:

- Open the blank project folder in OpenCode Desktop.
- Ask the agent to inspect `pubspec.yaml`, `lib/`, Android configuration, Flutter/Dart versions, and Git status.
- Run `flutter --version`, `dart --version`, `flutter doctor -v`, and `git status`.
- Confirm the project launches unchanged on an emulator/device.
- Initialize Git if needed.
- Do not let the agent upgrade Flutter or rewrite Android configuration without a demonstrated need.

**Gate:**

- [ ] Flutter toolchain works.
- [ ] Blank app builds and launches.
- [ ] Git repository exists.
- [ ] No unrelated files are modified.

**Commit:** `chore: verify Flutter starter project`

### Phase 1 — Dependency and architecture setup

**Goal:** Add the required packages and create the feature-first skeleton.

Tasks:

- Select package versions compatible with the installed stable Flutter/Dart SDK.
- Add Riverpod, Riverpod annotation/codegen, GoRouter, Dio, Freezed/codegen, easy_localization, and a lightweight local preferences package.
- Add dev dependencies for build_runner, riverpod_generator, freezed annotation/codegen, and linting if compatible.
- Run `flutter pub get`.
- Create the folder structure.
- Configure `ProviderScope`, app entry point, router, theme, and localization bootstrapping.
- Generate code only after annotated source files exist.
- Keep the router to one notices route; no notice-detail route.

**Gate:**

- [ ] `flutter pub get` succeeds.
- [ ] App starts with ProviderScope.
- [ ] One notices page opens.
- [ ] No data-layer imports in page/widgets.
- [ ] `flutter analyze` has no errors.

**Commit:** `chore: add required dependencies and app structure`

### Phase 2 — Domain models and repository contract

**Goal:** Define stable, testable contracts before UI work.

Tasks:

- Create immutable Notice domain entity with ID, category, bilingual title/body, publication time, and read flag.
- Create filter enum/value object.
- Define repository methods for fetch-all, fetch-unread, mark-one-read, and mark-all-read.
- Define typed failure/result handling. Avoid leaking Dio or raw exceptions into domain/presentation.
- Decide whether Freezed is used for domain entities, DTOs, and state; use it consistently rather than adding it decoratively.
- Add unit tests for mapping and derived counts.

**Gate:**

- [ ] Domain compiles independently of data implementation.
- [ ] JSON mapping handles all required fields.
- [ ] Tests cover read/unread mapping and malformed data.
- [ ] Generated files are up to date.

**Commit:** `feat: define notice domain and repository contracts`

### Phase 3 — Mock data and mock API

**Goal:** Implement deterministic local API behaviour.

Tasks:

- Create `assets/data/notices.json`.
- Preserve the five sample notices from page 4 of the brief exactly in meaning and schema. Correct only obvious PDF line-break artefacts in Bangla words (for example, words split by OCR/layout).
- Add seven fictional notices to reach 12 total.
- Ensure both languages are represented in every notice.
- Ensure categories include classes, general, and exams.
- Include a realistic mix of read and unread flags.
- Register the asset in `pubspec.yaml`.
- Implement mock API delay and in-memory read state.
- Implement all four endpoint-equivalent methods.
- Add deterministic one-shot load/save failures.
- Ensure the unread endpoint filters on `is_read == false`.
- Keep the mock API injectable so tests can use short delays and controlled failures.

**Gate:**

- [ ] Exactly 12 valid records load.
- [ ] Every record has unique ID and all required fields.
- [ ] Both language fields are non-empty.
- [ ] All API operations return the expected shape/semantics.
- [ ] Unread filter returns only unread notices.
- [ ] Failure flags fail once and then reset.
- [ ] Delay can be configured to five seconds for loading-state verification.

**Commit:** `feat: add deterministic mock notices API`

### Phase 4 — Local read-state persistence

**Goal:** Make read flags survive restart.

Tasks:

- Implement a storage interface and preferences-backed implementation.
- Merge persisted read flags with mock API data at repository/startup boundary.
- Persist only successful read operations.
- Handle unknown IDs, missing keys, and corrupt values safely.
- Add tests for save/load/merge behaviour.

**Gate:**

- [ ] Marking a notice read and restarting preserves it.
- [ ] Mark-all read survives restart.
- [ ] A failed save does not persist the optimistic state.
- [ ] New mock records without stored values retain their JSON defaults.

**Commit:** `feat: persist notice read state locally`

### Phase 5 — Riverpod providers and controller

**Goal:** Implement all state transitions and rollback rules outside widgets.

Tasks:

- Create providers for mock API, storage, repository, and controller.
- Use `riverpod_annotation` and generated providers as appropriate.
- Implement initial fetch and refresh.
- Implement All/Unread filtering and derived unread count.
- Implement expanded notice ID.
- Implement optimistic mark-one-read with snapshot and rollback.
- Implement optimistic mark-all-read with full snapshot and rollback.
- Prevent duplicate actions while the same save is pending.
- Expose a friendly failure event/state that the UI can use to show a snackbar with Retry.
- Ensure Retry repeats the original failed action.
- Keep all state transitions immutable and predictable.

**Gate:**

- [ ] Unit tests cover initial load, refresh, filter, expand, and unread count.
- [ ] Optimistic mark-one updates count immediately.
- [ ] Failed mark-one restores unread state.
- [ ] Optimistic mark-all sets count to zero immediately.
- [ ] Failed mark-all restores the exact previous read flags.
- [ ] Double taps do not create duplicate requests.
- [ ] Retry performs the correct action.
- [ ] No widget owns business logic.

**Commit:** `feat: implement notice state and optimistic actions`

### Phase 6 — Main screen and required states

**Goal:** Build the complete single-screen UI.

Tasks:

- Create the Notices page with app bar/title and Mark all read action.
- Add All and Unread filter chips and unread count.
- Build reusable notice cards with category, time, unread cue, and expandable body.
- Opening a card expands it in place and triggers optimistic mark-read.
- Add pull-to-refresh.
- Add skeleton loading placeholders.
- Add general empty state.
- Add Unread empty state (“You're all caught up”).
- Add error state with Retry.
- Show save-failure snackbar with Retry and no raw exception.
- Ensure mark-all read has a sensible disabled/loading state.
- Use theme spacing/colours; no hard-coded UI strings.

**Gate:**

- [ ] No detail screen/route exists.
- [ ] Expanded card stays in the list.
- [ ] Unread indicator is not colour-only.
- [ ] Badge changes immediately on opening a notice.
- [ ] Loading skeleton is visible during configured 5-second delay.
- [ ] Empty and error layouts are correct.
- [ ] Pull-to-refresh works.
- [ ] Retry works.
- [ ] No overflow on target phone size.

**Commit:** `feat: build notices screen and interaction states`

### Phase 7 — Localization, themes, and polish

**Goal:** Meet language and visual requirements.

Tasks:

- Add complete English and Bangla translation files.
- Replace every visible literal string with localization keys.
- Add language selection or a documented locale-switch method for verification.
- Add light and dark ThemeData/ColorScheme.
- Use the suggested palette through theme tokens.
- Verify unread/read visual hierarchy, typography, card spacing, and snackbar placement.
- Verify Bangla glyph rendering and long text wrapping.
- Add semantics labels for interactive controls and unread state.

**Gate:**

- [ ] English UI has no missing keys.
- [ ] Bangla UI has no missing keys.
- [ ] No hard-coded user-facing strings remain in widgets.
- [ ] Light and dark themes work.
- [ ] Both languages are readable on the target device.
- [ ] Accessibility labels describe key controls.

**Commit:** `feat: add Bangla localization and light-dark themes`

### Phase 8 — Automated tests and failure-path verification

**Goal:** Prove the assessment’s critical behaviours.

Write tests at the correct layers:

**Data/repository tests**
- JSON asset decoding and 12-record count.
- Fetch all and fetch unread.
- Mark one read.
- Mark all read.
- One-shot load failure and recovery.
- One-shot save failure and recovery.
- Persistence merge.

**Controller tests**
- Initial loading → data.
- Initial loading → empty.
- Initial loading → error → retry → data.
- Optimistic mark-one → success.
- Optimistic mark-one → failure → rollback.
- Optimistic mark-all → success.
- Optimistic mark-all → failure → rollback.
- Double-tap protection.
- Retry action correctness.
- Unread count and filter derivation.

**Widget tests**
- Loading skeleton appears.
- All/Unread chips update visible items.
- Unread badge is visible and correct.
- Tapping expands a card in place.
- Opening marks it read.
- Unread-empty message appears.
- Error Retry button appears.
- Save failure snackbar includes Retry.
- Bangla and English labels render.
- Light/dark theme renders without exceptions.

**Gate:**

- [ ] `flutter test` passes.
- [ ] `flutter analyze` passes without errors (prefer zero warnings/info as well).
- [ ] No flaky time-based tests; inject a short test delay.
- [ ] Tests do not depend on real internet access.

**Commit:** `test: cover notice flows and failure recovery`

### Phase 9 — Manual device verification and evidence

**Goal:** Capture evidence for every required screen/state on one phone.

Use one emulator or physical phone consistently. Record device model/resolution and app build details for README.

Verification runbook:

1. **Notices list:** launch app; show All filter, unread badge, read/unread cards.
2. **Notice opened:** tap an unread card; show its expanded body and immediate unread-count decrease.
3. **Mark all read:** trigger Mark all read; verify count becomes zero.
4. **Save failure rollback:** enable one-shot next-save failure; open an unread notice; verify it becomes unread again and snackbar offers Retry. Tap Retry and verify success.
5. **Mark-all rollback:** enable one-shot next-save failure; tap Mark all read; verify all previous read flags are restored and Retry works.
6. **Loading:** enable the 5-second mock delay; relaunch or refresh; capture skeletons while loading is active.
7. **Empty:** use the documented debug/test method to return an empty list; capture the general empty state.
8. **Unread empty:** mark all read, select Unread; capture “You're all caught up”.
9. **Error:** enable one-shot next-load failure; load/refresh; capture error and Retry; retry after the one-shot failure is consumed.
10. **Offline test:** if using a real Dio/network-backed mock path, disable internet and verify the error state, then reconnect and Retry. If using an in-process fake, state honestly in README that the deterministic debug failure is the verified error path.
11. **Persistence:** mark a notice read, fully close the app, reopen, and verify it remains read.
12. **Localization/theme:** capture English and Bangla, light and dark if practical.

Save evidence under:

```text
docs/
  screenshots/
    01-notices.png
    02-notice-expanded.png
    03-save-failed-rollback.png
    04-loading.png
    05-empty.png
    06-error.png
    07-unread-empty.png
    08-bangla.png
    09-dark-mode.png
  recording/
    notice-101-demo.mp4
```

Record a **30-second** walkthrough with this sequence:

- 0–5s: notice list and unread count.
- 5–12s: open a notice; show in-place expansion and count decrease.
- 12–19s: trigger failed save; show rollback and Retry snackbar.
- 19–25s: show Unread filter and empty state or Mark all read.
- 25–30s: show a second language/theme or refresh.

Do not fake, edit, or imply that a state was captured if it was not actually verified.

**Gate:**

- [ ] Required screenshots are present and legible.
- [ ] Recording is approximately 30 seconds.
- [ ] Evidence is from the same app build.
- [ ] No debug-only controls accidentally dominate the normal UI.

### Phase 10 — README, AI log, and final repository audit

**Goal:** Make the repository easy for a reviewer to run and evaluate.

README should include:

1. Project name and short description.
2. Feature checklist.
3. Tech stack.
4. Architecture and folder responsibilities.
5. Setup requirements and exact run commands.
6. How to run code generation.
7. How to run tests and analysis.
8. How to switch language/theme.
9. How to trigger one-shot load/save failures and empty state.
10. How read-state persistence works.
11. Key design/technical decisions.
12. What was deliberately cut (if anything).
13. What would be improved with more time.
14. Evidence links/paths to screenshots and recording.
15. AI usage disclosure and link to `docs/AI_PROMPTS.md`.

Create `docs/AI_PROMPTS.md` and append every prompt sent to OpenCode/AI models **verbatim and in order**, including follow-up prompts that changed code. Do not reconstruct the log from memory at the end. Add prompts as you work. Do not include private secrets or tokens.

Before final commit, run:

```bash
dart format .
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk --debug
git status --short
git log --oneline -5
```

If code generation is not required after the final edit, it is still safe to run the generator once more and verify the working tree. Do not commit generated build output, caches, or secrets.

**Gate:**

- [ ] README is complete and accurate.
- [ ] AI prompt log is complete and chronological.
- [ ] At least 3 meaningful commits exist.
- [ ] No untracked required evidence is missing.
- [ ] Analyze, tests, and debug build pass.
- [ ] Git working tree is clean after final commit.

**Commit:** `docs: add assessment guide and verification evidence`

---

## 6. OpenCode Desktop operating protocol

Free models can be inconsistent on long tasks. Use OpenCode as a supervised coding assistant, not an autonomous project owner.

### Before every coding task

1. Open the project root, not just `lib/`, in OpenCode Desktop.
2. Ensure the agent can read this `ASSESSMENT_PLAN.md` and the original assessment brief.
3. Ask it to inspect relevant files before editing.
4. Give it **one phase or one small task at a time**.
5. Require it to list files it intends to change before making broad changes.
6. Require it to explain assumptions and package/API choices.
7. Ask it to run the exact verification commands after editing.
8. Review the diff yourself.
9. Append the exact prompt to `docs/AI_PROMPTS.md`.
10. Commit only after the phase gate passes.

### Model selection and context management

- Use the strongest available free model for architecture, state transitions, rollback, and test review.
- Use smaller/faster models for bounded tasks such as translation keys, simple widgets, or documentation.
- Do not ask a model to generate the whole app in one prompt.
- If context becomes large, start a fresh session and provide this plan, current Git status, completed phase list, and failing command output.
- Do not let the agent delete tests or weaken assertions merely to make a command pass.
- Do not accept “should work” as evidence. Require command output.
- Do not accept package versions or APIs invented from memory. Verify them against the local SDK/package resolution.
- If a model changes unrelated files, revert those changes after inspecting the diff.
- Never paste credentials, personal tokens, signing keys, or private account data into prompts.

### Required response format from the coding agent

For each task, ask the agent to report:

1. What it inspected.
2. What it changed (file-by-file).
3. Which requirements are satisfied.
4. Exact commands it ran.
5. Actual command results (pass/fail and relevant output).
6. Known limitations or unresolved issues.
7. Suggested next smallest task.

---

## 7. Copy-ready OpenCode prompts

Use these in order. **Append each prompt verbatim to `docs/AI_PROMPTS.md` before or immediately after sending it.** Replace only bracketed placeholders where required.

### Prompt 0 — Project reconnaissance (no edits)

```text
Read ASSESSMENT_PLAN.md and the supplied Notice 101 assessment brief completely. Do not edit any files yet.

Inspect the existing Flutter project, Flutter/Dart versions, pubspec.yaml, current folder structure, Android configuration, Git status, and whether the blank app builds.

Report:
1. Exact Flutter and Dart versions.
2. Existing dependencies and project structure.
3. Commands needed to verify the starter app.
4. Any compatibility risks for flutter_riverpod + riverpod_annotation codegen, go_router, dio, freezed, and easy_localization.
5. A concise implementation proposal aligned with the plan.

Do not invent package versions. Do not upgrade the SDK. Do not modify files.
```

### Prompt 1 — Dependency and skeleton setup

```text
Implement Phase 1 of ASSESSMENT_PLAN.md only. First inspect the current files and resolved SDK constraints. Add compatible dependencies for flutter_riverpod, riverpod_annotation/codegen, go_router, dio, freezed/codegen, easy_localization, and lightweight local preferences. Create the planned feature-first skeleton and minimal app bootstrap with ProviderScope, one Notices route, theme placeholders, and localization initialization.

Do not implement notice business logic or UI yet. Do not create a detail route. Keep presentation independent of the data layer. Run flutter pub get and flutter analyze. Report exact changed files, package versions resolved, commands, and actual results. Do not claim success without command output.
```

### Prompt 2 — Domain and contracts

```text
Implement Phase 2 of ASSESSMENT_PLAN.md only. Define the immutable Notice domain entity, filter type, repository contract, and typed failure/result approach. Keep domain free of Flutter UI, Dio, preferences plugins, and data-layer imports. Use Freezed/code generation consistently where useful. Add focused unit tests for model invariants, JSON/domain mapping if applicable, and unread-count derivation.

Inspect existing code first. Do not implement widgets or mock API yet. Run code generation, dart format, flutter test, and flutter analyze. Fix root causes rather than suppressing diagnostics. Report changed files and actual command results.
```

### Prompt 3 — Twelve mock notices and fake API

```text
Implement Phase 3 of ASSESSMENT_PLAN.md only. Create the local JSON asset with exactly 12 fictional notices. Preserve the five sample records and their meaning from page 4 of the assessment brief; correct only obvious PDF line-break artefacts. Add seven fictional records. Every record must contain unique id, category, title_en, title_bn, body_en, body_bn, published_at, and is_read. Include classes, general, and exams categories, and a mixture of read/unread records.

Implement an injectable deterministic mock API with fetch-all, fetch-unread, mark-one-read, and mark-all-read operations. Include configurable delay and one-shot fail-next-load and fail-next-save controls. Failure must be deterministic and consumed once, never random. Keep read flags in mock API memory. Register the asset. Add data/repository tests.

Do not build UI. Run tests, code generation if needed, format, and analyze. Report proof that there are exactly 12 unique valid records and that each failure flag is consumed once.
```

### Prompt 4 — Local persistence

```text
Implement Phase 4 of ASSESSMENT_PLAN.md only. Add a small storage abstraction and preferences-backed implementation for notice read flags keyed by notice ID. On startup, merge stored flags over the bundled mock data by ID. Persist only after successful saves, never persist an optimistic change before the mock save succeeds, and safely handle missing/corrupt/unknown stored values.

Add tests for save/load, merge, new IDs, and failed-save non-persistence. Inspect current repository boundaries first. Do not add a database. Run tests, format, and analyze; report actual results.
```

### Prompt 5 — Riverpod controller and rollback

```text
Implement Phase 5 of ASSESSMENT_PLAN.md only. Build Riverpod providers and a testable controller for loading, refreshing, All/Unread filtering, expanded notice ID, derived unread count, optimistic mark-one-read, optimistic mark-all-read, rollback, and retry.

For mark-one: snapshot previous state, update UI immediately, save, persist only on success, and restore the snapshot on failure. For mark-all: snapshot all affected flags, update all immediately, save, persist only on success, and restore the exact snapshot on failure. Prevent duplicate requests/double taps. Retry must repeat the failed operation. Keep UI widgets free of business logic and keep presentation independent of data-layer classes.

Write controller tests for success, failure, rollback, retry, count changes, and duplicate calls. Do not implement the screen yet. Run code generation, tests, format, and analyze. Report actual command output and any unresolved edge cases.
```

### Prompt 6 — Main screen and required UI states

```text
Implement Phase 6 of ASSESSMENT_PLAN.md only. Build the single Notices screen using the existing controller/providers. Include app bar, Mark all read, All/Unread chips, unread count, reusable notice cards, in-place expansion, immediate optimistic read behaviour, pull-to-refresh, skeleton loading, general empty state, Unread empty state with the exact meaning “You're all caught up”, error state with Retry, and save-failure snackbar with Retry.

Do not create a separate detail page or route. Do not import data-layer files from presentation. Use theme tokens, not scattered hard-coded colours. Ensure unread is indicated by more than colour alone. Keep all visible strings localized through keys (translation files can be completed in the next phase, but do not leave architectural barriers). Add widget tests for the main interactions and states. Run tests, format, and analyze; report actual results.
```

### Prompt 7 — Bangla/English and themes

```text
Implement Phase 7 of ASSESSMENT_PLAN.md only. Complete easy_localization setup with en.json and bn.json. Move every visible user-facing string, including buttons, filters, categories, empty/error messages, snackbars, Retry, Mark all read, and accessibility labels, into translation files. Use title_en/title_bn and body_en/body_bn based on active locale. Add a practical locale switch or documented verification mechanism. Implement light and dark themes using centralized theme colours and spacing, based on the assessment palette. Check Bangla text wrapping, glyph rendering, accessibility contrast, and small-screen overflow.

Do not change business logic unless a real defect is found. Add localization/theme widget tests. Run tests, format, and analyze. Report missing-key checks and actual results.
```

### Prompt 8 — Adversarial review and test completion

```text
Act as a strict Flutter assessment reviewer. Read ASSESSMENT_PLAN.md and compare every required item against the current implementation. Do not make speculative changes.

First produce a gap report grouped into: architecture, API/mock data, persistence, optimistic actions/rollback, loading-empty-error states, localization, themes/accessibility, tests, deliverables. For each gap cite the exact file and behaviour.

Then fix only confirmed gaps in small changes. Add or improve tests for:
- 12 valid mock notices;
- unread endpoint/filter;
- one-shot load/save failures;
- initial loading, empty, and error/retry;
- optimistic mark-one and mark-all;
- rollback and retry;
- duplicate action protection;
- persistence across repository/app restart;
- in-place expansion;
- Bangla/English and light/dark rendering.

Do not remove tests, loosen assertions, suppress analyzer warnings, or claim manual verification from unit tests. Run flutter test, dart format ., and flutter analyze. Report actual command output and remaining limitations.
```

### Prompt 9 — Evidence and README

```text
Implement Phase 10 of ASSESSMENT_PLAN.md after I have manually captured the screenshots and 30-second recording. Inspect the actual docs/evidence files before documenting them. Write a concise but complete README covering setup, exact run/codegen/test/analyze commands, architecture, key decisions, persistence, localization/theme switching, debug failure/empty-state controls, omitted scope, future improvements, and evidence paths.

Check docs/AI_PROMPTS.md for the chronological prompt log. Do not invent screenshots, recording files, test results, or manual verification. If evidence is missing, list exactly what I still need to capture rather than creating placeholders that imply completion. Run final verification commands and report actual results.
```

### Prompt 10 — Final independent audit (read-only first)

```text
Perform a final read-only audit against every checkbox in ASSESSMENT_PLAN.md and the original Notice 101 brief. Do not edit files during the first pass.

Inspect source, tests, README, AI prompt log, screenshots, recording, Git history, and working-tree status. Run:
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
git status --short
git log --oneline -5

Report each requirement as PASS, FAIL, or NOT VERIFIED, with file/test/evidence references. Distinguish automated verification from manual device verification. Do not mark a requirement PASS based only on code inspection if it requires runtime evidence. Do not hide warnings or failures. After the report, propose the smallest fixes for any FAIL items, but wait for my approval before changing files.
```

---

## 8. Final submission checklist

### Functionality

- [ ] All notices display correctly in both languages.
- [ ] All/Unread filters work.
- [ ] Unread count is correct and immediate.
- [ ] Opening a notice expands it in place.
- [ ] Opening marks it read immediately.
- [ ] Mark all read works.
- [ ] Mark-one failure rolls back.
- [ ] Mark-all failure rolls back.
- [ ] Both failure paths offer working Retry.
- [ ] Duplicate taps are protected.
- [ ] Pull-to-refresh works.
- [ ] Loading skeleton is visible for the required configured delay.
- [ ] General empty, unread-empty, and error states work.
- [ ] Retry recovers after one-shot failure.
- [ ] Read state survives a full app restart.

### Engineering quality

- [ ] Required stack is present and actually used.
- [ ] Feature-first folder structure is respected.
- [ ] Presentation does not import data layer.
- [ ] No hard-coded user-facing UI strings.
- [ ] Light and dark themes work.
- [ ] No real API keys or secrets.
- [ ] Code is formatted.
- [ ] Analyzer is clean.
- [ ] Tests pass.
- [ ] Debug APK builds.

### Submission evidence

- [ ] At least 3 meaningful Git commits.
- [ ] README is complete and truthful.
- [ ] `docs/AI_PROMPTS.md` contains all prompts in order.
- [ ] Screenshots cover every required screen/state.
- [ ] 30-second screen recording exists.
- [ ] Final Git working tree is clean.
- [ ] Repository is pushed and accessible to the assessors.

---

## 9. Scope control — what to do if time is running out

Do not start optional bonuses while a required item is incomplete.

Recommended order under time pressure:

1. Correct architecture and mock data.
2. Core list, filters, unread count, in-place expansion.
3. Optimistic read and mark-all with complete rollback/retry.
4. Persistence.
5. Loading, empty, error, pull-to-refresh.
6. Bangla/English and light/dark.
7. Tests and analyzer.
8. README, prompt log, screenshots, recording, commits.
9. Optional category filter, swipe/undo, attachment chip.

A small, complete, tested implementation is stronger than a visually elaborate app with unreliable rollback or missing deliverables.

## 10. Reviewer-facing quality standard

Before submission, be able to explain without AI assistance:

- Why the repository separates presentation from data.
- Where the mock API is implemented and how its delay/failure switch works.
- How optimistic state is snapshotted and restored.
- Why local persistence is updated only after successful saves.
- How the unread count is derived.
- How localization selects Bangla/English notice fields.
- How the loading, empty, and error states are triggered and verified.
- Which tests cover the most failure-prone behaviours.
- Which features were intentionally omitted and why.

**Do not submit code you cannot explain.** The brief explicitly says you must know every file and design choice you submit.
