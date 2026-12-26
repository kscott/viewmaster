import AppKit
import ViewmasterCore

/// The Back and Forward arrows before the title, dimmed with nowhere to go (spec 006, FR-009).
@MainActor
final class TrailToolbarItem: NSObject {

  // MARK: Lifecycle

  init(navigator: PageNavigator) {
    self.navigator = navigator

    super.init()

    arrows.target = self
    arrows.action = #selector(didClick)
    arrows.setToolTip("Back", forSegment: 0)
    arrows.setToolTip("Forward", forSegment: 1)

    item.label = "Back/Forward"
    item.view = arrows
    item.isNavigational = true

    // As high as the find bar's, so opening it doesn't move the arrows to the overflow menu.
    item.visibilityPriority = .high

    dim()
  }

  // MARK: Internal

  let item = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("Trail"))

  // MARK: Private

  /// In the arrows' order.
  private static let directions = [Trail.Direction.back, .forward]

  private let navigator: PageNavigator

  /// The size of Finder's; a toolbar item group makes the same control wider.
  private let arrows = NSSegmentedControl(
    images: [("chevron.backward", "Back"), ("chevron.forward", "Forward")].compactMap { symbol, name in
      NSImage(systemSymbolName: symbol, accessibilityDescription: name)
    },
    trackingMode: .momentary,
    target: nil,
    action: nil,
  )

  @objc
  private func didClick() {
    if Self.directions.indices.contains(arrows.selectedSegment) {
      navigator.go(Self.directions[arrows.selectedSegment])
    }
  }

  /// Dims the arrows as the trail stands, then waits for the next change.
  private func dim() {
    withObservationTracking {
      for (segment, direction) in Self.directions.enumerated() {
        arrows.setEnabled(navigator.canGo(direction), forSegment: segment)
      }
    } onChange: { [weak self] in
      Task { @MainActor in self?.dim() }
    }
  }

}
