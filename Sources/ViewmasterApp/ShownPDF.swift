import PDFKit
import ViewmasterCore

/// The PDF on screen, for the window to move, zoom and search (specs/012-pdf-files/contracts/core-api.md).
@MainActor
final class ShownPDF: ShownPage {

  // MARK: Lifecycle

  init(_ view: GuardedPDFView, theme: Theme) {
    self.view = view
    matchColor = NSColor(theme.match)
    currentMatchColor = NSColor(theme.currentMatch)
  }

  // MARK: Internal

  /// How large it's drawn, as a percentage of the size it would print; nil until it is.
  var drawnPercent: Double? {
    view.map { $0.scaleFactor / printScale * Zoom.fullSize }
  }

  /// Shows another document, or the next version of this one, at the size he has it.
  func open(data: Data, password: String?) {
    let document = TintedPDFDocument(data: data)
    password.map { _ = document?.unlock(withPassword: $0) }

    clear()
    finding = PDFSearch(data: data, password: password)
    view?.show(document)
    applyZoom()
  }

  /// Draws it at another size, with the middle of what he sees kept in the middle.
  func zoom(to zoom: Zoom) {
    guard let view, zoom != self.zoom else {
      return
    }

    let middle = NSPoint(x: view.clearArea.midX, y: view.clearArea.midY)
    let place = view.place(at: middle)
    self.zoom = zoom
    applyZoom()
    place.map { view.scroll($0, to: middle) }
  }

  /// The viewer changed the size by itself: nil when that's only the page filling the width, otherwise what he
  /// pinched it to.
  func didChangeScale() -> Zoom? {
    guard let view, !isZooming, !view.autoScales, let drawnPercent else {
      return nil
    }

    zoom = .percent(min(max(drawnPercent, Zoom.range.lowerBound), Zoom.range.upperBound))
    return zoom
  }

  /// A screen with points of another size takes another scale for the same printed size.
  func didChangeScreen() {
    applyZoom()
  }

  /// Other pages came into view: their matches are highlighted, and only theirs, since a search can have a great
  /// many.
  func didChangePages() {
    highlight()
  }

  func position(completion: @escaping @MainActor (PagePosition?) -> Void) {
    completion(place.map(PagePosition.inPDF))
  }

  func start(at start: PageStart, showing _: TextSize, zoom: Zoom, completion: @escaping @MainActor () -> Void) {
    self.zoom(to: zoom)

    switch start {
    case .place(.inPDF(let place), _):
      go(to: place)
    case .heading(let id):
      go(to: PDFPlace(fragment: id) ?? PDFPlace(page: 0))
    case .top,
         .place(.scrolled, _):
      go(to: PDFPlace(page: 0))
    }

    completion()
  }

  func search(_ pattern: FindPattern, marks: Bool, completion: @escaping @MainActor (FindAnswer?) -> Void) {
    clear()

    searching = Task { [weak self, finding] in
      let found = try? await finding?.matches(of: pattern)

      guard let self, !Task.isCancelled else {
        return
      }

      matches = found ?? []
      isMarking = marks
      highlight()

      completion(found.map {
        FindAnswer(count: $0.count, firstOnScreen: self.firstOnScreen, selected: self.selectedMatch)
      })
    }
  }

  func show(_ match: Int, scrolls: Bool) {
    current = match
    highlight()

    if scrolls, let selection = selection(of: match) {
      reveal(selection)
    }
  }

  func select(_ match: Int) {
    if let selection = selection(of: match) {
      view?.setCurrentSelection(selection, animate: false)
      reveal(selection)
    }
  }

  func clear() {
    searching?.cancel()
    matches = []
    current = nil
    isMarking = false
    view?.highlightedSelections = nil
  }

  /// `open` has cleared what was found already.
  func pageChanged() { }

  /// Nothing when the PDF forbids copying (FR-003).
  func selectedText(completion: @escaping @MainActor (String) -> Void) {
    let canCopy = view?.document?.allowsCopying == true
    completion(canCopy ? view?.currentSelection?.string ?? "" : "")
  }

