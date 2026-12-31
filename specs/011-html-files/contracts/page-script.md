# Page script: HTML files

`viewmaster.js` is split. `page.js` holds what suits any page; the rest stays for Viewmaster's own pages.

| `page.js` | Does |
|---|---|
| `place()`, `start(place)` | Where he is, and going back there |
| Links pointed at, scrolling stopped | Reported, as now |
| Clicks and key presses | Reported with where the page was, trusted events only |
| Clicks on `file:` links | Reported: WebKit never asks about one to a file that isn't there |
| `begin(findStyles, tintStyles)` | On an HTML file: adds the styles, and reports that the page can be seen once its own content is in, whatever the web is still sending. Keeps the tint on while it's dark and the page has no background of its own |

- On an HTML page, `page.js` and `find.js` run in Viewmaster's own script world. The page can't see them.
- On Viewmaster's own pages they load as they do now.
- `find.js` reports selection, as now. `viewmasterFind.watch()` has it forget its index of the text when the page
  changes itself, and while matches are marked, has the app look again at most twice a second.
- Find's highlight colors move to a file of their own, used by both.
- Everything a page reports is checked by the app before it's used.
