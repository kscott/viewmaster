import Testing
@testable import ViewmasterCore

enum HTMLTextSpec {
  struct Escaped {
    @Test
    func `markup comes out as characters`() {
      #expect(HTMLText.escaped("<b>&amp;</b>") == "&lt;b&gt;&amp;amp;&lt;/b&gt;")
    }

    @Test
    func `a quotation mark can't end an attribute`() {
      #expect(HTMLText.escaped("say \"hi\"") == "say &quot;hi&quot;")
    }

    @Test
    func `accents, emoji and line breaks are kept`() {
      #expect(HTMLText.escaped("café 🎞️\r\n\t2") == "café 🎞️\r\n\t2")
    }
  }
}
