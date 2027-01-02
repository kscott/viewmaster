# Viewmaster — Architecture

**Update this document when** a structural decision is made or a significant pattern is
established. GitHub issues are the source of truth for work to be done; nothing task-like
belongs here except the improvement backlog.

---

## Current structure

Swift package, built with SwiftPM and Xcode's tools, from the command line. No Xcode project. Every script that
builds, tests, checks or releases gets those tools from `scripts/xcode-tools`, whatever the Mac is set to.

| Target | Kind | Imports | Job |
|---|---|---|---|
| `ViewmasterCore` | library | Foundation, Apex | Every decision: file classification (`FileKind`, `SourceLanguage`), the sidebar's rows, symbols and accent (`Outline`, `SidebarSymbol`, `ThemeColor`), reading folders (`FolderReader`, `FolderListing`, `GitFiles`), Marked's render settings and the themed page (`RenderSettings`, `MarkdownRenderer`, `PageBuilder`, `PageAddress`, `PageID`), what a page is made of and when it's loaded again (`RenderedPage`, `PageContents`), every kind of text file as a page (`FilePage` picks among `SourceFragment`, `TableFragment` and `PictureFragment`; `DelimitedText`, `JSONLayout`, `HTMLText`, and `RenderLimits` and `PageNote` for files too big for one), image files as pages (`PictureFormat`, `Bitmap`) and what the page is served (`PageFile`), HTML files as pages (`AddedScript`, `MarkupText`) and where one may go (`PageMove`, `PageAction`), PDFs (`PDFFile`, `PDFClick`, `PDFPlace`, `PrintSize`, `LastGoodPage`), what draws a page (`PageDrawing`), what the pane shows (`SelectionPreview`, `FolderLanding`, `PaneContent`), finding in the page (`FindOptions`, `FindPattern`, `TextMatch`, `FindPosition`, `RecentSearches`), the size of the page's text, picture or PDF (`SizeCommand`, `SizeStep`, `PageSizing`, `TextSize`, `Zoom`), links and the way back (`FileFacts`, `LinkTarget`, `PageStart`, `PagePosition`, `PageOffset`, `Trail`), the path bar and status bar (`PathPart`, `StatusLine`), launch and windows (`WindowTitle`, `WindowState`, `PagePlace`, `LaunchPlan`, `OpenFolders`, `InitialWindowFrame`, `OpenDialogStart`, `OpenDialogChoice`, `OpenRequest`), updates and releases (`UpdaterSetup`, `AppVersion`, `ReleaseNotes`, `AppcastItem`, `Appcast`, `FeedCheck`, `ReleaseProblem`). Resources: the bundled theme (`Resources/Theme/`). |
| `ViewmasterApp` | executable | SwiftUI, AppKit, WebKit, PDFKit, Sparkle, ViewmasterCore | `AppDelegate` owns folder windows, launch and `Updates` (Sparkle's updater and Check for Updates…); each `FolderWindowController` is an `NSWindow` whose content is `FolderSplitViewController` (AppKit's sidebar split: `SidebarOutlineController`, an `NSOutlineView`, beside SwiftUI's `PaneView`); `FolderWindowModel` is one window's state, over an `OpenedFolder`, which reads and watches the disk, and a `PaneLoader`, which has the pane's content made in the background; `PageView` is the web view, which `WebViewSetup` makes for each kind of page; its `PageCoordinator` loads pages, asks Core where they may go and hears what they report (`PageMessage`), with `PageFileHandler` feeding the pages Viewmaster writes, `ScriptBlock` limiting what an HTML page loads as a script, and `PageDialogs` showing its message boxes; `PDFPageView` is Apple's PDF viewer in its place, a `PDFPane` of a `GuardedPDFView` and the thumbnails, with `PDFCoordinator` loading PDFs and hearing what he does, and `PasswordView` asking for a password that `PDFPasswords` keeps until he quits; `ShownPage` is whichever shows, `ShownWebPage` or `ShownPDF`; each window's `PageFinder` runs its search through it and shows it in `FindBarController`, which `FindBar` puts in the status bar, with `FindCommands` as Edit > Find and `FindPasteboard` as the search text Mac apps share; each window's `PageNavigator` follows links and keeps the trail, asking and moving the page through `ShownPage`, with `TrailToolbarItem` as the arrows and `TrailItems` as the Go menu; `ZoomToolbarItem` is the toolbar's zoom buttons; `PathBar` and `StatusBar` are the bars at the bottom of the page, with `BottomBar` as their look and View menu items; `PageSizeItems` and `ShowSourceItem` are the View menu's items for the page, `ThumbnailsItem` its one for a PDF, and `HiddenItemsItem` its one for the sidebar; `RecentFolders` feeds Open Recent; `FrontFolderWindow` tells the View, Go and Find menus which window they act on. Draws what Core decides. |
| `ViewmasterRelease` | executable (`viewmaster-release`) | Foundation, ViewmasterCore | The release script's checks and the feed: `notes`, `rises`, `name`, `appcast`, `verify-feed`. Parses arguments and prints Core's answers. |
| `ViewmasterCoreTests` | tests | Testing, ViewmasterCore | Swift Testing, one `*Spec.swift` per Core source file. |
| `ViewmasterAppTests` | tests | Testing, ViewmasterApp | Uses the app's own windows through `TestWindow`, and its menus through `TestApp`, on the screen. The page's scripts are tested in the real page (`ViewmasterJSSpec`, `FindJSSpec`, `ColorWorkerJSSpec`, `PageJSSpec`). What needs only the page goes through `QuietPane`, whose window never appears. |
| `ViewmasterReleaseTests` | tests | Testing, ViewmasterRelease | The release tool, asked as `scripts/release` asks it. |

`scripts/build-app` builds release (arm64), assembles `.build/Viewmaster.app` with
`Sources/ViewmasterApp/Info.plist`, copies Core's resource bundle into `Contents/Resources`
(failing if the theme isn't there), embeds `Sparkle.framework` in `Contents/Frameworks`
without its XPC services, stamps the version from `VERSION`, and signs inside out with the
Developer ID Application certificate and hardened runtime (`SIGN_IDENTITY=-` signs ad hoc, as
CI does, without the hardened runtime, which won't load Sparkle under an ad hoc signature).

---

## Decision log

**2026-11-29 — Render with Apex.** Marked 3.2.38 ships `Apex.framework`, Brett Terpstra's
MIT-licensed processor (github.com/ApexMarkdown/apex). Using the same engine is the only way the
"rendering matches Marked" requirement holds. Apex is a Swift package, so it comes in as a
normal dependency; `Package.resolved` holds the exact version. It brings two Git submodules (cmark-gfm, libyaml).

**2026-11-29 — SwiftPM only, no Xcode.** Same toolchain as Get Clear. The app bundle is
assembled and signed by `scripts/build-app`. Cost: no SwiftUI previews; rebuild to see layout
changes. (The tools are Xcode's since 2027-01-01, #155; still no Xcode project.)

**2026-12-30 — macOS 27 minimum (#112).** Replaces the macOS 26 minimum of 2026-11-29. It was raised because an HTML
file's script can read a JSON file on macOS 26 by importing it as a module, and WebKit on 27.3 refuses. 27.0.1 doesn't,
so the version was never the answer; `ScriptBlock` is (2026-12-31, below). Ken's work Mac isn't on 27 yet, and he uses
the app on his others until it is. CI runs on GitHub's macOS 27 machine (`xcode-27`), since `macos-latest` is still 26.

**2026-11-29 — Not sandboxed; Developer ID distribution.** The embedded terminal (SwiftTerm's
`LocalProcessTerminalView`) runs a real shell that has to reach Ken's files, and the sandbox
would block it. No App Store. Signed and notarized with Ken's Developer ID.

**2026-11-29 — Two-layer split: Core decides, App draws.** Mirrors Get Clear's Lib/boundary
rule. Core imports no UI framework, so the package graph enforces the boundary.

**2026-11-29 — `FileKind` from extension only.** Markdown (`md`, `markdown`, `mdown`, `mkd`,
`mmd`), CSV/TSV, PDF, a fixed map of code extensions to highlight.js language names, everything
else → Quick Look. No content sniffing. `.txt` and `.html` deliberately go to Quick Look for
now. (Replaced 2026-12-26 by "Every text file is a page", but for `.html`, which waits for #112.)
What parts a CSV's or TSV's columns is found in the file since 2027-01-01 (`Delimiter`, #153): the mark that
gives the most of the first rows the same number of columns. A library was considered; the reader was already
here, and only the choice was missing. Going by contents for other kinds of file is #154.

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
(Coverage of Core only replaced 2026-12-27, #128: all the code is held to it.)

**2026-11-29 — Standards: Swift API Design Guidelines, then Airbnb, then ours.** Replaces the
hand-written SwiftFormat/SwiftLint configs from earlier the same day. Airbnb's guide comes in
as the `airbnb/swift` package, pinned to master commit b70e943 (2026-11-21): its last tag
(1.2.0, Dec 2025) predates its Swift 6.4 config. (1.3.0 has it, so the pin is a release since 2027-01-02, #165.) `scripts/lint` and `scripts/format` call the
package's downloaded SwiftFormat and SwiftLint binaries with its configs directly, not via
`swift package format`, so our own limits run with the same tools. No Homebrew tools, so no version drift. Viewmaster
adds `.swiftlint-metrics.yml` (size, complexity, force operations) on Sources. Airbnb's AI
skill is installed unmodified as `.claude/skills/swift/`. `swift-tools-version` went to 6.2
so the formatter allows raw-identifier test names. Effects: 2-space indent; tests named as
raw-identifier sentences with no display strings; `enum` namespaces for spec files.

**2026-11-29 — `scripts/test` from Get Clear.** With only the Command Line Tools, SwiftPM
sometimes omits Swift Testing's macro plugin path ("plugin for module 'TestingMacros' not
found"). The script passes it, plus Testing's framework paths, on every run. (Gone 2027-01-01, #155: Xcode's tools
find both by themselves.)

**2026-11-29 — Bundle our own theme CSS and highlight.js.** Ken's call. Nothing is read from
`/Applications/Marked.app` at runtime, so the app works without Marked installed and isn't
broken by a Marked update. The CSS starts as copies of Marked's themes (to keep "rendering
matches Marked") and borrows from other stylesheets as needed; each file's header names its
sources. highlight.js is BSD-3, bundled with its license. Owning the CSS is also the path to
Viewmaster's own look later (#35), away from Marked's basic styles.

**2026-11-29 — Apex through its C API, with Marked's settings in `RenderSettings`.** The
Swift `ApexOptions` can't set `base_directory`, so includes and images couldn't resolve from
the note's folder. Core builds a C `apex_options` from unified mode, sets header IDs, raw
HTML and includes, and switches plugins, external plugin detection
and external highlighters off for every render (constitution VI). Each setting has a test, of what it does to the
page where that shows. Unified mode always leaves front matter out: Apex never reads its `strip_metadata`.
Replaces the backlog item "Match Marked's Apex options"; differences found in live review
become `RenderSettings` changes. (Spec 001, research R1–R2.)

**2026-11-29 — The theme ships as Core's resource bundle; Core is told where it is.**
`Resources/Theme/` (Marked 3.2.38's GitHub CSS, Highlight.js 11.10.0 and its GitHub sheets,
Viewmaster's own `viewmaster.css` and `viewmaster.js`; `SOURCES.md` records each). The app
passes `Bundle.main.resourceURL` and `ThemeFiles` finds the bundle there. Core never uses
`Bundle.module`, whose fallback to the absolute build path would make a broken app look fine
on primo. (Research R3–R4.)

**2026-11-29 — Pages load from the app's Caches folder; the CSP limits what they load.**
`PageBuilder` makes a complete document (`<base href>` of the note's folder, theme linked by
`file:` URL, a CSP). No blanket no-network rule (Ken): images load as the note has them, from
disk or the web; the theme's styles, scripts and fonts are local files only. `PageView` writes it to
`~/Library/Caches/<bundle id>/` and loads it with read access to `/`, so local images load.
The same file changing calls `viewmaster.update(fragment)` instead of reloading, keeping the
scroll position. Images that don't load become a broken-image icon whose hover gives alt
text and source. Link clicks go through `LinkTarget`. (Research R5–R7.)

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
look through switchable themes, and the default is being built now (#61,
#35, #38). Core's `Theme` holds only the page's stylesheets and script today. When the default's
sidebar look is decided (icons, symlink badge, glass or page-colored), those choices go in
`Theme` as values Core hands to `SidebarView`, not as constants in the view. Until then the
sidebar draws a folder or document symbol on the system's glass sidebar.

**2026-12-05 — Launch and restore: Core decides, the windows are the list.** At
`didFinishLaunching`, Core's `LaunchPlan` picks folders handed in (collected by
`application(_:open:)` before launch finished), else last time's windows, else the default
folder, else the Open dialog; a missing default is reported by name, then Settings opens
(through the app menu's own Settings… item: SwiftUI's Settings window doesn't answer AppKit's
`showSettingsWindow:`). The open windows are stored as Core's `OpenFolders` in `UserDefaults`,
rebuilt from the windows on every change rather than kept as a second list; ⌘Q stops storing so
the windows come back, and closing the last window stores none. A restored selection whose
folders aren't read yet is `PaneContent.notReadYet`, not "removed". `Info.plist` claims
`public.folder` as an Alternate viewer, so Finder stays the default. Open Recent is AppKit's
recent list (`noteNewRecentDocumentURL`) drawn by a SwiftUI menu, since a SwiftUI app without
documents gets none. (Spec 001 US4, research R8.)

**2026-12-05 — The window's split is AppKit's `NSSplitViewController`.** SwiftUI's
`NavigationSplitView`, hosted in an `NSWindow`, ignored the remembered sidebar width and gave no
reliable way to read it: three workarounds failed in Ken's live review. `FolderSplitViewController`
hosts the sidebar and pane as split items, sets the width before the window shows, records the
sidebar's own width from `splitViewDidResizeSubviews` (the measure it sets, so it doesn't drift),
and follows the sidebar item's `isCollapsed`. The toolbar carries AppKit's Toggle Sidebar at the
sidebar's trailing edge, where macOS 26 puts it. Ken's bar: identical to the best Mac apps; when
SwiftUI fights standard behavior, use the AppKit component the system apps use.

**2026-12-05 — Window size, Open dialog, alerts held to the HIG.** A folder's first window comes
from Core's `InitialWindowFrame`: tall like a reading window, the sidebar plus a full text column
wide, centered (HIG Windows); a frame saved for the folder wins. File > Open… is modeless
(`begin`), as in Preview and TextEdit, so ⌘Tab back keeps it in front; it starts at the default
folder, else home (`OpenDialogStart`). Alert buttons name their result ("Open Settings"). The HIG
is saved as Markdown in `~/Notes/engineering/apple-hig/` by `scripts/hig-fetch`; UI decisions
cite it.

**2026-12-05 — The sidebar List keeps its own highlight, put back to the selection (#21).** A
constant selection binding threw the List's writes away. With a real ⌘-click the List toggles
its highlight after the row's tap is handled, so the highlight ended up the reverse of Core's
selection. Now `FolderWindowModel.highlightedPath` takes the List's write, then a task puts it
back to the selection once the event is done. Core still decides every click
(`Outline.clicked(_:state:holdingCommand:)`); synthetic clicks didn't reproduce the order, only
Ken's hand did.

**2026-12-05 — Distribution: a notarized `.dmg` on a GitHub Release (#19, #23).** Development
happens only on primo; other Macs get the installed app, never a dev checkout. Never Homebrew:
not a cask, not a tap, not a fallback (Ken, 2026-12-01). `scripts/release` builds, notarizes
and staples the app (so it opens offline), wraps it in a drag-to-Applications `.dmg` made with
`diskutil image` (`hdiutil create` is deprecated), notarizes and staples that, and attaches it to
a Release tagged `v<VERSION>`; `--dry-run` stops before the Release. Credentials stay in primo's
keychain, never in CI: the certificate, and the `apple-notary` notarytool profile, made from the
entries Get Clear already kept (Ken: shared; their move to a neutral name is get-clear#215). The
app icon: `AppIcon.svg` is the source, `scripts/make-icon` renders the committed `AppIcon.icns`,
and `build-app` only copies it.

**2026-12-05 — The app serves the page's files itself (#27).** The page used to load as a file
with WebKit's read access granted at `/`, but that grant stops at mount points: the theme
vanished when the app ran from the installer or a translocated copy, and a note's images
vanished for a folder on another volume. Now every file the page loads has a
`viewmaster-file:` address (Core's `PageAddress`: the mapping and each file's MIME type), and
`PageFileHandler` reads it in the app, off the main thread, so a not-yet-downloaded iCloud file
can't stall the window. The content policy allows only that scheme for disk files;
`LinkTarget` maps addresses back to files before deciding.

**2026-12-05 — The repo is public.** A Mac updating itself can't sign in to GitHub, so the
Release assets have to be public. Ken made the repo public after a credentials scan of its
history came up clean.

**2026-12-05 — Updates with Sparkle (spec 002, #25).** Sparkle (MIT), pinned `exact:` in `Package.swift`,
the standard Mac updater; its binary framework is the one exception to constitution V, approved
by Ken. It checks at launch, daily and from Viewmaster > Check for Updates…; asks the first
time, with "install automatically" offered; menu checks report failures, automatic ones stay
quiet. The feed is `appcast.xml`, an asset on each GitHub Release, reached through
`releases/latest/download/`. Every update is signed with an EdDSA key whose private half lives
only in primo's login keychain (Sparkle's `ed25519` account), backed up in `Secure
Documents.dmg`, never in CI or a repo; `SUPublicEDKey` in `Info.plist` is the public half.
`scripts/release` refuses to run without approved notes in
`Distribution/release-notes/<VERSION>.md` (Claude drafts them, user-facing; Ken approves by
merging) or when `VERSION` isn't newer than the last Release; it signs the stapled `.dmg`,
writes the feed through `viewmaster-release`, and after publishing reads the live feed back
until it lists the version. Notes render as GitHub Flavored Markdown so the update dialog
matches the Release page. Verified end to end on primo with a local feed (2026-12-05): install
and relaunch, up to date, failure messages, a wrong signature refused, a copy run from the
`.dmg` told to move to Applications.

**2026-12-08 — The sidebar is AppKit's `NSOutlineView` (spec 003, #75).** Replaces the SwiftUI
`List`, and with it the #21 highlight workaround: only Core sets the selection, and the outline's
own is vetoed. Row and icon sizes follow System Settings by themselves; the leading disclosure is
AppKit's. The opened folder is the group row heading the tree, which scrolls with it
(`floatsGroupRows` off, 2026-12-21: pinned, it stretched the title bar's area down past it).
Icons are system symbols per kind (`SidebarSymbol`), kept apart from `FileKind`, which says how a
file renders. The accent is the system's, or `Theme.accent` (the system's Red) under Multicolor.
The background is plain system glass; a wash of the page's color was tried and dropped (#78).

**2026-12-21 — The title bar is AppKit's, untouched (spec 003, #75).** The title is the name of what's
showing (`WindowTitle`; its path until 2026-12-25), the proxy icon that item. A long one shortens
at the end, as AppKit does it: reaching the middle meant hiding the native title, which loses the
proxy icon, or digging out a private view (Ken: "I want appkit as-is period, I don't want to hack
it"). The page runs under the bar and the web view keeps WebKit's own backing color, the page's,
so the bar takes it with no color of ours. Panes without a page keep the system's slightly lighter
bar.

**2026-12-21 — The place in the page is part of the window's state (spec 003, #75).**
`viewmaster.js` reports the scroll offset once scrolling stops; the coordinator tags it with the
document its page belongs to, so a late report can't land on the next note. `WindowState.place`
is optional, so state stored earlier still reads. A fresh page scrolls there before it's shown.
The place is only the open note's: moving to another clears it.

**2026-12-21 — New windows cascade; Settings' chooser is a sheet (spec 003, #75).** A folder with
no saved frame opens by AppKit's `cascadeTopLeft` from the window in front, stepping on while
another window is exactly there. Settings' folder chooser runs with `beginSheetModal`. SwiftUI's
`fileImporter` was the simpler route but needs `@State`, now a macro whose plugin comes only with
Xcode: with the Command Line Tools, `@State` can't be used anywhere in the app. (It can since 2027-01-01, #155:
Viewmaster is built with Xcode's tools. `PasswordView` uses it.)

**2026-12-23 — The find bar is our own, not `NSTextFinder` (spec 004, #71).** With a web view as its
client, Apple's bar counted matches but never highlighted or stepped through them while typing, and
it beeped. Ours is standard controls in an `NSSplitViewItemAccessoryViewController`. Core makes the
search a JavaScript pattern (`FindPattern`) and steps through the matches (`FindPosition`);
`find.js` finds it in the page's text and paints it with the CSS Custom Highlight API, which leaves
Apex's elements alone. In a page with very many matches only those around the screen are painted,
and again as it scrolls, so a million-character note keeps up with typing. The page starts below
the bar through `obscuredContentInsets`, measured from where the bar ends. With the bar closed, ⌘G
selects what it finds; when there's nothing, the bar opens to say so, since Find makes no sound.

**2026-12-23 — Menus are brought up to date before each ⌘ shortcut (#71).** SwiftUI hands menu
items their new state only when the menu opens, so a shortcut went by what was dimmed the last time
it did, and beeped. `MenuShortcuts` watches for ⌘ key presses in the app and asks each menu's
delegate to update first, as AppKit does when a menu opens. It covers every menu, not only Find.

**2026-12-25 — Text size is the page's base font size (spec 005, #72).** WebKit's `pageZoom` scales
images too, and it has no public text-only zoom. So `viewmaster.js` sets `--viewmaster-text-size` on
the root element, for the screen only, and everything else follows. That binds every theme (#35,
#61): text sizes are relative (`rem`, `em`, `%`), never points or pixels, or that text won't grow; a
test holds the bundled stylesheets to it. The page keeps the character at the top of the screen in
place, or Find's current match when it's on screen. The size is in `WindowState` beside the place,
and moving to another note clears both.

**2026-12-25 — The find bar is a toolbar item (#95).** Replaces the split view accessory under the
title bar, and with it the measuring that moved the page down through `obscuredContentInsets`: the
title bar keeps its height, so WebKit places the page itself. `FindBarController`'s item is always in
the toolbar and hidden except while finding. The toolbar puts it in the window a moment after it's
shown, so the field takes the keyboard in `viewDidAppear`. AppKit keeps room for the title, and a bar
that doesn't fit goes to the overflow menu, where it can't be typed in; so the field shrinks, and the
pane is never narrower than the title and bar need. (Replaced 2026-12-27, #126.)

**2026-12-25 — Links, and the app's own trail (spec 006, #40).** Everything the page tries to load but
the app's own page is a link, and Core's `LinkTarget` decides it from the address and what's on disk
(`FolderReader.facts`). What would run is told by the file's type, after symlinks and Finder aliases,
never by its "executable" permission. WebKit drops `file:` links without asking, so `viewmaster.js` passes
those on. Back and Forward are the app's (`Trail`), not WebKit's back list: every page loads from one
address, so WebKit can't tell them apart. The page is asked for its place as he leaves it, because the
last report can be 250 ms old, and a place is kept with its text size, since the same offset is other words
at another size. `PageNavigator` starts every page, after a relaunch too. A selected note the sidebar
hasn't listed yet is shown from disk.

**2026-12-25 — A path bar over a status bar (spec 006, #40).** One bar held both until Ken saw it: "I don't
want the path info to be hidden/overwritten by the link info." They're split view accessories at the bottom
of the pane, so AppKit draws one sheet of glass behind both and the page runs under them, as under the toolbar (Ken: "path bar/status bar have transparency in finder, like toolbar"). WebKit makes room
by itself only for the title bar, so `PaneView` hands the pane's safe area to the web view. WebKit also
colors only the toolbar's glass, so the bars lay `Theme.bottomBars` over theirs to match (Ken: "I want top
and bottom bars in vw to be consistent with each other"). The path is AppKit's `NSPathControl` with names
alone: with symbols it squeezed and skewed them. With the status bar hidden, nothing is said, broken links
included; that's Ken's exception to "no silent failures". (2026-12-27, #119: the status bar is on top now, the
path bar at the very bottom. 2027-01-01, #144: each bar has the separator along its top; they ran together before.)

**2026-12-25 — The app says which SDK it was built with (#93).** SwiftPM stamps an executable with the
deployment target (26.0) as its SDK, and AppKit keeps old behavior for old SDKs: in full screen it drew
the toolbar's background on the strip that holds the buttons, solid, instead of in the window over the
page. `scripts/build-app` stamps the real SDK with `vtool` before signing. `swift run` still has SwiftPM's
stamp, so judge looks only in the built app. A new SDK can change how AppKit draws the app: look it over
after updating Xcode.

**2026-12-26 — The Open dialog asks Core about each file (#37).** It takes notes as well as folders. As the
panel's delegate, the app dims whatever `OpenDialogChoice` has no window for, rather than giving the panel
a list of file types: one rule says what a note is, in the dialog, the sidebar and links. When Viewmaster
learns to show another kind of file, that rule grows and the dialog with it. The window a note opens comes
from `FileFacts.window`, which a link to a note outside the open folder uses too.

**2026-12-26 — One rule for which window shows a file (#106).** `OpenRequest` takes the window something
would get by itself and the folders open now, and answers with an open window or a new one. File > Open…,
files handed in while running and `LaunchPlan` at launch all go through it. A note shown in an open window
goes on its trail, so Back returns; one already showing keeps its place. `Info.plist` claims Markdown as an
Alternate viewer and imports its type, since macOS doesn't know every extension `FileKind` does.

**2026-12-26 — A file's window is its git project's (#113).** `FileFacts.window` roots it at the nearest
folder holding `.git`, else the direct parent as before, so the Open dialog, files handed in, launch and links
all follow. A link outside the open folder now goes through `OpenRequest` too, and reuses an open window. Every
git folder counts; Ken is trying that on `~/Notes` and `~/ai`, and it may change.

**2026-12-26 — Every text file is a page (spec 007, #57, #56).** Core turns each kind into a fragment for
the same `PageBuilder` page as a note, so find, text size, links and live update come along. `FileKind`
goes by known names, then extensions, never the Mac's own file types: they count RTF and HTML as text and
don't know `.resolved` or `.toml`. Only a file with neither is opened, when it's chosen, linked to or
offered in the Open dialog: a zero byte in its first 8 KB means it isn't text, a `#!` line names the
language, and the rest are shell (Ken). A link's kind is its target's. `FileFacts.shown` replaces "note", so links, the
Open dialog and `OpenRequest` all grew with it, and only what Viewmaster can't show can count as a program.

**2026-12-26 — Limits go by time, not kind (spec 007).** Measured in `specs/007-text-files/research.md` and
kept in `RenderLimits`. A short file is colored as its page loads. A long one shows plain first while
`color-worker.js` colors it beside the page; the page works out what putting the colors in would cost, since
that can't be interrupted, and gives up past 5 seconds. A table with too many cells and a note too long for Apex
show as text, with a `PageNote` saying why. The biggest files aren't read at all.

**2026-12-26 — The pane's content is made off the main thread (spec 007).** `PaneLoader` runs Core's
`SelectionPreview` in the background and drops an answer he's no longer waiting for; the old page stays until
the new one is ready, under a spinner after half a second. A page left while still busy would hold up the
next one in the same web view, so the next gets a new web view. Apex keeps shared state, so
`MarkdownRenderer` renders one note at a time. A page is a `PageID`, the item and its form, page or source: Show
Source is another document, with no place of its own. When a page's process dies while idle, macOS wanted
its memory and the page loads again; one that dies while busy would die again, so the window says so.

**2026-12-27 — An image file is a page too (spec 008, #115).** A `FileKind.picture` is an SVG, made from its text,
or a bitmap, which the page loads by its address: a photo is too big to hold in the page. The address carries when
the file was saved and its size, so a saved change is another page. Core opens each bitmap with ImageIO (`Bitmap`)
before making its page, because a page can't say what's wrong with an image. `PageFile` decides what's served:
WebKit can't draw `.icns`, so that becomes a PNG; and it takes over a second to draw a phone's JPEG, so on its own
page that's served as TIFF, which takes about 0.14 seconds. Any other image is served as it is, so GIFs still move.

**2026-12-27 — One set of size commands (spec 008).** `SizeCommand` names each View menu item for the page showing
and says what it does to the `WindowState`, or that it does nothing and is dimmed. A picture's `Zoom` isn't
a `TextSize`: a fitted photo can be a tenth of its full size, and fitting follows the window. ⌘+ steps from the
size drawn, which only the page knows, so `viewmaster.js` reports it. Full size is one image pixel to one screen
pixel. A place in a page (`PageOffset`) is now across as well as down.

**2026-12-27 — The find bar is in the status bar (#126).** Replaces the toolbar item (#95). The title bar had no
room for zoom buttons (#120) beside it in the narrowest window: measured, the toolbar's » button pushed the find
bar into the overflow menu. The status bar makes a new `FindBarController` each time finding starts, so its field takes the
keyboard as it appears. With the status bar hidden, `StatusBar.isShown` brings it back while finding. The controls
are AppKit's small size, 20 points in a bar of 24. The field keeps the Mac's focus ring, which is a close fit (Ken).

**2026-12-27 — The zoom buttons run `SizeCommand` (spec 009, #120).** `ZoomToolbarItem` is built as the arrows are
and asks its own window's model for each button's name, dimming and action, the same answers the View menu gets.
They're always in the toolbar, dimmed with nothing to zoom: controls don't come and go with other features (Ken).

**2026-12-27 — A sidebar heading has no `textField` (#130).** AppKit styles a group row's `textField` on every layout.
Styling it back made each layout ask for another, and a name too long for the sidebar crashed the app. The heading's
text is ours alone, styled once. The first test to open the app's own window found it.

**2026-12-27 — The app reaches the rest of the Mac through `Surroundings` and `OtherApps` (#128).**
Settings, Open Recent, the shared search text, dialogs, showing windows, and opening links or Finder
each go through one value the app is given, so a test hands over its own and never touches Ken's.
The menus are tested in the whole app: `TestApp` runs `ViewmasterApp.main()` inside the test process,
from the run loop, with one window. SwiftUI makes the app delegate itself, so a test hands
over its `Surroundings` through a task-local. An app runs once per process, so every test of it is in
`ViewmasterAppSpec` or an extension of it, which takes turns with the other window tests.

**2026-12-27 — The coverage threshold is for all the code (#128).** 98% of the lines of Core, the app, the release
tool and the page's scripts together, and since 2026-12-30 of each on its own: the total had hidden page scripts at
97.2%. Swift can't see JavaScript, so the app's tests load a
copy of the scripts that counts its own lines (`scripts/page-coverage`). Sparkle's updater is
one that's never started (`TestUpdater`), so no test shows its alerts or goes to the network. (Ken: "why are we only maintaining quality on a
subset of the code??")

**2026-12-27 — The window tests run in several processes (#128).** Tests that use a window take turns
(`OneAtATime`), since a process has one app, one mouse and one keyboard, so a single process used one core and most
of the time. `scripts/run-tests.py` runs the built test binary itself and splits the app's suites between processes;
`swift test` can't. It shows results as they come, stops a run that goes quiet and names the test it was on, and
fails a run in which any test didn't run. Every build counts coverage, so `scripts/test` and `scripts/coverage`
share one. (Ken: "tests can't take this long going forward".)

**2026-12-28 — App tests read the window, not the model (#128).** A test of something he'd see reads it off the
window: the find bar's count, the status bar's text (`TestWindow+Bars`), which bars are in sight (`NSWindow+Bars`),
the sidebar's width. The same tests against the model passed with the bar blank or the bar never hidden. A new or
rewritten test is run once against its behavior deliberately broken, in a separate worktree, and has to fail.

**2026-12-28 — Which bars show is a setting the app is handed (#128).** The menu items and the window's views take
`Surroundings.defaults` instead of reading the shared settings, so test processes no longer hide each other's bars.

**2026-12-28 — The sidebar's width is the divider's place (#128).** `setPosition` sets the divider; the sidebar
view's own width is 8 points less on macOS 26, so remembering that would shrink the sidebar with each launch.

**2026-12-28 — The status bar's text goes only when the page does (#128).** A folder's own page is made again
whenever anything in the folder changes, usually just as it was; the status bar went blank each time.

**2026-12-29 — A picture's own size is read once, before it's laid out (#128, #135).** Once an SVG has been laid out,
macOS 26 gives the size it got as its `naturalWidth`, so each zoom started from the last one and zooming in shrank it.
`viewmaster.js` remembers the first size it reads, and the stylesheet keeps the picture out of the page until it's drawn:
reading once wasn't enough, since the page could lay it out first, shrunk to fit. macOS 27 doesn't do this, so a test
makes the page do it.

**2026-12-29 — Task items have the Mac's own checkbox (#107).** It replaces one drawn by `viewmaster.css` to look like
Marked's (Ken: "turn them back on"). It stands where the bullet would, out of the line, so the text lines up with a
bullet's. The Mac would dim it, since it does nothing when clicked until checking one off works (#43), but a dimmed
check is hard to see at a glance. So `viewmaster.js` turns it on and ignores the click (Ken: "full strength checkboxes").

**2026-12-30 — The tree holds hidden items, and `Outline` leaves them out (#54).** So showing them reads only the hidden
folders, and a file that's merely hidden is never taken for deleted. The rest of the sidebar stays up while those are
read. Git's own folder is marked closed without being read, and `GitFiles` alone decides what's git's, for the sidebar,
links, the Open dialog and files handed in.

**2026-12-30 — A redraw keeps the sidebar's top row where it is (#54).** Rows that come or go above it, hidden ones or
files added on disk, no longer push the rest along.

**2026-12-30 — A dimmed name's text field stays enabled (#54).** In the sidebar AppKit draws a disabled field's text in
white, whatever color it has. VoiceOver is told separately that the row is dimmed.

**2026-12-30 — An HTML file loads at its own address (#112).** WebKit gives every local file an origin of its own, so a
page shows what's beside it, above it and on the web, but its script can read none of it. Viewmaster's file scheme, made
for the pages it writes, isn't there for it. `HostilePageSpec` tries each way of reading a file twice: in the app, and
with WebKit's protection off, where it has to work.

**2026-12-31 — Viewmaster blocks an HTML file's imports itself (#112).** WebKit on macOS 27.0.1 let a page's script
import the JSON file beside it as a module and read it, though 27.3 doesn't. `ScriptBlock` is a WebKit content rule
that loads nothing from disk as a script but `.js` and `.mjs`, and the page isn't loaded until it's in place. Cost: a
page whose script has another extension runs without it. `ScriptBlockSpec` tries it with WebKit's protection off, so
the block has to do the work alone.

**2026-12-30 — Viewmaster's scripts run where an HTML page can't see them (#112).** `page.js` is what suits any page,
split from `viewmaster.js`; with `find.js` it runs in a script world of its own, and so do the messages to the app.
Styles go in as adopted style sheets, so the page's own elements stay as they were.

**2026-12-30 — A page goes somewhere only at his click (#112).** `page.js` reports real clicks and key presses, and
`PageMove` follows a link only within a second of one; a page that moves by itself stays where it is. The click says
where the page was, for Back: by the time the page could be asked, WebKit has jumped.

**2026-12-30 — An HTML page has its own web view and its own zoom (#112).** Going to or from one takes a new web view,
so a stuck page can't hold up the next file. Its zoom is WebKit's, for the whole page, and kept apart from the text
size, which its source has.

**2026-12-30 — The tint asks what an empty page looks like (#112).** A page's computed `color-scheme` says "normal"
even when it has a dark look, so `page.js` reads the color an empty page would have (`Canvas`) instead. The tint goes
in only when that's white and neither the page nor its body has a background.

**2027-01-01 — A small visual change skips the full run (#146).** Ken, after a divider line waited on every test:
"yes for small visual changes that have nothing else changed with them". `VISUAL_TESTS` names the tests to run, and
`scripts/check-visual-change` refuses the push if any other kind of file changed. CI on `main` still runs everything.

**2027-01-01 — The window talks to a `ShownPage`, which can be a PDF (spec 012, #58).** Find, links, Back and zoom used
to run scripts in a web view. Now they ask `ShownPage`: `ShownWebPage` still runs the scripts, and `ShownPDF` works
Apple's PDF viewer. A place is a `PagePosition`, so many points down a page that scrolls or so far into a PDF's page,
and a place stored before still reads.

**2027-01-01 — Viewmaster finds text in a PDF itself (#58).** PDFKit's own search misses "Ken’s" when he types "Ken's".
`PDFSearch` reads the pages' text in the background, in a second copy of the document, and `FindPattern` matches it as
it does a note's. Only the pages in sight are highlighted: a search can have thousands of matches.

**2027-01-01 — A PDF acts only through `GuardedPDFView.perform` (#58).** PDFKit sends it every link, button and script,
and nothing happens unless Viewmaster does it: `PDFClick` lets links through and nothing else. On macOS 27.3 that
holds only if the view overrides `mouseDown`, even just to call `super`. Without it a click never reached `perform` in
a test. `HostilePDFSpec` clicks a script, a program and a Print button, and a plain link to show the click was real.

**2027-01-01 — The document tints its pages, not the view (#58).** PDFKit draws pages in pieces off the main thread,
which stops the app if the view, held to the main thread, draws the tint. `TintedPDFPage` can draw it there. It goes under what
the page draws, so pictures keep their colors; a page that paints its own white stays white. PDFKit makes its
thumbnails without it, so the strip has a tinted layer over it, pictures and all.

**2027-01-01 — A PDF's 100% is the size it prints (#58).** PDFKit's own 100% is one point to a screen point, which is a
different size on each screen. `PrintSize` works it out from how wide the screen says it is, again when the window
changes screens. A pinch becomes the window's zoom, so the menu and buttons step on from it.

**2027-01-01 — A PDF that can't be read keeps its last version for three seconds (#58).** Apps write a PDF in place, and
half of one is a broken one. `LastGoodPage` decides, and `PageKeeper` has the file tried again meanwhile.

**2027-01-01 — The scripts choose Xcode themselves (#155).** The Command Line Tools leave out what compiles `@State`
and what tells Shortcuts about an app's actions (#134). `scripts/xcode-tools` sets `DEVELOPER_DIR` for the run: the
Xcode the Mac is set to, or else the one in Applications, if it's new enough. `xcode-select -s` would have changed
Ken's other projects too. `swift build` typed by hand still uses whatever the Mac is set to.

**2027-01-01 — A weekly check for new versions (#123).** `scripts/check-versions` runs on GitHub every Monday and opens
an issue labeled `new version`, with the release notes, when Apex, Sparkle, Airbnb's style or highlight.js has one. It
only tells: a move is a change of its own, and for Apex every note is rendered both ways and compared. Dependabot was
passed over: it opens a pull request that changes the pin, can't follow highlight.js, which is a file in the repo, and
doesn't offer a release for a package pinned to a commit. A package added to `Package.swift` has to be named in the
script, or the run fails.

**2027-01-02 — highlight.js 11.13.0, from its own package (#166).** It came with Marked before, at 11.10.0. It knows
every language the old one did, and colors more: function calls in Swift and Python, a command's flags in a shell
script. A script inside a YAML file is one color throughout, where it used to change at a blank line. The colors
themselves are the same, so the two theme files stay.

**2027-01-02 — A beta is a plain version below 1.0.0 (#170).** `AppVersion.releaseName` adds "beta" to the release's
title; `VERSION`, the tag and the feed keep the number alone, which is what Sparkle compares. Releases are never marked
as pre-releases on GitHub: `releases/latest/` skips those, and that's where installed copies look for the feed.

**2027-01-02 — A CI run that never got a Mac starts again by itself (#172).** GitHub's macOS 27 machines are few, and it
fails a job that has waited about 15 minutes for one. `.github/workflows/retry.yml` runs `scripts/retry-ci` after a
failed run: it reruns one whose jobs have no steps, while its commit is still its branch's newest, up to a limit. A run
that began and failed is never retried. It waits for the rerun itself, since a rerun made with GitHub's own token may
not start another workflow.

---

## Improvement backlog

- **Moving the Airbnb pin.** Raise the version in `Package.swift` deliberately, run
  `swift package resolve`, then `./scripts/format` and review the diff as
  its own commit.
