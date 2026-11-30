import Foundation

/// What one folder window remembers: the selection, open folders and the sidebar's shape.
public struct WindowState: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    selection: URL? = nil,
    expanded: Set<URL> = [],
    sidebarWidth: Double = Self.defaultSidebarWidth,
    isSidebarVisible: Bool = true,
  ) {
    self.selection = selection
    self.expanded = expanded
    self.sidebarWidth = sidebarWidth
    self.isSidebarVisible = isSidebarVisible
  }

  // MARK: Public

  public static let defaultSidebarWidth = 240.0

  /// Nil shows the top folder (spec clarification 2).
  public var selection: URL?
  public var expanded: Set<URL>
  public var sidebarWidth: Double
  public var isSidebarVisible: Bool

}
