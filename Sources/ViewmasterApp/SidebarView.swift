import AppKit
import SwiftUI
import ViewmasterCore

// MARK: - SidebarView

/// The folder outline: draws Core's rows and hands clicks and arrow keys back to the model.
struct SidebarView: View {

  // MARK: Internal

  let rows: [OutlineRow]

  /// The path the List highlights: the List may write it, and the model puts it back to Core's
  /// selection (`FolderWindowModel.listDidHighlight`).
  let highlighted: Binding<String?>

  /// The row, and whether ⌘ was held.
  let didClick: (OutlineRow, Bool) -> Void
  let didPress: (OutlineKey) -> Void

  var body: some View {
    // The List draws the selection; clicks and keys go through Core. Rows own their clicks
    // outright: a simultaneous tap lost the first clicks to the List's own handling.
    List(selection: highlighted) {
      ForEach(rows) { row in
        if let item = row.item {
          SidebarItemRow(item: item, depth: row.depth, isExpanded: row.isExpanded, marker: row.marker)
            .tag(Optional(item.url.path))
            .onTapGesture {
              isFocused = true
              didClick(row, Self.isCommandClick)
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

  /// Whether ⌘ was down for the click being handled, read from the click itself as the List
  /// does: the key's state now can differ if it was let go before the tap fired, and then the
  /// List's highlight and Core's selection disagree.
  @MainActor
  private static var isCommandClick: Bool {
    NSApp.currentEvent?.modifierFlags.contains(.command) ?? false
  }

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
        // Before the frame, so the badge sits on the drawn folder or page, not the column.
        .overlay(alignment: .bottomLeading) {
          if item.isLink {
            LinkBadge()
          }
        }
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

    case .loop(let targetName):
      Image(systemName: "arrow.uturn.backward")
        .font(.callout.weight(.semibold))
        .foregroundStyle(.secondary)
        .help("Links to “\(targetName)”, which holds it")
    }
  }

}

// MARK: - LinkBadge

/// Finder's symlink badge: a curved arrow in a light circle that sits over the icon's lower-left
/// corner. SF Symbols has no such arrow, so it's drawn here (`AliasArrow`). In Dark Mode the disc
/// takes the gray of the icon under it, so it isn't the brightest thing in the sidebar; on a
/// selected row it's bright again, like the white icon it sits on (#28).
private struct LinkBadge: View {

  // MARK: Internal

  var body: some View {
    Circle()
      .fill(Color(white: isDark ? 0.6 : 0.93))
      .overlay(Circle().stroke(.black.opacity(0.2), lineWidth: 0.5))
      .overlay(AliasArrow().fill(Color(white: isDark ? 0.1 : 0.15)).padding(1.1))
      .frame(width: 6.5, height: 6.5)
      .shadow(color: .black.opacity(0.2), radius: 0.5, y: 0.3)
      .offset(x: -1.5, y: 1)
  }

  // MARK: Private

  @Environment(\.colorScheme) private var colorScheme
  @Environment(\.backgroundProminence) private var backgroundProminence

  /// The dim badge: Dark Mode, on a row that isn't selected.
  private var isDark: Bool {
    colorScheme == .dark && backgroundProminence != .increased
  }

}

// MARK: - AliasArrow

/// Finder's alias arrow: a stem that rises and bends to an arrowhead pointing up and right.
private struct AliasArrow: Shape {
  func path(in rect: CGRect) -> Path {
    func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
      CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
    }

    var path = Path()
    // Arrowhead: a right-angled point at the top right.
    path.move(to: point(1, 0))
    path.addLine(to: point(1, 0.62))
    path.addLine(to: point(0.38, 0))
    path.closeSubpath()
    // Stem: from the bottom, curving up into the head.
    path.move(to: point(0.12, 1))
    path.addQuadCurve(to: point(0.62, 0.3), control: point(0.05, 0.55))
    path.addLine(to: point(0.78, 0.46))
    path.addQuadCurve(to: point(0.32, 1), control: point(0.3, 0.68))
    path.closeSubpath()
    return path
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
