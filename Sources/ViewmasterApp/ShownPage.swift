import ViewmasterCore

// MARK: - ShownPage

/// What a window asks of the page on screen, whatever draws it: where it is, and what Find needs. Asked of a
/// page that's gone, nothing happens.
@MainActor
protocol ShownPage: AnyObject {

  /// Where the page is now; nil when it can't say.
  func position(completion: @escaping @MainActor (PagePosition?) -> Void)

  /// Moves the page to `start`, its text ending up at `size`, or drawn at `zoom`.
  func start(at start: PageStart, showing size: TextSize, zoom: Zoom, completion: @escaping @MainActor () -> Void)

  /// Looks for `pattern`, highlighting what it finds when `marks` says so. `completion` gets nil when the page
  /// couldn't be searched.
  func search(_ pattern: FindPattern, marks: Bool, completion: @escaping @MainActor (FindAnswer?) -> Void)

  /// Makes a match the current one.
  func show(_ match: Int, scrolls: Bool)

  /// Selects a match, as if he had.
  func select(_ match: Int)

  /// Forgets the search and its highlights.
  func clear()

  /// The page's text changed, so what was found in it is out of date.
  func pageChanged()

  func selectedText(completion: @escaping @MainActor (String) -> Void)

  /// Scrolls to what's selected.
  func showSelection()

  func takeKeyboard()

}

// MARK: - FindAnswer

/// What the page found: how many matches, the first at or below the top of the screen, and the one that's
/// selected, if one is.
struct FindAnswer: Equatable {
  let count: Int
  let firstOnScreen: Int
  let selected: Int?
}
