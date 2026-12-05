# Research: 001 Folder + Render

Decisions the plan rests on. Each: what was chosen, why, what else was considered. Sources are
files on primo unless noted; nothing here was taken on inference without saying so.

## R1. How Core calls Apex

- **Decision**: Build a C `apex_options` from `apex_options_for_mode(APEX_MODE_UNIFIED)`, set
  Viewmaster's fields on it, and call `apex_markdown_to_html` (freed with `apex_free_string`).
  `ApexC` is re-exported by the Apex package (`objc/Apex.swift:9`), so no new dependency.
- **Rationale**: The Swift `ApexOptions` (`objc/Apex.swift:43-89`) has no `base_directory`, so
  relative includes and local-image resolution can't know the note's folder. The
  `convert(_:sourceURL:)` overload sets the base directory but ignores options and hard-codes its
  own (`NSString+Apex.m:379-414`). The C struct (`include/apex/apex.h:119-343`) has every field.
- **Alternatives**: Swift `ApexOptions` plus a `<base href>` in the page: fixes images, not
  includes. `convert(sourceURL:)`: can't set Marked's options.

## R2. Marked's Apex settings ("Match Marked's Apex options", now in scope)

- **Decision**: Unified mode defaults, plus: `generate_header_ids = true`, `unsafe = true`,
  `base_directory` = the note's folder, `enable_file_includes = true`, `strip_metadata = true`
  (already the default), and explicitly `enable_plugins = false`,
  `allow_external_plugin_detection = false`, `code_highlighter = NULL`. All of it lives in one
  Core value (`RenderSettings`) with a test per setting.
