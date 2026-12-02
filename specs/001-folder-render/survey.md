# Survey: 001 Folder + Render

**Created**: 2026-11-29 · **Spec**: [spec.md](spec.md) · Two agents: existing capability landscape; seams and risks.

## What exists

Almost nothing to attach to. The risk is picking the wrong shape, not breaking existing code.

- `Sources/ViewmasterCore/FileKind.swift`: `FileKind(fileName:)`, extension-only, cases `.markdown`, `.delimited`, `.code(language:)`, `.pdf`, `.other`. `markdownExtensions` (l.48) and `codeLanguages` are internal statics.
- `Sources/ViewmasterCore/MarkdownRenderer.swift`: `html(from: String) -> String`, Apex unified mode, header IDs, unsafe HTML. Returns a body fragment only. Its doc comment (l.4) calls the themed page "the app's job", which contradicts constitution III.
- `Sources/ViewmasterApp/ViewmasterApp.swift`: placeholder `WindowGroup` / `NavigationSplitView` with text stubs.
- Tests: `enum <Source>Spec`, nested scenario structs, raw-identifier names, one `#expect` each. No fixtures, no temp directories yet.
- `docs/mockups/sidebar-click-styles.html`: the settled click-to-open sidebar style. Read before designing the sidebar.

## Apex: what the Swift API does and doesn't give us

Apex 1.1.56 (`.build/checkouts/apex/objc/Apex.swift`).

- `ApexOptions` (l.43-89) is narrow: no `base_directory`, no `strip_metadata`, no file-include switch, no wiki links.
- `Apex.convert(_:mode:sourceURL:…)` (l.279) sets the base directory from the file URL but ignores `ApexOptions` and hard-codes its own settings.
- `ApexC` is `@_exported`: the full C `apex_options` (`include/apex/apex.h` l.119-343) is reachable from Swift, plus `apex_resolve_local_image_path` and `apex_markdown_to_toc_entries` (useful for the later Outline).
- Unified-mode defaults (`src/apex.c` ~2951-2995): `strip_metadata = true` (FR-014 already holds, untested); **`enable_file_includes = true` with `base_directory = NULL`**, so a `<<[file]` include resolves against the process's working directory, not the note's folder; plugins off.
- `ApexPluginManager` (`ApexPlugins.swift`) fetches a catalog from GitHub. Never call it (constitution VI). `plugins.c` can `popen("git rev-parse …")`; a test should prove it stays cold with plugins off.

## What wants to exist (Core types)

Each is a pure decision the app would otherwise make in a view:

1. **Render settings** (`RenderSettings` or a "Marked profile"): one place that builds C `apex_options`, including the base directory. Gives the "Match Marked's Apex options" backlog item a testable home.
2. **Document source**: file URL plus contents, passed to the renderer instead of a bare string, so relative images and includes resolve against the note's folder (FR-021).
3. **Rendered page**: fragment plus theme, base URL and image notes. Owns the themed wrapper (CSS, highlight.js, dark mode, 75ch column). Leave a theme value, not a hard-wired path (open questions 3 and 13). Later CSV and code previews reuse it.
4. **Pane content**: enum for what the main pane shows: page, folder placeholder (name and counts), "No preview available", unreadable, missing (file, subfolder, root), empty folder, no folder open. Always carries the item's name (constitution V).
5. **Folder tree + a file-system protocol**: subfolders first, Finder name order (`localizedStandardCompare`), dot names dropped, unreadable items, symlink loops, README-before-index. The protocol is the seam for the later hidden-files toggle and Inspector, and keeps the 95% gate honest.
6. **Tree change reconciliation**: keep selection and expansion where items still exist (FR-010). Set logic on paths.
7. **Launch decision**: handed-in folders > restored windows > default folder (missing → report, then Settings) > Open dialog > empty window on cancel. A pure function; untestable if it lives in the SwiftUI `App`.
8. **Window state**: folder, selection, expansion, sidebar width and visibility. Codable, stored in app storage; rules in Core.
9. **Recent folders**: ordering, de-duplication, pruning in Core; storage in the app.

