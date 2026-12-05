import SwiftUI
import ViewmasterCore

// MARK: - SidebarView

/// The folder outline: draws Core's rows and hands clicks and arrow keys back to the model.
struct SidebarView: View {

  // MARK: Internal

  let rows: [OutlineRow]
  let selection: URL?
  let didClick: (OutlineRow) -> Void
  let didPress: (OutlineKey) -> Void

  var body: some View {
    // The binding only draws the selection; clicks and keys go through Core. Rows own their
    // clicks outright: a simultaneous tap lost the first clicks to the List's own handling.
    List(selection: .constant(selection?.path)) {
      ForEach(rows) { row in
        if let item = row.item {
          SidebarItemRow(item: item, depth: row.depth, isExpanded: row.isExpanded, marker: row.marker)
            .tag(Optional(item.url.path))
            .onTapGesture {
              isFocused = true
              didClick(row)
            }
        } else if case .note(let note, _) = row.content {
          SidebarNoteRow(note: note, depth: row.depth)
            .selectionDisabled()
        }
      }
    }
    .listStyle(.sidebar)
    .focused($isFocused)
    .onAppear { isFocused = true }
    .onKeyPress(keys: Self.arrowKeys) { press in
      Self.outlineKey(for: press.key).map(didPress)
      return .handled
    }
  }

  // MARK: Private

  private static let arrowKeys: Set<KeyEquivalent> = [.upArrow, .downArrow, .leftArrow, .rightArrow]

  @FocusState private var isFocused: Bool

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

/// A file or folder: icon, name, and Core's trailing marker (chevron, or can't read; no disclosure triangle).
private struct SidebarItemRow: View {

  // MARK: Internal

  let item: FolderItem
  let depth: Int
  let isExpanded: Bool
  let marker: OutlineRow.Marker

  var body: some View {
    HStack(spacing: 6) {
      Image(systemName: item.isFolder ? "folder" : "doc.text")
        .foregroundStyle(.secondary)
        .frame(width: 16)

      Text(item.name)
        .lineLimit(1)
        .truncationMode(.middle)

      Spacer(minLength: 4)

      markerView
    }
    .padding(.leading, CGFloat(depth) * SidebarLayout.indent)
    .contentShape(Rectangle())
  }

  // MARK: Private

  @ViewBuilder
  private var markerView: some View {
    switch marker {
    case .none:
      EmptyView()

    case .chevron:
      Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
        .font(.caption2.weight(.semibold))
        .foregroundStyle(.tertiary)

    case .cannotRead:
      Image(systemName: "lock.fill")
        .font(.caption2.weight(.semibold))
        .foregroundStyle(.tertiary)
        .help("Can’t be read; select it to see why.")

    case .loop:
      Image(systemName: "arrow.triangle.2.circlepath")
        .font(.caption2.weight(.semibold))
        .foregroundStyle(.tertiary)
        .help("Loops back to a folder that holds it")
    }
  }

}

// MARK: - SidebarNoteRow

/// "Empty folder", in place of an empty opened folder's items.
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
