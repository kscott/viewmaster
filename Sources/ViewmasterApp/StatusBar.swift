import AppKit
import SwiftUI
import ViewmasterCore

// MARK: - StatusBar

/// The bar below the page: the path to what's showing, or where a link goes, or what couldn't be
/// found (spec 006, FR-012, FR-013). Hidden, it's not there at all (FR-014).
struct StatusBar: View {

  // MARK: Internal

  /// Whether the bar shows, in every window; the View menu sets it.
  static let visibleKey = "isStatusBarVisible"

  let navigator: PageNavigator

  var body: some View {
    if isVisible, let line = navigator.statusLine {
      Divider()

      content(line)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .frame(height: 24)
    }
  }

  // MARK: Private

  @AppStorage(Self.visibleKey) private var isVisible = true

  @ViewBuilder
  private func content(_ line: StatusLine) -> some View {
    switch line {
    case .path(let parts):
      PathBar(parts: parts, didOpen: navigator.didOpen)

    case .link(let text),
         .message(let text):
      Text(text)
        .font(.callout)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .truncationMode(.middle)
        .padding(.leading, 4)
    }
  }

}

// MARK: - StatusBarItem

/// View > Hide Status Bar, or Show Status Bar (spec 006, FR-014).
struct StatusBarItem: View {

  // MARK: Internal

  var body: some View {
    Button(isVisible ? "Hide Status Bar" : "Show Status Bar") {
      isVisible.toggle()
    }
    .keyboardShortcut("/")
  }

  // MARK: Private

  @AppStorage(StatusBar.visibleKey) private var isVisible = true

}

// MARK: - PathBar

/// AppKit's path control, as at the bottom of a Finder window: a double-click on a folder shows it.
private struct PathBar: NSViewRepresentable {

  // MARK: Internal

  @MainActor
  final class Coordinator: NSObject {

    var parts = [StatusLine.PathPart]()
    var didOpen: ((URL) -> Void)?

    @objc
    func didDoubleClick(_ control: NSPathControl) {
      guard
        let clicked = control.clickedPathItem,
        let index = control.pathItems.firstIndex(where: { $0 === clicked }),
        parts.indices.contains(index),
        parts[index].kind == .folder
      else {
        return
      }

      didOpen?(parts[index].url)
    }

  }

  let parts: [StatusLine.PathPart]
  let didOpen: (URL) -> Void

  func makeCoordinator() -> Coordinator {
    Coordinator()
  }

  func makeNSView(context: Context) -> NSPathControl {
    let control = NSPathControl()
    control.pathStyle = .standard
    control.isEditable = false
    control.controlSize = .small
    control.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
    control.focusRingType = .none
    control.refusesFirstResponder = true
    control.target = context.coordinator
    control.doubleAction = #selector(Coordinator.didDoubleClick)

    // A long path shortens inside the bar instead of widening the window.
    control.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return control
  }

  func updateNSView(_ control: NSPathControl, context: Context) {
    context.coordinator.didOpen = didOpen

    guard context.coordinator.parts != parts else {
      return
    }

    context.coordinator.parts = parts
    control.pathItems = parts.map(Self.item)
  }

  // MARK: Private

  /// The same symbol and color as the item's row in the sidebar.
  private static func item(_ part: StatusLine.PathPart) -> NSPathControlItem {
    let item = NSPathControlItem()
    item.title = part.name

    item.image = NSImage(systemSymbolName: part.symbol, accessibilityDescription: nil)?
      .withSymbolConfiguration(.init(paletteColors: [.sidebarAccent(.github)]))

    return item
  }

}
