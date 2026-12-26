# Contract: the page's script

Additions to `viewmaster.js`. New calls pass their arguments through `callAsyncJavaScript`, as `FindScript`
does.

| The app calls | Does |
|---|---|
| `viewmaster.place()` | Answers how far down the page is now |
| `viewmaster.start({ offset, size })` | Lets go of any held text, sets `size`, scrolls to `offset`, then goes to normal size keeping the text at the top. Answers the new offset |
| `viewmaster.start({ heading })` | Scrolls to the heading; the top if it isn't there. Answers whether it was |
| `viewmaster.start({})` | Scrolls to the top |

| The page posts | When |
|---|---|
| `viewmasterLink { href }` | The pointer is on a link; `href` null when it leaves. Not repeated for the same link |
| `viewmasterFileLink { href }` | A `file:` link was clicked, which WebKit would drop |

- Every other click still arrives through WebKit's own navigation, so there's one place that decides.
- A page starts before it's shown, so it isn't seen to jump.
- Replacing the page's body (`viewmaster.update`) clears what the pointer was on.
