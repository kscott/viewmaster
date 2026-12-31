import Foundation
import ViewmasterCore

/// What a window shows: the item chosen, its page, and the title and place that go with it.
extension FolderWindowModel {
  /// What the window shows: the selection, or the folder with nothing selected.
  var shownItem: URL? {
    state.selection ?? folder
  }

  /// Which document he chose, so a new file can be told from an edit to the same one.
  var documentID: PageID? {
    shownItem.map { PageID(item: $0, form: form) }
  }

  /// What's selected, as the sidebar lists it; nil for the opened folder, or when it's gone.
  var selectedItem: FolderItem? {
    state.selection.flatMap { tree?.item(at: $0) ?? reader.item(at: $0) }
  }

  /// The page showing; nil when the pane shows anything else.
  var page: RenderedPage? {
    switch content {
    case .page(let page):
      page
    default:
      nil
    }
  }

  /// The file the page showing was made from.
  var pageFile: URL? {
    page?.file
  }

  /// Where Ken last was on the page showing, which a relaunch goes back to; a source has no place.
  var place: PageStart? {
    guard !isShowingSource else {
      return nil
    }

    return state.place?.offset(for: shownItem).map { .place(offset: $0, size: textSize) }
  }

  var title: String {
    guard let folder else {
      return "Viewmaster"
    }

    return WindowTitle.text(root: folder, selection: state.selection)
  }

  /// The file behind the title's proxy icon: what's shown, a link followed to its target.
  var proxyItem: URL? {
    guard let tree, let shownItem else {
      return shownItem
    }

    return tree.resolvedURL(of: shownItem)
  }
}
