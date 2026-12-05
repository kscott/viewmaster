# Survey: Sparkle updates (002)

Two agents surveyed the codebase on 2026-12-05 before planning: one for what exists, one for
seams and risks. Paths are relative to the repo root. Nothing for updates exists yet: no Sparkle
dependency, no version type, no update menu item, no appcast or update signing.

## What exists that's relevant

- **Version.** `VERSION` (`0.1.0`) is the only source. `scripts/build-app:45` stamps it into both
  `CFBundleShortVersionString` and `CFBundleVersion` (`Info.plist:17-20`, placeholders `0.0.0`).
  Sparkle compares `CFBundleVersion`, so `VERSION` must strictly rise with every release. No
  Core code reads the version.
- **Dependencies** (`Package.swift`). Apex (Core) and `airbnb/swift` (tools). The constitution
  (lines 89-92) requires each new dependency pinned and logged in `ARCHITECTURE.md` with reason
  and license.
- **Menus** (`ViewmasterApp.swift:13-49`). File, View and an emptied Help; no app-menu group yet.
  Menu state follows `FrontFolderWindow` / `RecentFolders`: `@MainActor @Observable` classes
  owned by `AppDelegate`.
- **Launch** (`AppDelegate.swift:14-27`) is where an updater would start. Settings live in
  `UserDefaults.standard` and `@AppStorage` (`SettingsView.swift:33`). Alerts follow
  `reportMissing` (141-150).
- **Errors.** `PaneProblem` (`PaneContent.swift:43-87`): Core writes the headline and detail;
  the app only shows them.
- **Release.** `scripts/release` guards a clean, pushed main; notarizes and staples the app and
  the `.dmg`; `--dry-run` exits before `gh release create`, whose `--notes` is a fixed line.
- **Tool locator.** `scripts/airbnb-tools:4-6` finds pinned binaries in `.build/artifacts`.
  Sparkle's `generate_keys` and `sign_update` arrive there too.
- **CI** (`.github/workflows/ci.yml`) runs lint, a debug build and coverage; never `build-app`,
  never signing.

## Seams the feature crosses

| Where | What attaches |
|---|---|
| `Package.swift` | Sparkle as a pinned binary package, on `ViewmasterApp` only (Core and tests stay free of it) |
| `scripts/build-app:29-48` | New `Contents/Frameworks`: copy `Sparkle.framework`, add the `@executable_path/../Frameworks` rpath, sign Sparkle's nested code inside out with Developer ID + hardened runtime + timestamp, then the app. Line 48's `--deep --strict` verify fails the build on anything missed |
| `Info.plist` | `SUFeedURL`, `SUPublicEDKey`, `SUEnableAutomaticChecks` = YES (checks aren't optional, so no Sparkle permission prompt), automatic-update choice allowed |
| `AppDelegate` launch | Start the updater, plus an explicit check at launch: Sparkle's scheduler alone doesn't check at launch (FR-005). Not under `swift run`, which has no bundle Info.plist |
| `ViewmasterApp.swift` | `CommandGroup(after: .appInfo)` "Check for Updates…", enabled from Sparkle's `canCheckForUpdates` via an `@Observable` wrapper like `FrontFolderWindow` |
| `scripts/release` | Notes file required; update signature; appcast; read-back after publishing |

## Risks the planner shouldn't rediscover

- **Sign after staple.** The update's signature must be made after `stapler staple` on the
  `.dmg`; stapling changes the file, and a signature made before it fails on every installed Mac.
- **Re-sign Sparkle.** Its framework, XPC services, `Autoupdate` and `Updater.app` must be
  re-signed with Ken's Developer ID; a hardened-runtime app refuses a framework signed by
  another team. Notarization rejects anything missed, so a dry run catches it.
- **Notes must be committed before release.** The release refuses a dirty or unpushed main, so
  approved notes (FR-011) land as a committed per-version file merged beforehand; the release
  refuses to publish without it.
- **Feed lives on the Release.** An `appcast.xml` committed to the repo would need a commit after
  publishing, which the clean-main rule forbids. An asset on each Release, read through
  `releases/latest/download/appcast.xml`, fits.
- **Read-back lags.** GitHub's "latest" redirect and CDN can trail a fresh release; FR-010's
  check needs a bounded retry.
- **Dry run.** Must write the appcast and signature into `.build` before it exits (FR-008).
- **CI doesn't test embedding.** It never runs `build-app`. An ad-hoc-signed `build-app` in CI
  would catch rpath and embedding breaks early.

## Where decisions belong

At runtime, Sparkle's standard UI already decides nearly everything: up-to-date and failure
messages (its default split matches FR-007: user-started checks report, background ones don't),
Skip This Version, the read-only-volume case. Don't rebuild those in views.

The real decisions are on the release side, where bash would hide them from tests and the
coverage gate: building the appcast item, checking the read-back feed lists version N, turning
approved Markdown notes into the `<description>` HTML (reuse `MarkdownRenderer`, not a second
converter). Putting these in Core as pure types with `*Spec.swift`, called by a thin
command-line target, keeps constitution III and VI. That's a new pattern: today the only
executable is the app.

## Constraints and records this touches

- **Constitution II / FR-009.** Sparkle writes only its own defaults and caches, never the viewed
  folder.
- **Network.** `ARCHITECTURE.md:107` has no blanket no-network rule; the feed fetch is allowed.
  Tests stay network-free, so feed logic is tested on in-memory XML.
- **Window restore.** Sparkle's relaunch goes through `terminate`, so windows open at the time
  come back (`AppDelegate.swift:46-48`), as after any ⌘Q. Closing the last window quits with no
  windows open, so there are none to restore and the default folder opens, with or without an
  update (docs/spec.md: closing the last window quits). Nothing to change; check in live review.
- **Stale records.** `ARCHITECTURE.md:211-214` still says the repo is private; it becomes a
  decision-log entry (repo public, Ken 2026-12-05). `docs/roadmap.md:19, 90` updates.
- **Coverage gate wording.** The constitution says 95% (line 107); `CLAUDE.md` and
  `scripts/coverage` enforce 98%. Release logic moved into Core must hold 98%. The constitution
  text needs Ken's amendment to match; separate from this feature.
- **Open questions in `docs/spec.md`.** None touched.
