import Observation
import ViewmasterCore

// MARK: - PageFinder

/// One window's search: has the page look for the pattern Core makes, and keeps the options, the
/// current match and the recent searches. Asks Core; decides nothing.
@MainActor
@Observable
final class PageFinder {

  // MARK: Lifecycle

  init(pasteboard: FindPasteboard) {
    self.pasteboard = pasteboard
  }

  // MARK: Internal

  /// The page the search looks in; nil until the pane has had one.
  @ObservationIgnored var page: (any ShownPage)?

  /// Told on every ⌘F, so the bar shows and its field takes the keyboard.
  @ObservationIgnored var didOpen: (() -> Void)?

  /// Told when the bar closes, so the keyboard goes back to the page.
  @ObservationIgnored var didClose: (() -> Void)?

  private(set) var isOpen = false
  private(set) var text = ""
  private(set) var options = FindOptions()
  private(set) var recentSearches = RecentSearches()

  /// Whether the pane shows a page to look in.
  private(set) var isPageShown = false

  /// Whether anything is selected on the page.
  private(set) var hasSelection = false

  var canStep: Bool {
    isPageShown && !searchText.isEmpty
  }

  /// Whether the bar shows a current match; never while it's closed.
  var hasMatches: Bool {
    position?.current != nil
  }

  var canJump: Bool {
    hasMatches || hasSelection
  }

  /// "3 of 5", "Not found", or that the page couldn't be searched (constitution V).
  var label: String {
    hasFailed ? "Can’t search" : position?.label ?? ""
  }

  /// ⌘F: opens the bar with the last search, or goes back to its field.
  func open() {
    if !isOpen {
      text = pasteboard.text
      isOpen = true
      search(from: .screen)
    }

    didOpen?()
  }

  /// Options go back to the defaults, so a forgotten one can't hide text next time (FR-013).
  func close() {
    guard isOpen else {
      return
    }

    isOpen = false
    options = FindOptions()
    clear()
    didClose?()
  }

  func didType(_ text: String) {
    guard text != self.text else {
      return
    }

    self.text = text
    pasteboard.share(text)
    search(from: .screen)
  }

  func didChange(_ options: FindOptions) {
    self.options = options
    search(from: .screen)
  }

  func didPickRecent(_ text: String) {
    recentSearches.add(text)
    didType(text)
  }

  func clearRecentSearches() {
    recentSearches.clear()
  }

  /// Goes to the next or previous match. With the bar closed it looks for the shared text from
  /// the selection, and selects what it finds.
  func step(_ step: FindPosition.Step) {
    guard isOpen else {
      search(from: .selection(step))
      return
    }

    recentSearches.add(text)

    if isSearching {
      waitingSteps.append(step)
    } else if let position {
      show(position.moved(step, wrappingAround: options.wrapsAround))
    }
  }

  /// ⌘E. The search goes on from the selected match.
  func useSelection() {
    page?.selectedText { [weak self] selected in
      guard let self, !selected.isEmpty else {
        return
      }

      pasteboard.share(selected)

      if isOpen {
        text = selected
        search(from: .selection(nil))
      }
    }
  }

  /// ⌘J: back to the current match while the bar shows one, otherwise to what's selected.
  func jumpToSelection() {
    if let position, hasMatches {
      show(position)
    } else {
      page?.showSelection()
    }
  }

  /// The pane shows something: another document, or no page, closes the bar (FR-010). The same
  /// one, changed on disk, doesn't.
  func didShow(documentID: PageID?, isPage: Bool) {
    if documentID != self.documentID || !isPage {
      close()
      hasSelection = false
    }

    self.documentID = documentID
    isPageShown = isPage
  }

  /// A page finished loading: the search, if there's one, starts over in it.
  func didLoadPage() {
    hasSelection = false

    if isOpen {
      search(from: .screen)
    }
  }

  /// The page was updated in place: the search goes on in its new text, without scrolling.
  func didUpdatePage() {
    page?.pageChanged()

    if isOpen {
      search(from: .current)
    }
  }

  func didChangeSelection(_ hasSelection: Bool) {
    self.hasSelection = hasSelection
  }

  // MARK: Private

  private let pasteboard: FindPasteboard
  private var position: FindPosition?
  private var hasFailed = false

  @ObservationIgnored private var documentID: PageID?

  /// Tells the answer to the latest search from the answer to one it replaced.
  @ObservationIgnored private var searchID = 0
  @ObservationIgnored private var isSearching = false

  /// Steps asked for before the search was answered: a quick Return after typing.
  @ObservationIgnored private var waitingSteps = [FindPosition.Step]()

  /// With the bar closed, ⌘G looks for the shared text (FR-008).
  private var searchText: String {
    isOpen ? text : pasteboard.text
  }

  private func search(from start: SearchStart) {
    guard let pattern = FindPattern(text: searchText, options: options) else {
      clear()
      return
    }

    searchID += 1
    isSearching = true
    waitingSteps = []

    page?.search(pattern, marks: isOpen) { [weak self, searchID] answer in
      if let self, searchID == self.searchID {
        isSearching = false
        didSearch(answer, from: start)
      }
    }
  }

  private func didSearch(_ answer: FindAnswer?, from start: SearchStart) {
    hasFailed = answer == nil

    guard let answer else {
      position = nil
      return
    }

    guard isOpen else {
      select(FindPosition(
        count: answer.count,
        firstOnScreen: answer.firstOnScreen,
        selected: answer.selected,
        step: start.step,
      ))

      return
    }

    let first = FindPosition(count: answer.count, current: answer.firstOnScreen)

    switch start {
    case .screen:
      show(first)
    case .selection:
      show(FindPosition(count: answer.count, current: answer.selected ?? answer.firstOnScreen))
    case .current:
      show(position?.updated(count: answer.count) ?? first, scrolls: false)
    }

    for step in waitingSteps {
      self.step(step)
    }

    waitingSteps = []
  }

  private func show(_ position: FindPosition, scrolls: Bool = true) {
    self.position = position

    if let current = position.current {
      page?.show(current, scrolls: scrolls)
    }
  }

  /// Finding with the bar closed selects the match, as Mac apps do. When there's none the bar
  /// opens to say so (constitution V), since Find makes no sound.
  private func select(_ position: FindPosition) {
    guard let current = position.current else {
      open()
      return
    }

    page?.takeKeyboard()
    page?.select(current)
  }

  private func clear() {
    searchID += 1
    isSearching = false
    waitingSteps = []
    hasFailed = false
    position = nil
    page?.clear()
  }

}

// MARK: - SearchStart

/// Where a search starts from.
private enum SearchStart {
  /// The first match on screen.
  case screen

  /// The match that's current now.
  case current

  /// The match that's selected, or a step from it.
  case selection(FindPosition.Step?)

  // MARK: Internal

  var step: FindPosition.Step? {
    switch self {
    case .selection(let step): step
    case .screen,
         .current: nil
    }
  }
}
