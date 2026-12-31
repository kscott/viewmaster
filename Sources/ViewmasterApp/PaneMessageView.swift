import SwiftUI
import ViewmasterCore

// MARK: - PaneMessageView

/// Draws the main pane when it isn't a page: a placeholder, "No preview available", or a problem.
struct PaneMessageView: View {

  // MARK: Internal

  let title: String
  let detail: String?
  let systemImage: String

  var body: some View {
    ContentUnavailableView {
      Label(title, systemImage: systemImage)
    } description: {
      if let detail {
        Text(detail)
      }
    }
  }

}

extension PaneMessageView {

  // MARK: Internal

  static let noFolderOpen = PaneMessageView(
    title: "No folder open",
    detail: "Press ⌘O, or choose File > Open…, to pick a folder.",
    systemImage: "folder.badge.questionmark",
  )

  static func placeholder(name: String, folderCount: Int, fileCount: Int) -> Self {
    PaneMessageView(
      title: name,
      detail: PaneContent.contentsSummary(folderCount: folderCount, fileCount: fileCount),
      systemImage: "folder",
    )
  }

  static func noPreview(name: String) -> Self {
    PaneMessageView(title: name, detail: "No preview available", systemImage: "doc")
  }

  static func problem(_ problem: PaneProblem) -> Self {
    PaneMessageView(title: problem.headline, detail: problem.detail, systemImage: symbol(for: problem.kind))
  }

  // MARK: Private

  private static func symbol(for kind: PaneProblem.Kind) -> String {
    switch kind {
    case .empty,
         .tooBig,
         .pageStopped,
         .gitFile: "doc"

    case .unreadable,
         .missing,
         .folderMissing,
         .themeMissing: "questionmark.folder"
    }
  }

}
