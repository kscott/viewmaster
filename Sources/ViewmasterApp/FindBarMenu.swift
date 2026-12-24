import AppKit
import ViewmasterCore

/// The search field's menu: the options with those in use checked, then the recent searches
/// (FR-011, FR-012).
@MainActor
enum FindBarMenu {

  // MARK: Internal

  /// What picking an item asks for; each item carries its own.
  enum Choice {
    case options(FindOptions)
    case recentSearch(String)
    case clearRecentSearches
  }

  static func menu(options: FindOptions, recentSearches: [String], target: AnyObject, action: Selector) -> NSMenu {
    func item(_ title: String, _ choice: Choice, isOn: Bool = false) -> NSMenuItem {
      let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
      item.target = target
      item.representedObject = choice
      item.state = isOn ? .on : .off
      return item
    }

    func option(_ title: String, isOn: Bool, change: (inout FindOptions) -> Void) -> NSMenuItem {
      var changed = options
      change(&changed)
      return item(title, .options(changed), isOn: isOn)
    }

    let menu = NSMenu()

    menu.items = [
      option("Ignore Case", isOn: options.ignoresCase) { $0.ignoresCase.toggle() },
      option("Wrap Around", isOn: options.wrapsAround) { $0.wrapsAround.toggle() },
      .separator(),
    ] + FindOptions.Match.allCases.map { match in
      option(title(of: match), isOn: options.match == match) { $0.match = match }
    }

    if !recentSearches.isEmpty {
      menu.items += [.separator(), .sectionHeader(title: "Recent Searches")]
      menu.items += recentSearches.map { item($0, .recentSearch($0)) }
      menu.items += [.separator(), item("Clear Recent Searches", .clearRecentSearches)]
    }

    return menu
  }

  // MARK: Private

  private static func title(of match: FindOptions.Match) -> String {
    switch match {
    case .contains: "Contains"
    case .startsWith: "Starts With"
    case .fullWord: "Full Word"
    }
  }

}
