# Implementation Plan: Sparkle updates

**Branch**: `issue-25` | **Date**: 2026-12-05 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-sparkle-updates/spec.md`; survey in
[survey.md](survey.md).

## Summary

The installed app updates itself with Sparkle 2.10.1, reading a one-item feed published as an
asset on each GitHub Release of the public `kscott/viewmaster`. Sparkle's standard dialogs give
the behavior Ken settled: checks at launch and daily, "Check for Updates…" in the Viewmaster
menu, a first-time prompt with an "install automatically" choice, and failures reported only for
checks Ken starts. `scripts/build-app` embeds and re-signs the framework; `scripts/release`
requires approved notes, signs the stapled `.dmg` for Sparkle, publishes the feed with the
installer, and reads it back. The release's decisions (versions rising, notes, the feed, the
read-back) are Core types run by a small `viewmaster-release` tool, so they're tested and under
the coverage gate.

## Technical Context

**Language/Version**: Swift 6 (toolchain on primo), SwiftPM, Command Line Tools only.

**Primary Dependencies**: Sparkle 2.10.1 (new, MIT, `ViewmasterApp` only); Apex (existing, for
the notes HTML).

**Storage**: none of Viewmaster's own. Sparkle keeps its state in the app's defaults and caches.

**Testing**: Swift Testing; new Core specs on in-memory strings and XML, no network.

**Target Platform**: macOS 26, Apple Silicon, Developer ID, not sandboxed.

**Project Type**: desktop app plus its release scripts.

**Performance Goals**: none beyond Sparkle's; checks run in the background.

**Constraints**: no Xcode (framework embedded by script); credentials only on primo; nothing
published until Ken approves a release; never writes into the viewed folder.

**Scale/Scope**: one user, a few Macs, a release now and then.

## Constitution Check

*Before research and again after design.*

| Principle | Check | Result |
|---|---|---|
| I Rendering matches Marked | Untouched. Notes HTML uses the same renderer. | Pass |
| II Viewer, not editor | Sparkle writes only the app's defaults and caches (FR-009). | Pass |
| III Core decides | Versions, updater start, notes, feed, read-back are Core values; the app wires Sparkle; the tool parses arguments. | Pass |
| IV Native Mac | Sparkle's standard UI; "Check for Updates…" under About. | Pass |
| V No silent failures | Automatic checks fail quietly (FR-007). See Complexity Tracking. | Pass, recorded |
| VI Tests ship with the code | A `*Spec.swift` per new Core file; no network. | Pass |
| VII Live review | Quickstart 4, on primo. | Pass |
| Dependencies | Sparkle pinned `exact:`, logged with reason and license. | Pass |
| One job per file | Each new file states its job; no helpers. | Pass |

Re-checked after Phase 1: no change.

## Project Structure

### Documentation (this feature)

```text
specs/002-sparkle-updates/
├── spec.md, survey.md, plan.md, research.md, data-model.md, quickstart.md
├── contracts/release-tool.md, contracts/appcast.md
└── tasks.md            (/speckit-tasks)
```

### Source Code

```text
Package.swift                         Sparkle (exact 2.10.1) on ViewmasterApp; rpath linker setting;
                                      ViewmasterRelease executable target
Sources/ViewmasterCore/
├── AppVersion.swift                  a release version, compared part by part
├── UpdaterSetup.swift                whether the app starts Sparkle, from its info dictionary
├── ReleaseNotes.swift                the approved notes for a version, and their HTML
├── AppcastItem.swift                 one release as the feed lists it
├── Appcast.swift                     the feed's XML, and whether a feed lists a version
├── FeedCheck.swift                   what reading the published feed back found
└── ReleaseProblem.swift              the release tool's errors and their messages
Sources/ViewmasterApp/
├── Updates.swift                     owns Sparkle's updater; observable "can check now" for the menu
├── ViewmasterApp.swift               + CommandGroup(after: .appInfo) "Check for Updates…"
├── AppDelegate.swift                 + starts Updates at launch, with a background check
└── Info.plist                        + SU* keys (contracts/appcast.md)
Sources/ViewmasterRelease/
└── main.swift                        viewmaster-release: notes, rises, appcast, verify-feed
Tests/ViewmasterCoreTests/
└── AppVersionSpec, UpdaterSetupSpec, ReleaseNotesSpec, AppcastItemSpec, AppcastSpec,
    FeedCheckSpec, ReleaseProblemSpec
Distribution/release-notes/           <version>.md, approved notes, one per release
scripts/build-app                     + Frameworks: copy, strip XPCServices, sign inside out
scripts/release                       + notes gate, rises check, sign_update after staple, appcast,
                                        feed asset, read-back
scripts/artifact-tool                 one locator for pinned binaries in .build/artifacts (Airbnb's
                                      and Sparkle's), generalized from scripts/airbnb-tools
.github/workflows/ci.yml              + ad-hoc build-app and embed check (R13)
```

**Structure Decision**: one new target, `ViewmasterRelease`, an executable that only parses
arguments and calls Core. It and its job go into the Targets sections of
`.claude/skills/speckit-survey` and `.claude/skills/critique` in the same commit (CLAUDE.md).
Records updated in the same work: `ARCHITECTURE.md` (Sparkle dependency, the feed, the signing
key, the repo now public replacing the stale backlog entry, the new target), `docs/roadmap.md`
(Sparkle done), `CLAUDE.md` (release notes step, key setup).

## Complexity Tracking

| Item | Why needed | Simpler alternative rejected because |
|---|---|---|
| Constitution V: an automatic check that fails says nothing | Ken, 2026-12-05 (FR-007): a Mac offline shouldn't nag. A broken feed is caught where it can be fixed, at release time (FR-010). | Reporting every failed background check: nags on every flight, and the person seeing it can't fix the feed. Approved by Ken, 2026-12-05 (clarify Q3, signed off on the plan). |
| A second executable target | Release decisions need tests and the coverage gate (constitution III, VI). | Bash or Python: the same logic, untested. |

## Open items for implement

- Confirm stripping `XPCServices` passes notarization and the live update (fallback: sign them,
  R2).
- Confirm the quickstart's local-feed override works (fallback: stamp the local URL at build).
- One-time: `generate_keys` on primo and Ken's backup of the key (R6). Ken runs nothing else.
