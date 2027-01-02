import PDFKit
import ViewmasterCore

/// The Mac's PDF viewer, with its paper tinted in dark mode, its forms closed, and every click passed on instead
/// of acted on (spec 012, FR-004, FR-010, FR-013, FR-017).
final class GuardedPDFView: PDFView {

  // MARK: Internal

  /// What white paper is in dark mode.
  var darkPaper: ViewmasterCore.RGBColor?

  /// He clicked something in the PDF.
  var didClick: ((PDFClick) -> Void)?

  /// The pointer is on a link, or on nothing.
  var didPoint: ((PDFClick?) -> Void)?

  func show(_ document: TintedPDFDocument?) {
    document?.paper = paper
    self.document = document
  }

  override func viewDidChangeEffectiveAppearance() {
    (document as? TintedPDFDocument)?.paper = paper
    super.viewDidChangeEffectiveAppearance()
  }

  /// PDFKit sends every link, button and script here. Its own answer is never asked for.
  override func perform(_ action: PDFAction) {
    didClick?(click(for: action))
  }

  /// Looks as if it does nothing, but PDFKit checks for it: without it, clicks take a newer way through PDFKit
  /// that doesn't ask `perform` (macOS 27.3).
  override func mouseDown(with event: NSEvent) {
    super.mouseDown(with: event)
  }

  override func mouseMoved(with event: NSEvent) {
    super.mouseMoved(with: event)
    point(at: convert(event.locationInWindow, from: nil))
  }

  override func mouseExited(with event: NSEvent) {
    super.mouseExited(with: event)
    didPoint?(nil)
  }

  /// Only what acts on the text he selected, which PDFKit puts first and ends with Copy. Its own items for
  /// sizes and layouts come after, and would go around the window's (FR-006).
  override func menu(for event: NSEvent) -> NSMenu? {
    guard let menu = super.menu(for: event), let copy = menu.items.firstIndex(where: { $0.action == #selector(copy(_:)) }) else {
      return nil
    }

    for item in menu.items.dropFirst(copy + 1) {
      menu.removeItem(item)
    }

    return menu
  }

  /// Runs `action` once the view has a size, which it has to have before it can go anywhere.
  func whenLaidOut(_ action: @escaping @MainActor () -> Void) {
    awaitingLayout = action
    needsLayout = true
    runIfLaidOut()
  }

  override func layout() {
    super.layout()
    runIfLaidOut()
  }

  /// Fields can be seen but not changed, a page at a time as pages come into view (FR-017).
  func closeForms() {
    for annotation in pagesInSight.flatMap(\.annotations) where annotation.type == "Widget" {
      annotation.isReadOnly = true
    }
  }

  // MARK: Private

  private var awaitingLayout: (@MainActor () -> Void)?

  /// What the paper is now.
  private var paper: ViewmasterCore.RGBColor? {
    effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? darkPaper : nil
  }

  /// A change to what's shown can't be made in the middle of a layout, so it waits for the end.
  private func runIfLaidOut() {
    guard !bounds.isEmpty, let action = awaitingLayout else {
      return
    }

    awaitingLayout = nil
    Task { action() }
  }

  private func point(at point: NSPoint) {
    let annotation = page(for: point, nearest: false).flatMap { $0.annotation(at: convert(point, to: $0)) }
    let click = annotation.flatMap { $0.action.map(click(for:)) ?? $0.destination.map(click(for:)) }
    didPoint?(click == .other ? nil : click)
  }

  private func click(for action: PDFAction) -> PDFClick {
    switch action {
    case let action as PDFActionGoTo:
      return click(for: action.destination)

    // Asking this for its address stops the app when it has none; asked by name, it says so.
    case let action as PDFActionRemoteGoTo:
      let file = action.value(forKey: "URL") as? URL
      let fragment = PDFPlace(page: action.pageIndex).fragment
      return file.flatMap { URL(string: "\($0.relativeString)#\(fragment)") }.map(PDFClick.address) ?? .other

    // A program to start comes as an address too.
    case let action as PDFActionURL where action.type != "Launch":
      return action.url.map(PDFClick.address) ?? .other

    default:
      return .other
    }
  }

  private func click(for destination: PDFDestination) -> PDFClick {
    place(of: destination).map(PDFClick.page) ?? .other
  }

}
