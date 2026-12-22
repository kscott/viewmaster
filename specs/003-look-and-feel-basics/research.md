# Research: Look and feel, the basics

Decisions behind [plan.md](plan.md). Each gives what was chosen, why, and what was turned down.
Line numbers are as of `d2064ed`.

## R1. The sidebar becomes AppKit's `NSOutlineView`

**Decision.** Replace the SwiftUI `List(.sidebar)` (`SidebarView.swift`) with an
`NSOutlineView` in source-list style, `rowSizeStyle = .default`, hosted in the existing sidebar
`NSSplitViewItem` (`FolderSplitViewController.swift:29`). Core's `Outline` keeps every decision;
the outline view is told what to show and hands clicks, disclosure and keys back.

**Why.**
- FR-001: with `.default` row size, a source-list outline follows System Settings > Appearance >
  Sidebar icon size by itself; the List is hand-sized (`SidebarLayout`, a 16 pt icon frame,
  fixed marker fonts).
- FR-004: the outline view's own disclosure triangle sits at the leading edge and is a separate
  click from the row. The List has no disclosure we control, so the chevron would be another
  hand-drawn hit target.
- #21: the List writes its own highlight on ⌘-click, which forced the `highlightedPath`
  put-back (`FolderWindowModel.swift:31-84`). An outline view's selection is set by us and
  vetoed through its delegate, so the workaround and its comment go away.
- Ken's bar (decision log 2026-12-05): when SwiftUI fights standard behavior, use the AppKit
  component. The backlog entry (`ARCHITECTURE.md:244-250`) asked for this to be weighed here.

**How the tree maps.** Core still produces flat `OutlineRow`s; a new Core function gives the
outline view each level's children (`Outline.children(of:in:rows:)`, contracts), so the data
source asks Core instead of rebuilding the tree. Expansion is Core's: the delegate's
`shouldExpandItem`/`shouldCollapseItem` route to `Outline.toggled`, return false, and the view
expands and collapses to match `state.expanded` after Core answers.

**Markers.** The padlock and U-turn stay at the row's trailing edge, in the cell beside the
name (Ken, 2026-12-08, at the first live look: the plan had moved them into the disclosure's
place, reading `docs/spec.md:34`'s "where the chevron would be" literally after the chevron moved
leading). The link badge stays on the icon.

**Rejected.** Keeping the List and hand-building the leading chevron, row metrics and icon
scaling: three re-implementations of what the outline view does natively, and #21 stays.

## R2. The folder row

**Decision.** `Outline.rows` emits a folder row first (a new `OutlineRow.Content.folder`), then
the tree at depth 0, unindented under it (A2). The app draws a separator below it; the separator
is layout, so it isn't a Core row. The folder row's id maps to `selection == nil` both ways.

