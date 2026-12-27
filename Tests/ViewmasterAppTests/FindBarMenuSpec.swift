import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct FindBarMenuSpec {

  // MARK: Internal

  @MainActor
  struct Options {
    @Test
    func `the options in use are checked`() {
      let checked = menu().items.filter { $0.state == .on }.map(\.title)
      #expect(checked == ["Ignore Case", "Wrap Around", "Contains"])
    }

    @Test
    func `picking one carries the options with that one changed`() throws {
      let item = try #require(menu().item(withTitle: "Ignore Case"))
      let choice = try #require(item.representedObject as? FindBarMenu.Choice)
      var expected = FindOptions()
      expected.ignoresCase.toggle()
      #expect(options(in: choice) == expected)
    }
  }

  @MainActor
  struct Recent {
    @Test
    func `with no recent searches there's nothing to clear`() {
      #expect(menu().item(withTitle: "Clear Recent Searches") == nil)
    }

    @Test
    func `recent searches follow the options, then the way to clear them`() {
      let titles = menu(recentSearches: ["relay", "lamp"]).items.suffix(5).map(\.title)
      #expect(titles == ["Recent Searches", "relay", "lamp", "", "Clear Recent Searches"])
    }
  }

  // MARK: Private

  @MainActor
  private static func menu(recentSearches: [String] = []) -> NSMenu {
    FindBarMenu.menu(
      options: FindOptions(),
      recentSearches: recentSearches,
      target: NSObject(),
      action: #selector(NSObject.description),
    )
  }

  private static func options(in choice: FindBarMenu.Choice) -> FindOptions? {
    switch choice {
    case .options(let options): options
    case .recentSearch,
         .clearRecentSearches: nil
    }
  }

}
