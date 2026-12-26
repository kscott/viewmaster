import AppKit
import ViewmasterCore

/// The Back and Forward arrows before the title, dimmed with nowhere to go (spec 006, FR-009).
@MainActor
final class TrailToolbarItem: NSObject {

  // MARK: Lifecycle

  init(navigator: PageNavigator) {
    self.navigator = navigator

    item = NSToolbarItemGroup(
      itemIdentifier: NSToolbarItem.Identifier("Trail"),
      images: ["chevron.backward", "chevron.forward"].compactMap {
        NSImage(systemSymbolName: $0, accessibilityDescription: nil)
      },
      selectionMode: .momentary,
      labels: ["Back", "Forward"],
      target: nil,
      action: nil,
    )

    super.init()

    item.label = "Back/Forward"
    item.isNavigational = true
    item.target = self
    item.action = #selector(didClick)
    item.autovalidates = false

    // As high as the find bar's, so opening it doesn't move the arrows to the overflow menu.
    item.visibilityPriority = .high

    for arrow in item.subitems {
      arrow.toolTip = arrow.label
      arrow.autovalidates = false
    }

    dim()
  }

  // MARK: Internal

  let item: NSToolbarItemGroup

  // MARK: Private

  /// In the arrows' order.
  private static let directions = [Trail.Direction.back, .forward]

  private let navigator: PageNavigator

  @objc
  private func didClick() {
    if Self.directions.indices.contains(item.selectedIndex) {
      navigator.go(Self.directions[item.selectedIndex])
    }
  }

  /// Dims the arrows as the trail stands, then waits for the next change.
  private func dim() {
    withObservationTracking {
      for (arrow, direction) in zip(item.subitems, Self.directions) {
        arrow.isEnabled = navigator.canGo(direction)
      }
    } onChange: { [weak self] in
      Task { @MainActor in self?.dim() }
    }
  }

}
