# Contract: Core API

Shapes, not final code. Rules are in [data-model.md](../data-model.md).

```swift
public enum FileKind {
  case picture(PictureFormat)

  /// Whether Viewmaster shows it itself.
  var isShown: Bool
  /// Whether its page is made from its text.
  var isText: Bool
}

public enum PictureFormat { case svg, bitmap }

/// How large a picture is drawn, and the steps it moves in.
public enum PictureZoom: Codable, Equatable, Sendable {
  case automatic
  case fit
  case percent(Double)

  static func actualSize(of format: PictureFormat) -> PictureZoom
  /// One step on from the size it's drawn at now; nil at an end.
  static func moved(_ step: SizeStep, from drawnPercent: Double) -> PictureZoom?
}

/// What ⌘+ changes on a page.
public enum PageSizing { case text, picture(PictureFormat) }

/// Whether an image file can be drawn.
enum BitmapCheck { static func check(_ file: URL) throws(PictureProblem) }

/// What the app serves for an address: the file's bytes and type, an icon file's largest picture as PNG.
public enum PageFile { static func contents(of file: URL) throws -> (data: Data, mimeType: String) }

extension PageAddress {
  static func address(of file: URL, version: String) -> URL
  /// Without the version.
  static func file(at address: URL) -> URL?
}
```

`SizeStep` is `TextSize.Step`, bigger or smaller, moved out so both use it.

## Tests that define it

- **`FileKind`**: every extension, in capitals too; raw and Photoshop files still `other`; an SVG still has source.
- **`FileFacts`, `LinkTarget`, `OpenDialogChoice`**: an image is shown; a PDF isn't.
- **`FilePage`**: a bitmap's page; an empty file, text named `.png`, a first few bytes; no source for a bitmap; the
  page changes when the file does; a link with no extension to an image.
- **`BitmapCheck` and `PageFile`**: small files the tests make. An icon file with several sizes gives the largest.
- **`PageAddress`**: the version comes off again; a name with `?`, `#` or `%` in it survives.
- **`PictureZoom`**: each step; stopping at 100 from both sides; both ends; starting from 14 percent; Actual Size for
  each format; a stored value that can't be read.
- **`WindowState`, `Trail`, `PagePlace`**: the zoom clears with the selection; the place across; state stored before
  this.
