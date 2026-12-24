import JavaScriptCore
import Testing
@testable import ViewmasterCore

/// Runs each pattern in JavaScriptCore, the engine the page runs it in.
enum FindPatternSpec {

  // MARK: Internal

  struct SearchText {
    @Test
    func `text is found wherever it appears`() throws {
      #expect(try matches(of: "need", in: "needle, needles, unneeded") == ["need", "need", "need"])
    }

    @Test
    func `no text makes no pattern`() {
      #expect(FindPattern(text: "", options: FindOptions()) == nil)
    }

    @Test(arguments: ["a.b", "(", "[x]", "50%?", "C++", "$5 ^ {2}", "a|b", #"\d"#, "and/or", "- [ ]"])
    func `punctuation is looked for as typed`(text: String) throws {
      #expect(try matches(of: text, in: "axb 7 \(text) end") == [text])
    }

    @Test
    func `punctuation with an accent after it is looked for as typed`() throws {
      #expect(try matches(of: "(\u{301}", in: "a (\u{301} b") == ["(\u{301}"])
    }

    @Test
    func `spaces count as typed`() throws {
      #expect(try matches(of: "one two", in: "one two, onetwo") == ["one two"])
    }

    @Test
    func `an emoji is found whole`() throws {
      #expect(try matches(of: "👍🏽", in: "ok 👍🏽 fine") == ["👍🏽"])
    }
  }

  struct AsItReads {
    @Test
    func `a space matches a line break in the file`() throws {
      #expect(try matches(of: "one two", in: "one\ntwo, one  two") == ["one\ntwo", "one  two"])
    }

    @Test
    func `a backslash before an s is looked for as typed`() throws {
      #expect(try matches(of: #"\s\s"#, in: #"\s\s \sss\s"#) == [#"\s\s"#])
    }

    @Test
    func `text is never found across two paragraphs`() throws {
      #expect(try matches(of: "one two", in: "one\0two").isEmpty)
    }

    @Test(arguments: ["'", "‘", "’", "‚", "‛", "‹", "›", "׳"])
    func `every single quotation mark matches every other, as in the Mac's own search`(mark: String) throws {
      #expect(try matches(of: mark, in: "'‘’‚‛‹›׳\"").count == 8)
    }

    @Test(arguments: ["\"", "“", "”", "„", "‟", "«", "»", "״"])
    func `every double quotation mark matches every other, as in the Mac's own search`(mark: String) throws {
      #expect(try matches(of: mark, in: "\"“”„‟«»״'").count == 8)
    }

    @Test(arguments: ["Ken's", "Ken’s", "Ken‘s"])
    func `an apostrophe matches straight or curly`(text: String) throws {
      #expect(try matches(of: text, in: "Ken’s, Ken's") == ["Ken’s", "Ken's"])
    }

    @Test(arguments: ["\"reel\"", "“reel”"])
    func `quotation marks match straight or curly`(text: String) throws {
      #expect(try matches(of: text, in: "“reel” \"reel\"") == ["“reel”", "\"reel\""])
    }
  }

  struct Case {
    @Test
    func `ignoring case finds every capitalization`() throws {
      #expect(try matches(of: "needle", in: "Needle NEEDLE needle") == ["Needle", "NEEDLE", "needle"])
    }

    @Test
    func `ignoring case covers accented letters`() throws {
      #expect(try matches(of: "été", in: "Été ÉTÉ") == ["Été", "ÉTÉ"])
    }

    @Test
    func `minding case finds only what was typed`() throws {
      let options = FindOptions(ignoresCase: false)

      #expect(try matches(of: "Needle", in: "Needle NEEDLE needle", options: options) == ["Needle"])
    }
  }

  struct StartsWith {

    // MARK: Internal

    @Test
    func `the start of a word matches`() throws {
      #expect(try matches(of: "need", in: "needle (need) “needs”", options: options).count == 3)
    }

    @Test(arguments: ["unneeded", "éneed", "e\u{301}need", "4need", "_need"])
    func `the middle of a word doesn't`(word: String) throws {
      #expect(try matches(of: "need", in: word, options: options).isEmpty)
    }

    // MARK: Private

    private let options = FindOptions(match: .startsWith)

  }

  struct FullWord {

    // MARK: Internal

    @Test
    func `a whole word matches beside spaces, punctuation and the ends of the text`() throws {
      #expect(try matches(of: "need", in: "need, (need) need", options: options).count == 3)
    }

    @Test(arguments: ["needle", "unneed", "needé", "neede\u{301}", "need4", "need_"])
    func `part of a word doesn't`(word: String) throws {
      #expect(try matches(of: "need", in: word, options: options).isEmpty)
    }

    @Test
    func `a letter with its accent added on isn't the plain letter`() throws {
      #expect(try matches(of: "cafe", in: "cafe\u{301}", options: options).isEmpty)
    }

    // MARK: Private

    private let options = FindOptions(match: .fullWord)

  }

  // MARK: Private

  private static func matches(
    of text: String,
    in sample: String,
    options: FindOptions = FindOptions(),
  ) throws -> [String] {
    let pattern = try #require(FindPattern(text: text, options: options))
    let context = try #require(JSContext())
    let find = context.evaluateScript(
      "(source, flags, sample) => Array.from(sample.matchAll(new RegExp(source, flags)), match => match[0])"
    )

    let found = find?.call(withArguments: [pattern.source, pattern.flags, sample])

    try #require(context.exception == nil)
    return try #require(found?.toArray() as? [String])
  }

}
