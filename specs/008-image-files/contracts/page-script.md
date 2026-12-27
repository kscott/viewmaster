# Contract: the page's scripts

Adds to [spec 007's](../../007-text-files/contracts/page-script.md). Core decides the zoom; the script draws it.

## Markup from Core

| Markup | Meaning |
|---|---|
| `<img class="viewmaster-picture">` | A picture, SVG or bitmap |
| `data-pixels` on the same element | A bitmap: full size is one image pixel to one screen pixel |

## `viewmaster.js`

- `viewmaster.setZoom(zoom)`: draws the picture at `automatic`, `fit` or a percentage, keeping the middle of what's
  on screen in the middle. Gives back how far down and across the page is.
- `viewmaster.start(…)` also takes the zoom and how far across.
- Posts `viewmasterPicture` with the percentage the picture is drawn at, when it's first drawn and whenever that
  changes: a zoom, a resized window, another screen, a saved change.
- `viewmasterScroll` and `viewmaster.place()` also say how far across.
- The zoom is kept on the page, not the picture, so a live update keeps it and the place.
- New calls pass their arguments; none are written into the script's text.

## `viewmaster.css`

- In dark mode a picture has a pale backing, exactly its own size, so a photo covers it. Images in notes don't.
- A picture larger than the window scrolls the page itself, both ways.