**Keys and clicks (Core).** Clicking the folder row selects nil. ⌘-click on it does nothing (it
can't be deselected). Up from the first tree row selects the folder row; up from the folder row
stays. Down from the folder row selects the first tree row. Left on a depth-0 row that isn't
open selects the folder row, its parent. Today up with nothing selected selects the last row
(`Outline.swift:66`, `OutlineSpec.swift:217`); that test changes.

## R3. The window title

**Decision.** `WindowTitle.text(root:selection:)` in Core: the opened folder's name, then each
folder down to the selection, then the selection's name with its extension, joined with ` › `;
the folder's name alone for nil. It's computed from the two URLs, not the tree.

**App.** `FolderWindowController` observes the model's title (`withObservationTracking`) and
sets `window.title`, which keeps the Window menu and Mission Control right. AppKit truncates a
long window title at the end, not the middle: if the live check confirms that, the visible title
is a toolbar item holding a label with middle truncation, and `window.title` stays the full
text for the Window menu. Settled at the first live check, not guessed.

**Settled 2026-12-21: AppKit's title as it is.** A test window built like ours confirmed that the
title truncates at the end. Both ways to the middle were turned down (Ken: "I want appkit as-is
period, I don't want to hack it"): our own label needs `titleVisibility = .hidden`, which removes
the proxy icon; setting `lineBreakMode` on AppKit's title field means digging a private view out
of the title bar. The file selected in the sidebar fills the name back in.

**`representedURL`** follows what's showing (the file, or the folder for nil), so the proxy icon
and ⌘-click path menu match the title.

## R4. Sidebar symbols

**Decision.** `SidebarSymbol.name(for:)` in Core maps an item to a system symbol name: `folder`
for folders; by extension, `doc.text` for Markdown, `doc.plaintext` for text, `tablecells` for
CSV, TSV and spreadsheets, `photo` for images, `doc.richtext` for PDF and word-processing
documents, `curlybraces` for JSON and other code, `doc.zipper` for archives, `play.rectangle` for
video, `waveform` for audio; `doc` for anything else. The app draws `NSImage(systemSymbolName:)`
tinted with the accent (R6).

**Separate from `FileKind`.** `FileKind` says how a file renders (`.other` covers images, `.xlsx`
and `.txt` alike); the symbol says what it is. They look alike and mean different things, so they
stay apart, each with a comment saying so. Growing `FileKind` would change `SelectionPreview`
and Quick Look routing, out of scope.

## R5. Tinted glass

**Decision.** The sidebar stays the system's glass (the sidebar split item), with a wash of the
page's color over it: the outline view's background is clear, and a view behind it fills with
the theme's page color at the theme's sidebar tint strength. Starting strength 50%, the value
Ken liked in the demo; tuned in the live review.

**The page color in Swift.** `Theme` gains the page's background color, light and dark, beside
its stylesheet names. The same colors are in the stylesheet; that's a duplication with a written
reason (Swift can't read CSS at draw time), held honest by a `ThemeSpec` test that reads the
bundled stylesheet and checks the two agree.

**Rejected.** A page-colored opaque sidebar (Ken chose glass) and plain glass (clashes with a
tinted page). macOS 26's glass tint API (`NSGlassEffectView.tintColor`) tints the glass itself;
the sidebar's glass belongs to the split item, not to a glass view of ours, so the wash is the
reachable route. If the live review shows the wash reads wrong, the fallback is a glass view of
our own behind the outline with `tintColor`.

**Superseded, 2026-12-08.** Built and seen live, the wash "just looks like a lighter version of
the main window color": the glass has nothing behind it, so tinting it toward the page only
lightens it, and the wash hid the system's Liquid Glass setting (which, Ken checked, doesn't
visibly change Finder's sidebar either). The wash, `Theme`'s page colors and tint, and the
stylesheet check came out. The sidebar is plain system glass. The route that would work is the
page running under a floating sidebar (`automaticallyAdjustsSafeAreaInsets`,
`NSBackgroundExtensionView`); a first try put the page inside the title bar's safe area too, so
it's #78, not part of this feature.

## R6. Viewmaster's accent color

**Decision.** `Theme` carries Viewmaster's accent (starting value the icon's deep red,
`#7a0c12`; Ken picks in the live review. Picked 2026-12-08: the system's Red accent, `#e0383e`
light and `#ff5257` dark, measured from `controlAccentColor`). Sidebar symbols use the system accent, except under
Multicolor, where they use Viewmaster's.

**Open for implement.** An app declares its accent with `NSAccentColorName` and an asset
catalog, and SwiftPM with the Command Line Tools has no `actool`. Two routes, tried in order:
1. Detect Multicolor (the global `AppleAccentColor` default is absent) and use `Theme`'s accent
   there; `NSColor.controlAccentColor` otherwise.
2. A prebuilt `Assets.car` committed beside `AppIcon.icns` and copied by `scripts/build-app`.
Route 1 needs no build change and is tried first.

## R7. Scroll restored on relaunch

**Decision.** The page reports its scroll offset through a `WKScriptMessageHandler`
(`viewmasterScroll`), debounced in `viewmaster.js` to one message per quarter second after
scrolling stops. The model records it in `WindowState.place`, an optional `PagePlace` (the file
and its offset). On a fresh load (a new `documentID`, never an in-place update, which already
keeps the scroll) Core's `PagePlace.offset(for:)` says whether to restore: only when the place
is for the file being shown. The page scrolls there after `didFinish`; the browser clamps an
offset past the end, so a shrunk note lands at its bottom.

**Codable.** `place` is optional and `WindowState` gains no other stored field, so state stored
by the current version still decodes. A test decodes the current shape.

**⌘Q.** The debounce can drop the last quarter second; acceptable. Stores stop at
`isTerminating` (`AppDelegate.swift:209`); the last debounced message lands before that in any
normal quit.

## R8. Settings

**Decision.** `.formStyle(.grouped)`, 480 wide and as tall as its content: sized to its content
both ways, the window would change width with the folder's path. A long path shortens in the
middle. The folder chooser runs with `beginSheetModal(for:)` on the Settings window (FR-016), the
key window once its button is clicked.

**Rejected, 2026-12-21.** SwiftUI's `fileImporter`, which attaches to its own window: it needs
`@State`, now a macro whose plugin ships only with Xcode, not the Command Line Tools.

## R9. New windows cascade

**Decision.** A new folder window, with no saved frame, opens with AppKit's own
`cascadeTopLeft(from:)` from the window in front, as Finder's do. The first window still takes
`InitialWindowFrame`'s centered reading frame. AppKit's cascade is the standard behavior
(constitution IV); the decision of *when* is the controller's single condition, not logic worth
moving to Core.

**Built, 2026-12-21.** It steps on while another window is exactly there: cascading from an older
window brought to the front would otherwise land on the one opened after it. A folder already open
in another window cascades too, since its saved frame is taken.

## R10. Where the toolbar meets the content

**Decision.** Checked live against Finder, Mail and Notes on macOS 26. Starting point:
`titlebarSeparatorStyle = .automatic` with the scroll edge effect the system draws for a full
size content view, no hairline of our own. Adjusted only if the side-by-side shows a difference.

**The bar takes the page's color, 2026-12-21.** The page stopped below the title bar, so the bar
showed the window's gray. Now the web view runs under it (`ignoresSafeArea(edges: .top)`); WebKit
takes the bar's height from the safe area as its `obscuredContentInsets`, so nothing starts
hidden. `underPageBackgroundColor` is left at WebKit's default, the page's own color: set to
the window's gray, as it was, it painted the bar gray. The line under the bar is the system's;
`titlebarSeparatorStyle = .none` on the window and split items doesn't remove it.
