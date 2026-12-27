import SwiftUI
import ViewmasterCore

/// The bar above the path bar: where the link he points at goes, or what couldn't be found
/// (spec 006, FR-007, FR-013), with the find bar at its left while finding (#126).
struct StatusBar: View {
  let navigator: PageNavigator
  let finder: PageFinder
  let theme: Theme

  var body: some View {
    HStack(spacing: 14) {
      if finder.isOpen {
        FindBar(finder: finder)
      }

      // Centered, as Finder's is; at the left it read as part of the page (Ken, 2026-12-25). While
      // finding, that's the middle of the space beside the find bar (Ken, 2026-12-27).
      Text(navigator.statusLine?.text ?? "")
        .font(.callout)
        .foregroundStyle(.secondary)
        .lineLimit(1)
        .truncationMode(.middle)
        .frame(maxWidth: .infinity)
    }
    .bottomBar(isOverPage: navigator.isShowingPage, isTopmost: true, theme: theme)
  }

  /// Finding shows the bar even when he has it hidden, until the find bar closes (Ken, 2026-12-27).
  static func isShown(isChosen: Bool, finder: PageFinder) -> Bool {
    isChosen || finder.isOpen
  }
}
