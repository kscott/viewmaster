import Foundation
import Testing
@testable import ViewmasterCore

enum TextMatchSpec {

  // MARK: Internal

  struct Finding {
    @Test
    func `matches come page by page, in reading order`() throws {
      #expect(try matches(of: "fish", in: ["a fish, a fish", "", "fish"]) == [
        TextMatch(page: 0, range: NSRange(location: 2, length: 4)),
        TextMatch(page: 0, range: NSRange(location: 10, length: 4)),
        TextMatch(page: 2, range: NSRange(location: 0, length: 4)),
      ])
    }

    @Test
    func `a match can run onto the next line`() throws {
      #expect(try matches(of: "sword fish", in: ["a sword\nfish"]).count == 1)
    }

    @Test
    func `a match never runs onto the next page`() throws {
      #expect(try matches(of: "sword fish", in: ["a sword", "fish"]).isEmpty)
    }

    @Test
    func `characters are counted as the PDF viewer counts them, an emoji as two`() throws {
      #expect(try matches(of: "fish", in: ["🐟 fish"]).first?.range == NSRange(location: 3, length: 4))
    }
  }

  struct Options {
    @Test(arguments: [(true, 2), (false, 1)])
    func `capitals count only when he says so`(ignoresCase: Bool, count: Int) throws {
      #expect(try matches(of: "fish", in: ["Fish fish"], FindOptions(ignoresCase: ignoresCase)).count == count)
    }

    @Test
    func `a full word isn't found inside another`() throws {
      #expect(try matches(of: "fish", in: ["swordfish fish"], FindOptions(match: .fullWord)).count == 1)
    }

    @Test
    func `a straight apostrophe finds a curly one`() throws {
      #expect(try matches(of: "Ken's", in: ["Ken’s"]).count == 1)
    }

    @Test(arguments: ["a.b", "(", "[x]", "C++", "a|b", #"\d"#, "and/or", "👍🏽", "$5 ^ {2}"])
    func `punctuation is looked for as typed`(text: String) throws {
      #expect(try matches(of: text, in: ["axb 7 \(text) end"]).count == 1)
    }
  }

  // MARK: Private

  private static func matches(
    of text: String,
    in pages: [String],
    _ options: FindOptions = FindOptions(),
  ) throws -> [TextMatch] {
    try #require(FindPattern(text: text, options: options)).matches(inPages: pages)
  }

}
