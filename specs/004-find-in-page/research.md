# Research: find in the page (spec 004, #71)

From a throwaway trial build (2026-12-23), used by Ken and by a silent scripted check, on macOS
27.3.1. None of its code is in the repo.

## R1: Our own bar, not `NSTextFinder`

**Decision:** a bar made of `NSSearchField`, a label, `NSSegmentedControl` and `NSButton`.

**Why:** `NSTextFinder` with `WKWebView` as its client showed its bar and counted matches. With
search-as-you-type on, Next never moved the page and nothing was highlighted; Ken saw the same by
hand. It also stretched across the pane, and beeped.

**Caveat:** with search-as-you-type off, Next did move the page once, and then a bug of the trial's
own closed the bar (R6). That mode wasn't taken further: it gives no matches while typing.

**Also considered:** `WKWebView.find`, which finds one match at a time and gives no count.

## R2: The page highlights with the CSS Custom Highlight API

**Decision:** two named highlights, one for every match and one for the current match, colored in
`viewmaster.css`.

**Why:** it paints over text ranges without touching the page's elements, so nothing Apex produced
changes and closing the bar leaves nothing behind. A match across formatting (`view**master**`)
works.

**Note:** WebKit ignores the `background` shorthand in `::highlight()`; it has to be
`background-color`.

## R3: The bar's place

**Decision:** an `NSSplitViewItemAccessoryViewController` at the top of the pane, hidden while
closed, its controls held to the right. While it's open the web view's `obscuredContentInsets.top` is
the title bar's height plus the bar's, set again on layout, so entering full screen is covered.

**Why:** AppKit's own place for it; the title bar keeps the page's color.

**Measure, don't assume:** AppKit insets the accessory's view, so the bar takes more room than its own
height. The trial used its height, and a picture of the window showed the controls sitting on the
line where the page starts. Take the inset from where the bar ends in the window, with even space
above and below the controls.

**Trap:** the trial crashed when a bar held by constraints was removed from its accessory. Hide the
accessory; don't remove the bar's view.

## R4: Speed in long notes

**Decision:** build an index of the page's text once (when the bar opens, and after an update) and
search that. Match positions are found in one pass, and ranges are `StaticRange`.

Measured on a page of a million characters:

| | Trial's first script | With an index and one pass |
|---|---|---|
| Building the index | each keystroke | 7 ms, once |
| Finding "n" (64,000 matches) | 3.9 s, all in | 10 ms |
| Marking those matches | included above | 1.2 s |
| Finding "needle" (8,000 matches) | 0.5 s, all in | 3 ms, plus 29 ms to mark |

**As built:** batches weren't needed. Matches are kept as plain positions, and ranges are made only
for those around the screen, which are marked again as the page scrolls. Measured in the whole app,
from keystroke to answer, on a page of a million characters:

| Typed | Matches | Answered in |
|---|---|---|
| "needle" | 21,900 | 43 ms |
| "ne" | 58,400 | 55 ms |
| "e" | 146,000 | 74 ms |
| "n", the first search, which also builds the index | 146,001 | 93 ms |

Words meet the plan's 50 ms, near enough; a single letter doesn't. The search field itself is held
up for 2 ms at most, so typing never waits.

## R5: Options as a pattern

**Decision:** Core builds a regular expression source and flags; the page runs it. The text is
escaped, so what he types is looked for as typed. Starts With means no letter, digit or underscore
before the match; Full Word, none on either side. Letters are Unicode letters, so accents count.

**Why:** the rule is Core's and can be tested there: the specs run the
pattern in JavaScriptCore, the engine the page uses. Foundation's escaping isn't used: JavaScript's
Unicode mode refuses some of what it escapes.

**Left out:** Insert Pattern, which Apple's bar also has. Ken's "etc." may have meant it; not asked
for by name.

## R6: What closes the bar

**Decision:** compare which document is showing with the one before; close only when it differs or
there's no page.

**Why:** the trial closed the bar on any change to the window's state. Each scroll is saved as
Ken's place, so stepping to a match closed the bar.

## R7: Checking the app part

**Decision:** before each live review, run the built app through the find steps in a fully
transparent window, silently, with real mouse events for the arrows.

**Why:** checking the bar apart from the rest of the app missed R6. Whether this check becomes a
script in the repo is for `/speckit-tasks`.

## R8: Sharing the search text

**Decision:** `NSPasteboard(name: .find)`, written as he types and by ⌘E, read when the bar opens and
by ⌘G. An open bar isn't changed by it (FR-008).

## R9: Recent searches

**Decision:** Core keeps the list and the search field shows it; AppKit's own adding is overridden,
since it listed the same search more than once. A search is added when he presses Return, uses an
arrow, or picks it from the menu. Searches that differ only in case count as the same, and the
latest spelling is the one listed.

## R10: What can be dimmed

**Decision:** Find…, Next and Previous dim when the pane shows no page; Next and Previous also with no
search text. Use Selection for Find and Jump to Selection dim with nothing selected on the page. The
page script reports when its selection comes or goes.
