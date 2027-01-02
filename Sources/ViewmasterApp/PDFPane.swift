import PDFKit
import ViewmasterCore

// MARK: - PDFPane

/// The PDF, and beside it the strip of page thumbnails when he wants it (spec 012, FR-008, FR-009).
final class PDFPane: NSView {

  // MARK: Lifecycle

  init(theme: Theme) {
    tint = TintOverlay(color: NSColor(theme.darkPaper))
    super.init(frame: .zero)

    viewer.darkPaper = theme.darkPaper
    viewer.displayMode = .singlePageContinuous
    viewer.autoScales = true
    addSubview(viewer)
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  let viewer = GuardedPDFView()

  /// The strip, while it shows.
  private(set) var strip: PDFThumbnailView?

  /// How much of the pane the bars cover.
  var covered = NSEdgeInsets() {
    didSet { needsLayout = true }
  }

  var showsThumbnails = false {
    didSet {
      if showsThumbnails != oldValue {
        showOrHideStrip()
      }
    }
  }

  override func layout() {
    super.layout()

    let stripWidth = strip == nil ? 0 : Self.stripWidth
    let stripFrame = NSRect(
      x: 0,
      y: covered.bottom,
      width: stripWidth,
      height: max(0, bounds.height - covered.top - covered.bottom),
    )

    strip?.frame = stripFrame
    tint.frame = stripFrame
    viewer.frame = NSRect(x: stripWidth, y: 0, width: max(0, bounds.width - stripWidth), height: bounds.height)

    // The window's own bars are taken into account already.
    let uncounted = max(0, covered.bottom - safeAreaInsets.bottom)
    viewer.additionalSafeAreaInsets = NSEdgeInsets(top: 0, left: 0, bottom: uncounted, right: 0)
  }

  // MARK: Private

  private static let stripWidth = 140.0
  private static let thumbnailSize = NSSize(width: 100, height: 130)

  private let tint: TintOverlay

  private func showOrHideStrip() {
    strip?.removeFromSuperview()
    tint.removeFromSuperview()
    strip = nil

    if showsThumbnails {
      let strip = PDFThumbnailView()
      strip.thumbnailSize = Self.thumbnailSize
      strip.backgroundColor = viewer.backgroundColor
      strip.pdfView = viewer
      addSubview(strip)
      addSubview(tint)
      self.strip = strip

      // It marks the page he's on only when it hears of a change, so it hears of one now.
      NotificationCenter.default.post(name: .PDFViewPageChanged, object: viewer)
    }

    needsLayout = true
  }

}

// MARK: - TintOverlay

/// Tints the thumbnails behind it in dark mode, since PDFKit makes them without the tint the pages have, and lets
/// every click through.
private final class TintOverlay: NSView {

  // MARK: Lifecycle

  init(color: NSColor) {
    super.init(frame: .zero)
    wantsLayer = true
    layer?.backgroundColor = color.cgColor
    layer?.compositingFilter = "multiplyBlendMode"
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  override func hitTest(_: NSPoint) -> NSView? {
    nil
  }

  override func viewDidChangeEffectiveAppearance() {
    super.viewDidChangeEffectiveAppearance()
    isHidden = effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) != .darkAqua
  }

}
