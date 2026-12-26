# Page script: text size

## `viewmaster.setTextSize(percent)`

In `viewmaster.js`. Sets the page's base font size and holds the reading place. Returns the new
scroll offset, which the app stores with the size.

- **The size** goes on the page's root as a CSS variable. `viewmaster.css` uses it for the screen
  only, so printing is untouched.
- **What's held still:** Find's current match if it's on screen; otherwise the character at the top
  of the screen. At the very top of the page it stays at the top.
- **Pressing again** holds the same character until Ken scrolls, so repeated presses don't drift.
- **A recheck** over the next frames scrolls again if the place was lost (research, "The exception").
- It knows no steps or limits; those are Core's.
- Setting the size again after an in-place update isn't needed: the update replaces only what's
  inside `#wrapper`.

## `viewmasterFind.currentOnScreen()`

In `find.js`. The current match's range if any of it is on screen, otherwise null.

## Styles, in `viewmaster.css`

- The root's font size, from the variable, on screen only.
- `#wrapper`'s side margins fixed at today's width, so images don't shrink as text grows.
- Long unbroken words and addresses wrap.
