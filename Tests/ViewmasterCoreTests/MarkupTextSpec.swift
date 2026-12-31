import Foundation
import Testing
@testable import ViewmasterCore

enum MarkupTextSpec {

  // MARK: Internal

  struct Encodings {
    @Test
    func `UTF-8 is read as it is, whatever the file says`() throws {
      #expect(try read("<meta charset=\"shift_jis\">é", in: .utf8) == "<meta charset=\"shift_jis\">é")
    }

    @Test(arguments: [
      "<meta charset=\"shift_jis\">日本",
      "<META CHARSET=Shift_JIS>日本",
      "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=shift_jis\">日本",
      "<?xml version=\"1.0\" encoding=\"shift_jis\"?>日本",
    ])
    func `an older encoding is read when the file names it`(text: String) throws {
      #expect(try read(text, in: .shiftJIS) == text)
    }

    @Test(arguments: ["“é”", "<meta charset=\"iso-8859-1\">“é”", "<meta charset=\"no-such-thing\">“é”"])
    func `anything else is Windows Latin 1, as in browsers`(text: String) throws {
      #expect(try read(text, in: .windowsCP1252) == text)
    }

    @Test
    func `UTF-16 is known by its mark`() throws {
      #expect(try read("<p>é", in: .utf16) == "<p>é")
    }

    @Test
    func `bytes no encoding has still read as something`() {
      #expect(MarkupText.text(from: Data([0x41, 0x81, 0x42])).hasPrefix("A"))
    }
  }

  // MARK: Private

  private static func read(_ text: String, in encoding: String.Encoding) throws -> String {
    try MarkupText.text(from: #require(text.data(using: encoding)))
  }

}
