import AppKit
import SwiftUI
import ViewmasterCore

// MARK: - PathBar

/// The bar at the bottom of the pane, under the status bar: the path from the opened folder to what's
/// showing, at the left as in Finder (spec 006, FR-012; #119).
struct PathBar: View {

  // MARK: Internal

  let navigator: PageNavigator
  let finder: PageFinder
  let theme: Theme

  var body: some View {
    PathControl(parts: navigator.path, didOpen: navigator.didOpen)
      .frame(maxWidth: .infinity, alignment: .leading)
      .bottomBar(
        isOverPage: navigator.isShowingPage,
        isTopmost: !StatusBar.isShown(isChosen: isStatusBarVisible, finder: finder),
        theme: theme,
      )
  }

  // MARK: Private

  @AppStorage(BottomBar.status.visibleKey) private var isStatusBarVisible = true

}

// MARK: - PathControl

/// AppKit's path control: a double-click on a folder shows it.
private struct PathControl: NSViewRepresentable {
  @MainActor
  final class Coordinator: NSObject {

    var parts = [PathPart]()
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

  let parts: [PathPart]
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
}
