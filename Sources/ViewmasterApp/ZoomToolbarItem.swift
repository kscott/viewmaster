import AppKit
import ViewmasterCore

/// The Zoom Out and Zoom In buttons at the right of the toolbar: ⌘− and ⌘+ for its own window's page,
/// named and dimmed as their View menu items are (spec 009).
@MainActor
final class ZoomToolbarItem: NSObject {

  // MARK: Lifecycle

  init(model: FolderWindowModel) {
    self.model = model

    super.init()

    buttons.target = self
    buttons.action = #selector(didClick)

    item.label = "Zoom"
    item.view = buttons

    showCommands()
  }

  // MARK: Internal

  let item = NSToolbarItem(itemIdentifier: NSToolbarItem.Identifier("Zoom"))

  // MARK: Private

  /// In the buttons' order.
  private static let commands = [SizeCommand.step(.smaller), .step(.bigger)]

  private let model: FolderWindowModel

  /// Built as the Back and Forward arrows are, so the two look alike.
  private let buttons = NSSegmentedControl(
    images: ["minus.magnifyingglass", "plus.magnifyingglass"].compactMap { symbol in
      NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
    },
    trackingMode: .momentary,
    target: nil,
    action: nil,
  )

  @objc
  private func didClick() {
    if Self.commands.indices.contains(buttons.selectedSegment) {
      model.resize(Self.commands[buttons.selectedSegment])
    }
  }

  /// Names and dims the buttons for the page showing, then waits for the next change.
  private func showCommands() {
    withObservationTracking {
      for (segment, command) in Self.commands.enumerated() {
        let title = command.title(for: model.sizing)
        buttons.setToolTip(title, forSegment: segment)
        buttons.image(forSegment: segment)?.accessibilityDescription = title
        buttons.setEnabled(model.canResize(command), forSegment: segment)
      }
    } onChange: { [weak self] in
      Task { @MainActor in self?.showCommands() }
    }
  }

}
