import Foundation

/// What one window has shown, in order, and where in it he is: what Back and Forward move through
/// (spec 006, FR-008, FR-010).
public struct Trail: Equatable, Sendable {

  // MARK: Lifecycle

  /// Starts at what the window first shows; nil is the opened folder.
  public init(item: URL? = nil) {
    stops = [Stop(id: 0, item: item)]
  }

  // MARK: Public

  /// One thing the window showed, and the place he left it at.
  public struct Stop: Equatable, Sendable {
    /// Tells this visit from another to the same item.
    public let id: Int

    /// Nil is the opened folder.
    public let item: URL?

    public fileprivate(set) var position = PagePosition.start
    public fileprivate(set) var size = TextSize.normal

    /// How large a picture or a PDF was drawn; going back to it draws it that way again.
    public fileprivate(set) var zoom = Zoom.automatic

    /// How far an HTML page was zoomed.
    public fileprivate(set) var pageZoom = TextSize.normal

    /// Whether a PDF had its thumbnails beside it.
    public fileprivate(set) var showsThumbnails = false

    /// The page starts where he left it.
    public var start: PageStart {
      .place(position, size: size)
    }
  }

  public enum Direction: Equatable, Sendable {
    case back
    case forward
  }

  /// How he got to something new.
  public enum Way: Equatable, Sendable {
    /// A link, or a click in the sidebar.
    case click

    /// An arrow key in the sidebar, which may only be passing through.
    case arrowKey
  }

  /// Leaving an item sooner than this with the arrow keys is passing it, not reading it.
  public static let passingTime: TimeInterval = 1

  public var current: Stop {
    stops[index]
  }

  /// What Back or Forward leads to; nil when there's nowhere to go.
  public func next(_ direction: Direction) -> Stop? {
    let next = index(direction)
    return stops.indices.contains(next) ? stops[next] : nil
  }

  /// Somewhere new. What was forward is gone; an item he only passed is replaced.
  public mutating func visit(_ item: URL?, by way: Way, at time: Date) {
    stops.removeSubrange((index + 1)...)

    if way == .arrowKey, let arrowedAt, time.timeIntervalSince(arrowedAt) < Self.passingTime {
      stops.removeLast()
    }

    // Back at the item he set out from, having only passed others: he never left it.
    if way == .arrowKey, let last = stops.last, last.item == item {
      arrowedAt = nil
    } else {
      add(item)
      arrowedAt = way == .arrowKey ? time : nil
    }

    index = stops.count - 1
  }

  /// Somewhere else in what's showing: a heading, a footnote or the top.
  public mutating func jump() {
    stops.removeSubrange((index + 1)...)
    add(current.item)
    arrowedAt = nil
    index = stops.count - 1
  }

  /// Where he left the stop `id`. A stop that's gone since is left alone.
  public mutating func leave(
    _ id: Int,
    at position: PagePosition,
    size: TextSize,
    zoom: Zoom = .automatic,
    pageZoom: TextSize = .normal,
    showsThumbnails: Bool = false,
  ) {
    if let left = stops.firstIndex(where: { $0.id == id }) {
      stops[left].position = position
      stops[left].size = size
      stops[left].zoom = zoom
      stops[left].pageZoom = pageZoom
      stops[left].showsThumbnails = showsThumbnails
    }
  }

  /// Back or Forward; at an end, nothing.
  public mutating func go(_ direction: Direction) {
    if next(direction) != nil {
      index = index(direction)
      arrowedAt = nil
    }
  }

  /// Forgets what Back or Forward leads to, because it's gone from the disk.
  public mutating func forget(_ direction: Direction) {
    guard next(direction) != nil else {
      return
    }

    stops.remove(at: index(direction))

    if direction == .back {
      index -= 1
    }
  }

  // MARK: Private

  private var stops: [Stop]
  private var index = 0
  private var lastID = 0

  /// When an arrow key brought him to the current stop; nil when something else did.
  private var arrowedAt: Date?

  private func index(_ direction: Direction) -> Int {
    switch direction {
    case .back: index - 1
    case .forward: index + 1
    }
  }

  private mutating func add(_ item: URL?) {
    lastID += 1
    stops.append(Stop(id: lastID, item: item))
  }

}
