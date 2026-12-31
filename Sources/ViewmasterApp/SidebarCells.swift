import AppKit
import ViewmasterCore

// MARK: - SidebarCellView

/// One sidebar row's content: its kind's symbol in the accent color, badged for a link; its name
/// with the extension, shortened in the middle; and at the trailing edge the padlock or U-turn of
/// a folder that doesn't open. A note is set in italics with no icon.
@MainActor
final class SidebarCellView: NSTableCellView {

  // MARK: Lifecycle

  override init(frame: NSRect) {
    super.init(frame: frame)

    // One column for every icon, sized with the row, so the names line up whatever the symbol's
    // own width; a note keeps the column empty and lines up too.
    let icon = NSImageView()
    icon.translatesAutoresizingMaskIntoConstraints = false
    icon.imageAlignment = .alignCenter
    icon.imageScaling = .scaleProportionallyDown

    name.translatesAutoresizingMaskIntoConstraints = false
    name.lineBreakMode = .byTruncatingMiddle
    name.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

    marker.translatesAutoresizingMaskIntoConstraints = false
    marker.setContentHuggingPriority(.required, for: .horizontal)
    marker.setContentCompressionResistancePriority(.required, for: .horizontal)

    // The badge beside the icon, not in it: the icon's tint would color it too.
    addSubview(icon)
    addSubview(badge)
    addSubview(name)
    addSubview(marker)
    imageView = icon
    textField = name

    // A heading has no icon column: its name starts at the cell's edge.
    nameAfterIcon = name.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 6)
    nameAtEdge = name.leadingAnchor.constraint(equalTo: leadingAnchor)

    NSLayoutConstraint.activate([
      icon.widthAnchor.constraint(equalTo: heightAnchor, multiplier: Self.iconColumnToRow),
      icon.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
      icon.centerYAnchor.constraint(equalTo: centerYAnchor),
      nameAfterIcon,
      name.trailingAnchor.constraint(lessThanOrEqualTo: marker.leadingAnchor, constant: -4),
      name.centerYAnchor.constraint(equalTo: centerYAnchor),
      marker.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
      marker.centerYAnchor.constraint(equalTo: centerYAnchor),
    ])
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  override var backgroundStyle: NSView.BackgroundStyle {
    didSet {
      badge.isOnSelection = backgroundStyle == .emphasized
      drawTint()
    }
  }

  /// The marker and badge take their size from the row, which the outline sets from the Sidebar
  /// icon size setting: the marker from the name's font, the badge from the symbol as drawn, over
  /// its lower-left corner.
  override func layout() {
    super.layout()
    sizeMarker()

    guard let icon = imageView, let size = icon.image?.size else {
      return
    }

    let side = size.height * Self.badgeToSymbol
    badge.frame = NSRect(
      x: icon.frame.midX - size.width / 2 - side * 0.2,
      y: icon.frame.midY - size.height / 2 - side * 0.15,
      width: side,
      height: side,
    )
  }

  /// Shows `row`: the folder row as the section heading, its name alone in the outline's heading
  /// font and Mail's dim gray; an item as itself; a note in italics.
  func show(_ row: OutlineRow, accent: NSColor) {
    self.accent = accent
    let isHeading = row.isFolderRow
    nameAfterIcon.isActive = !isHeading
    nameAtEdge.isActive = isHeading
    badge.isHidden = row.item?.isLink != true
    showMarker(row.marker)
    isDimmed = row.marker == .closed

    // VoiceOver says it's dimmed. The field stays enabled, since AppKit draws a disabled one's name in white.
    name.setAccessibilityEnabled(!isDimmed)

    // The outline styles a group row's `textField` its own way on every layout. Styling it back made
    // each layout ask for another, until AppKit stopped the app (#130), so a heading has none.
    textField = isHeading ? nil : name

    switch row.content {
    case .folder(let folder):
      imageView?.image = nil
      showHeading(folder.lastPathComponent)

    case .item(let item, _, _):
      showLabel(item.name, symbol: SidebarSymbol.name(for: item))

    case .note(let note, _):
      imageView?.image = nil
      textField?.stringValue = note
      textField?.textColor = .secondaryLabelColor
      textField?.font = textField?.font.map { NSFontManager.shared.convert($0, toHaveTrait: .italicFontMask) }
    }

    drawTint()
  }

  // MARK: Private

  /// The icon column's width as a share of the row's height: the folder symbol's own proportion.
  private static let iconColumnToRow = 0.75

  /// The link badge's width as a share of the symbol's height.
  private static let badgeToSymbol = 0.5

  private let name = NSTextField(labelWithString: "")
  private let badge = LinkBadgeView()
  private let marker = NSImageView()
  private var accent = NSColor.controlAccentColor
  private var nameAfterIcon = NSLayoutConstraint()
  private var nameAtEdge = NSLayoutConstraint()

  /// The marker's symbol and its size as a share of the name's font; nil for no marker.
  private var markerSymbol: (name: String, scale: Double)?

  /// The font size the marker was last drawn for.
  private var markerFontSize = 0.0

  /// Whether the item can't be opened, which makes its icon and name gray.
  private var isDimmed = false