- **Rationale**: Unified mode is Apex's Marked-compatible mode. Marked supports `<<[file]`
  includes resolved against the document, so includes stay on, pointed at the note's folder
  (unified mode leaves `base_directory` NULL, `src/apex.c:2993`, which would resolve against the
  process's working directory). Plugins and external highlighters run processes or fetch
  (`src/plugins.c`, `plugins_remote.c`, `apex.h:287`); constitution VI keeps them off, set
  explicitly rather than trusted to defaults. `includes.c` makes no network or process calls.
- **Verification**: SC-001's side-by-side on 20 real notes. Differences found there adjust
  `RenderSettings`, each with a test.

## R3. Theme files

- **Decision**: Copy into `Sources/ViewmasterCore/Resources/Theme/`:
  - `github.css` from `/Applications/Marked.app/Contents/Resources/github.css` (Marked 3.2.38;
    keeps its "leave this notice in place" header). Its rules hang off `#wrapper`, and its dark
    variant off `body.inverted` (`github.css:647`).
  - `syntax-github.css` and `syntax-github-dark.css` from `Resources/syntax/github.css` and
    `github-dark.css`.
  - `highlight.min.js` from `Resources/highlight.min.js` (Highlight.js 11.10.0, BSD-3-Clause,
    header intact) plus `LICENSE-highlight.js.txt`.
  - Viewmaster's own `viewmaster.css` (page padding, image notes, pane chrome) and
    `viewmaster.js` (dark-mode toggle, highlighting, image notes, in-place update).
  - `SOURCES.md` listing where each file came from and its version.
- **Rationale**: ARCHITECTURE decision 2026-11-29 (bundle our own, copied from Marked). Same
  files Marked uses means same look. The page reproduces Marked's skeleton
  (`<body class="normal|inverted"><div id="wrapper">`) so the copied CSS applies unchanged.
- **Dark mode**: `viewmaster.js` sets `body.inverted` from `matchMedia('(prefers-color-scheme:
  dark)')` and listens for changes, so the switch is live without a re-render (FR-012). Both
  syntax sheets are included, each scoped by `media`.
- **Alternatives**: Read Marked's files at runtime: rejected by the theme decision.

## R4. Shipping resources in the app

- **Decision**: Core declares `resources: [.copy("Resources/Theme")]`. `scripts/build-app`
  copies `Viewmaster_ViewmasterCore.bundle` into `Contents/Resources/` before signing and fails
  if `github.css` isn't inside the built app. The app finds the theme at
  `Bundle.main.resourceURL/Viewmaster_ViewmasterCore.bundle/Theme` (in the `.app`, that's
  `Contents/Resources`; under `swift run`, the executable's directory, where SwiftPM puts the
  bundle). Core takes that directory as a parameter; it never calls `Bundle.module` itself.
  Tests pass `Bundle.module`'s copy.
- **Rationale**: SwiftPM's generated `Bundle.module` looks beside the `.app`'s root, then falls
  back to the absolute build path. On primo that fallback would make a broken app look fine in
  live review; on the work Mac it would fail. Putting the bundle at the `.app` root breaks
  codesigning. Passing the directory in also follows "file system comes in as a parameter".
- **Missing theme**: if the directory or a file is missing, the pane says so (constitution V).

## R5. Loading the page

- **Decision**: Core builds a complete HTML document that links the theme's CSS and JS by
  their `file:` URLs inside the app (not inlined: Highlight.js alone is about 1 MB), with a
  `<base href>` of the note's folder and a Content-Security-Policy meta tag. The app writes it
  to `~/Library/Caches/<bundle id>/page-<window>.html` and loads it with
  `loadFileURL(_:allowingReadAccessTo: /)`. Later changes to the same file call
  `viewmaster.update(html)` through `evaluateJavaScript`, replacing `#wrapper`'s contents.
- **Rationale**: `loadHTMLString(_:baseURL:)` doesn't grant file read access, so local images
  wouldn't load (FR-021). Read access to `/` is fine: the app isn't sandboxed and reads local
  files anyway. Updating in place keeps the scroll position without measuring it (FR-018,
  SC-004); a page whose content shrinks lands at the nearest point WebKit can keep. The cache
  file is the app's own storage, never the viewed folder (constitution II).
- **Alternatives**: A custom `WKURLSchemeHandler` serving files: more code for the same result.
  Reload and restore `scrollY`: flickers and jumps when content above changes.
- **Verified** (T001 spike, 2026-11-29): a page in `~/Library/Caches/com.kenscott.viewmaster/`
  with a `<base href>` to another folder loads that folder's relative image
  (`naturalWidth` 1); an `https` image under the CSP doesn't load (0).

## R6. What the page may load (FR-020)

- **Decision** (revised; Ken, settled before US1 merged and restated 2026-12-05): there is no
  blanket no-network rule. What a note's own content references is fetched to render it: a
  remote image loads like any other. Everything else stays local. One CSP meta tag in the page:
  `default-src 'none'; img-src file: data: https: http:; style-src file: 'unsafe-inline';
  script-src file: 'unsafe-inline'; font-src file: data:` (`PageBuilder.contentSecurityPolicy`).
  An image that doesn't load (unreachable or missing) shows a broken-image icon in its place,
  with a hover tooltip of its alt text and `src`: a single `error` handler in `viewmaster.js`
  sets a class (icon from `viewmaster.css`, inline SVG) and the `title`.
- **Rationale**: the note decides what it shows, as in Marked. The theme's styles, scripts and
  fonts never come from the network, and rendering never runs plugins or fetches anything the
  note didn't ask for (constitution VI). WebKit's own broken-image display isn't reliable
  (often nothing shows), so the icon is ours. Marking in the page, not rewriting Apex's HTML,
  keeps constitution I (Ken confirmed).
- **Superseded**: the first draft allowed only `file:` and `data:` images and set a no-network
  success criterion (SC-007), dropped from the spec when remote images were settled.

## R7. Links (FR-022, clarification 1)

- **Decision**: `WKNavigationDelegate` asks Core's `LinkPolicy` about every link click:
  same-page fragments (footnotes, header links) are allowed; `http`, `https` and `mailto` open
  with `NSWorkspace` and are cancelled in the page; everything else is cancelled and does nothing.
- **Rationale**: Footnotes and the TOC-style header links Marked produces are fragments and must
  keep working; the spec's "does nothing" is for links to other files.

## R8. Windows, opening and launch

- **Decision** (revised after the T001 spike):
  - **The app delegate owns folder windows.** Each is an `NSWindow` hosting the SwiftUI
    `FolderWindow` in an `NSHostingView`. The SwiftUI `App` declares only the `Settings` scene and
    menu commands; there is no `WindowGroup`.
  - **Restoring is ours, not SwiftUI's.** The app keeps the list of open folders, and each
    folder's `WindowState`, in `UserDefaults`, updated as windows open, change and close. ⌘Q
    leaves the list as it was, so those windows come back (FR-004). Closing the last window
    empties the list and quits (FR-004b), so the next launch goes to the default folder. Window
    frames use `setFrameAutosaveName` per folder.
  - The empty window is a folder window with no folder; opening a folder from it fills it.
  - Per-window UI state (selection, expanded folders, sidebar width and visibility) is Core's
    `WindowState`, Codable. App storage, not the folder.
  - `application(_:open:)` receives Finder, Dock drop and `open -a` folders;
    `applicationShouldTerminateAfterLastWindowClosed` returns true.
- **Verified** (T001 spike, 2026-11-29, four launch scenarios):
  - With a `WindowGroup(for:)`, SwiftUI opened its own nil-valued window for every folder handed
    in, before `application(_:open:)` ran, and restored windows without their values. That rules
    the `WindowGroup` design out.
  - With only a `Settings` scene: a plain launch has zero windows at `didFinishLaunching`.
    Folders handed in at launch reach `application(_:open:)` **before** `didFinishLaunching`.
    Folders handed in while running arrive any time later. No stray windows.
  - So `LaunchPlan` runs at `didFinishLaunching` with the folders collected so far; later open
    events just open windows.
  - `Info.plist` gains `CFBundleDocumentTypes` for `public.folder` (role Viewer) so Finder, the
    Dock and `open -a` hand folders over (FR-002).
  - Open Recent is AppKit's own: `NSDocumentController.shared.noteNewRecentDocumentURL` on each
    open, and the standard menu (FR-003). No Core list, since the system already keeps one.
  - The launch decision is Core's `LaunchPlan` (pure). The app gathers the inputs (folders
    handed in, whether windows were restored, the default folder and whether it exists) and
    carries out the result.
  - Settings is a SwiftUI `Settings` scene with a folder chooser; the default folder is stored
    in `UserDefaults`.

