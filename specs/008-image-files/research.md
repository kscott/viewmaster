# Research: Image files

Tried 2026-12-27 on Undici (Apple M5, Retina, macOS 27.3.1) with throwaway programs: a web view kept off screen,
given its files by the app's own kind of address, and ImageIO reading the same files. The photo is one of Ken's,
5712 × 4284 and 5.8 MB.

## What WebKit draws

| Type | Result |
|---|---|
| JPEG, PNG, HEIC, TIFF, BMP, WebP, GIF | Drawn. That a GIF moves is left to the live review |
| ICNS | Refused |
| JPEG and HEIC taken sideways | Upright, and their size is given the right way round |
| A JPEG named `.png` | Drawn |
| A JPEG, HEIC or PNG cut short | Loads with no error, at its full size |
| A WebP cut short, a JPEG's first bytes, text named `.png` | Refused |

**Decision**: WebKit draws every type itself but ICNS, whose largest size Core turns into PNG as it's served: 11 ms
for the app's icon. The file isn't touched.

**Rejected**: converting everything, which would stop GIFs moving and cost time on every photo.

## Telling a bad image

ImageIO says at once when a file isn't an image, or has none in it. It calls a cut-short JPEG, HEIC or PNG
complete, before and after drawing it.

**Decision**: Core checks each file with ImageIO before making its page: it must hold an image with a width and a
height. Reading that took 5 ms or less, without decoding the picture. A cut-short one shows as much as there is.

**Rejected**: looking for each format's end marker. Good files can have more after it.

## How long a photo takes

One run each, so rough:

| | ImageIO draws it | WebKit loads and decodes it |
|---|---|---|
| JPEG, 24 megapixels | 95 ms | 1183 ms |
| HEIC, 24 megapixels | 199 ms | 143 ms |
| JPEG, 1200 × 900 | 5 ms | 13 ms |

The large JPEG misses SC-002 if that number holds.

Measured again with the feature built, on the page itself: it holds. The 24-megapixel JPEGs in `~/Notes` took 1.1 to
1.2 seconds each to decode, one after another. The same photo converted by ImageIO as it's served, three runs each,
converting included:

| Served as | Drawn in |
|---|---|
| JPEG, as it is | 1135–1162 ms |
| TIFF | 132–145 ms |
| BMP | 240–251 ms |
| HEIC | 298–324 ms |

**Decision**: a JPEG on its own page is served as TIFF. Nothing is lost, and it keeps its colors and which way is up.
An image in a note is served as it is.

## Noticing a saved change

The page is updated only when its contents differ, and an address doesn't change with the file.

**Decision**: the address carries the file's modification time and size after `?version=`. Only that comes off again: a
link in a note may have a file name's own `?` in it plain. Loading an address with a `?` worked in the trial.

**Rejected**: putting the picture in the page, as an SVG is. A photo would be held in it twice.

## Full size on Retina

WebKit draws one image pixel per point, which on this screen is twice as large in each direction, and softer.

**Decision**: the page divides by the screen's scale, and does so again when the window moves to another screen.

## The backing

A color set behind the image, in dark mode, showed through a clear PNG exactly to its edges. Nothing has to be
detected: a photo covers it.

## Zoom

**Decision**: the page sets the picture's width. Core holds the zoom and its steps. The page tells the app how large
the picture is drawn, because ⌘+ from a fitted picture steps from there.

**Rejected**: WebKit's own `pageZoom` and `magnification`, which know nothing of fitting a picture.
