# Implementation Plan: Folder + Render

**Branch**: `001-folder-render` | **Date**: 2026-11-29 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-folder-render/spec.md`; survey in
[survey.md](survey.md).

## Summary

Open a folder in its own window, browse it in a sidebar that matches the click-to-open mockup,
and read the selected Markdown file rendered by Apex with Marked's settings and a copy of
Marked's GitHub theme. Edits on disk show up live. Folders open from Finder, the Dock, Open
Recent, the command line or a default folder in Settings.

Core makes every decision as a pure value: what the sidebar lists and in what order, what a
click or arrow key does, what the main pane shows, what to do at launch, what a link click does,
and the complete HTML page. The app is AppKit and SwiftUI glue: windows, a `List`, a `WKWebView`,
an FSEvents watcher and the app delegate. Decisions and their reasons are in
[research.md](research.md); types in [data-model.md](data-model.md); Core's API in
[contracts/core-api.md](contracts/core-api.md); the live review in [quickstart.md](quickstart.md).

## Technical Context

**Language/Version**: Swift 6.2 tools, Swift 6 language mode, strict concurrency

**Primary Dependencies**: Apex 1.1.56 via its C API (`ApexC`, already a dependency).
SwiftUI, AppKit, WebKit (system). Vendored, not packages: Marked's GitHub theme CSS and
Highlight.js 11.10.0 (BSD-3) as Core resources. No new Swift packages.

**Storage**: `UserDefaults` (default folder), `@SceneStorage` (per-window `WindowState`),
AppKit's recent-documents list, `~/Library/Caches/<bundle id>/` (the page file). Nothing in the
viewed folder.

**Testing**: Swift Testing via `./scripts/test` / `./scripts/coverage`; file-system tests in
per-test temp folders. App views by live review ([quickstart.md](quickstart.md)).

**Target Platform**: macOS 26, Apple Silicon. Not sandboxed; Developer ID.

**Project Type**: Desktop app (Swift package: Core library + App executable)

**Performance Goals**: Sidebar for `~/Notes` in under 1s (SC-002); a note under 50 KB rendered
in under 0.5s (SC-003); changes on disk shown within 1s (SC-004, FR-010, FR-018).

**Constraints**: No network (CSP and content rules); no writes to the viewed folder; lint limits
(functions 40 lines, complexity 10, 5 parameters, types 200, files 400); Core ≥ 95% line
coverage.

**Scale/Scope**: A few hundred files, a few levels deep; notes up to a few MB.

## Constitution Check

*Before Phase 0 and again after Phase 1. Both passes: no unjustified violations.*

| Principle | How the plan meets it |
|---|---|
| I. Rendering matches Marked | Apex unified mode with Marked's settings in one tested value (R2); Marked's own GitHub CSS and syntax sheets, unchanged, in Marked's page skeleton (R3). Apex's HTML goes into the page untouched. Image notes and dark-mode class are set by the page script, which is display, not Markdown processing (R6). **Ken to confirm this reading.** |
| II. A viewer, not an editor | No writes anywhere in the folder. State in `@SceneStorage`, `UserDefaults`, AppKit recents; the page file in the app's Caches. Quickstart row 17 checks with `git status`. |
| III. Core decides, the app draws | Listing, order, hidden names, outline clicks and keys, README/index, pane content, launch, links, page HTML: all Core (data model). App views switch on Core values only. |
| IV. Native Mac behavior | `WindowGroup` windows and restoration, `SidebarCommands` (⌃⌘S), `Settings` scene (⌘,), AppKit Open Recent, document types for Finder and the Dock, light and dark mode. |
| V. No silent failures | `PaneProblem` names the item for every failure, including a missing theme file; sidebar note rows for unreadable and empty folders. |
| VI. Local only | Plugins, external plugin detection and external highlighters off explicitly (R2); CSP plus content rules (R6); remote images say so. Quickstart row 18. |
| VII. Tests ship with the code | One `Spec` per Core file, same commit; temp folders only; interfaces in the contract first. |
| VIII. Live review | [quickstart.md](quickstart.md), including the moved-build-folder check (row 19). |
| Technical constraints | Dependencies: **one deviation**, see Complexity Tracking. |

## Project Structure

### Documentation (this feature)

```text
specs/001-folder-render/
├── spec.md, survey.md, plan.md, research.md, data-model.md, quickstart.md
├── contracts/core-api.md
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks, next
```

### Source Code

```text
Sources/ViewmasterCore/
├── FileKind.swift                 (exists, unchanged)
├── MarkdownRenderer.swift         (changed: takes a MarkdownSource; uses RenderSettings)
├── MarkdownSource.swift
├── RenderSettings.swift           Marked's Apex profile → C apex_options
├── Theme.swift                    theme name and its resource files
├── ThemeFiles.swift               reads a theme's files from a directory passed in
├── PageBuilder.swift              complete HTML document (CSP, base href, inlined theme)
├── FolderEntry.swift
├── FolderReader.swift             FileManager edge: list a folder, read a text file
├── FolderItem.swift
├── FolderListing.swift            hidden names out, Finder order
├── FolderContents.swift
├── FolderTree.swift
├── Outline.swift                  visible rows, clicks, arrow keys
├── OutlineRow.swift
├── FolderLocation.swift
├── WindowState.swift
├── FolderLanding.swift            README / index / placeholder
├── PaneContent.swift              PaneContent and PaneProblem
├── SelectionPreview.swift         what the pane shows for a selection
├── LaunchPlan.swift
├── LinkPolicy.swift
└── Resources/Theme/               github.css, syntax-github(.dark).css, highlight.min.js,
                                   LICENSE-highlight.js.txt, viewmaster.css, viewmaster.js,
                                   SOURCES.md