`FileKind` stays as it is. "No preview available" is a pane decision built on it, not a new case. README/index detection reuses `markdownExtensions` instead of hard-coding `.md`.

## Seams and risks the planner must not rediscover

- **`build-app` doesn't copy resources.** It copies the binary and Info.plist only (`scripts/build-app:26-29`); `Contents/Resources/` is created empty. The SwiftPM resource bundle would sit in `.build/release`, so `Bundle.module` works under `swift run` and fails in the signed app. Add a copy step before signing (`:32`), and decide which target owns the resources (Core lets tests check they exist). CI never runs `build-app`, so only the live review would catch it.
- **No `resources:` in `Package.swift`**; App target excludes Info.plist only (l.27).
- **Info.plist has no `CFBundleDocumentTypes`.** FR-002 (Finder, Dock drop, `open -a`) needs a `public.folder` entry, Viewer role.
- **SwiftUI `WindowGroup` doesn't route folder opens or Open Recent.** Needs an `NSApplicationDelegate` adaptor and `NSDocumentController.noteNewRecentDocumentURL`. Window restore (FR-004) and quit on last window (FR-004b) are delegate work.
- **Network blocking (FR-020, SC-007):** a `WKContentRuleList` blocking `^https?://` plus a CSP meta tag. Load with `loadFileURL(_:allowingReadAccessTo:)` scoped so both the folder's images and the bundled CSS are readable, or inline the CSS. Link clicks go through the navigation delegate: web links to `NSWorkspace`, everything else cancelled (FR-022, clarification 1).
- **File watching:** not sandboxed, so FSEvents works on plain paths and restore can store paths, not bookmarks. Watch directories, not files: editors that save by write-and-rename break per-file watches. Keep the watcher thin in the app behind a protocol; Core gets the diff logic.
- **Coverage gate** measures `Sources/ViewmasterCore/` only (`scripts/coverage:19-23`). A real file-system wrapper placed in Core drags it down; inject the file system.
- **Lint limits:** functions 40 lines, complexity 10, 5 parameters, types 200, files 400, no `swiftlint:disable`. The launch decision, sidebar key handling and page template will hit these if written as long conditionals or Swift string literals. Keep the template as a resource file.

## Decisions for the plan

1. **Remote and missing image placeholders vs. constitution I.** "No Markdown pre- or post-processing Marked doesn't do." Rewriting `<img>` in the HTML is arguably that. Options: do it in the page (content rules block the load, CSS/JS marks blocked or missing images), or record a Complexity Tracking exception for Ken to approve. Page-side keeps the principle intact.
2. **How Core reaches Apex:** call `ApexC` directly with a full `apex_options` (base directory, includes), or keep the Swift API and set a `<base href>`. The first is the only one that fixes includes.
3. **File includes:** match Marked (on, resolved against the note's folder) or turn them off. Needs Marked's actual behavior checked; part of SC-001.
4. **Which target owns the bundled CSS and highlight.js**, and the `build-app` copy step.

## Constraints from the docs

- Open question 5 (links) is settled for this feature: nothing happens. Questions 3 (one theme vs. switchable) and 13 (own look) stay open; don't hard-wire one CSS path.
- "Match Marked's Apex options" moves from backlog into scope: SC-001 depends on it.
- New dependencies get a decision-log entry with license: highlight.js (BSD-3, with its license file), and any file-watching package. Copied CSS files carry source headers.
- Nothing is written into the folder (constitution II): window state, recents and the default folder live in app storage.
- Leave room for features that come later: hidden-files toggle (`.git` dimmed), folder overview, checkbox toggling (needs source lines), Inspector, front matter view, Outline.

## Tests to extend

- `MarkdownRendererSpec.swift`: front matter stripped, footnotes, code-fence classes for highlighting, includes and plugins stay off or resolve correctly. If the renderer's signature gains a source, every existing call changes.
- Each new Core file gets its own `*Spec.swift` in the same commit; file-system tests each use their own temp folder (suites run in parallel).
