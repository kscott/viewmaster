import SwiftUI
import ViewmasterCore

// MARK: - SidebarView

/// The folder outline: draws Core's rows and hands clicks and arrow keys back to the model.
struct SidebarView: View {

  // MARK: Internal

  let rows: [OutlineRow]
  let selection: URL?
  let didClick: (FolderItem) -> Void
  let didPress: (OutlineKey) -> Void

  var body: some View {
    // The binding only draws the selection; clicks and keys go through Core.
    List(selection: .constant(selection?.path)) {
      ForEach(rows) { row in
        if let item = row.item {
          SidebarItemRow(item: item, depth: row.depth, isExpanded: row.isExpanded)
            .tag(Optional(item.url.path))
            .simultaneousGesture(TapGesture().onEnded { didClick(item) })
        } else if case .note(let note, _) = row.content {
          SidebarNoteRow(note: note, depth: row.depth)
            .selectionDisabled()
        }
      }
    }
    .listStyle(.sidebar)
    .onKeyPress(keys: Self.arrowKeys) { press in
      Self.outlineKey(for: press.key).map(didPress)
      return .handled
    }
  }

  // MARK: Private

  private static let arrowKeys: Set<KeyEquivalent> = [.upArrow, .downArrow, .leftArrow, .rightArrow]

  private static func outlineKey(for key: KeyEquivalent) -> OutlineKey? {
    switch key {
    case .upArrow: .up
    case .downArrow: .down
    case .leftArrow: .left
    case .rightArrow: .right
    default: nil
    }
  }

}

// MARK: - SidebarItemRow

/// A file or folder: icon, name, and for a folder the chevron that hints it opens (no disclosure triangle).
private struct SidebarItemRow: View {
  let item: FolderItem
  let depth: Int
  let isExpanded: Bool

  var body: some View {
    HStack(spacing: 6) {
      Image(systemName: item.isFolder ? "folder" : "doc.text")
        .foregroundStyle(.secondary)
        .frame(width: 16)

      Text(item.name)
        .lineLimit(1)
        .truncationMode(.middle)

      Spacer(minLength: 4)

      if item.isFolder {
        Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
          .font(.caption2.weight(.semibold))
          .foregroundStyle(.tertiary)
      }
    }
    .padding(.leading, CGFloat(depth) * SidebarLayout.indent)
    .contentShape(Rectangle())
  }
}

// MARK: - SidebarNoteRow

/// "Empty folder", or why a folder can't be listed, under that folder.
private struct SidebarNoteRow: View {
  let note: String
  let depth: Int

  var body: some View {
    Text(note)
      .font(.callout)
      .italic()
      .foregroundStyle(.secondary)
      .lineLimit(2)
      .padding(.leading, CGFloat(depth) * SidebarLayout.indent + SidebarLayout.iconColumn)
  }
}

// MARK: - SidebarLayout

/// Spacing from `docs/mockups/sidebar-click-styles.html`: 16pt per level.
private enum SidebarLayout {
  static let indent: CGFloat = 16
  static let iconColumn: CGFloat = 22
}
