# Core API: PDF files

Names may shift while building; the jobs don't.

```swift
/// What draws a page. Replaces `RenderedPage.isFile`.
public enum PageDrawing: Equatable, Sendable { case built, webFile, pdf }

extension PageContents { case pdf(version: String, data: Data, password: String?) }
extension RenderedPage { public var drawing: PageDrawing { get } }
extension PaneContent { case locked(name: String, wasWrong: Bool) }

/// What a PDF's bytes turn out to be.
public enum PDFFile: Equatable, Sendable {
  case damaged
  case locked
  case readable(pageCount: Int)
  public init(_ data: Data, password: String?)
}

/// A point on a page of a PDF.
public struct PDFPlace: Equatable, Sendable {
  public let page: Int
  public let down: Double
  public let across: Double
  public func within(pageCount: Int) -> PDFPlace

  /// From an address's `page=12` or `page=12&view=FitH,500`; nil when it names no page.
  public init?(fragment: String)
  public var fragment: String { get }
}

public enum PagePosition: Equatable, Sendable { case scrolled(PageOffset), inPDF(PDFPlace) }

/// Where a pattern is found in a PDF's text, a page at a time.
public struct TextMatch: Equatable, Sendable { public let page: Int; public let range: NSRange }
extension FindPattern { public func matches(inPages pages: [String]) -> [TextMatch] }

/// What a click on something in a PDF asks for, and what comes of it.
public enum PDFClick: Equatable, Sendable { case page(PDFPlace), address(URL), other }
extension PDFClick { public func link(in file: URL) -> URL? }     // nil: nothing happens

/// How long a page stays when its file can't be read any more.
public struct LastGoodPage: Equatable, Sendable {
  public enum Answer: Equatable, Sendable { case show, keep(tryAgainAfter: Duration) }
  public mutating func answer(to next: PaneContent, showing: PaneContent, at now: Date) -> Answer
}

/// Points on screen to a printed point.
public enum PrintSize { public static func scale(screenPoints: Double, screenMillimeters: Double) -> Double }

extension PageSizing { case pdf }
extension WindowState { public var showsThumbnails: Bool }
extension Theme { public var backing: ThemeColor }       // the pale tint
```

- `StatusLine` says "Page 12" for a link to a page of the PDF showing.
- `SizeCommand` on `.pdf`: ⌘0 is 100%, dimmed there; ⌘9 is `automatic`, dimmed there; steps are a picture's.
- An empty file is `.problem(.empty)`, one over the limit `.tooBig`, a damaged one `.unreadable`.

# The page on screen (app)

```swift
/// The page the window moves and searches, whatever draws it. The web view's is `ShownWebPage`, the PDF's `ShownPDF`.
@MainActor protocol ShownPage: AnyObject {
  func position(completion: @escaping @MainActor (PagePosition?) -> Void)
  func start(at start: PageStart, showing size: TextSize, zoom: Zoom, completion: @escaping @MainActor () -> Void)

  func search(_ pattern: FindPattern, marks: Bool, completion: @escaping @MainActor (FindAnswer?) -> Void)
  func show(_ match: Int, scrolls: Bool)
  func select(_ match: Int)
  func clear()
  func pageChanged()
  func selectedText(completion: @escaping @MainActor (String) -> Void)
  func showSelection()
  func takeKeyboard()
}
```

`PageNavigator` and `PageFinder` hold one of these and no longer know about WebKit.
