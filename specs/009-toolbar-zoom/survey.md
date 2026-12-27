# Survey: Zoom buttons in the toolbar

**Date**: 2026-12-27 | **Spec**: [spec.md](spec.md)

**In short:** Core already decides everything the buttons need. The work is one new App file and its place in the
toolbar. The one real risk is room for the find bar in the narrowest window, which only a trial build can settle.

## What exists

- **The commands.** `SizeCommand.step(.smaller)` and `.step(.bigger)` are the buttons. `title(for:)` gives the wording
  FR-005 asks for, and `applied(to:sizing:drawnPercent:)` is nil when a command would do nothing: the dimming rule.
- **Each window's answers.** `FolderWindowModel` has `sizing`, `canResize(_:)` and `resize(_:)`. They already cover a
  picture still loading, a page that isn't yet the file picked, and a file with no page. All of it is observed, so
  the buttons can redraw when any of it changes.
- **The pattern.** `TrailToolbarItem` holds the Back and Forward arrows: a segmented control in a toolbar item, dimmed
  by observing the model. Its comment records that a toolbar item group draws the same control wider than Finder's.
- **The order things overflow.** The arrows and the find bar have high priority, so an item at the standard priority
  goes to the » menu first.

## Where it lands

- A new `ZoomToolbarItem.swift` beside `TrailToolbarItem.swift`. It takes its own window's model, not the front window's
  as the menus do.
- `FolderWindowController`: the item goes between the last flexible space and the find bar, and in the list the toolbar
  looks items up in. Left out of that list, it never shows and nothing says why.

## What the planner needs to know

- **The names change with the page**, unlike the arrows'. Tips and VoiceOver names have to be set again each time.
- **The » menu needs its own version of the buttons.** From AppKit's header: an item made from a view gets one menu
  entry with its label and nothing to do. It needs an entry with both commands under it, titled and dimmed as the menu
  opens.
- **Dimming and wording stay in Core.** Nothing in the App should ask whether the page is a picture.

## Risks

- **The » button takes room too.** The narrowest pane, 560 points, was measured with the arrows, the title and the find
  bar, and no » button. If » needs more than there is to spare, the find bar goes into the menu as well, where it can't
  be typed in, and ⌘F seems dead. To measure in a trial build: the pane at 560 with the sidebar showing, the window at
  750 without it, and a wide window with the sidebar dragged until the pane is 560. If it doesn't fit, the find field
  can go narrower or the narrowest window can get wider.
- **Quick double-clicks on a picture.** A step starts from the size the page last reported, so a second click might be
  lost. ⌘+ would do the same.
- **A window behind another.** Whether one click acts, or only brings the window forward, has to be seen.

## Tests and documents

- The App has no test target, so the buttons, the » menu and the fit are checked in the built app. `SizeCommandSpec` is
  extended only if Core changes; it could state directly that a page at its limit dims the command.
- `ARCHITECTURE.md`: the App's row in the module table and a decision log entry. `docs/spec.md`: the text size and
  images bullets.

## Open questions it touches

- #39 leans toward nothing in the window moving by itself. Collapsing into the » menu is the Mac's own behavior and Ken
  has settled it for these buttons; it doesn't settle #39.
- #79 is about controls in the title bar, which this partly answers.

## Considered and left alone

- One shared type for the arrows and these buttons. They're alike, but the arrows' names never change and they never
  overflow. The plan should compare the two once written and share only what is truly the same.
