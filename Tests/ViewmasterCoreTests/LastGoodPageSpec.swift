import Foundation
import Testing
@testable import ViewmasterCore

enum LastGoodPageSpec {

  // MARK: Internal

  struct Keeping {
    @Test(arguments: [PaneProblem.Kind.unreadable(reason: "It’s damaged."), .empty])
    func `a PDF stays when its file is suddenly broken or empty, to be tried again`(kind: PaneProblem.Kind) {
      var page = LastGoodPage()

      #expect(page.answer(to: problem(kind), showing: pdf, at: start) == .keep(tryAgainAfter: .milliseconds(500)))
    }

    @Test
    func `after three seconds the window says what's wrong`() {
      var page = LastGoodPage()
      _ = page.answer(to: problem(.empty), showing: pdf, at: start)

      #expect(page.answer(to: problem(.empty), showing: pdf, at: start + 3) == .show)
    }

    @Test
    func `once it reads again, the next time it breaks gets its own three seconds`() {
      var page = LastGoodPage()
      _ = page.answer(to: problem(.empty), showing: pdf, at: start)
      _ = page.answer(to: pdf, showing: pdf, at: start + 1)

      #expect(page.answer(to: problem(.empty), showing: pdf, at: start + 4) != .show)
    }
  }

  struct Showing {
    @Test(arguments: [PaneProblem.Kind.missing, .tooBig])
    func `a PDF that's gone or too big isn't half-written`(kind: PaneProblem.Kind) {
      var page = LastGoodPage()

      #expect(page.answer(to: problem(kind), showing: pdf, at: start) == .show)
    }

    @Test
    func `a new version shows`() {
      var page = LastGoodPage()

      #expect(page.answer(to: pdf, showing: pdf, at: start) == .show)
    }

    @Test(arguments: [PaneContent.notReadYet, page(.built(html: "", fragment: ""))])
    func `only a PDF is kept`(showing: PaneContent) {
      var page = LastGoodPage()

      #expect(page.answer(to: problem(.empty), showing: showing, at: start) == .show)
    }
  }

  // MARK: Private

  private static let start = Date(timeIntervalSinceReferenceDate: 0)
  private static let pdf = page(.pdf(version: "1", data: Data(), password: nil))

  private static func problem(_ kind: PaneProblem.Kind) -> PaneContent {
    .problem(PaneProblem(itemName: "bill.pdf", kind: kind))
  }

  private static func page(_ contents: PageContents) -> PaneContent {
    let file = URL(filePath: "/Users/ken/Notes/bill.pdf")
    return .page(RenderedPage(id: PageID(item: file, form: .page), contents: contents, file: file))
  }

}