## R9. Sidebar

- **Decision**: A SwiftUI `List` of flattened visible rows. Core's `Outline` computes the rows
  from the folder tree and the expanded set, with a depth for indentation, and decides what
  clicks and the arrow keys do (select, expand, collapse, go to parent). The row draws a chevron
  per `docs/mockups/sidebar-click-styles.html`; no disclosure triangles. `SidebarCommands` gives
  the standard Hide Sidebar command (⌃⌘S) and toolbar button (FR-009).
- **Rationale**: `OutlineGroup` and `List(children:)` draw disclosure triangles, which the spec
  rules out. Flattening in Core keeps click and key behavior testable and out of the view.

## R10. Folder listing and watching

- **Decision**: Folders list lazily, one level when first shown or expanded. Core's
  `FolderReader` (FileManager, tested in temp folders) returns raw entries; Core's
  `FolderListing` filters names starting with `.`, sorts subfolders first then files with
  `localizedStandardCompare` (Finder order), and marks unreadable folders. Symlinks resolve; a
  folder whose resolved path matches an ancestor's is shown as unreadable ("loops back to …").
  The app watches the opened folder with FSEvents (recursive, file events, ~0.2s latency) and
  hands changed paths to the window's model, which re-lists changed folders and re-reads the
  shown file. `WindowState.reconciled(with:)` drops expansions that no longer exist and keeps
  the selection, so a deleted selected file shows "gone" (US3.3).
- **Rationale**: Watching the directory tree catches editors that save by writing a new file and
  renaming it, which breaks per-file watches. The watcher itself is a thin App wrapper; all the
  "what changed and what to keep" logic is Core.
- **Performance**: lazy listing means opening `~/Notes` reads one directory (SC-002).
