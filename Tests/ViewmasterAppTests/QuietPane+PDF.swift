import PDFKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

/// What a test does with a PDF in the pane. Clicks and pinches go to the viewer alone.
extension QuietPane {

  // MARK: Internal

  /// The page at the top of what can be seen, counted from 1 as he would.
  var shownPage: Int? {
    get throws { try viewer.place(at: viewer.clearCorner).map { $0.page + 1 } }
  }

  /// How far down that page the top is, in points.
  var shownDown: Double? {
    get throws { try viewer.place(at: viewer.clearCorner)?.offset.down }
  }

  /// The drawn size, as a percentage of the printed one.
  var drawnPercent: Int? {
    model.drawn.map { Int($0.percent.rounded()) }
  }

  func waitToShow(page: Int, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    try await wait(sourceLocation: sourceLocation) { try shownPage == page }
  }

  /// Follows a link to a page, as one in a note or in the PDF itself does.
  func go(toPage page: Int, in name: String) async throws {
    let link = try #require(URL(string: "#page=\(page)", relativeTo: folder.file(name)))
    model.navigator.follow(link.absoluteURL, from: folder.file(name))
    try await waitToShow(page: page)
  }

  /// Opens the find bar, looks for `text`, and waits until the bar says what it found.
  func find(_ text: String, expecting label: String, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    finder.open()
    finder.didType(text)
    try await wait(sourceLocation: sourceLocation) { finder.label == label }
  }

  /// Puts this on the first page where it can be seen.
  func add(_ annotation: PDFAnnotation) throws {
    try #require(viewer.document?.page(at: 0)).addAnnotation(annotation)
  }

  /// Clicks the middle of this, once the viewer has its page in place, which comes a moment after a scroll.
  func click(_ annotation: PDFAnnotation) async throws {
    let place = try place(of: annotation)
    let pages = try #require(viewer.documentView)
    try await wait { window.contentView?.hitTest(place).map { $0 !== pages && $0.isDescendant(of: pages) } == true }
    let target = try #require(window.contentView?.hitTest(place))

    // The viewer clicks what the pointer was last on, and waits for the button to come up before it's done with
    // it going down.
    try point(at: annotation)
    try NSApp.postEvent(mouse(.leftMouseUp, at: place), atStart: true)
    try target.mouseDown(with: mouse(.leftMouseDown, at: place))
    _ = NSApp.nextEvent(matching: .leftMouseUp, until: nil, inMode: .eventTracking, dequeue: true)
    try target.mouseUp(with: mouse(.leftMouseUp, at: place))
  }

  func point(at annotation: PDFAnnotation) throws {
    try viewer.mouseMoved(with: mouse(.mouseMoved, at: place(of: annotation)))
  }

  /// Spreads two fingers, for a size this much larger.
  func pinch(by amount: Double) throws {
    for (phase, part) in [(NSEvent.Phase.began, 0), (.changed, amount), (.ended, 0)] {
      let middle = NSPoint(x: 400, y: 300)
      let target = try #require(window.contentView?.hitTest(middle))
      target.magnify(with: Pinch(by: part, phase: phase, at: middle, in: window))
    }
  }

  func mouse(_ type: NSEvent.EventType, at place: NSPoint) throws -> NSEvent {
    try #require(NSEvent.mouseEvent(
      with: type,
      location: place,
      modifierFlags: [],
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: window.windowNumber,
      context: nil,
      eventNumber: 0,
      clickCount: 1,
      pressure: 1,
    ))
  }

  // MARK: Private

  private func place(of annotation: PDFAnnotation) throws -> NSPoint {
    let middle = NSPoint(x: annotation.bounds.midX, y: annotation.bounds.midY)
    return try viewer.convert(viewer.convert(middle, from: #require(annotation.page)), to: nil)
  }

}

// MARK: - Pinch

/// Two fingers on the trackpad. The Mac has no way to make one of these, so it's an event that says it is one.
private final class Pinch: NSEvent {

  // MARK: Lifecycle

  init(by amount: Double, phase: NSEvent.Phase, at place: NSPoint, in target: NSWindow) {
    self.amount = amount
    pinchPhase = phase
    self.place = place
    self.target = target
    super.init()
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  override var type: NSEvent.EventType {
    .magnify
  }

  override var magnification: CGFloat {
    amount
  }

  override var phase: NSEvent.Phase {
    pinchPhase
  }

  override var locationInWindow: NSPoint {
    place
  }

  override var window: NSWindow? {
    target
  }

  // MARK: Private

  private let amount: Double
  private let pinchPhase: NSEvent.Phase
  private let place: NSPoint
  private weak var target: NSWindow?

}
