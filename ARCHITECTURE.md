# Viewmaster — Architecture

**Update this document when** a structural decision is made or a significant pattern is
established. GitHub issues are the source of truth for work to be done; nothing task-like
belongs here except the improvement backlog.

---

## Current structure

Swift package, built with SwiftPM and the Command Line Tools. No Xcode project.

| Target | Kind | Imports | Job |
|---|---|---|---|
| `ViewmasterCore` | library | Foundation, Apex | Every decision: file classification (`FileKind`), reading folders (`FolderReader`, `FolderListing`), Marked's render settings and the themed page (`RenderSettings`, `MarkdownRenderer`, `PageBuilder`), what the pane shows (`SelectionPreview`, `FolderLanding`, `PaneContent`), links (`LinkPolicy`). Resources: the bundled theme (`Resources/Theme/`). |
| `ViewmasterApp` | executable | SwiftUI, AppKit, WebKit, ViewmasterCore | `AppDelegate` owns folder windows (`FolderWindowController` hosting SwiftUI `FolderWindow`); `PageView` is the web view. Draws what Core decides. |
| `ViewmasterCoreTests` | tests | Testing, ViewmasterCore | Swift Testing, one `*Spec.swift` per Core source file. |

`scripts/build-app` builds release (arm64), assembles `.build/Viewmaster.app` with
`Sources/ViewmasterApp/Info.plist`, copies Core's resource bundle into `Contents/Resources`
(failing if the theme isn't there), stamps the version from `VERSION`, and signs with the
Developer ID Application certificate and hardened runtime.

---

## Decision log

**2026-11-29 — Render with Apex.** Marked 3.2.38 ships `Apex.framework`, Brett Terpstra's
MIT-licensed processor (github.com/ApexMarkdown/apex). Using the same engine is the only way the
"rendering matches Marked" requirement holds. Apex is a Swift package, so it comes in as a
normal dependency, pinned `from: 1.1.56`. It brings two Git submodules (cmark-gfm, libyaml).

**2026-11-29 — SwiftPM only, no Xcode.** Same toolchain as Get Clear. The app bundle is
assembled and signed by `scripts/build-app`. Cost: no SwiftUI previews; rebuild to see layout
changes.

**2026-11-29 — macOS 26 minimum.** Ken runs macOS 26 on every Mac that matters. Gets current
SwiftUI (inspector, split views, full screen) without availability checks.

**2026-11-29 — Not sandboxed; Developer ID distribution.** The embedded terminal (SwiftTerm's
`LocalProcessTerminalView`) runs a real shell that has to reach Ken's files, and the sandbox
would block it. No App Store. Signed and notarized with Ken's Developer ID.

**2026-11-29 — Two-layer split: Core decides, App draws.** Mirrors Get Clear's Lib/boundary
rule. Core imports no UI framework, so the package graph enforces the boundary.

**2026-11-29 — `FileKind` from extension only.** Markdown (`md`, `markdown`, `mdown`, `mkd`,
`mmd`), CSV/TSV, PDF, a fixed map of code extensions to highlight.js language names, everything
else → Quick Look. No content sniffing. `.txt` and `.html` deliberately go to Quick Look for
now.

**2026-11-29 — Spec Kit 1.4.5 with Python scripts.** Same workflow as Get Clear, current
version. The shell variant of Spec Kit's scripts calls `sed` (`create-new-feature.sh`, a
fallback in `common.sh`), which Ken's shim blocks in Claude sessions. `--script py` makes every
skill call the Python scripts instead, which use none, so nothing has to be patched locally
and upgrades stay clean. The `specify` CLI comes from Homebrew (`brew "specify"` in dotfiles
`Brewfile.personal`).

**2026-11-29 — Gates: zero lint warnings, 95% Core coverage.** Ken's bar: high standards,
met. SwiftLint runs `--strict` (warnings fail), tighter than Get Clear's limits (functions 40
lines, complexity 10, lines 120). SwiftFormat on current defaults, no opt-outs. SwiftFormat
owns brace placement and trailing commas, where the two tools conflict. `inclusive_language`
allows "viewmaster", the app's name. Coverage is gated on `ViewmasterCore` only; the SwiftUI
views are checked by live review. Enforced by `.githooks/pre-push` and CI, both calling
`scripts/lint` and `scripts/coverage`. Raised to 98% on 2026-12-01 (Ken), with Core at 98.9%.

