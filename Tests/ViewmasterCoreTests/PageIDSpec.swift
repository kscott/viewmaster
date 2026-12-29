import Foundation
import Testing
@testable import ViewmasterCore

enum PageIDSpec {

  // MARK: Internal

  struct Documents {
    @Test
    func `a note's source is another document than its page`() {
      #expect(PageID(item: plan, form: .page) != PageID(item: plan, form: .source))
    }
  }

  // MARK: Private

  private static let plan = URL(fileURLWithPath: "/notes/plan.md")

}
