/// How large a picture or a PDF is drawn, and the steps it moves in (spec 008, FR-002, FR-006, FR-012; spec
/// 012, FR-006).
///
/// This isn't `TextSize`, though both answer to ⌘+: a photo fitted to the window can be a tenth of its
/// full size, and fitting follows the window, which no percentage does.
public enum Zoom: Codable, Equatable, Sendable {
  /// As it opens: a picture at its own size, or shrunk to fit; a PDF's page filling the width.
  case automatic

  /// As large as fits the window, a small picture enlarged. A PDF has no use for it.
  case fit

  /// This percentage of a picture's full size, or of the size a PDF would print.
  case percent(Double)

  // MARK: Lifecycle

  /// Never throws: a stored zoom that can't be read is how a picture opens. An error here would take
  /// every remembered window with it (`OpenFolders`).
  public init(from decoder: any Decoder) {
    let stored = try? decoder.singleValueContainer()

    if let percent = try? stored?.decode(Double.self), Self.range.contains(percent) {
      self = .percent(percent)
    } else if let name = try? stored?.decode(String.self), name == Self.fitName {
      self = .fit
    } else {
      self = .automatic
    }
  }

  // MARK: Public

  /// The smallest and largest anything is drawn, as percentages.
  public static let range = 1.0...1600.0

  public static let fullSize = 100.0

  /// Full size. An SVG has no size in pixels, so its actual size is the window's (Ken, 2026-12-27).
  public static func actualSize(of format: PictureFormat) -> Zoom {
    switch format {
    case .bitmap: .percent(fullSize)
    case .svg: .fit
    }
  }

  /// One step on from `drawnPercent`, the size the picture is drawn at now; nil at an end. Full size is
  /// never stepped over.
  public static func moved(_ step: SizeStep, from drawnPercent: Double) -> Zoom? {
    let unlimited =
      switch step {
      case .bigger: drawnPercent * stepFactor
      case .smaller: drawnPercent / stepFactor
      }

    let next = min(max(unlimited, range.lowerBound), range.upperBound)
    let isAtEnd =
      switch step {
      case .bigger: next < drawnPercent + tolerance
      case .smaller: next > drawnPercent - tolerance
      }

    guard !isAtEnd else {
      return nil
    }

    let stepsOverFullSize = !isFullSize(drawnPercent) && (drawnPercent < fullSize) != (next < fullSize)
    return .percent(stepsOverFullSize ? fullSize : next)
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()

    switch self {
    case .automatic: try container.encode("automatic")
    case .fit: try container.encode(Self.fitName)
    case .percent(let percent): try container.encode(percent)
    }
  }

  // MARK: Internal

  /// Whether a picture drawn at `drawnPercent` is already at full size, however it got there.
  static func isFullSize(_ drawnPercent: Double) -> Bool {
    abs(drawnPercent - fullSize) < tolerance
  }

  // MARK: Private

  private static let stepFactor = 1.25

  /// The page measures what it drew, so a percentage can come back a hair off.
  private static let tolerance = 0.01

  private static let fitName = "fit"
}
