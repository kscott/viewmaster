import ViewmasterCore

/// How large a window's page is, and what the size items would make it.
extension FolderWindowModel {
  /// How big the page's text is.
  var textSize: TextSize {
    state.textSize ?? .normal
  }

  /// How large the picture or the PDF is drawn.
  var zoom: Zoom {
    state.zoom ?? .automatic
  }

  /// How far the HTML page is zoomed.
  var pageZoom: TextSize {
    state.pageZoom ?? .normal
  }

  /// What the size items change on the page showing; nil without one.
  var sizing: PageSizing? {
    page?.sizing
  }

  func canResize(_ command: SizeCommand) -> Bool {
    resized(command) != nil
  }

  /// Nil when the command would change nothing, or the page isn't yet what he chose.
  func resized(_ command: SizeCommand) -> WindowState? {
    guard let page, page.id == documentID else {
      return nil
    }

    let drawnPercent = drawn?.id == page.id ? drawn?.percent : nil
    return command.applied(to: state, sizing: page.sizing, drawnPercent: drawnPercent)
  }
}
