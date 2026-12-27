# Data model: Image files

## FileKind

- `picture` says which sort: `svg`, made from its text and with a source to show, or `bitmap`.
- `bitmap`: `.png`, `.jpg`, `.jpeg`, `.heic`, `.gif`, `.tif`, `.tiff`, `.webp`, `.bmp`, `.icns`, in any capitals.
- Two questions in place of one: whether Viewmaster shows it, which links, File > Open… and handed-in files go by;
  and whether it's made from its text.

## PictureZoom

How large a picture is drawn. It belongs to the picture showing.

| Value | Drawn |
|---|---|
| `automatic` | At its own size, or shrunk to fit. How every picture opens |
| `fit` | As large as fits the window, a small one enlarged. Follows the window |
| `percent` | That percentage of full size |

| Command | Bitmap | SVG |
|---|---|---|
| Actual Size (⌘0) | `percent` 100 | `fit` |
| Zoom to Fit (⌘9) | `fit` | `fit` |
| Zoom in or out (⌘+, ⌘−) | The next step from the size it's drawn at | The same |

- Steps go up and down by a quarter of the current size, and stop at 100 on the way past. They run from 1 to 1600
  percent. At either end that item is dimmed.
- Actual Size and Zoom to Fit are dimmed when the picture is already that way.
- A stored zoom that can't be read is `automatic`; it never fails, or every remembered window would go with it.

## What ⌘+ changes

`RenderedPage` says it: the text's size, or a picture's zoom. It replaces the yes or no about having text. HTML files
(#112) will add the whole page.

## Where he was

- `WindowState` gains the zoom, in a field of its own. Another selection clears it, as it does the text size.
- `PagePlace` and the trail's stops gain how far across the page is, and the stops the zoom. State stored before
  this still reads, as zero across.
- Back, Forward and a relaunch return a picture at its zoom, and at its place when it's larger than the window.
- An SVG's zoom doesn't carry into its source, nor its source's text size into the picture.

## Picture file

What Core learns from an image before making its page: that it can be drawn, or why not. An empty file is empty, as
for text.
