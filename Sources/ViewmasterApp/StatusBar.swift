import AppKit
import SwiftUI
import ViewmasterCore

// MARK: - StatusBar

/// The bar at the bottom of the pane: the path to what's showing, or where a link goes, or what
/// couldn't be found (spec 006, FR-012, FR-013). The split view attaches it, draws the system's glass
/// behind it, and hides it (FR-014); the page runs under it, as under the title bar.
struct StatusBar: View {

  // MARK: Internal

  /// Whether the bar shows, in every window; the View menu sets it.
  static let visibleKey = "isStatusBarVisible"

  let navigator: PageNavigator
  let theme: Theme

  var body: some View {
    // Centered, as Finder's is; at the left it read as part of the page (Ken, 2026-12-25).
    content
      .padding(.horizontal, 8)
      .frame(maxWidth: .infinity)
      .frame(height: 24)
      .background {
        // Over a page, WebKit colors the toolbar's glass and nothing colors this bar's.
        if navigator.isShowingPage {
          Color(nsColor: NSColor(theme.statusBar)).opacity(0.3)
        }
      }
  }

  // MARK: Private

  @ViewBuilder
  private var content: some View {
    switch navigator.statusLine {
    case .path(let parts):
      PathBar(parts: parts, didOpen: navigator.didOpen)

    case .link(let text),
         .message(let text):
      Text(text)
        .font(.callout)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .truncationMode(.middle)

    case nil:
      EmptyView()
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

    // Names alone, no icons (Ken, 2026-12-25).
    control.pathItems = parts.map { part in
      let item = NSPathControlItem()
      item.title = part.name
      return item
    }
  }

  /// As wide as the path, so the bar can center it, or the bar's width when it doesn't fit.
  func sizeThatFits(_ proposal: ProposedViewSize, nsView control: NSPathControl, context _: Context) -> CGSize? {
    let size = control.intrinsicContentSize
    return CGSize(width: min(size.width, proposal.width ?? size.width), height: size.height)
  }
}
