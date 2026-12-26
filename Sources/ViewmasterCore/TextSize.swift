/// How big a page's text is beside the theme's own size, and the steps it moves in (spec 005,
/// FR-001, FR-006, FR-007).
public struct TextSize: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  /// The step nearest `percent`, so a size stored before the steps changed still means something.
  public init(percent: Int) {
    let withinSteps = min(max(percent, Self.smallest), Self.biggest)
    self.percent = Self.steps.reduce(Self.smallest) { nearest, step in
      abs(step - withinSteps) < abs(nearest - withinSteps) ? step : nearest
    }
  }

  /// Never throws: a stored size that can't be read is the normal one. An error here would take
  /// every remembered window with it (`OpenFolders`).
  public init(from decoder: any Decoder) {
    let stored = try? decoder.singleValueContainer().decode(Int.self)
    self = stored.map(Self.init(percent:)) ?? .normal
  }

  // MARK: Public

  /// A step to the next size up or down.
  public enum Step: Sendable {
    case bigger
    case smaller
  }

  /// The theme's own size.
  public static let normal = TextSize(percent: 100)

  /// A percentage of the theme's own size; always one of the steps.
  public let percent: Int

  public var isNormal: Bool {
    self == .normal
  }

  public func canMove(_ step: Step) -> Bool {
    percent(after: step) != nil
  }

  /// One step on, or this size at an end.
  public func moved(_ step: Step) -> TextSize {
    percent(after: step).map(Self.init(percent:)) ?? self
  }

  public func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    try container.encode(percent)
  }

  // MARK: Private

  private static let smallest = 50
  private static let biggest = 200

  /// In order. The biggest is twice the normal size (SC-003); past that, words in a heading break in
  /// the narrowest pane (research).
  private static let steps = [smallest, 75, 85, 100, 115, 125, 150, 175, biggest]

  /// Nil at an end.
  private func percent(after step: Step) -> Int? {
    switch step {
    case .bigger: Self.steps.first { $0 > percent }
    case .smaller: Self.steps.last { $0 < percent }
    }
  }

}
