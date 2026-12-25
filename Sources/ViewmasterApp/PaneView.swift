import SwiftUI
import ViewmasterCore

/// The main pane: draws whatever Core decided it shows.
struct PaneView: View {
  let content: PaneContent
  let documentID: String
  let startingOffset: Double?
  let textSize: TextSize
  let didScroll: (_ offset: Double, _ documentID: String) -> Void
  let finder: PageFinder

  var body: some View {
    switch content {
    case .page(let page):
      // Under the title bar, so the bar takes the page's color; WebKit insets the page's content.
      PageView(
        page: page,
        documentID: documentID,
        startingOffset: startingOffset,
        textSize: textSize,
        didScroll: didScroll,
        finder: finder,
      )
      .ignoresSafeArea(edges: .top)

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
}
