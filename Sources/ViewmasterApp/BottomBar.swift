import AppKit
import SwiftUI
import ViewmasterCore

// MARK: - BottomBar

/// Which of the bars at the bottom of every window show, as the View menu sets them (spec 006, FR-014).
enum BottomBar: String {
  case path = "isPathBarVisible"
  case status = "isStatusBarVisible"

  /// Where the setting is stored.
  var visibleKey: String {
    rawValue
  }
}

// MARK: - BottomBarItem

/// View > Hide Path Bar or Hide Status Bar, and Show when it's hidden.
struct BottomBarItem: View {

  // MARK: Lifecycle

  /// `defaults` is where the app keeps its settings.
  init(_ bar: BottomBar, defaults: UserDefaults) {
    self.bar = bar
    _isVisible = AppStorage(wrappedValue: true, bar.visibleKey, store: defaults)
  }

  // MARK: Internal

  var body: some View {
    // Finder's shortcuts.
    switch bar {
    case .path:
      Button(isVisible ? "Hide Path Bar" : "Show Path Bar") { isVisible.toggle() }
        .keyboardShortcut("p", modifiers: [.option, .command])

    case .status:
      Button(isVisible ? "Hide Status Bar" : "Show Status Bar") { isVisible.toggle() }
        .keyboardShortcut("/")
    }
  }

  // MARK: Private

  @AppStorage private var isVisible: Bool

  private let bar: BottomBar

}

extension View {
  /// The bars' shared size and color. The split view draws the system's glass behind them; over a page,
  /// WebKit colors the toolbar's glass and nothing colors theirs, so the theme does.
  /// The one line is where the page goes under; the bars run together, as Finder's do.
  func bottomBar(isOverPage: Bool, isTopmost: Bool, theme: Theme) -> some View {
    padding(.horizontal, 8)
      .frame(height: 24)
      .background {
        if isOverPage {
          Color(nsColor: NSColor(theme.bottomBars)).opacity(0.3)
        }
      }
      .overlay(alignment: .top) {
        if isTopmost {
          Divider()
        }
      }
  }
}
