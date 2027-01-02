/// The View menu's size items: what each is called, and what it does to the page showing (spec 005,
/// FR-001, FR-007; spec 008, FR-006). One item for each shortcut, whatever the page is.
public enum SizeCommand: Equatable, Hashable, Sendable {
  case actualSize
  case step(SizeStep)
  case zoomToFit

  // MARK: Public

  /// `sizing` is the page's; nil when no page is showing.
  public func title(for sizing: PageSizing?) -> String {
    switch (self, sizing) {
    case (.actualSize, _): "Actual Size"
    case (.zoomToFit, _): "Zoom to Fit"
    case (.step(.bigger), .text),
         (.step(.bigger), nil): "Make Text Bigger"
    case (.step(.smaller), .text),
         (.step(.smaller), nil): "Make Text Smaller"
    case (.step(.bigger), _): "Zoom In"
    case (.step(.smaller), _): "Zoom Out"
    }
  }

  /// What a toolbar button for the command says when he points at it: the title in sentence case, as
  /// Apple's guidelines ask of tooltips.
  public func tip(for sizing: PageSizing?) -> String {
    let title = title(for: sizing)
    return title.prefix(1) + title.dropFirst().lowercased()
  }

  /// The window's state after the command; nil when it would change nothing, and the item is dimmed.
  /// `drawnPercent` is how large the page says its picture or PDF is drawn, nil until it has.
  public func applied(to state: WindowState, sizing: PageSizing, drawnPercent: Double?) -> WindowState? {
    var next = state

    switch sizing {
    case .text:
      guard let size = size(from: state.textSize ?? .normal) else {
        return nil
      }

      next.textSize = size

    case .page:
      guard let size = size(from: state.pageZoom ?? .normal) else {
        return nil
      }

      next.pageZoom = size

    case .picture(let format):
      guard let zoom = zoom(from: state.zoom ?? .automatic, format: format, drawnPercent: drawnPercent) else {
        return nil
      }

      next.zoom = zoom

    case .pdf:
      guard let zoom = pdfZoom(from: state.zoom ?? .automatic, drawnPercent: drawnPercent) else {
        return nil
      }

      next.zoom = zoom
    }

    return next
  }

  // MARK: Private

  /// Of the text, or of an HTML page, which goes by the same steps.
  private func size(from size: TextSize) -> TextSize? {
    switch self {
    case .actualSize: size.isNormal ? nil : .normal
    case .step(let step): size.canMove(step) ? size.moved(step) : nil
    case .zoomToFit: nil
    }
  }

  private func zoom(from zoom: Zoom, format: PictureFormat, drawnPercent: Double?) -> Zoom? {
    switch self {
    case .actualSize:
      let actualSize = Zoom.actualSize(of: format)
      let isThere = zoom == actualSize || (format == .bitmap && drawnPercent.map(Zoom.isFullSize) == true)
      return isThere ? nil : actualSize

    case .step(let step):
      return drawnPercent.flatMap { Zoom.moved(step, from: $0) }

    case .zoomToFit:
      return zoom == .fit ? nil : .fit
    }
  }

  /// A PDF's actual size is the size it would print, and it fits by filling the width, as it opens (spec 012,
  /// FR-006).
  private func pdfZoom(from zoom: Zoom, drawnPercent: Double?) -> Zoom? {
    switch self {
    case .actualSize:
      let actualSize = Zoom.percent(Zoom.fullSize)
      return zoom == actualSize || drawnPercent.map(Zoom.isFullSize) == true ? nil : actualSize

    case .step(let step):
      return drawnPercent.flatMap { Zoom.moved(step, from: $0) }

    case .zoomToFit:
      return zoom == .automatic ? nil : .automatic
    }
  }
}
