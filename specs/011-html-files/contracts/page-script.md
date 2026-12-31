# Page script: HTML files

`viewmaster.js` is split. `page.js` holds what suits any page; the rest stays for Viewmaster's own pages.

| `page.js` | Does |
|---|---|
| `place()`, `start(place)` | Where he is, and going back there |
| Links pointed at, clicks and key presses | Reported, trusted events only |
| Selection, scrolling stopped | Reported, as now |
| `ready` | The page can be seen: its own content is in, whatever the web is still sending |
| `tint(color)` | The dark backing, when the page has none of its own |

- On an HTML page, `page.js` and `find.js` run in Viewmaster's own script world. The page can't see them.
- On Viewmaster's own pages they load as they do now.
- `find.js` forgets its index of the text when the page changes itself.
- Find's highlight colors move to a file of their own, used by both.
- Everything a page reports is checked by the app before it's used.
