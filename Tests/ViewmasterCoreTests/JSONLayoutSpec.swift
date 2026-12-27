import Testing
@testable import ViewmasterCore

enum JSONLayoutSpec {
  struct OneLine {
    @Test
    func `values go on lines of their own, indented`() {
      let expected = """
        {
          "film": "Heat",
          "years": [
            1995,
            2025
          ]
        }
        """

      #expect(JSONLayout.spreadOut("{\"film\":\"Heat\",\"years\":[1995,2025]}") == expected)
    }

    @Test
    func `spaces already there aren't doubled`() {
      #expect(JSONLayout.spreadOut("{ \"a\" : 1 }\n") == "{\n  \"a\": 1\n}")
    }

    @Test
    func `empty objects and lists stay on their line`() {
      #expect(JSONLayout.spreadOut("{\"a\":{ },\"b\":[]}") == "{\n  \"a\": {},\n  \"b\": []\n}")
    }

    @Test
    func `a string keeps its brackets, commas, spaces and escaped quotation marks`() {
      #expect(JSONLayout.spreadOut(#"["{a, b:  [\"c\\\"]}"]"#) == "[\n  " + #""{a, b:  [\"c\\\"]}""# + "\n]")
    }

    @Test
    func `numbers and the order of keys are kept as written`() {
      #expect(JSONLayout
        .spreadOut("{\"z\":1.10,\"a\":12345678901234567890}") == "{\n  \"z\": 1.10,\n  \"a\": 12345678901234567890\n}")
    }
  }

  struct LeftAlone {
    @Test(arguments: ["{\n\"a\":1}", "{\"a\":1", "{\"a\":1}{\"b\":2}", "\"just text\"", "12", ""])
    func `JSON on several lines, invalid JSON and single values show as they are`(text: String) {
      #expect(JSONLayout.spreadOut(text) == text)
    }
  }
}