**2026-11-29 — Standards: Swift API Design Guidelines, then Airbnb, then ours.** Replaces the
hand-written SwiftFormat/SwiftLint configs from earlier the same day. Airbnb's guide comes in
as the `airbnb/swift` package, pinned to master commit b70e943 (2026-11-21): its last tag
(1.2.0, Dec 2025) predates its Swift 6.4 config. `scripts/lint` and `scripts/format` call the
package's downloaded SwiftFormat and SwiftLint binaries with its configs directly, not via
`swift package format`: SwiftPM's plugin sandbox strips `DYLD_FRAMEWORK_PATH`, and SwiftLint
needs it with only the Command Line Tools. No Homebrew tools, so no version drift. Viewmaster
adds `.swiftlint-metrics.yml` (size, complexity, force operations) on Sources. Airbnb's AI
skill is installed unmodified as `.claude/skills/swift/`. `swift-tools-version` went to 6.2
so the formatter allows raw-identifier test names. Effects: 2-space indent; tests named as
raw-identifier sentences with no display strings; `enum` namespaces for spec files.

**2026-11-29 — `scripts/test` from Get Clear.** With only the Command Line Tools, SwiftPM
sometimes omits Swift Testing's macro plugin path ("plugin for module 'TestingMacros' not
found"). The script passes it, plus Testing's framework paths, on every run.

**2026-11-29 — Bundle our own theme CSS and highlight.js.** Ken's call. Nothing is read from
`/Applications/Marked.app` at runtime, so the app works without Marked installed and isn't
broken by a Marked update. The CSS starts as copies of Marked's themes (to keep "rendering
matches Marked") and borrows from other stylesheets as needed; each file's header names its
sources. highlight.js is BSD-3, bundled with its license. Owning the CSS is also the path to
Viewmaster's own look later (spec open question 13), away from Marked's basic styles.

**2026-11-29 — Apex through its C API, with Marked's settings in `RenderSettings`.** The
Swift `ApexOptions` can't set `base_directory`, so includes and images couldn't resolve from
the note's folder. Core builds a C `apex_options` from unified mode, sets header IDs, raw
HTML, includes and front-matter stripping, and switches plugins, external plugin detection
and external highlighters off for every render (constitution VI). Each setting has a test.
Replaces the backlog item "Match Marked's Apex options"; differences found in live review
become `RenderSettings` changes. (Spec 001, research R1–R2.)