  /// A gray padlock for a folder that can't be read; a larger U-turn, naming where it leads, for
  /// one that links back to a folder holding it (`docs/spec.md`). The chevron is the outline's own.
  private func showMarker(_ kind: OutlineRow.Marker) {
    marker.isHidden = [.none, .chevron, .closed].contains(kind)
    markerFontSize = 0

    switch kind {
    case .none,
         .chevron,
         .closed:
      markerSymbol = nil
      marker.toolTip = nil

    case .cannotRead:
      markerSymbol = ("lock.fill", 0.85)
      marker.contentTintColor = .tertiaryLabelColor
      marker.toolTip = "Can’t be read; select it to see why."

    case .loop(let targetName):
      markerSymbol = ("arrow.uturn.backward", 1)
      marker.contentTintColor = .secondaryLabelColor
      marker.toolTip = "Links to “\(targetName)”, which holds it"
    }
  }

  /// Draws the marker at the size of the name beside it, once per font size.
  private func sizeMarker() {
    let fontSize = textField?.font?.pointSize ?? NSFont.systemFontSize
    guard let markerSymbol, fontSize != markerFontSize else {
      return
    }

    markerFontSize = fontSize

    marker.image = NSImage(systemSymbolName: markerSymbol.name, accessibilityDescription: nil)?
      .withSymbolConfiguration(.init(pointSize: fontSize * markerSymbol.scale, weight: .semibold))
  }

  /// The names' size, bold, in Mail's dim gray (Ken, 2026-12-08: the system's smaller heading
  /// looked wrong here).
  private func showHeading(_ title: String) {
    name.stringValue = title
    name.font = .systemFont(ofSize: NSFont.systemFontSize, weight: .bold)
    name.textColor = .tertiaryLabelColor
  }

  private func showLabel(_ name: String, symbol: String) {
    imageView?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
      ?? NSImage(systemSymbolName: "doc", accessibilityDescription: nil)

    textField?.stringValue = name
    textField?.textColor = isDimmed ? .tertiaryLabelColor : .labelColor
  }

  /// The accent on a plain row; white on the selection, like the text beside it; gray when dimmed.
  private func drawTint() {
    if isDimmed {
      // A shade stronger than the name: its thin lines look fainter (Ken, 2026-12-30: "barely shows up").
      imageView?.contentTintColor = .secondaryLabelColor
    } else {
      imageView?.contentTintColor = backgroundStyle == .emphasized ? nil : accent
    }
  }

}

// MARK: - LinkBadgeView

/// Finder's symlink badge: a curved arrow in a light circle over the icon's lower-left corner.
/// SF Symbols has no such arrow, so it's drawn here. In Dark Mode the disc takes the gray of the
/// icon under it, so it isn't the brightest thing in the sidebar; on a selected row it's bright
/// again, like the white icon it sits on (#28).
@MainActor
final class LinkBadgeView: NSView {

  // MARK: Internal

  override var isFlipped: Bool {
    true
  }

  var isOnSelection = false {
    didSet { needsDisplay = true }
  }

  override func draw(_: NSRect) {
    guard !isOnSelection else {
      drawOnSelection()
      return
    }

    let isDark = effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
    let disc = NSBezierPath(ovalIn: bounds.insetBy(dx: 0.25, dy: 0.25))

    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = .black.withAlphaComponent(0.2)
    shadow.shadowBlurRadius = 0.5
    shadow.shadowOffset = NSSize(width: 0, height: -0.3)
    shadow.set()
    NSColor(white: isDark ? 0.6 : 0.93, alpha: 1).setFill()
    disc.fill()
    NSGraphicsContext.restoreGraphicsState()

    NSColor.black.withAlphaComponent(0.2).setStroke()
    disc.lineWidth = 0.5
    disc.stroke()

    NSColor(white: isDark ? 0.1 : 0.15, alpha: 1).setFill()
    Self.arrow(in: bounds.insetBy(dx: 1.1, dy: 1.1)).fill()
  }

  // MARK: Private

  /// Finder's alias arrow: a stem that rises and bends to an arrowhead pointing up and right.
  private static func arrow(in rect: NSRect) -> NSBezierPath {
    func point(_ x: CGFloat, _ y: CGFloat) -> NSPoint {
      NSPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
    }

    let path = NSBezierPath()
    // Arrowhead: a right-angled point at the top right.
    path.move(to: point(1, 0))
    path.line(to: point(1, 0.62))
    path.line(to: point(0.38, 0))
    path.close()
    // Stem: from the bottom, curving up into the head.
    path.move(to: point(0.12, 1))
    path.curve(to: point(0.62, 0.3), controlPoint: point(0.05, 0.55))
    path.line(to: point(0.78, 0.46))
    path.curve(to: point(0.32, 1), controlPoint: point(0.3, 0.68))
    path.close()
    return path
  }

  /// On the selection the icon is white, so a light disc would run into it: the badge is cut out
  /// of the icon with a ring of the selection's color, and its arrow takes that color too.
  private func drawOnSelection() {
    let selection = NSColor.selectedContentBackgroundColor
    selection.setFill()
    NSBezierPath(ovalIn: bounds).fill()

    NSColor.white.setFill()
    NSBezierPath(ovalIn: bounds.insetBy(dx: bounds.width * 0.12, dy: bounds.height * 0.12)).fill()

    selection.setFill()
    Self.arrow(in: bounds.insetBy(dx: bounds.width * 0.28, dy: bounds.height * 0.28)).fill()
  }

}
