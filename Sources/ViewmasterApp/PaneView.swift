import SwiftUI
import ViewmasterCore

/// The main pane: draws whatever Core decided it shows.
struct PaneView: View {
  let content: PaneContent
  let documentID: String
  let textSize: TextSize
  let didScroll: (_ offset: Double, _ documentID: String) -> Void
  let finder: PageFinder
  let navigator: PageNavigator

  var body: some View {
    switch content {
    case .page(let page):
      // Under the title bar and the status bar, so both show the page through them.
      GeometryReader { pane in
        PageView(
          page: page,
          documentID: documentID,
          textSize: textSize,
          covered: pane.safeAreaInsets,
          didScroll: didScroll,
          finder: finder,
          navigator: navigator,
        )
        .ignoresSafeArea(edges: .vertical)
      }

    case .folderPlaceholder(let name, let folderCount, let fileCount):
      PaneMessageView.placeholder(name: name, folderCount: folderCount, fileCount: fileCount)

    case .noPreview:
      QuickLookTrial(file: URL(fileURLWithPath: documentID))

    case .problem(let problem):
      PaneMessageView.problem(problem)

    case .noFolderOpen:
      PaneMessageView.noFolderOpen

    case .notReadYet:
      Color.clear
    }
  }
}
