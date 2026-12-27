# Research: zoom buttons in the toolbar (spec 009, #120)

## The trial, 2026-12-27

A throwaway app with the folder window's toolbar, stamped with the real SDK, in a window nobody could see. Its page
column went from 760 points down to 520 with the find bar open and the longest count showing, "9999 of 9999".

| Question | Result |
|---|---|
| Does the find bar fit today, without the buttons? | Yes, down to a column of about 540. The narrowest allowed is 560. |
| Does it fit with the buttons beside it? | Yes, from a column of about 620. |
| And when the buttons collapse into the » menu? | At 600, yes. At 580 and narrower, no: » takes room itself, and the find bar goes into the menu too, where it can't be typed in. |
| With the sidebar hidden | The same, further up: it fits at 760 and not at 700. The narrowest window is 750. |
| Do the buttons fit while not finding? | Yes, at 560, with no » button. |
| How big are they? | 74 points wide; the arrows are 73. |
| Does a click in a window behind another one count? | AppKit says the control takes it. To be seen in the built app. |

## Decisions

- **Find moves to the status bar** (Ken, #126), so the toolbar has room for the buttons in every window.
  - *Turned down by Ken: buttons that step aside while finding*, and *a wider narrowest window*.
  - *Rejected: the » menu.* It hides the find bar in a narrow window.
- **The same control as the arrows,** a segmented control in a toolbar item, observed the same way. AppKit's own item
  group came out about as wide and makes its own » menu, but nothing overflows now, and two neighbors built two ways
  need a reason.
- **No shared type with the arrows.** The arrows' names never change and these do. What's left in common is a few lines.
- **Nothing new in Core.** `SizeCommand` and the window's model answer everything.
