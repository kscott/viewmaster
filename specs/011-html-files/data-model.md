# Data model: HTML files

## PageContents (new, Core)

What a page is made of, in place of `RenderedPage`'s `html` and `fragment`.

| Case | Holds |
|---|---|
| `built` | The whole document, and the fragment that updates it in place |
| `file` | The file's version, so a saved change is a different page, and the script Viewmaster adds beside it |

From the page showing to the next one: nothing to do, update in place, or load. A `file` page is always loaded again,
and any change of document or between the two cases is a load.

## FileKind

- `webPage`: `.html`, `.htm`, `.xhtml`. Shown; its source is text.

## PageMove (new, Core)

Whether a page may go where it's going.

| Input | Meaning |
|---|---|
| Address | Where to |
| Is it the page's own address | With or without `#…` |
| Is it in a frame | A frame inside the page |
| Is it his doing | `PageAction`: a click or key press within the last second, or the link he opened a menu on. Reported by our script, trusted events only |

| Answer | When |
|---|---|
| Go ahead | The page itself, or a frame |
| Jump | A `#` place in the page, at his click: goes ahead, and Back returns |
| Follow as a link | Anything else, just after his click |
| Refuse | Everything else |

## PageSizing

- `page`: the whole page zooms. Zoom In, Zoom Out and Actual Size; Zoom to Fit is dimmed.

## WindowState and Trail.Stop

- `pageZoom`: optional, the steps `TextSize` has. Kept apart from `textSize`, so the source has its own size. State
  stored earlier still reads.

## FolderLanding

- The landing file comes with its kind. Order: `README.md`, `index.md`, `index.html`, `index.htm`; Markdown always
  first.

## Theme

- `tint.css`: a solid color, the one the picture backing comes out as on the dark page.
