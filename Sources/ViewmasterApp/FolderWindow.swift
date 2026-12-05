import SwiftUI
import ViewmasterCore

/// One folder window's content: the sidebar beside the main pane.
struct FolderWindow: View {

  // MARK: Internal

  static let minimumSidebarWidth = 180.0

  let model: FolderWindowModel

  var body: some View {
    NavigationSplitView(columnVisibility: sidebarVisibility) {
      SidebarView(
        rows: model.rows,
        selection: model.state.selection,
        didClick: model.didClick,
        didPress: model.didPress,
      )
      .navigationSplitViewColumnWidth(min: Self.minimumSidebarWidth, ideal: model.state.sidebarWidth)
    } detail: {
      PaneView(content: model.content, documentID: model.documentID)
    }
    .frame(minWidth: 700, minHeight: 450)
  }

  // MARK: Private

  private var sidebarVisibility: Binding<NavigationSplitViewVisibility> {
    Binding(
      get: { model.state.isSidebarVisible ? .all : .detailOnly },
      set: { model.didSetSidebarVisible($0 != .detailOnly) },
    )
  }

}
