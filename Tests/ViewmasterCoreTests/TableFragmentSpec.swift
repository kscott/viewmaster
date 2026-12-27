import Testing
@testable import ViewmasterCore

enum TableFragmentSpec {
  struct Rows {
    @Test
    func `the first row is the header`() {
      let html = TableFragment.html(from: [["Film"], ["Heat"]])

      #expect(html.hasSuffix("<thead><tr><th>Film</th></tr></thead><tbody><tr><td>Heat</td></tr></tbody></table>"))
    }

    @Test
    func `markup in a cell is shown, not run`() {
      #expect(TableFragment.html(from: [["<img src=x>"]]).contains("<th>&lt;img src=x&gt;</th>"))
    }

    @Test
    func `a line break in a cell is a line break in the table`() {
      #expect(TableFragment.html(from: [["a\r\nb\n\nc"]]).contains("<th>a<br>b<br><br>c</th>"))
    }
  }
}