Sources/ViewmasterApp/
├── ViewmasterApp.swift            scenes: WindowGroup(for: FolderLocation), Settings, commands
├── AppDelegate.swift              open events, quit after last window, runs LaunchPlan
├── FolderWindow.swift             one window: split view, state, watcher hookup
├── FolderWindowModel.swift        @Observable: tree, state, pane content; calls Core
├── SidebarView.swift              List of OutlineRows, chevron rows, key handling
├── PaneView.swift                 switches on PaneContent
├── PageView.swift                 WKWebView: content rules, nav delegate, in-place update
├── PaneMessageView.swift          problems, placeholder, no preview, no folder open
├── FolderWatcher.swift            FSEvents wrapper
├── SettingsView.swift             default folder chooser
└── Info.plist                     + CFBundleDocumentTypes (public.folder, Viewer)

Tests/ViewmasterCoreTests/         one <Source>Spec.swift per Core file above
scripts/build-app                  + copy Viewmaster_ViewmasterCore.bundle, check theme present
Package.swift                      + Core resources: .copy("Resources/Theme")
```

**Structure Decision**: The existing two-target split. Twenty new or changed Core files, each one
job, each with its spec; ten App files. The App's `FolderWindowModel` holds state and calls Core
but decides nothing; anything conditional in it beyond "call Core, store the result" is a sign
something belongs in Core.

## Build order

Each step is usable on its own and gets a live look before the next. Matches the spec's
priorities.

1. **Spike (App)**: log the launch order (restored windows, initial nil window,
   `application(_:open:)`), and confirm local images load and remote ones don't with R5/R6.
   Throwaway; deleted before step 2 merges, findings written into research.md.
2. **Render (US1)**: `RenderSettings`, `MarkdownSource`, renderer change, `Theme`, `ThemeFiles`,
   `PageBuilder`, resources, `build-app` copy and check, `PageView`. Open one hard-coded note.
   Live look: compare with Marked.
3. **Browse (US2)**: folder types, `Outline`, `WindowState`, `FolderLanding`, `PaneContent`,
   `SelectionPreview`, `LinkPolicy`, the window, sidebar and pane views, File > Open. Live look.
4. **Live updates (US3)**: `FolderWatcher`, reconciliation, in-place page update. Live look.
5. **Opening (US4)**: document types, app delegate, `LaunchPlan`, Settings, Open Recent, quit
   on last window, restoration. Full quickstart.

ARCHITECTURE.md is updated in the commits that make each decision: the C API for Apex (R1), the
theme resources and how they ship (R3, R4), page loading and network blocking (R5, R6), windows
and restoration (R8). The "Match Marked's Apex options" backlog item moves to the decision log
when R2's settings land.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
|---|---|---|
| Technical Constraints: "Every dependency is a pinned Swift package." Highlight.js 11.10.0 and Marked's CSS are vendored files in Core's resources, not packages. | ARCHITECTURE decision 2026-11-29 bundles our own theme and highlighter copied from Marked. Neither exists as a Swift package; they're browser assets. Pinned by version and source in `SOURCES.md` and each file's header; license file shipped. | A Swift package wrapping JS and CSS would add a dependency to pin nothing. Reading Marked's copies at runtime was rejected by Ken. **Needs Ken's approval** (constitution: recorded violations). |
