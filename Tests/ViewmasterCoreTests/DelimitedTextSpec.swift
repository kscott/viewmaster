import Testing
@testable import ViewmasterCore

enum DelimitedTextSpec {
  struct Cells {
    @Test
    func `commas part cells and lines part rows`() {
      #expect(DelimitedText.rows(in: "a,b\n1,2\n", named: .comma) == [["a", "b"], ["1", "2"]])
    }

    @Test
    func `tabs part cells in a .tsv, and commas don't`() {
      #expect(DelimitedText.rows(in: "a,b\tc", named: .tab) == [["a,b", "c"]])
    }

    @Test
    func `a .csv parted by something else has its own columns`() {
      let text = "\"Title\"|\"Year\"\n\"Good, Bad, Ugly\"|\"1966\"\n"
      #expect(DelimitedText.rows(in: text, named: .comma) == [["Title", "Year"], ["Good, Bad, Ugly", "1966"]])
    }

    @Test
    func `an empty last cell is still a cell`() {
      #expect(DelimitedText.rows(in: "a,b,\n", named: .comma) == [["a", "b", ""]])
    }
  }

  struct Quoted {
    @Test
    func `a quoted cell keeps its commas and line breaks`() {
      #expect(DelimitedText.rows(in: "\"a, b\nc\",d", named: .comma) == [["a, b\nc", "d"]])
    }

    @Test
    func `two quotation marks in a quoted cell are one`() {
      #expect(DelimitedText.rows(in: "\"say \"\"hi\"\"\",b", named: .comma) == [["say \"hi\"", "b"]])
    }

    @Test
    func `a quotation mark inside an unquoted cell is kept`() {
      #expect(DelimitedText.rows(in: "27\" screen,b", named: .comma) == [["27\" screen", "b"]])
    }

    @Test
    func `text after the closing quotation mark is kept`() {
      #expect(DelimitedText.rows(in: "\"a\" b,c", named: .comma) == [["a b", "c"]])
    }

    @Test
    func `a quotation mark that's never closed takes the rest of the file`() {
      #expect(DelimitedText.rows(in: "\"a,b\nc", named: .comma) == [["a,b\nc"]])
    }
  }

  struct Lines {
    @Test(arguments: ["a\r\nb\r\n", "a\rb\r", "a\nb"])
    func `lines end the Windows, old Mac or Unix way, the last with or without one`(text: String) {
      #expect(DelimitedText.rows(in: text, named: .comma) == [["a"], ["b"]])
    }

    @Test
    func `a byte order mark isn't part of the first cell`() {
      #expect(DelimitedText.rows(in: "\u{FEFF}a,b", named: .comma) == [["a", "b"]])
    }

    @Test
    func `short rows are filled out with empty cells`() {
      #expect(DelimitedText.rows(in: "a\n1,2,3", named: .comma) == [["a", "", ""], ["1", "2", "3"]])
    }

    @Test
    func `an empty file has no rows`() {
      #expect(DelimitedText.rows(in: "", named: .comma) == [])
    }
  }
}
