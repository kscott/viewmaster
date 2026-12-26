# Viewmaster — Product Spec (draft)

Started 2026-11-29. Named for the 1970s View-Master picture viewer: click through a reel of pictures, one at a time. Spelled Viewmaster, one word, lowercase m. (View-Master is a Mattel trademark; fine for a personal app, worth a second look if it's ever published.)

## Icon

Play off the View-Master reel: a disc with a ring of small picture windows around a center hole. Settled (Ken, 2026-12-05): a cream reel tilted back in perspective, large and low in the tile so it covers the whole bottom edge; a document in every window, behind amber film that reads as glass; a red gradient behind it, darkest at the bottom. Never a flat full wheel, which reads as the Empire or First Order emblem; no clouds, motion lines or viewer. Source: `Sources/ViewmasterApp/AppIcon.svg`; the candidates that led here are in `docs/mockups/app-icon.html`.

## What it is

A native Mac app that shows a folder of Markdown files on the left and the selected file on the right, rendered by Marked's engine in Viewmaster's own look.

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

- **Marked's engine, Viewmaster's look.** Markdown renders with Apex, Marked's engine, so the same file gives the same HTML. How the page looks is Viewmaster's own: its themes, styles and feel (Ken, 2026-12-05: "I want the same markdown render engine, but want my own themes/styles/feels").
- **The theme ships with the app.** Viewmaster bundles its own CSS and highlight.js; it never reads them from an installed Marked. The CSS is copied from Marked's themes and other stylesheets, with each source noted in the file. The first theme is a copy of Marked's GitHub theme, a starting point; Viewmaster's themes become its own. The page has no border around it (Ken, 2026-12-26, #103, replacing the GitHub theme's box). Copying Marked's CSS is fine for a private, personal app; like the name, worth a second look if it's ever published.
- **Sidebar is the real folder.** Subfolders, real filenames, no import, no database. Files added or removed on disk show up without a relaunch. When the note being viewed is deleted or moved away, the window goes to nothing selected and shows the folder's page; how Ken is told is open, #81 (Ken, 2026-12-13, replacing spec 001's "the pane says it's gone"). A symlink gets Finder's current link badge, a curved arrow in a small light circle on the icon's lower-left corner. A folder that can't be read shows a gray padlock at the row's trailing edge; a folder that links back to one holding it shows a gray U-turn arrow there (`arrow.uturn.backward`), larger than the badge, its tooltip naming the folder it leads to. Chasing arrows were rejected because they read as syncing (Ken, 2026-12-05). They stay trailing though the chevron moved to the leading edge (Ken, 2026-12-08). A link keeps its own name and its place in the folder, in the sidebar and the window title; in every other way it's the item it points to: its kind, how it renders and its icon (Ken, 2026-12-13, #80), and the title's proxy icon, which is the target, as in TextEdit (Ken, 2026-12-13). A linked note's relative images and includes resolve beside the link; if that breaks them, it's accepted (Ken, 2026-12-13).
- **Themes.** Viewmaster gets its own look through themes, switchable. A theme covers the whole window, page and sidebar. Themes are bundled, never read from Marked; the default theme is built in (Ken, 2026-12-02).
- **The sidebar looks like Mail's.** Rows the size of the system's Sidebar icon size setting. The opened folder's name heads the tree, as an account does in Mail: clicking it shows the folder's page, it's never highlighted (Ken, 2026-12-08), and it scrolls with the tree (Ken, 2026-12-21). Icons are Apple's system symbols in the accent color, one per file kind and a plain page for the rest; Viewmaster has its own accent color for when the system's is Multicolor: the system's Red accent, light and dark; the icon's deep red was too dark in both (Ken, 2026-12-08). Filenames always show their extensions: the icons are symbols, not Finder's, so the extension is what tells one kind of file from another (Ken, 2026-12-13). The sidebar is the system's glass, as Finder's is; glass that takes the page's color is #78 (Ken, 2026-12-08, spec 003).
- **The path bar says where you are; the status bar says where a link goes.** Two bars over the bottom of the page, not the sidebar, as in Finder, always there, looking the same as the toolbar, with the page showing through alike (Ken, 2026-12-25: "I don't want the path info to be hidden/overwritten by the link info. I think we need a path bar and a status bar", replacing one bar for both). The path bar, on top: the path from the opened folder to what's showing (`Notes › engineering › sidebars.md`), at the left, in names alone, no icons; double-clicking a folder in it shows that folder. The status bar, below it, its text centered: where the link Ken points at goes, and a link that leads nowhere. View > Hide Path Bar (⌥⌘P) and Hide Status Bar (⌘/) each hide one and everything it does. The title bar has only the name of what's showing (Ken, 2026-12-25, spec 006, replacing the path in the title, 2026-12-05). A name that doesn't fit shortens however AppKit does it (Ken, 2026-12-21).
- **Hidden files on demand.** Items whose names start with `.` are hidden by default, as in Finder. A toggle shows all files so the hidden ones are available, using Finder's own shortcut (⌘⇧.), remembered per window. With hidden files shown, a `.git` folder appears in its place but dimmed: it doesn't expand, and its contents are never listed or previewed. Viewmaster isn't a source control tool. Not in the first feature.
- **Clicking a folder opens it.** An outline tree. Clicking a folder selects it, expands it in the tree and shows it in the main pane; clicking it again collapses it. A chevron at the row's leading edge, before the icon as in Mail, opens or closes the folder in the tree without changing the page (Ken, 2026-12-05). The main pane shows the folder's `README.md` or `index.md` if there is one, otherwise a folder overview: subfolders, then files with their first line or two and modified date. The Inspector follows the selection. The terminal doesn't move. ⌘-click on the selected item deselects it, as in Finder, and the pane goes back to the opened folder (Ken, 2026-12-05).
- **Live update.** A file changed on disk re-renders in place and keeps the scroll position.
- **Native Mac.** Feels like a Mac app: keyboard navigation, standard window behavior, light and dark mode.
- **Find in the page.** ⌘F finds text in the page showing, as it reads on screen: straight and curly quotation marks match each other, the Mac standard (Ken, 2026-12-23). Each change of note resets the search: the find bar closes and the file selected shows (Ken, 2026-12-23, spec 004, #71). The bar is Viewmaster's own, made of standard Mac controls: compact, at the right inside the title bar, which keeps its height while the page stays where it was (Ken, 2026-12-25, #95, replacing spec 004's bar under the title bar), saying which match he's on ("3 of 5"), and never making a sound. Every match is highlighted. The search field's menu holds the options (Ignore Case, Wrap Around, Contains / Starts With / Full Word) and the recent searches, each once; the options go back to their defaults when the bar closes. The search text is shared with other windows and apps, the Mac standard (Ken, 2026-12-23).
- **Text size.** View > Make Text Bigger (⌘+), Make Text Smaller (⌘−) and Actual Size (⌘0) change the page's text, not its images; the text rewraps to the pane. The size belongs to the note showing in that window: picking another goes back to the normal size, and a relaunch brings the open note back at the size it had (Ken, 2026-12-25, spec 005, #72).
- **Links go where they lead.** Clicking a link to another note or folder in the open folder shows it in the same window and selects it in the sidebar; one outside the open folder opens a new window. A link to any other file opens in its default app, and a script or an app is shown in Finder, never run. A link to something that isn't there says so in the status bar. Back and Forward (⌘[ and ⌘], and arrows in the title bar) retrace everything the window has shown, by link or by the sidebar, each at the place he was reading; notes only passed with the arrow keys are skipped, and jumps to a heading or footnote count. `[[Wikilinks]]` are left out for now (Ken, 2026-12-25, spec 006, #40).
- **Native full screen.** The green button gives the app its own Space. Sidebar and toolbar slide away and reappear at the edge. Works in Split View beside an editor.
- **Panels: fixed places, resizable, toggleable.** Sidebar left, Inspector right. The terminal isn't fixed: on a wide window it sits beside the document, preview and terminal side by side; on a narrow one it goes below. A command flips it either way, and the app remembers the choice. Drag the dividers to resize; a keystroke shows or hides each panel. The app remembers sizes and visibility between launches, stored in its own settings, never in the folder. The folder sidebar in particular is one keystroke or one toolbar button to hide and bring back (the standard Mac Hide Sidebar, ⌃⌘S), so the document can take the whole window.
- **The page fills its pane.** Rendered text reflows to the width of the view it's in, as in Marked. (A 75-character column held centered was Claude's suggestion, never Ken's, and came out 2026-12-05.)
- **Checkboxes work.** The one exception to read-only. Clicking a rendered task-list checkbox checks or unchecks it and saves the change to the file. Only that item's `[ ]` / `[x]` changes; nothing else in the file is touched or reformatted, so the git diff is that one item. If the file changed on disk since it was rendered, the app reloads it before saving rather than overwriting. ⌘Z doesn't undo a checkbox click; clicking it again is the only way back (Ken, 2026-12-05).
- **CSV and TSV render as tables.** Comma- and tab-delimited files show as a table in the current theme, first row as the header.
- **Code files render as highlighted source.** JSON, YAML, shell, Swift, Python and other code files show with syntax highlighting in the current theme, language picked from the extension. Minified JSON is pretty-printed for display only; the file isn't changed. Very large files fall back to plain text.
- **PDFs use the Mac's own PDF viewer.** The same one Preview uses: scroll, zoom, find, text selection, page thumbnails.
- **Everything else goes to Quick Look.** Images and any other file show as Finder's preview pane would. A starting point: revisit if it turns out to be too much.
- **Open With, like Finder.** An "Open With" menu for the current file (and in the sidebar's right-click menu) listing the apps macOS has registered for that file type, the default app at the top, then the rest, then "Other…". Works for non-Markdown files too. One key command opens the current file straight in the default app (shortcut not settled; ⌘E is Use Selection for Find, the Mac standard).
- **Front matter hidden, viewable on demand.** YAML front matter is hidden by default. A keystroke or button shows it rendered as a readable key/value table in its own view, not as raw YAML in the document.
- **One folder per window, any folder.** Open as many folders as you like, each in its own window. Folders open from Finder, a drop on the Dock icon, Open Recent, or the command line (`open -a Viewmaster ~/Notes ~/dev/penventory/docs`). The same folder in two windows is allowed, but not something to design for. No window tabs: "This app is more of a document model, not a browse model" (Ken, 2026-12-25, #36, replacing the tab bar macOS adds). A folder's first window opens tall like a reading window, wide enough for the sidebar and a full text column, centered on the screen; after that each folder's window keeps the size and place Ken gives it (Ken, 2026-12-05). A new window opens offset from the one before it, never exactly on top of it.
- **Default folder.** Settings holds a default folder (usually `~/Notes`). It opens at launch unless something else says where to start: a folder handed in from Finder, the Dock or the command line, or windows restored from last time. With no default set, the Open dialog appears, saying "Choose a folder to view in Viewmaster." (Ken, 2026-12-23, #85); cancelling it leaves an empty window (menus, empty sidebar, a main pane saying no folder is open), and a folder opened from it fills that window. A missing default folder is reported by name, then Settings opens. Closing the last window quits the app. File > Open… starts at the default folder, or the home folder when none is set, like Ken's new Finder windows; not wherever it was last used (Ken, 2026-12-05). It takes a Markdown note as well as a folder: the folder holding the note is the new root, with the note selected and showing. A new root is a new window, whatever is already open; the dialog is for going somewhere outside the current folder, so a note inside it gets no special treatment. What Viewmaster can't show yet stays dimmed (Ken, 2026-12-26, #37, replacing a dialog for folders alone).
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

## Open questions and the plan

Not in this file. Undecided questions are GitHub issues labeled `question`; ideas are labeled
`idea`; the plan is GitHub milestones, one per step, in order (Ken, 2026-12-05). A feature's
questions are settled before its plan, and what's settled is written into the requirements
above.

## Technical notes (parked until the product is settled)

Captured from the 2026-11-28 discussion so they aren't lost. Not decisions yet.

- Marked 3.2.38 renders with Apex (`Apex.framework` in the app bundle), Brett Terpstra's MIT-licensed C library (github.com/ApexMarkdown/apex). Marked's themes are plain CSS in the bundle. Using both would make the output match Marked.
- Buildable with Swift Package Manager and the Command Line Tools. Xcode isn't required.
- Developer ID certificate and `notarytool` are both on primo, so the app can be signed and notarized.
- Embedded terminal: SwiftTerm (github.com/migueldeicaza/SwiftTerm). Actively maintained (builds against Swift 6.4, Oct 2026); its `LocalProcessTerminalView` runs a shell in a pseudo-terminal inside an AppKit view. The app can't be sandboxed or the shell can't reach files, which is fine for Developer ID distribution. Check Claude Code's TUI rendering in it on the first prototype.
