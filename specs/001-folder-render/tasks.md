---
description: "Tasks for 001 Folder + Render"
---

# Tasks: Folder + Render

**Input**: `specs/001-folder-render/`: [plan.md](plan.md), [spec.md](spec.md),
[research.md](research.md), [data-model.md](data-model.md),
[contracts/core-api.md](contracts/core-api.md), [quickstart.md](quickstart.md)

**Tests**: Required by the constitution (VII). Every Core task writes the source file **and** its
`Tests/ViewmasterCoreTests/<Source>Spec.swift` in the same commit, interface and test first, then
the code. Spec structure per `CLAUDE.md` (enum namespace, scenario structs, one `#expect` per
raw-identifier `@Test`, temp folders only). App files are checked by live review.

**Every task ends green**: `./scripts/format`, `./scripts/lint` (zero warnings), `./scripts/coverage`
(Core ≥ 95%). Each source file opens with its one-sentence job comment.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: US1–US4 from spec.md

---

## Phase 1: Setup

- [X] T001 Spike (throwaway, never merged; done 2026-11-29, findings in research.md R5 and R8: windows move from `WindowGroup` to the app delegate): in a scratch `Sources/ViewmasterApp/Spike.swift`, log the order of SwiftUI window restoration, the initial nil-valued `WindowGroup(for:)` window and `application(_:open:)` at launch (cold launch, relaunch with windows, `open -a` with two folders, Dock drop); and load a page via `loadFileURL(_:allowingReadAccessTo:)` from `~/Library/Caches` with a `<base href>` to a folder and check a relative local image loads. Write findings into research.md R5 and R8 ("Verified" lines), adjust `LaunchPlan` inputs in data-model.md if the order differs, then delete the spike file
- [X] T002 Copy theme resources into `Sources/ViewmasterCore/Resources/Theme/` per research.md R3: `github.css`, `syntax-github.css`, `syntax-github-dark.css`, `highlight.min.js`, `LICENSE-highlight.js.txt` (Highlight.js BSD-3 text), and `SOURCES.md` (source path, Marked 3.2.38, Highlight.js 11.10.0, license for each). Headers left intact
- [X] T003 Declare `resources: [.copy("Resources/Theme")]` on `ViewmasterCore` in `Package.swift`
- [X] T004 `scripts/build-app`: copy `Viewmaster_ViewmasterCore.bundle` from the bin path into `Contents/Resources/` before signing; fail if `Contents/Resources/Viewmaster_ViewmasterCore.bundle/Contents/Resources/Theme/github.css` is missing (the bundle has its own `Contents/Resources`; the app opens it with `Bundle(url:)`); update the layout comment (research.md R4)

---

## Phase 2: Foundational (blocks every story)

