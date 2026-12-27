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
    case (.step(.bigger), .picture): "Zoom In"
    case (.step(.smaller), .picture): "Zoom Out"
    case (.step(.bigger), _): "Make Text Bigger"
    case (.step(.smaller), _): "Make Text Smaller"
    }
  }

  /// What a toolbar button for the command says when he points at it: the title in sentence case, as
  /// Apple's guidelines ask of tooltips.
  public func tip(for sizing: PageSizing?) -> String {
    let title = title(for: sizing)
    return title.prefix(1) + title.dropFirst().lowercased()
  }

  /// The window's state after the command; nil when it would change nothing, and the item is dimmed.
  /// `drawnPercent` is how large the page says its picture is drawn, nil until it has.
  public func applied(to state: WindowState, sizing: PageSizing, drawnPercent: Double?) -> WindowState? {
    var next = state

    switch sizing {
    case .text:
      guard let size = textSize(from: state.textSize ?? .normal) else {
        return nil
      }

      next.textSize = size

    case .picture(let format):
      guard let zoom = zoom(from: state.zoom ?? .automatic, format: format, drawnPercent: drawnPercent) else {
        return nil
      }

      next.zoom = zoom
    }

    return next
  }

  // MARK: Private

  private func textSize(from size: TextSize) -> TextSize? {
    switch self {
    case .actualSize: size.isNormal ? nil : .normal
    case .step(let step): size.canMove(step) ? size.moved(step) : nil
    case .zoomToFit: nil
    }
  }

  private func zoom(from zoom: PictureZoom, format: PictureFormat, drawnPercent: Double?) -> PictureZoom? {
    switch self {
    case .actualSize:
      let actualSize = PictureZoom.actualSize(of: format)
      let isThere = zoom == actualSize || (format == .bitmap && drawnPercent.map(PictureZoom.isFullSize) == true)
      return isThere ? nil : actualSize

    case .step(let step):
      return drawnPercent.flatMap { PictureZoom.moved(step, from: $0) }

    case .zoomToFit:
      return zoom == .fit ? nil : .fit
    }
  }
}
