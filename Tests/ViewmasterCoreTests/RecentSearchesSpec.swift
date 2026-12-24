import Testing
@testable import ViewmasterCore

enum RecentSearchesSpec {

  // MARK: Internal

  struct Adding {
    @Test
    func `the latest search comes first`() {
      #expect(searches("reel", "disc").texts == ["disc", "reel"])
    }

    @Test
    func `a repeated search is listed once, moved to the top`() {
      #expect(searches("reel", "disc", "reel").texts == ["reel", "disc"])
    }

    @Test
    func `the same search in another case is listed once, as last typed`() {
      #expect(searches("reel", "disc", "Reel").texts == ["Reel", "disc"])
    }

    @Test
    func `an empty search isn't listed`() {
      #expect(searches("reel", "").texts == ["reel"])
    }

    @Test
    func `past the limit, the oldest goes`() {
      let recent = (0...RecentSearches.limit).reduce(into: RecentSearches()) { $0.add("search \($1)") }

      #expect(recent.texts.last == "search 1")
    }
  }

  struct Clearing {
    @Test
    func `clearing leaves none`() {
      var recent = searches("reel", "disc")
      recent.clear()

      #expect(recent.texts.isEmpty)
    }
  }

  // MARK: Private

  private static func searches(_ texts: String...) -> RecentSearches {
    texts.reduce(into: RecentSearches()) { $0.add($1) }
  }

}