  func showSelection() {
    view?.currentSelection.map(reveal)
  }

  func takeKeyboard() {
    view?.window?.makeFirstResponder(view)
  }

  // MARK: Private

  private weak var view: GuardedPDFView?
  private let matchColor: NSColor
  private let currentMatchColor: NSColor

  private var zoom = Zoom.automatic

  /// Whether the size is changing because the window said so.
  private var isZooming = false

  private var finding: PDFSearch?
  private var searching: Task<Void, Never>?
  private var matches = [TextMatch]()
  private var current: Int?
  private var isMarking = false

  private var place: PDFPlace? {
    view.flatMap { $0.place(at: $0.clearCorner) }
  }

  private var printScale: Double {
    (view?.window?.screen ?? .main)?.printScale ?? 1
  }

  /// The first match at or below the top of what he sees; past the last one when they're all above it.
  private var firstOnScreen: Int {
    guard let view, let page = place?.page else {
      return 0
    }

    return matches.indices.first { index in
      let match = matches[index]
      return match.page > page || (match.page == page && (frame(of: index)?.minY ?? 0) < view.clearArea.maxY)
    } ?? matches.count
  }

  /// The match that starts in what's selected.
  private var selectedMatch: Int? {
    guard let selection = view?.currentSelection, let document = view?.document else {
      return nil
    }

    let selected = selection.pages.map { (page: document.index(for: $0), range: selection.range(at: 0, on: $0)) }

    return matches.firstIndex { match in
      selected.contains { $0.page == match.page && NSLocationInRange(match.range.location, $0.range) }
    }
  }

  private func applyZoom() {
    guard let view else {
      return
    }

    isZooming = true
    view.minScaleFactor = Zoom.range.lowerBound / Zoom.fullSize * printScale
    view.maxScaleFactor = Zoom.range.upperBound / Zoom.fullSize * printScale

    switch zoom {
    case .automatic,
         .fit:
      view.autoScales = true
    case .percent(let percent):
      view.autoScales = false
      view.scaleFactor = percent / Zoom.fullSize * printScale
    }

    view.layoutDocumentView()
    isZooming = false
  }

  /// The top of a page comes with the gap above it, as the first page opens.
  private func go(to place: PDFPlace) {
    guard let view else {
      return
    }

    let gap = place.offset.down == 0 ? view.pageBreakMargins.top * view.scaleFactor : 0
    view.scroll(place, to: NSPoint(x: view.clearCorner.x, y: view.clearCorner.y - gap))
  }

  private func selection(of match: Int) -> PDFSelection? {
    if matches.indices.contains(match) {
      view?.document?.page(at: matches[match].page)?.selection(for: matches[match].range)
    } else {
      nil
    }
  }

  private func frame(of match: Int) -> NSRect? {
    selection(of: match).flatMap(frame(of:))
  }

  private func frame(of selection: PDFSelection) -> NSRect? {
    selection.pages.first.flatMap { view?.convert(selection.bounds(for: $0), from: $0) }
  }

  private func highlight() {
    guard isMarking, let view, let document = view.document else {
      return
    }

    let pages = Set(view.pagesInSight.map(document.index(for:)))

    view.highlightedSelections = matches.indices.filter { pages.contains(matches[$0].page) }.compactMap { index in
      let selection = selection(of: index)
      selection?.color = index == current ? currentMatchColor : matchColor
      return selection
    }
  }

  /// Brings it into view if it isn't, a third of the way down, as on any other page.
  private func reveal(_ selection: PDFSelection) {
    guard let view, let frame = frame(of: selection) else {
      return
    }

    let clear = view.clearArea
    let isAcross = frame.minX >= clear.minX && frame.maxX <= clear.maxX
    let isDown = frame.minY >= clear.minY && frame.maxY <= clear.maxY

    if !isAcross || !isDown {
      let corner = NSPoint(x: frame.minX, y: frame.maxY)

      view.scroll(corner, to: NSPoint(
        x: isAcross ? corner.x : clear.minX + clear.width / 3,
        y: isDown ? corner.y : clear.maxY - clear.height / 3,
      ))
    }
  }

}
