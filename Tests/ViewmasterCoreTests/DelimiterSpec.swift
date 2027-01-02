import Testing
@testable import ViewmasterCore

enum DelimiterSpec {

  struct InAFileNamedCSV {

    // MARK: Internal

    @Test(arguments: [(",", Delimiter.comma), (";", .semicolon), ("\t", .tab), ("|", .pipe)])
    func `what parts the columns is found in the file`(mark: String, delimiter: Delimiter) {
      let text = [["Title", "Year"], ["Alien", "1979"], ["Aliens", "1986"]].map { $0.joined(separator: mark) }
      #expect(found(in: text.joined(separator: "\n")) == delimiter)
    }

    @Test
    func `commas in quoted cells don't count`() {
      #expect(found(in: "\"Title\"|\"Year\"\n\"Good, Bad, Ugly\"|\"1966\"\n\"Oh, God!\"|\"1977\"") == .pipe)
    }

    @Test
    func `decimal commas don't make columns of semicolons`() {
      #expect(found(in: "Item;Price\nPen;1,50\nInk;12,95\nPaper;8,25") == .semicolon)
    }

    @Test
    func `a comma in some of the titles doesn't either`() {
      #expect(found(in: "Title|Year\nAlien|1979\nGood, Bad, Ugly|1966\nAliens|1986") == .pipe)
    }

    @Test
    func `a title above the columns doesn't hide them`() {
      #expect(found(in: "My films\n\nTitle;Year\nAlien;1979\nAliens;1986") == .semicolon)
    }

    @Test
    func `when two fit as well, the name decides`() {
      #expect(found(in: "a|b,c|d\n1|2,3|4") == .comma)
    }

    @Test
    func `a single column is as its name says`() {
      #expect(found(in: "Title\nAlien\nGood, Bad, Ugly\nAliens") == .comma)
    }

    @Test
    func `an empty file is as its name says`() {
      #expect(found(in: "") == .comma)
    }

    @Test
    func `of two that the name doesn't say, the one with more columns`() {
      #expect(found(in: "a;b|c|d\n1;2|3|4") == .pipe)
    }

    // MARK: Private

    private func found(in text: String) -> Delimiter {
      Delimiter(in: Array(text.utf8), named: .comma)
    }

  }

  struct InAFileNamedTSV {
    @Test
    func `tabs are found though every row has commas`() {
      #expect(Delimiter(in: Array("a,b\tc,d\n1,2\t3,4".utf8), named: .tab) == .tab)
    }

    @Test
    func `without a tab in it, commas are`() {
      #expect(Delimiter(in: Array("a,b\n1,2".utf8), named: .tab) == .comma)
    }
  }

}
