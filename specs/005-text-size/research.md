# Research: text size (spec 005, #72)

## The trial, 2026-12-25

A throwaway build that sets the page's base font size (never merged), pressed its own keys and
measured two notes: one of a million characters, and a short one with a wide image, a long address,
nested lists, a table and code.

| Question | Result |
|---|---|
| ⌘+ with and without Shift | Both work, and so does the keypad's +, from the sidebar, the page and the find bar. A SwiftUI menu item with `+` is enough; no hidden second item. |
| The place holds | Yes, within a point or so, from 50% to 300% and back, by following the character at the top of the screen. One exception, below. |
| Find's highlights | They stay on the right words at every size. |
| Speed, a million characters | About 20 ms to lay the page out again; on screen in about 33 ms. |
| Images | Exactly the same width at every size, once the page's side margins are fixed in points. |

**The exception.** In the first run three changes of size out of 36 in the long note lost their scroll, all
in one series near the top of the note; the next change usually put it right. It never came back:
224 more tries, 144 of them at that spot with the same timing, missed none. The cause isn't known.
A recheck on the next frames was tried and does no harm, but with nothing left to catch, it isn't
proven either.

## Decisions

- **The page's base font size, in CSS, for the screen only.** WebKit's `pageZoom` scales images, and
  it has no public text-only zoom.
- **The place is held by the character at the top of the screen,** kept until Ken scrolls, so
  pressing ⌘+ several times doesn't drift. With the recheck, because of the exception above.
- **With a match showing in Find, hold the match instead.** Holding the top line pushed the current
  match off the screen at 200% in the long note.
- **The page's side margins become fixed**, at today's width.
- **Long addresses wrap.** In the narrowest pane a long address already runs past the edge at the
  normal size, and further as text grows. Letting it break fixes that at the normal size.
- **The biggest size: 200%, to be judged live.** It reads well in the narrowest pane. At 300% an
  ordinary word in a heading no longer fits there and breaks in the middle, and something still runs
  off sideways. 200% meets SC-003.

## The finished build, 2026-12-25

The real feature, driven by its own key presses on the million-character note:

- **Speed:** on screen in 23 to 54 ms, under the 100 ms goal.
- **The place:** held on all 60 presses, never more than 1 point off, including at the spot near the
  top where the trial's first run lost it.

## Noticed, not part of this

- A task list straight after a bulleted list draws each checkbox on a line above its text. Seen at
  the normal size; not checked against Marked.
- New View menu items have to go inside the group that replaces the sidebar's; one placed before it
  doesn't appear.
