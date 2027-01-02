import SwiftUI
import ViewmasterCore

/// Shows a PDF in the Mac's PDF viewer; its next version takes its place where he is.
struct PDFPageView: NSViewRepresentable {
  let page: RenderedPage
  let theme: Theme

  /// Whether the PDF is what he chose last; until the next page is ready, it isn't, and the zoom and the
  /// thumbnails are already the next one's.
  let isCurrent: Bool

  let zoom: Zoom
  let showsThumbnails: Bool

  /// How much of the pane the title bar and the bottom bars cover.
  let covered: EdgeInsets

  /// Told where he is once scrolling stops, and in which document.
  let didScroll: (_ position: PagePosition, _ documentID: PageID) -> Void

  let finder: PageFinder
  let navigator: PageNavigator

  func makeCoordinator() -> PDFCoordinator {
    PDFCoordinator(finder: finder, navigator: navigator)
  }

  func makeNSView(context: Context) -> PDFPane {
    let pane = PDFPane(theme: theme)
    context.coordinator.begin(with: pane.viewer, theme: theme)
    return pane
  }

  func updateNSView(_ pane: PDFPane, context: Context) {
    context.coordinator.didScroll = didScroll
    pane.covered = NSEdgeInsets(top: covered.top, left: 0, bottom: covered.bottom, right: 0)
    context.coordinator.show(page)

    if isCurrent {
      pane.showsThumbnails = showsThumbnails
      context.coordinator.zoom(to: zoom)
    }
  }
}
