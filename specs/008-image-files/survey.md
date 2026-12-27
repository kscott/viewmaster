# Survey: Image files

Surveyed 2026-12-27, before planning. Paths are under `Sources/ViewmasterCore/` (Core) and
`Sources/ViewmasterApp/` (App). "Inferred" marks what was reasoned, not read or tried; the plan's research
checks those that matter.

## What exists

- **SVG is the model.** `PictureFragment` makes `<img class="viewmaster-picture">`, `PageBuilder` wraps it, and
  `viewmaster.css:79` fits it to the window. `PictureProblem` says why one can't be drawn.
- **The page can already load images from disk.** `PageBuilder`'s content policy allows the app's own scheme, and
  `PageFileHandler` reads files off the main thread.
- **Slow files are handled.** `PaneLoader` has the spinner and drops an answer he's no longer waiting for.
- **Text size is the nearest thing to zoom.** `TextSize`, its menu items in `TextSizeItems`, and its place in
  `WindowState`, `Trail.Stop` and `PageStart`.

## Where it lands

- **`FileKind`.** `.picture` means SVG only; other images are `.other`. `isText` answers both "does Viewmaster
  show it?" and "is it made from its text?". Images split those. Once `FileFacts` asks the first, links, File >
  Open…, handed-in files and launch follow.
- **`FilePage`.** It expects text throughout: `isText`, the zero-byte check, UTF-8. Images branch off after the
  size check.
- **`RenderedPage.hasText`.** Becomes what ⌘+ changes: text, picture or nothing. HTML (#112) will add the whole
  page.
- **`SidebarSymbol`.** Lacks `icns`.
- **`Info.plist`.** Needs an image document type, Alternate, listing the covered types. `public.image` would also
  claim raw and Photoshop files. No test covers this file.

## What goes wrong otherwise

- **A saved picture doesn't refresh.** `PageCoordinator.show` (App `PageView.swift:127`) does nothing when the
  fragment is unchanged, and an address is the same after every save. The address needs a version that changes
  with the file, which `PageAddress.file(at:)` has to strip again.
- **ICNS shows nothing.** WebKit refused `AppIcon.icns` in a trial on macOS 27.3.1; HEIC, TIFF and BMP loaded.
  Its largest size has to be converted to PNG. ImageIO can do that in Core without AppKit (inferred).
- **Photos are too big to embed as SVG is.** They'd sit in the page twice and be sent again on each update. They
  load by address.
- **A broken image shows a small icon, not a reason.** `viewmaster.js:107` does that for images in notes. FR-009
  needs Core to check the file first. A photo cut short may draw in part with no error (inferred).
- **A link with no extension gets the wrong type.** The type comes from the address, so it must be the target's.
- **Memory follows pixels, not bytes.** A 5712 × 4284 photo is about 98 MB once decoded. Time one against SC-002.

## Zoom

- **Its own type, not `TextSize`.** That runs from 50 to 200 percent; a 24-megapixel photo fitted to a pane is
  about 14 percent. Fit is also a state that follows the window, not a percentage.
- **Its own field in `WindowState`.** An SVG and its source share a selection, so a shared field would carry the
  zoom into the source's text size. It decodes without ever throwing, as `TextSize` does, or every remembered
  window is lost.
- **Places are vertical only.** A zoomed picture scrolls sideways too.
- **⌘9 is free.** ⌘0, ⌘+ and ⌘− need one menu item each that acts on what's showing, not a second item sharing
  the shortcut.
- **Zoom is kept on the page's root**, as text size is; a live update replaces the picture itself.

## The backing

Probably no detection. A CSS background behind the picture, in dark mode only, is covered by a photo's own
pixels and shows through clear ones. Check live for a pale flash while loading and a fringe at the edges. The
color belongs in `Theme`, and the rule covers `.viewmaster-picture` only, so images in notes don't change.

## Decisions it touches

- `docs/spec.md` says ⌘+ changes a page's text, "not its images". Reword so picture zoom doesn't contradict it.
- #97 (images in notes) stays open: the global `img` rule isn't changed.
- #35 (Viewmaster's own look): the backing's color is part of the theme.
- #100 (status bar details) is separate work. An image's size, read in Core here, is what it will need.

## Tests

- **Will change:** `FileKindSpec` (`swatch.heic` is `.other`), `FileFactsSpec` and `OpenDialogChoiceSpec`
  (`photo.png` can't be shown).
- **By eye only:** the page's script has no automated tests, so zoom is checked in the live review.

## Not yet verified

- Photos taken sideways show upright in WebKit.
- PNG, JPEG, GIF and WebP by address; animated GIFs play.
- What ⌘0 means for an SVG that gives no size of its own.

## Questions for Ken

- On a Retina screen, is full size one image pixel per screen pixel, or twice that?
- Does ⌘9 enlarge a picture smaller than the window?
