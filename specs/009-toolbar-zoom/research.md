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

- **The buttons step aside while finding.** The find bar opens where they were, and they come back when it closes. ⌘+
  and ⌘− still work meanwhile. **This changes what was settled** (collapse into the » menu), because that hides the find
  bar in a narrow window. It needs Ken's yes.
  - *Rejected: a wider narrowest window*, by about 60 points. It lasts, and the find bar may move anyway (Ken,
    2026-12-27, #41).
  - *Rejected: a narrower find field.* It's already at 80 points, and there isn't enough to take.
  - *Rejected: stepping aside only when it's too narrow.* The app would have to work out what the toolbar already
    works out, and the buttons would come and go as the window is resized.
- **The same control as the arrows,** a segmented control in a toolbar item, observed the same way. AppKit's own item
  group came out about as wide and makes its own » menu, but nothing overflows now, and two neighbors built two ways
  need a reason.
- **No shared type with the arrows.** The arrows' names never change and these do. What's left in common is a few lines.
- **Nothing new in Core.** `SizeCommand` and the window's model answer everything.
