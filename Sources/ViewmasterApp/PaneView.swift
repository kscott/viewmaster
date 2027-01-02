import SwiftUI
import ViewmasterCore

/// The main pane: draws whatever Core decided it shows, under a spinner while the next thing takes a while.
struct PaneView: View {

  // MARK: Internal

  let content: PaneContent
  let theme: Theme

  /// What he chose, which the page showing may not have caught up with.
  let documentID: PageID?

  let textSize: TextSize
  let zoom: Zoom
  let pageZoom: TextSize
  let showsThumbnails: Bool
  let didScroll: (_ position: PagePosition, _ documentID: PageID) -> Void
  let loader: PaneLoader
  let finder: PageFinder
  let navigator: PageNavigator

  var body: some View {
    shown
      // Over the page, not in its place, which would throw its web view away.
      .overlay {
        if loader.isWaiting {
          ProgressView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(nsColor: NSColor(theme.page)), ignoresSafeAreaEdges: .all)
        }
      }
      .overlay(alignment: .bottomTrailing) {
        if loader.isColoringSlowly, !loader.isWaiting {
          ProgressView()
            .controlSize(.small)
            .padding()
            .help("Coloring the text")
        }
      }
  }

  // MARK: Private

  @ViewBuilder
  private var shown: some View {
    switch content {
    case .page(let page):
      // Under the title bar and the status bar, so both show the page through them.
      GeometryReader { pane in
        drawn(page, covered: pane.safeAreaInsets)
          .id(loader.pageViewID)
          .ignoresSafeArea(edges: .vertical)
      }

    case .locked(let name, let wasWrong):
      PasswordView(name: name, wasWrong: wasWrong) { navigator.window?.didEnter(password: $0) }
        .id(name)

    case .folderPlaceholder(let name, let folderCount, let fileCount):
      PaneMessageView.placeholder(name: name, folderCount: folderCount, fileCount: fileCount)

    case .noPreview(let name):
      PaneMessageView.noPreview(name: name)

    case .problem(let problem):
      PaneMessageView.problem(problem)

    case .noFolderOpen:
      PaneMessageView.noFolderOpen

    case .notReadYet:
      Color.clear
    }
  }

  @ViewBuilder
  private func drawn(_ page: RenderedPage, covered: EdgeInsets) -> some View {
    switch page.drawing {
    case .pdf:
      PDFPageView(
        page: page,
        theme: theme,
        isCurrent: page.id == documentID,
        zoom: zoom,
        showsThumbnails: showsThumbnails,
        covered: covered,
        didScroll: didScroll,
        finder: finder,
        navigator: navigator,
      )

    case .built,
         .webFile:
      PageView(
        page: page,
        isCurrent: page.id == documentID,
        textSize: textSize,
        zoom: zoom,
        pageZoom: pageZoom,
        covered: covered,
        didScroll: didScroll,
        finder: finder,
        navigator: navigator,
      )
    }
  }

}
