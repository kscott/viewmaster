import Testing
@testable import ViewmasterCore

enum DelimitedTextSpec {
  struct Cells {
    @Test
    func `commas part cells and lines part rows`() {
      #expect(DelimitedText.rows(in: "a,b\n1,2\n", delimiter: .comma) == [["a", "b"], ["1", "2"]])
    }

    @Test
    func `tabs part cells in a .tsv, and commas don't`() {
      #expect(DelimitedText.rows(in: "a,b\tc", delimiter: .tab) == [["a,b", "c"]])
    }

    @Test
    func `an empty last cell is still a cell`() {
      #expect(DelimitedText.rows(in: "a,b,\n", delimiter: .comma) == [["a", "b", ""]])
    }
  }

  struct Quoted {
    @Test
    func `a quoted cell keeps its commas and line breaks`() {
      #expect(DelimitedText.rows(in: "\"a, b\nc\",d", delimiter: .comma) == [["a, b\nc", "d"]])
    }

    @Test
    func `two quotation marks in a quoted cell are one`() {
      #expect(DelimitedText.rows(in: "\"say \"\"hi\"\"\",b", delimiter: .comma) == [["say \"hi\"", "b"]])
    }

    @Test
    func `a quotation mark inside an unquoted cell is kept`() {
      #expect(DelimitedText.rows(in: "27\" screen,b", delimiter: .comma) == [["27\" screen", "b"]])
    }

    @Test
    func `text after the closing quotation mark is kept`() {
      #expect(DelimitedText.rows(in: "\"a\" b,c", delimiter: .comma) == [["a b", "c"]])
    }

    @Test
    func `a quotation mark that's never closed takes the rest of the file`() {
      #expect(DelimitedText.rows(in: "\"a,b\nc", delimiter: .comma) == [["a,b\nc"]])
    }
  }

  struct Lines {
    @Test(arguments: ["a\r\nb\r\n", "a\rb\r", "a\nb"])
    func `lines end the Windows, old Mac or Unix way, the last with or without one`(text: String) {
      #expect(DelimitedText.rows(in: text, delimiter: .comma) == [["a"], ["b"]])
    }

    @Test
    func `a byte order mark isn't part of the first cell`() {
      #expect(DelimitedText.rows(in: "\u{FEFF}a,b", delimiter: .comma) == [["a", "b"]])
    }

    @Test
    func `short rows are filled out with empty cells`() {
      #expect(DelimitedText.rows(in: "a\n1,2,3", delimiter: .comma) == [["a", "", ""], ["1", "2", "3"]])
    }

    @Test
    func `an empty file has no rows`() {
      #expect(DelimitedText.rows(in: "", delimiter: .comma) == [])
    }
  }
}
