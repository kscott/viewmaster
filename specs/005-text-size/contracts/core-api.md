# Core API: text size

```swift
public struct TextSize: Codable, Equatable, Sendable {
  public enum Step: Sendable { case bigger, smaller }

  /// The theme's own size.
  public static let normal: TextSize

  /// A percentage of the theme's own size; always one of the steps.
  public let percent: Int

  /// The step nearest `percent`.
  public init(percent: Int)

  /// Never throws: a stored size that can't be read is the normal one.
  public init(from decoder: any Decoder)

  public var isNormal: Bool { get }
  public func canMove(_ step: Step) -> Bool

  /// One step on, or itself at an end.
  public func moved(_ step: Step) -> TextSize
}

extension WindowState {
  /// Changing it clears `place` and `textSize`: both belong to the page being left.
  public var selection: URL?

  /// Nil is the normal size. Optional so that state stored before sizes were remembered still reads.
  public var textSize: TextSize?
}
```

`PaneContent.showsPage` already says whether there's a page to size.
