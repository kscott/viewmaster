# Viewmaster — Product Spec (draft)

Started 2026-11-29. Named for the 1970s View-Master picture viewer: click through a reel of pictures, one at a time. Spelled Viewmaster, one word, lowercase m. (View-Master is a Mattel trademark; fine for a personal app, worth a second look if it's ever published.)

## Icon

Play off the View-Master reel: a disc with a ring of small picture windows around a center hole. Settled (Ken, 2026-12-05): a cream reel tilted back in perspective, large and low in the tile so it covers the whole bottom edge; a document in every window, behind amber film that reads as glass; a red gradient behind it, darkest at the bottom. Never a flat full wheel, which reads as the Empire or First Order emblem; no clouds, motion lines or viewer. Source: `Sources/ViewmasterApp/AppIcon.svg`; the candidates that led here are in `docs/mockups/app-icon.html`.

## What it is

Marked with a sidebar. A native Mac app that shows a folder of Markdown files on the left and the selected file, rendered exactly as Marked renders it, on the right.

## Why

`~/Notes` is a few hundred Markdown files. Reading them well takes two apps today. Marked renders beautifully but shows one file at a time and has no way to browse. Editors with a sidebar (Lettera, FSNotes, iA Writer) show the source, not the rendered page, and none of them look like Marked.

Finder with the preview pane is the closest thing so far. It browses fine, but it isn't a reading window. No outline, no search, no following links between notes.

## Who

Ken. One user, his own Macs. Not a product for anyone else.

## Core workflow

1. Open a folder, usually `~/Notes`.
2. Browse the folder tree in the sidebar. Click a file.
3. Read it, rendered with a Marked theme.
4. Edit it elsewhere. The preview updates on save.

## Requirements (first pass)

- **Rendering matches Marked.** Same output, same theme. If it looks different from Marked, it's wrong.
- **The theme ships with the app.** Viewmaster bundles its own CSS and highlight.js; it never reads them from an installed Marked. The CSS is copied from Marked's themes and other stylesheets, with each source noted in the file. The first theme is a copy of Marked's GitHub theme. Copying Marked's CSS is fine for a private, personal app; like the name, worth a second look if it's ever published.
- **Sidebar is the real folder.** Subfolders, real filenames, no import, no database. Files added or removed on disk show up without a relaunch.
- **Hidden files on demand.** Items whose names start with `.` are hidden by default, as in Finder. A toggle shows all files so the hidden ones are available, using Finder's own shortcut (⌘⇧.), remembered per window. With hidden files shown, a `.git` folder appears in its place but dimmed: it doesn't expand, and its contents are never listed or previewed. Viewmaster isn't a source control tool. Not in the first feature.
- **Clicking a folder opens it.** An outline tree with no disclosure triangles. Clicking a folder selects it, expands it in the tree and shows it in the main pane; clicking it again collapses it. A small chevron hints that it opens. The main pane shows the folder's `README.md` or `index.md` if there is one, otherwise a folder overview: subfolders, then files with their first line or two and modified date. The Inspector follows the selection. The terminal doesn't move. ⌘-click on the selected item deselects it, as in Finder, and the pane goes back to the opened folder (Ken, 2026-12-05).
- **Live update.** A file changed on disk re-renders in place and keeps the scroll position.
- **Native Mac.** Feels like a Mac app: keyboard navigation, standard window behavior, light and dark mode.
- **Native full screen.** The green button gives the app its own Space. Sidebar and toolbar slide away and reappear at the edge. Works in Split View beside an editor.
- **Panels: fixed places, resizable, toggleable.** Sidebar left, Inspector right. The terminal isn't fixed: on a wide window it sits beside the document, preview and terminal side by side; on a narrow one it goes below. A command flips it either way, and the app remembers the choice. Drag the dividers to resize; a keystroke shows or hides each panel. The app remembers sizes and visibility between launches, stored in its own settings, never in the folder. The folder sidebar in particular is one keystroke or one toolbar button to hide and bring back (the standard Mac Hide Sidebar, ⌃⌘S), so the document can take the whole window.
- **The page fills its pane.** Rendered text reflows to the width of the view it's in, as in Marked. (A 75-character column held centered was Claude's suggestion, never Ken's, and came out 2026-12-05.)
- **Checkboxes work.** The one exception to read-only. Clicking a rendered task-list checkbox checks or unchecks it and saves the change to the file. Only that item's `[ ]` / `[x]` changes; nothing else in the file is touched or reformatted, so the git diff is that one item. If the file changed on disk since it was rendered, the app reloads it before saving rather than overwriting.
- **CSV and TSV render as tables.** Comma- and tab-delimited files show as a table in the current theme, first row as the header.
- **Code files render as highlighted source.** JSON, YAML, shell, Swift, Python and other code files show with syntax highlighting in the current theme, language picked from the extension. Minified JSON is pretty-printed for display only; the file isn't changed. Very large files fall back to plain text.
- **PDFs use the Mac's own PDF viewer.** The same one Preview uses: scroll, zoom, find, text selection, page thumbnails.
- **Everything else goes to Quick Look.** Images and any other file show as Finder's preview pane would. A starting point: revisit if it turns out to be too much.
- **Open With, like Finder.** An "Open With" menu for the current file (and in the sidebar's right-click menu) listing the apps macOS has registered for that file type, the default app at the top, then the rest, then "Other…". Works for non-Markdown files too. One key command opens the current file straight in the default app (proposed: ⌘E).
- **Front matter hidden, viewable on demand.** YAML front matter is hidden by default. A keystroke or button shows it rendered as a readable key/value table in its own view, not as raw YAML in the document.
- **One folder per window, any folder.** Open as many folders as you like, each in its own window. Folders open from Finder, a drop on the Dock icon, Open Recent, or the command line (`open -a Viewmaster ~/Notes ~/dev/penventory/docs`). The same folder in two windows is allowed, but not something to design for. A folder's first window opens tall like a reading window, wide enough for the sidebar and a full text column, centered on the screen; after that each folder's window keeps the size and place Ken gives it (Ken, 2026-12-05).
- **Default folder.** Settings holds a default folder (usually `~/Notes`). It opens at launch unless something else says where to start: a folder handed in from Finder, the Dock or the command line, or windows restored from last time. With no default set, the Open dialog appears; cancelling it leaves an empty window (menus, empty sidebar, a main pane saying no folder is open), and a folder opened from it fills that window. A missing default folder is reported by name, then Settings opens. Closing the last window quits the app.
- **Inspector.** A right-side panel, like Xcode's or Pages', that slides in and out with a keystroke (proposed: ⌥⌘I). Shows the selected file or folder: name, kind, size, created and modified dates, Finder tags, location (click to show in Finder), default app. Plus what Finder can't show: word count, heading count, git status (last commit, uncommitted changes); leaning both per file and summarized for a folder, to settle when the Inspector is specified. Comes before Finder's Get Info.
- **Get Info in Finder.** ⌘I, or Get Info in the right-click menu, on any sidebar item opens Finder's own Get Info window for it, for permissions and anything the Inspector doesn't cover.
- **Images show as the note has them.** Local or remote. Any image that doesn't load shows a broken-image icon; hovering shows its alt text and source.
- **iCloud Drive files work.** A file macOS hasn't downloaded yet is listed like any other and downloads when selected.
- **Updates come to the app.** Installed by dragging a notarized `.dmg` to Applications; new versions arrive through an in-app feed (Sparkle). Never Homebrew.
- **Never writes anything else.** No settings files, caches or indexes inside `~/Notes`, and no changes to files beyond checkbox toggles. (The nvALT `Notes & Settings` file is the thing to avoid.)

## Non-goals

- Not an editor. A viewer, except for checking off task-list items.
- No sync, no iOS, no sharing.
- No knowledge-graph features: no graph view, no tags database.

## Open questions

1. **Undo.** Settled (Ken, 2026-12-05): ⌘Z doesn't undo a checkbox click. Clicking it again is the only way back. Leaning (Ken, 2026-12-05): no keyboard way to check a box either, only the click. WebKit lets Tab and Space reach a checkbox when macOS keyboard navigation is on, so this would mean turning that off; settle it when checkboxes are specified.
2. **Quick Look fallback.** Showing everything else through Quick Look is a starting point. What would make it "too much," and what replaces it then: hiding those files, or dimming them?
3. **Theme.** Settled (Ken, 2026-12-02): Viewmaster gets its own look through themes, switchable. A theme covers the whole window, page and sidebar. The default theme is the one being built now, in spec 001. (Where themes come from is settled: bundled, not read from Marked.)
4. **Search.** Filter the sidebar by filename only, or full-text search across the folder?
5. **Links between notes.** Follow relative links and `[[wikilinks]]` inside the app? Back and forward like a browser? Leaning: it depends on the linked item. Some links select it in the sidebar and show it; others open it in its default app. Links do nothing in the first feature.
6. **Outline.** Show a table of contents for the current file (headings), like Marked's TOC? If so, as an Inspector tab (Info, Outline, Front Matter), the Xcode and Pages pattern?
7. **Front matter view.** Hidden by default is settled. When shown: a tab in the Inspector, or a collapsible block above the document?
8. **Later: `vm` command.** A small shell wrapper in `~/dotfiles/bin`: `vm` opens the current folder, `vm notes` opens a saved folder by nickname. Not part of the app itself.
9. **Hand-off to Marked.** A command to open the current file in Marked itself, for export or printing?
10. **Widescreen.** Ken's vision (2026-12-05): "my vision for the fullscreen widescreen is that there will be multiple parallel vertical zones with content." The options below were Claude's list from 2026-11-29, not Ken's choices. Which of these should use the extra width?
    - Outline on the right: sidebar, document, table of contents
    - Wide tables, code blocks and images extend past the text column
    - Footnotes shown in the margin beside their paragraph
    - Two documents side by side
    - Panels that show or hide as the window gets wider or narrower
    - Embedded terminal panel, opened in the current folder, side by side with the preview, for running Claude Code beside the document. Claude edits files; the viewer re-renders them live as they change. (The app itself still writes nothing; whatever runs in the terminal does.)
11. **Later: layouts.** Not in the first version. If fixed panels feel limiting: let each panel pick its position (left, right, bottom), and save named layouts (e.g. Reading, Claude, Research) switchable by keystroke. Free drag-and-dock is out: custom-built and the most expensive thing in the app.
12. **Pinned and Recent.** Outline tree with click-to-open is settled. Pinned and Recent sections above the tree: leaning no. Maybe instead as a toolbar dropdown list, out of the sidebar.
13. **Viewmaster's own look.** Ken ultimately wants to move away from Marked's basic styles. It comes through themes (3); the default theme starts now and grows as features land. Moving the page itself away from Marked's styles means revisiting "Rendering matches Marked" here and constitution principle I first: the Apex output should still match, while the theme becomes Viewmaster's own.
14. **Double-click a folder.** Should double-clicking a folder in the sidebar open it in its own window? It was in the requirements until 2026-12-01; Ken doesn't remember asking for it and is undecided.
15. **Window tabs.** macOS gives the app View > Show Tab Bar, so folders can share a window as tabs. Left alone for now; on Ken's short list to remove, but too early to decide.
16. **File > Open….** Ken hates it as it is (2026-12-01): a folder-only dialog that shows files greyed out. One idea: accept a Markdown file too, opening its folder with that file selected. To revisit. Settled (Ken, 2026-12-05): the dialog starts at the default folder, or the home folder when none is set, like Ken's new Finder windows; not wherever it was last used.
17. **Sidebar in the default theme.** The sidebar's look belongs to the theme (3). The default theme's first sidebar uses a plain folder and document symbol and the system's glass sidebar. Undecided (2026-12-02): icons per file kind (Markdown, CSV, PDF, code, other) or Finder's own icons; and whether the sidebar stays system glass or matches the page's background, light and dark. Settled (Ken, 2026-12-05): a symlink gets Finder's current link badge, a curved arrow in a small light circle on the icon's lower-left corner. A folder that can't be read shows a gray padlock where the chevron would be; a folder that links back to one holding it shows a gray U-turn arrow there (`arrow.uturn.backward`), larger than the badge, its tooltip naming the folder it leads to. Chasing arrows were rejected because they read as syncing.
18. **Fixed panels.** Leaning (Ken, 2026-12-05): "eventually, I want all content in its own panel that stays its size until changed. no dynamic movement, maybe." The document gets a panel of its own, like the sidebar; each panel keeps the size Ken gives it, and nothing resizes, collapses or slides by itself when the window changes or goes full screen. If it holds, it overrides three things: the terminal moving below on a narrow window (Panels), the sidebar and toolbar sliding away in full screen (Native full screen), and auto-collapsing the sidebar (`docs/hig-review.md`). Ken, 2026-12-05: "this does lead eventually to allowing for a blank background after shrinking the width of a frame": a panel made narrower than the space it sits in leaves window background showing beside it, so the window needs a background of its own. Settle in the Look and feel spec.
19. **Dropping a file on the app.** Ken, 2026-12-05: "something pinging in my head about dropping a file on the app and having it open in a panel. that needs to be fleshed out and thought about later." Unshaped: which file, which panel, how it relates to the folder in the window. Today Viewmaster opens folders only.

## Technical notes (parked until the product is settled)

Captured from the 2026-11-28 discussion so they aren't lost. Not decisions yet.

- Marked 3.2.38 renders with Apex (`Apex.framework` in the app bundle), Brett Terpstra's MIT-licensed C library (github.com/ApexMarkdown/apex). Marked's themes are plain CSS in the bundle. Using both would make the output match Marked.
- Buildable with Swift Package Manager and the Command Line Tools. Xcode isn't required.
- Developer ID certificate and `notarytool` are both on primo, so the app can be signed and notarized.
- Embedded terminal: SwiftTerm (github.com/migueldeicaza/SwiftTerm). Actively maintained (builds against Swift 6.4, Oct 2026); its `LocalProcessTerminalView` runs a shell in a pseudo-terminal inside an AppKit view. The app can't be sandboxed or the shell can't reach files, which is fine for Developer ID distribution. Check Claude Code's TUI rendering in it on the first prototype.
