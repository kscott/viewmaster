---
description: "Tasks for Sparkle updates"
---

# Tasks: Sparkle updates

**Input**: `specs/002-sparkle-updates/` — plan.md, spec.md, research.md, data-model.md,
contracts/, quickstart.md, survey.md

**Tests**: required by the constitution (VI). Every new Core file lands with its
`<Name>Spec.swift` in the same commit; the test is written first (interface, test, code).
Specs use in-memory strings and XML, never the network.

**Branch**: `issue-25`, PR #26. Gates before every push: `./scripts/format`, `./scripts/lint`,
`./scripts/coverage` (Core ≥ 98%).

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: US1 a new version reaches the installed app, US2 check by hand, US3 publishing
  feeds the update

---

## Phase 1: Setup

- [ ] T001 Add Sparkle `exact: "2.10.1"` to `Package.swift`, as a dependency of `ViewmasterApp`
  only, with the `-rpath @executable_path/../Frameworks` linker setting on that target and a
  comment saying why (research R1, R2); `swift package resolve` and confirm
  `.build/artifacts/sparkle/Sparkle/bin/sign_update` exists
- [ ] T002 Generalize `scripts/airbnb-tools`' lookup into a shared locator for pinned binaries in
  `.build/artifacts` (one job, header comment), used by both Airbnb's tools and Sparkle's
  `sign_update` (survey: generalize, don't copy)
- [ ] T003 Add the `SU*` keys to `Sources/ViewmasterApp/Info.plist` per `contracts/appcast.md`
  (`SUFeedURL`, `SUPublicEDKey`, `SUEnableAutomaticChecks`, `SUScheduledCheckInterval`,
  `SUAllowsAutomaticUpdates`)

---

## Phase 2: Foundational (blocks every story)

- [ ] T004 [P] `AppVersion` in `Sources/ViewmasterCore/AppVersion.swift` with
  `Tests/ViewmasterCoreTests/AppVersionSpec.swift`: data-model.md `AppVersion.init?(_:)`,
  `AppVersion` Comparable, `AppVersion.description`; bad input (`1.2`, `1.2.x`, `-1.0.0`,
  empty) is `nil`
- [ ] T005 [P] `ReleaseProblem` in `Sources/ViewmasterCore/ReleaseProblem.swift` with
  `ReleaseProblemSpec.swift`: each case and its message (data-model.md `ReleaseProblem`)
- [ ] T006 `ReleaseNotes` in `Sources/ViewmasterCore/ReleaseNotes.swift` with
  `ReleaseNotesSpec.swift`: data-model.md `ReleaseNotes.init(markdown:version:)` (empty or
  whitespace throws `notesEmpty`), `ReleaseNotes.markdown`, `ReleaseNotes.html` through
  `MarkdownRenderer`
- [ ] T007 `AppcastItem` in `Sources/ViewmasterCore/AppcastItem.swift` with
  `AppcastItemSpec.swift`: data-model.md `AppcastItem.length` > 0, `AppcastItem.signature`
  non-empty, `AppcastItem.downloadURL` https, `AppcastItem.publishedAt` passed in,
  `AppcastItem.minimumSystemVersion` (`26.0`)
- [ ] T008 `Appcast.xml` in `Sources/ViewmasterCore/Appcast.swift` with `AppcastSpec.swift`:
  the format in `contracts/appcast.md`; values escaped; CDATA with `]]>` split; RFC 822 date in
  UTC (data-model.md `Appcast.xml`)
- [ ] T009 `ViewmasterRelease` executable target in `Package.swift` and
  `Sources/ViewmasterRelease/main.swift` with the `notes` and `appcast` commands
  (`contracts/release-tool.md`); argument parsing only, decisions in Core; add the target to
  the Targets sections of `.claude/skills/speckit-survey/SKILL.md` and
  `.claude/skills/critique/SKILL.md` in the same commit
- [ ] T010 `scripts/build-app`: create `Contents/Frameworks`, `ditto` `Sparkle.framework` from
  the build products, remove its `XPCServices`, sign `Versions/B/Autoupdate`, then
  `Versions/B/Updater.app`, then the framework, with the same identity,
  `--options runtime --timestamp`, before the app (research R2, R3); update the header comment;
  `codesign --verify --deep --strict` passes

**Checkpoint**: `./scripts/build-app` makes a bundle that verifies and launches; Core specs green.

---

## Phase 3: User Story 1 — A new version reaches the installed app (P1) 🎯 MVP

**Goal**: an installed copy finds a newer version in its feed and replaces itself with it.

**Independent test**: quickstart 4.1–4.4 and 4.7, against a local feed.

- [ ] T011 [P] [US1] `UpdaterSetup` in `Sources/ViewmasterCore/UpdaterSetup.swift` with
  `UpdaterSetupSpec.swift`: data-model.md `UpdaterSetup.init(info:)`, `.start(feed:)` only with
  both keys and an https feed, `.off` otherwise (missing key, empty string, http, not a URL)
- [ ] T012 [US1] `Updates` in `Sources/ViewmasterApp/Updates.swift`: `@MainActor @Observable`,
  shaped like `FrontFolderWindow`; owns `SPUStandardUpdaterController` when `UpdaterSetup` says
  `.start`, nothing when `.off`; runs one background check after starting (research R7)
- [ ] T013 [US1] `AppDelegate` owns `Updates` and starts it in `applicationDidFinishLaunching`
  (`Sources/ViewmasterApp/AppDelegate.swift`)
- [ ] T014 [US1] `scripts/release`: after the `.dmg` is stapled, `sign_update` it (research R5),
  write the notes HTML and `appcast.xml` into `.build` through `viewmaster-release`, before the
  dry run exits (FR-008)
- [ ] T015 [US1] Draft `Distribution/release-notes/0.1.0.md`: what Viewmaster does for someone
  using it, in plain terms (FR-011); Ken approves by merging
- [ ] T016 [US1] Run quickstart 4.1–4.4 and 4.7 on primo; record what the local-feed override
  needed (plan "Open items") in `quickstart.md`. Also: the tampered update (4.7) is refused with
  a message on a menu check (SC-003); a listing of the open folder is identical before and after
  the update (FR-009); a copy launched from the mounted `.dmg` says it can't update there
  (edge case)

**Checkpoint**: N updates to N+1 from a local feed; a tampered update is refused.

---

## Phase 4: User Story 2 — Ken can check by hand (P2)

**Goal**: "Check for Updates…" under About, reporting found, up to date, or failure.

**Independent test**: quickstart 4.5–4.6.

- [ ] T017 [US2] `Updates.canCheckForUpdates`, observed from the updater, and
  `checkForUpdates()` in `Sources/ViewmasterApp/Updates.swift`
- [ ] T018 [US2] `CommandGroup(after: .appInfo)` "Check for Updates…" in
  `Sources/ViewmasterApp/ViewmasterApp.swift`, disabled while a check can't run; confirm
  `openSettings()` still finds Settings
- [ ] T019 [US2] Run quickstart 4.5–4.6: menu check reports up to date, and a failure with the
  server stopped; an automatic check with it stopped says nothing; a build with a higher
  `VERSION` than the feed reports up to date (edge case)

---

## Phase 5: User Story 3 — Publishing feeds the update (P3)

**Goal**: one `scripts/release` publishes the installer and its feed, refuses without approved
notes or a rising version, and reads the feed back.

**Independent test**: dry runs with and without notes, and with a version that doesn't rise;
`verify-feed` on good, missing and broken feeds.

- [ ] T020 [P] [US3] `FeedCheck` in `Sources/ViewmasterCore/FeedCheck.swift` with
  `FeedCheckSpec.swift`: data-model.md `FeedCheck.listed`, `FeedCheck.missing(found:)`,
  `FeedCheck.unreadable`, `FeedCheck.message`
- [ ] T021 [US3] `Appcast.lists(_:downloadURL:in:)` in `Sources/ViewmasterCore/Appcast.swift`
  with cases in `AppcastSpec.swift`: listed, other version, other URL, HTML error page, empty,
  malformed XML (data-model.md `Appcast.lists`)
- [ ] T022 [US3] `rises` and `verify-feed` commands in `Sources/ViewmasterRelease/main.swift`
  (`contracts/release-tool.md`)
- [ ] T023 [US3] `scripts/release`: refuse to start without
  `Distribution/release-notes/$version.md` (`viewmaster-release notes`), and when `VERSION`
  doesn't rise past the newest published release (`viewmaster-release rises`), both before
  building
- [ ] T024 [US3] `scripts/release`: publish `appcast.xml` with the `.dmg` in `gh release create`,
  the notes Markdown as the Release body plus the install line; then read the feed back with
  `curl`, up to 10 tries 15 s apart, through `verify-feed`, failing loudly (FR-010, research
  R12)
- [ ] T025 [US3] Dry-run checks: notes missing stops it naming the file; empty notes stops it;
  `rises 0.1.0 0.1.0` fails; `verify-feed` passes on the dry run's own `appcast.xml`

---

## Phase 6: Polish

- [ ] T026 [P] CI: `.github/workflows/ci.yml` runs `scripts/build-app` with `SIGN_IDENTITY=-`
  (no timestamp for ad-hoc; adjust `build-app` for it) and checks the embedded framework
  resolves (research R13)
- [ ] T027 [P] `ARCHITECTURE.md`: decision-log entries for Sparkle (dependency, reason, MIT,
  pin), the feed on Releases, the signing key and its backup, the repo made public (replacing
  the stale backlog entry), the `ViewmasterRelease` target; module table updated
- [ ] T028 [P] `docs/roadmap.md`: Sparkle done (#25); `CLAUDE.md`: release notes step, key
  location, `viewmaster-release`
- [ ] T029 Full gates, `./scripts/release --dry-run` notarized end to end
- [ ] T030 Live review with Ken: quickstart 5

---

## Dependencies

- Setup (T001–T003) → Foundational (T004–T010) → US1 → US2 and US3 (independent of each other)
  → Polish.
- T006 needs T004, T005. T007 needs T004, T006. T008 needs T007. T009 needs T006, T008.
- US2 needs US1's `Updates` (T012). US3's T021 needs T008; T023–T024 need T009 and T022.

## Parallel examples

- Foundational: T004 and T005 together.
- US1: T011 alongside T014–T015.
- US3: T020 alongside US2.
- Polish: T026, T027, T028 together.

## Implementation strategy

MVP is US1: an installed copy updating from a local feed, the riskiest part (embedding, signing,
notarization) proven first. US2 is small once US1 stands. US3 hardens the release for the first
real publish, which waits for Ken's OK.
