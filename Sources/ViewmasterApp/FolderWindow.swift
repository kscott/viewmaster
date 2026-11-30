import SwiftUI
import ViewmasterCore

/// One folder window's content: the sidebar beside the main pane.
struct FolderWindow: View {
  let model: FolderWindowModel

  var body: some View {
    NavigationSplitView {
      Color.clear
        .navigationSplitViewColumnWidth(min: 180, ideal: WindowState.defaultSidebarWidth)
    } detail: {
      PaneView(content: model.content, documentID: model.documentID)
    }
    .frame(minWidth: 700, minHeight: 450)
  }
}
