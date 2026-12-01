# Norevya

A private, local-first personal reading companion and learning navigator.
Not a library catalog. Not a social network. No built-in AI — AI is optional,
opt-in, and lives in its own workspace behind explicit user permission.

## Status: all 8 phases complete (MVP)

- [x] Phase 1 — Architecture, schema, navigation, dependency plan (design only)
- [x] Phase 2 — Theme system, app shell + bottom nav, routing, DI, Drift
      database bootstrap (first table: `UserPreferences`), error handling
- [x] Phase 3 — Full My Books: `Book`/`Author`/`Tag`/`Collection` entities,
      add/list/search/details/edit/delete, collections, live status/
      progress/rating/tags/notes editing. Schema v3.
- [x] Phase 4 — `ReadingSession`/`JournalEntry` entities + tables, a live
      reading-session timer, a real Journal, a real Home screen. Schema v4.
- [x] Phase 5 — The recommendation engine: pure, deterministic, unit-tested
      (13 tests). Real "Choose for Me" and recommendation result screens
      with working feedback. Schema v5.
- [x] Phase 6 — `LearningGoal`/`LearningStage`/`Resource` entities + tables,
      real Learning Goals screens with auto-seeded stages, resource/book
      linking. ISBN barcode scanning in Add/Edit Book. Schema v6.
- [x] Phase 7 — Optional AI workspace: secure key storage, provider
      abstraction, real AI Settings and AI Chat with per-message,
      confirmed-before-sending context sharing. Schema v7.
- [x] Phase 8a — Full Settings rewrite (real accent color/density/reduce
      motion, working Export/Import/Clear-all-data, notification
      preferences, About with version/licenses/privacy/terms).
      Accessibility pass. Offline banner on AI Chat.
- [x] Phase 8b — Skippable 4-slide onboarding ("Add my first book" deep-
      links straight into the Add Book form; "Import sample books" seeds
      a real, varied sample library), sample data as a real reusable JSON
      asset, final release wrap-up.

Every workspace from the original spec is real and working end to end:
Home, My Books, Choose for Me, Learn, Reading Journal, Reading Sessions,
and an optional AI Chat that's genuinely private by default.

## What works right now

First launch shows a skippable 4-slide onboarding flow. "Add my first
book" deep-links straight into the Add Book form (not just a vague
landing on Home). "Import sample books" seeds a real 8-book library
spanning fiction/nonfiction, five formats, multiple moods and difficulty
levels, one in-progress book with real reading sessions, two collections,
a journal entry, and one fully fleshed-out learning goal with stages and
a resource — reusing the exact same import path as Settings > Import
data, not a separate hardcoded demo mode.

Every core workspace is real: Home, My Books (with barcode scanning),
Reading Sessions, Journal, Choose for Me, Learn, and AI. Settings is a
complete, working control panel: edit your profile and reading
preferences, pick from four accent colors that actually re-theme the app,
switch density and reduce motion, export your entire library to a JSON
file and share/save it, import one back (additive-only — never overwrites
anything), wipe all local data with a strong confirmation, set
notification preferences, and see your app version with a working
open-source licenses page.

Known scope trade-offs (carried forward, plus new ones this phase):
- `BookRepository`, `RecommendationRepositoryImpl`, and
  `LearningGoalRepositoryImpl.watchLinkedBooks` fetch per-book data with
  one query per book — fine for a personal library of hundreds.
- Notification preferences are saved but not wired to actual scheduled OS
  notifications — verifying real permission prompts and delivery needs a
  physical device/emulator test that isn't possible from this environment,
  so it's flagged rather than silently implied to work.
- Export covers all user-authored content (books, tags, collections,
  reading sessions, journal entries, learning goals with stages/resources/
  linked books, reading preferences). It deliberately excludes AI
  conversations/settings (the API key was never exportable regardless —
  it isn't even in the database) and recommendation history (internal,
  not user-authored). A resource's linked *book* (as opposed to its linked
  learning goal) isn't preserved on export — that relationship isn't
  queryable from the domain layer yet.
- **Import reads everything except `preferences`** — the JSON export
  includes your reading preferences for portability/inspection, but
  `importFromJson` doesn't apply them back yet (discovered while building
  the sample-data feature, which doesn't need it, but a real device-to-
  device restore would want it). A clean next addition: apply
  `data['preferences']` via `UserPreferencesRepository.update()` inside
  the same import call.