- [X] T005 [P] `FolderEntry` in `Sources/ViewmasterCore/FolderEntry.swift` (data-model.md FolderEntry.url, .name, .isFolder, .resolvedURL) with its spec
- [X] T006 [P] `FolderItem` in `Sources/ViewmasterCore/FolderItem.swift` (data-model.md FolderItem.kind, .resolvedURL; kind from `FileKind(fileName:)`) with its spec
- [X] T007 `FolderReader` in `Sources/ViewmasterCore/FolderReader.swift`: `entries(in:)` and `text(of:)` per data-model.md FolderReader; errors name the item and a plain reason; non-UTF-8 throws. Spec builds real files, folders, a symlink and a `chmod 000` folder in a per-test temp directory
- [X] T008 `FolderListing` in `Sources/ViewmasterCore/FolderListing.swift`: drop names starting with `.`, folders first, `localizedStandardCompare` (FR-005, FR-006) with its spec (case, numbers, mixed kinds, empty input)
- [X] T009 [P] `PaneContent` and `PaneProblem` in `Sources/ViewmasterCore/PaneContent.swift` (data-model.md PaneContent cases, PaneProblem.itemName, PaneProblem.kind) with its spec (each problem's message names the item); `RenderedPage` in its own `Sources/ViewmasterCore/RenderedPage.swift`, tested through `PageBuilder` (T017)
- [X] T010 `WindowState` in `Sources/ViewmasterCore/WindowState.swift`: data-model.md WindowState.selection, .expanded, .sidebarWidth, .isSidebarVisible with their defaults; Codable round-trip in its spec (`reconciled(with:)` comes in T029)

**Checkpoint**: Core can list a folder the Finder way and say what the pane would show.

---

## Phase 3: User Story 1 — Read a Markdown file from a folder (P1) 🎯 MVP

**Goal**: File > Open a folder; its README (or index) renders exactly as Marked renders it.

**Independent test**: quickstart.md rows 3–6, side by side with Marked.

- [X] T011 [P] [US1] `MarkdownSource` in `Sources/ViewmasterCore/MarkdownSource.swift` (data-model.md MarkdownSource.text, .folder) with its spec
- [X] T012 [US1] `RenderSettings` in `Sources/ViewmasterCore/RenderSettings.swift`: static `.marked` building C `apex_options` from `apex_options_for_mode(APEX_MODE_UNIFIED)` with research.md R2's fields; `base_directory` C string kept alive for the call. Spec: one test per setting (header IDs, raw HTML, includes on and resolved from the folder, front matter stripped, plugins off, external plugin detection off, no external highlighter)
- [X] T013 [US1] Change `MarkdownRenderer.html(from:)` to take a `MarkdownSource` and `RenderSettings` (research.md R1) in `Sources/ViewmasterCore/MarkdownRenderer.swift`; drop the "app's job" comment; update `Tests/ViewmasterCoreTests/MarkdownRendererSpec.swift` calls and add front matter hidden, footnotes, a code fence's language (Apex writes `<pre lang="…">`, so `viewmaster.js` adds the `language-` class), a relative include rendered from the note's folder
- [X] T014 [P] [US1] `Theme` in `Sources/ViewmasterCore/Theme.swift` (data-model.md Theme; static `.github`) with its spec
- [X] T015 [US1] `viewmaster.css` and `viewmaster.js` in `Sources/ViewmasterCore/Resources/Theme/`: `#wrapper` 75ch column centered (FR-013); `body.inverted` from `prefers-color-scheme`, live (FR-012); highlight.js on `pre code`; broken-image icon (inline SVG) plus `title` of alt text and `src` for any image that errors (FR-020/021, research.md R6); `window.viewmaster.update(html)` per the page contract in contracts/core-api.md
- [X] T016 [US1] `ThemeFiles` in `Sources/ViewmasterCore/ThemeFiles.swift`: reads a `Theme`'s files from a directory passed in; a missing file throws `PaneProblem` `.themeMissing(file:)` (data-model.md ThemeFiles). Spec reads `Bundle.module`'s Theme directory and a temp folder missing one file
- [X] T017 [US1] `PageBuilder` in `Sources/ViewmasterCore/PageBuilder.swift`: complete document per data-model.md RenderedPage.html (CSP from research.md R6, `<base href>` of the folder, theme CSS and JS linked by file URL, `<body class="normal"><div id="wrapper">`) and RenderedPage.fragment. Spec: CSP present and exact, base href escapes spaces, fragment inside `#wrapper`, both syntax sheets scoped by `media`
- [X] T018 [US1] `FolderLanding` in `Sources/ViewmasterCore/FolderLanding.swift`: README before index, case-insensitive, any Markdown extension via `FileKind`; else placeholder with folder and file counts (FR-016) with its spec
- [X] T019 [US1] `SelectionPreview` in `Sources/ViewmasterCore/SelectionPreview.swift`: data-model.md SelectionPreview rules; nil selection means the top folder (clarification 2); Markdown → `.page`; other files → `.noPreview` (FR-017); read failures → `.problem` naming the item (FR-019). Spec in temp folders
- [X] T020 [US1] `PageView` in `Sources/ViewmasterApp/PageView.swift`: `WKWebView` in `NSViewRepresentable`; writes `RenderedPage.html` to `~/Library/Caches/<bundle id>/page-<window>.html` and loads it with read access to `/` (research.md R5); later updates for the same file go through `viewmaster.update` with the JSON-encoded fragment
- [X] T021 [P] [US1] `PaneMessageView` in `Sources/ViewmasterApp/PaneMessageView.swift`: draws `.folderPlaceholder`, `.noPreview` (name + "No preview available"), `.problem`, `.noFolderOpen`
- [X] T022 [US1] `PaneView` in `Sources/ViewmasterApp/PaneView.swift`: switches on `PaneContent` to `PageView` or `PaneMessageView`
- [X] T023 [US1] `FolderWindowModel` in `Sources/ViewmasterApp/FolderWindowModel.swift` (`@Observable`: folder (optional: nil is the empty window), tree, `WindowState`, current `PaneContent`; calls Core only) and `FolderWindow` in `Sources/ViewmasterApp/FolderWindow.swift` (split view with the sidebar column still empty, `PaneView` in the detail)
- [X] T024 [US1] App shell per research.md R8: `FolderWindowController` in `Sources/ViewmasterApp/FolderWindowController.swift` (an `NSWindow` hosting `FolderWindow`, titled with the folder name, frame autosave per folder); `AppDelegate` in `Sources/ViewmasterApp/AppDelegate.swift` owning the controllers and quitting after the last window closes (FR-004b); `ViewmasterApp.swift` reduced to the delegate adaptor, a `Settings` placeholder and a File > Open… command that opens a folder in a new window (or fills the empty one); remove the placeholder `ContentView`; theme directory from `Bundle.main.resourceURL` per research.md R4
- [X] T025 [US1] ARCHITECTURE.md decision log: Apex via C API with `RenderSettings` (move "Match Marked's Apex options" out of the backlog); theme resources and how they ship; page loading and the CSP
- [X] T026 [US1] (done 2026-12-01: Ken: readable and overall correct, not final, ugly; the look is spec open question 13. Compared against Marked in Apex mode; fixes in 6e0ba1a, 1bee5c7, 782f985) Live review: `./scripts/build-app`, quickstart.md rows 3–6 and 19; Ken compares with Marked (SC-001 sample of 20 notes); differences become `RenderSettings` changes with tests

**Checkpoint**: a folder's README reads like Marked. Stop here for Ken's review.

---

## Phase 4: User Story 2 — Browse the folder tree (P1)

**Goal**: the sidebar outline: click to open, keyboard, hide and resize.

**Independent test**: quickstart.md rows 7–9 and 12.

- [X] T027 [P] [US2] `FolderContents` in `Sources/ViewmasterCore/FolderContents.swift` (data-model.md FolderContents cases) with its spec
- [X] T028 [US2] `FolderTree` in `Sources/ViewmasterCore/FolderTree.swift`: data-model.md FolderTree.root, .contents, `replacingContents(of:with:)`, loop rule via FolderItem.resolvedURL, with its spec
- [X] T029 [US2] `WindowState.reconciled(with:)` in `Sources/ViewmasterCore/WindowState.swift`: keeps selection, drops missing expansions, with its tests
- [X] T030 [P] [US2] `OutlineRow` in `Sources/ViewmasterCore/OutlineRow.swift` (data-model.md OutlineRow.item, .depth, .isExpanded, note rows) with its spec
- [X] T031 [US2] `Outline` in `Sources/ViewmasterCore/Outline.swift`: `rows`, `clicked` (FR-007), `key` for up/down/right/left (FR-008), `foldersToLoad`; spec covers each key at the top, bottom, on files, on collapsed and expanded folders. Split into small functions to stay under complexity 10
- [X] T032 [P] [US2] (done early, with US1) `LinkPolicy` in `Sources/ViewmasterCore/LinkPolicy.swift`: same-page fragment → scroll in the page (the base href is the folder, so `#id` resolves to `folder/#id`); `http`/`https`/`mailto` → open externally; else ignore (research.md R7, FR-022, clarification 1) with its spec
- [X] T033 [US2] `SidebarView` in `Sources/ViewmasterApp/SidebarView.swift`: `List` of `Outline.rows`, indent by depth, chevron per `docs/mockups/sidebar-click-styles.html`, no disclosure triangles; clicks and arrow keys go to `Outline`; note rows for unreadable and empty folders
- [X] T034 [US2] (done early, with US1) `PageView` navigation delegate asks `LinkPolicy`; external links open with `NSWorkspace` in `Sources/ViewmasterApp/PageView.swift`
- [X] T035 [US2] `FolderWindow`: sidebar column with `SidebarView`; width and visibility from `WindowState`; `SidebarCommands` in `ViewmasterApp.swift` for ⌃⌘S and the toolbar button (FR-009). Remembering width and visibility across launches lands with `OpenFolders` (T040, T042)
- [X] T036 [US2] Live review: quickstart.md rows 7–9 and 12 (Ken, 2026-12-02; row 9's "width remembered" waits on US4)

---

## Phase 5: User Story 3 — Preview follows edits made elsewhere (P2)

**Goal**: changes on disk show within a second without losing place.

**Independent test**: quickstart.md rows 10–11.

- [X] T037 [US3] `FolderWatcher` in `Sources/ViewmasterApp/FolderWatcher.swift`: FSEvents on the opened folder, recursive, file events, ~0.2s latency; delivers changed paths on the main actor; stops when the window closes (research.md R10)
- [X] T038 [US3] `FolderWindowModel`: on changes, re-list changed loaded folders (`FolderTree.replacingContents`), `WindowState.reconciled`, re-read the shown file and update the page in place; the opened folder disappearing → `.problem(.folderMissing)`; the shown file disappearing → `.problem(.missing)` (US3.3)
- [X] T039 [US3] (Ken, 2026-12-02) Live review: quickstart.md rows 10–11

---

## Phase 6: User Story 4 — Open folders the Mac ways (P2)

**Goal**: Finder, Dock, `open -a`, Open Recent, restore, default folder, quit on last window.

**Independent test**: quickstart.md rows 1–2 and 13–16.

- [X] T040 [US4] (OpenFolders rebuilt from the windows instead of opening/closing/updating; data-model.md revised) `LaunchPlan` in `Sources/ViewmasterCore/LaunchPlan.swift` (data-model.md LaunchPlan inputs and results, a spec per row of its table) and `OpenFolders` in `Sources/ViewmasterCore/OpenFolders.swift` (data-model.md OpenFolders; opening, closing, updating, closing the last leaves it empty) with its spec
- [X] T041 [US4] (rank Alternate, so Finder stays the default for folders) `Info.plist`: `CFBundleDocumentTypes` for `public.folder`, role Viewer (FR-002) in `Sources/ViewmasterApp/Info.plist`
- [X] T042 [US4] `AppDelegate`: `application(_:open:)` collects folders before `didFinishLaunching` and opens windows for any after; at `didFinishLaunching`, passes inputs to `LaunchPlan` and carries out the result (open windows, alert naming a missing default then open Settings, Open dialog, empty window on cancel); keeps `OpenFolders` in `UserDefaults` current as windows open, change and close (FR-004)
- [X] T043 [US4] (Open Recent drawn by a SwiftUI menu over AppKit's recent list) Every folder open calls `NSDocumentController.shared.noteNewRecentDocumentURL` and Open Recent appears in the File menu (FR-003); opening from the empty window fills that window (clarification 3) in `Sources/ViewmasterApp/ViewmasterApp.swift`
- [X] T044 [P] [US4] (done early: the `App` needs a scene) `SettingsView` in `Sources/ViewmasterApp/SettingsView.swift`: `Settings` scene with a default-folder chooser stored in `UserDefaults` (FR-004a)
- [X] T045 [US4] ARCHITECTURE.md decision log: windows, restoration and launch (research.md R8)
- [X] T046 [US4] (Ken, 2026-12-05; review fixes: restored selection waits for its folder, AppKit split for the sidebar width, modeless Open dialog starting at the default or home, first window sized to the screen, Settings from the missing-default alert) Live review: quickstart.md rows 1–2 and 13–16

---

## Phase 7: Polish

- [X] T047 (2026-12-05: row 17 clean; row 18 revised, since remote images a note references load by design (research R6)) Full quickstart.md pass, including rows 17 (`git status` clean) and 18 (what the page loads)
- [X] T048 [P] `docs/spec.md`: write back anything this feature settled that the product spec still lists as open; ARCHITECTURE.md backlog for anything noticed and not done
- [X] T049 [P] Confirm the Targets sections in `.claude/skills/speckit-survey/SKILL.md` and `.claude/skills/critique/SKILL.md` still match (no targets changed by this feature)
- [X] T050 (Ken's OK 2026-12-05; one branch and PR per issue, #1 and #6–#8, squash-merged) Close out per CLAUDE.md workflow after Ken's live review: merge to `main`, push, delete the branch once CI is green

---

## Dependencies

- Setup (T001–T004) → Foundational (T005–T010) → US1 → US2 → US3, US4.
- US3 and US4 both build on US2's window and model; they don't depend on each other.
- T001's findings feed T040–T042; nothing in US4 starts before T001 is written up.
- Within a story: Core tasks before the App tasks that use them; live review last.

## Parallel examples

- Foundational: T005, T006, T009 together; then T007 → T008; T010 any time.
- US1: T011 and T014 together; T015 alongside T012–T013; T021 alongside T020.
- US2: T027, T030, T032 together, before T028 → T029 → T031.
- US4: T044 alongside T040–T041.

## Implementation strategy

MVP is US1: a folder's README rendered like Marked, checked side by side by Ken. Each later
story is a live-reviewed increment on the same branch. Commit per task (source and spec
together); push as work lands.