**2026-11-29 — The theme ships as Core's resource bundle; Core is told where it is.**
`Resources/Theme/` (Marked 3.2.38's GitHub CSS, Highlight.js 11.10.0 and its GitHub sheets,
Viewmaster's own `viewmaster.css` and `viewmaster.js`; `SOURCES.md` records each). The app
passes `Bundle.main.resourceURL` and `ThemeFiles` finds the bundle there. Core never uses
`Bundle.module`, whose fallback to the absolute build path would make a broken app look fine
on primo. (Research R3–R4.)

**2026-11-29 — Pages load from the app's Caches folder, offline by CSP.** `PageBuilder` makes
a complete document (`<base href>` of the note's folder, theme linked by `file:` URL, a CSP
allowing only local files and inline data). `PageView` writes it to
`~/Library/Caches/<bundle id>/` and loads it with read access to `/`, so local images load.
The same file changing calls `viewmaster.update(fragment)` instead of reloading, keeping the
scroll position. Images that don't load become a broken-image icon whose hover gives alt
text and source. Link clicks go through `LinkPolicy`. (Research R5–R7.)

**2026-11-29 — The app delegate owns folder windows; no `WindowGroup`.** A spike showed
SwiftUI's `WindowGroup(for:)` opening its own empty window for every folder handed in and
restoring windows without their values. Folder windows are `NSWindow`s hosting SwiftUI; the
`App` declares only `Settings` and commands. Reopening after ⌘Q will be Viewmaster's own
list of open folders in `UserDefaults` (spec 001, US4). (Research R8.)

**2026-12-01 — Compare against Marked's Apex mode; `~` and `^` stay literal.** The US1 live
review compared against Marked set to Apex (beta), not its MultiMarkdown default; with that,
Viewmaster's text rendering matched. One deliberate difference: `enable_sup_sub` is off, so
`~600` and `^J` stay as typed. Apex reads them as subscript and superscript, its `\~` escape
is broken (ApexMarkdown/apex#35, open), and Ken's notes have about 90 lines with a `~` before
a word or number. Marked has no switch for it. Marked's own styles that the copied theme
lacks are in `viewmaster.css`: one box for highlighted code, checkboxes in place of bullets,
a rule above footnotes, header cells left-aligned unless the table says otherwise.

**2026-12-02 — Live updates: FSEvents in the app, what it means in Core.** `FolderWatcher`
watches the opened folder (file events, watch root, 0.2s latency) and hands changed paths to
the window's model. Core's `DiskChanges` decides which read folders to read again and whether
the pane's item changed; the re-read goes through the same background task as the sidebar, and
the pane is shown again once it lands. FSEvents spells paths canonically (`/private/tmp/…`)
while Foundation drops `/private` only for paths that exist, so the watched folder's canonical
path comes from `realpath` (`FolderReader.canonicalURL`) and is compared as given, never
standardized. `FolderTree.replacingContents` drops what was read inside subfolders that are
gone. Symlinked folders outside the opened folder aren't watched.

**2026-12-02 — Sidebar folders read in the background, two levels ahead.** Ken: no wrong
chevrons and no disappearing ones. `Outline` shows a folder's items only once it and every
subfolder have been read, so each row's marker (chevron, none, can't read) is known when
first drawn. `foldersToLoad` reads the subfolders of every folder on view, so a click opens
at once. `FolderWindowModel` runs one read at a time on a `@concurrent` task over a
`FolderTree` snapshot and keeps the result unless another folder was opened meanwhile. Empty
and unreadable folders don't open; the pane says what they are.

**2026-12-02 — A theme is the whole look, page and sidebar.** Ken: Viewmaster gets its own
look through switchable themes, and the default is being built now (spec open questions 3,
13, 17). Core's `Theme` holds only the page's stylesheets and script today. When the default's
sidebar look is decided (icons, symlink badge, glass or page-colored), those choices go in
`Theme` as values Core hands to `SidebarView`, not as constants in the view. Until then the
sidebar draws a folder or document symbol on the system's glass sidebar.

---

## Improvement backlog

- **Moving the Airbnb pin.** Bump the `revision:` in `Package.swift` deliberately, run
  `swift package resolve` in Ken's terminal, then `./scripts/format` and review the diff as
  its own commit.

- **Distribution: next after spec 001 merges, before spec 002.** `build-app` signs but
  doesn't notarize yet. Required, not optional: development happens only on primo, and the
  work Mac gets the installed app, never a dev checkout. Ken's call (2026-12-01): a
  drag-to-Applications `.dmg` (the app plus an Applications alias), signed and notarized,
  attached to a GitHub Release. Never Homebrew: not a cask, not a tap, not a fallback (Ken,
  2026-12-01). A `scripts/release` on primo builds, notarizes, staples and
  publishes; the certificate and notary credentials stay in primo's keychain, never in CI.
  Item 1 in `docs/roadmap.md`, with the app icon.

- **Sidebar view: `NSOutlineView` if SwiftUI's `List` keeps fighting.** Making `List` act as an
  outline cost a click fix (rows own their taps; the sidebar takes focus on open) and a
  first-click hosting view. `NSOutlineView` gives native clicks, arrows and focus; its disclosure
  triangle can be replaced by the chevron. Core's `Outline` stays as is either way; only
  `SidebarView` would change. Noted 2026-12-02, not needed yet.

- **The pane still reads and renders on the main thread.** Folders read in the background; a
  note or a folder's README is read and rendered on the main actor. Fine for notes so far;
  move it to the background task if a large note ever stalls a click.