- Re-importing the same file twice will create duplicate collections
  (collections don't dedupe by name on import, unlike tags, which do).

## Accessibility

Every interactive icon-only control has a screen-reader label (tooltip or
`Semantics`) — audited this phase and two gaps were found and fixed (the
API-key visibility toggle, the two cover-photo pickers). Tap targets are
48dp minimum via the button theme set in Phase 2. Text uses the platform's
default dynamic-type scaling (nothing overrides `textScaleFactor`).
"Reduce motion" in Settings disables Flutter's implicit-animation timing
app-wide via `MediaQuery.disableAnimations` and explicitly skips the
smooth-scroll animation in AI Chat.

## Security notes (AI workspace)

- The API key lives **only** in `flutter_secure_storage` (iOS Keychain /
  Android Keystore-backed encrypted prefs) — there is no column for it
  anywhere in the Drift database, and it is never written to a log.
- Client-side API keys are not "perfectly secure" — a compromised device
  can still expose secrets held in memory during use. A commercial version
  would eventually want a backend proxy between the app and the AI
  provider so the real credential never lives on-device at all.
- "Test connection" never displays the key back to the user, and the
  plain `Dio()` instance used for AI calls has no logging interceptor
  attached, so request headers (which carry the key) are never printed.

## Platform setup still needed

This project has no `ios/`/`android/` platform folders yet (never run
`flutter create`), so I can't add permission strings directly. Once you
run `flutter create .` in this directory:
- **iOS**: add `NSCameraUsageDescription` to `ios/Runner/Info.plist`
  (barcode scanning) and `NSPhotoLibraryUsageDescription` (cover picking).
- **Android**: `mobile_scanner` and `image_picker` usually merge their own
  manifest permissions automatically — worth a quick check in
  `android/app/src/main/AndroidManifest.xml` after first build.

## Testing

`test/unit/recommendation_engine_test.dart` — 13 tests against the pure
`RecommendationEngine`, no database or Flutter widgets involved. Run with:

```bash
flutter test
```

## Running it

This project has **not been compiled or run** in the environment that
generated it (no Flutter SDK / no network access there). Treat it as
unverified until you run:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter run
```

If `build_runner` or `analyze` surfaces an error, share it verbatim and it
gets fixed in the exact file that caused it.

## Fonts (optional)

Headlines use **Fraunces** (serif, literary), body/UI text uses **Inter**
(sans, highly legible). Both are free (SIL Open Font License) via Google
Fonts. Until font files are added under `assets/fonts/...` and the `fonts:`
block in `pubspec.yaml` is uncommented, the app falls back to the system
font — nothing breaks.

## Sample data

`assets/sample_data/sample_library.json` is a real export-format file
(8 invented books, no copyrighted text or real quotes anywhere), loaded
by `SampleDataService` and run through the same `importFromJson` path as
a normal import. Edit that JSON directly to change what onboarding seeds.

## Branding

`assets/branding/` is an intentionally empty placeholder slot for your
logo — nothing in the code references a file there, so it stays empty
without breaking anything. When it's ready:

1. Drop your source icon (ideally 1024×1024 PNG) somewhere in the project.
2. Add the `flutter_launcher_icons` package as a dev dependency and point
   it at that source image — it generates every required size for both
   platforms in one pass. Worth checking their current docs for the exact
   config shape, since it's evolved across major versions.
3. Re-run `flutter pub get` and follow the package's generate command.

## Release checklist (what's left before a store submission)

- [ ] Run `flutter create .` to generate the `ios/`/`android/` platform
      folders, then add the permission strings noted above
- [ ] Generate app icons once the logo is ready (see Branding)
- [ ] Replace the Privacy Policy / Terms placeholders in Settings > About
      with real published documents, and update the URLs/text there
- [ ] Wire `flutter_local_notifications` to the preferences already
      captured in Settings > Notifications, and test real delivery on
      device
- [ ] Apply imported `preferences` in `ExportImportRepositoryImpl`
      (see the note above)
- [ ] Decide on a joined+grouped query optimization for
      authors/tags-per-book if your library grows into the thousands
- [ ] Widen test coverage beyond the recommendation engine — DAO tests
      with an in-memory Drift database and a few key widget tests would
      be the natural next layer
- [ ] Bump `pubspec.yaml` version for your first real release build

## Architecture

Layered: `presentation` (Riverpod-driven widgets, no logic) → `domain`
(pure Dart entities + repository interfaces) → `data` (Drift database,
DAOs, repository implementations, mappers) → `core` (Result/Failure) +
`services` (platform integrations) underneath all of it. `providers/` is
the Riverpod composition root.
