import AppKit
import ViewmasterCore

/// The find bar: standard Mac controls, compact, at the right under the title bar. Draws one
/// window's `PageFinder` and passes on what Ken types and clicks.
@MainActor
final class FindBarController: NSSplitViewItemAccessoryViewController, NSSearchFieldDelegate {

  // MARK: Lifecycle

  init(finder: PageFinder) {
    self.finder = finder
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  /// Told whenever the bar's place or height may have changed.
  var didLayout: (() -> Void)?

  /// Whether the keyboard is in the bar: in the field's editor, or on a button.
  var hasFocus: Bool {
    (view.window?.firstResponder as? NSView)?.isDescendant(of: view) ?? false
  }

  override func loadView() {
    field.delegate = self
    field.target = self
    field.action = #selector(didSearch)
    field.sendsSearchStringImmediately = true
    field.placeholderString = "Find"

    count.alignment = .center
    count.textColor = .secondaryLabelColor
    count.font = .monospacedDigitSystemFont(ofSize: NSFont.smallSystemFontSize, weight: .regular)

    arrows.target = self
    arrows.action = #selector(didClickArrow)
    arrows.setToolTip("Find Previous", forSegment: 0)
    arrows.setToolTip("Find Next", forSegment: 1)

    let done = NSButton(title: "Done", target: self, action: #selector(didClickDone))
    let row = NSStackView(views: [field, count, arrows, done])
    row.translatesAutoresizingMaskIntoConstraints = false

    view = NSView()
    view.addSubview(row)

    NSLayoutConstraint.activate([
      field.widthAnchor.constraint(equalToConstant: Self.fieldWidth),
      count.widthAnchor.constraint(greaterThanOrEqualToConstant: Self.countWidth),
      row.topAnchor.constraint(equalTo: view.topAnchor),
      row.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      row.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      row.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor),
    ])
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    showSearch()
    showMenu()
  }

  override func viewDidLayout() {
    super.viewDidLayout()
    didLayout?()
  }

  /// The field takes the keyboard with its text selected, so typing replaces it.
  func focus() {
    isHidden = false
    field.stringValue = finder.text
    view.window?.makeFirstResponder(field)

    // Showing the bar moves it without a layout of its own, so its new place is reported here.
    view.window?.layoutIfNeeded()
    didLayout?()
  }

  func controlTextDidChange(_: Notification) {
    finder.didType(field.stringValue)
  }

  /// Taken here, before AppKit can beep or send the field's own action.
  func control(_: NSControl, textView _: NSTextView, doCommandBy selector: Selector) -> Bool {
    switch selector {
    case #selector(NSResponder.insertNewline(_:)):
      let isShiftDown = NSApp.currentEvent?.modifierFlags.contains(.shift) ?? false
      finder.step(isShiftDown ? .previous : .next)
      return true

    case #selector(NSResponder.cancelOperation(_:)):
      finder.close()
      return true

    default:
      return false
    }
  }

  // MARK: Private

  private static let fieldWidth = 200.0

  /// Room for "9999 of 9999", so the arrows stay put as the count changes.
  private static let countWidth = 76.0

  private let finder: PageFinder
  private let field = NSSearchField()
  private let count = NSTextField(labelWithString: "")

  private let arrows = NSSegmentedControl(
    images: [
      NSImage(systemSymbolName: "chevron.left", accessibilityDescription: "Find Previous"),
      NSImage(systemSymbolName: "chevron.right", accessibilityDescription: "Find Next"),
    ].compactMap(\.self),
    trackingMode: .momentary,
    target: nil,
    action: nil,
  )

  /// Draws the search, then waits for its next change.
  private func showSearch() {
    withObservationTracking {
      isHidden = !finder.isOpen
      count.stringValue = finder.label
      arrows.isEnabled = finder.hasMatches

      if field.stringValue != finder.text {
        field.stringValue = finder.text
      }
    } onChange: { [weak self] in
      Task { @MainActor in self?.showSearch() }
    }
  }

  /// The search field copies its menu, so a change of option or recent searches makes a new one.
  private func showMenu() {
    withObservationTracking {
      field.searchMenuTemplate = FindBarMenu.menu(
        options: finder.options,
        recentSearches: finder.recentSearches.texts,
        target: self,
        action: #selector(didPick),
      )
    } onChange: { [weak self] in
      Task { @MainActor in self?.showMenu() }
    }
  }

  /// The field's clear button.
  @objc
  private func didSearch() {
    finder.didType(field.stringValue)
  }

  @objc
  private func didClickArrow() {
    finder.step(arrows.selectedSegment == 0 ? .previous : .next)
  }

  @objc
  private func didClickDone() {
    finder.close()
  }

  @objc
  private func didPick(_ item: NSMenuItem) {
    switch item.representedObject as? FindBarMenu.Choice {
    case .options(let options):
      finder.didChange(options)
    case .recentSearch(let text):
      finder.didPickRecent(text)
    case .clearRecentSearches:
      finder.clearRecentSearches()
    case nil:
      break
    }
  }

}
