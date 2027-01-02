import Foundation
import Testing
@testable import ViewmasterCore

enum PDFClickSpec {

  // MARK: Internal

  struct Places {
    @Test
    func `a place in the PDF goes there as a note's heading does`() throws {
      let link = try #require(PDFClick.page(PDFPlace(page: 11)).link(in: manual))
      let target = LinkTarget(link: link, page: manual, root: URL(filePath: "/"), reader: FolderReader())

      #expect(target == .heading(id: "page=12"))
    }

    @Test
    func `how far down the page is part of the link`() {
      let link = PDFClick.page(PDFPlace(page: 11, down: 500)).link(in: manual)

      #expect(link?.fragment(percentEncoded: false) == "page=12&view=FitH,500.0")
    }
  }

  struct Addresses {
    @Test
    func `a web link is its own address`() throws {
      let address = try #require(URL(string: "https://example.com/film?id=1#cast"))

      #expect(PDFClick.address(address).link(in: manual) == address)
    }

    @Test
    func `a path goes from the folder the PDF is in`() throws {
      let address = try #require(URL(string: "../plan.md#ports"))

      #expect(PDFClick.address(address).link(in: manual)?.absoluteString == "file:///Users/ken/Notes/plan.md#ports")
    }
  }

  struct AnythingElse {
    @Test
    func `a script, a program or a Print button leads nowhere`() {
      #expect(PDFClick.other.link(in: manual) == nil)
    }
  }

  // MARK: Private

  private static let manual = URL(filePath: "/Users/ken/Notes/work/manual.pdf")

}
