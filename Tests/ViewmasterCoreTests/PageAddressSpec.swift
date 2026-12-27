import Foundation
import Testing
@testable import ViewmasterCore

enum PageAddressSpec {

  // MARK: Internal

  struct FromFile {
    @Test
    func `a file's address is its path under the app's own scheme`() {
      #expect(PageAddress.address(of: file).absoluteString == "viewmaster-file:///Volumes/Notes/red.png")
    }

    @Test
    func `a folder's address keeps its trailing slash`() {
      #expect(PageAddress.address(of: folder).absoluteString == "viewmaster-file:///Volumes/Notes/My%20Projects/")
    }

    @Test
    func `a relative image resolves inside the folder's address`() throws {
      let image = try #require(URL(string: "red%20dot.png", relativeTo: PageAddress.address(of: folder)))

      #expect(PageAddress.file(at: image.absoluteURL)?.path == "/Volumes/Notes/My Projects/red dot.png")
    }
  }

  struct ToFile {
    @Test
    func `an address leads back to its file`() {
      #expect(PageAddress.file(at: PageAddress.address(of: file)) == file)
    }

    @Test
    func `a fragment survives the way back`() throws {
      let link = try #require(URL(string: "viewmaster-file:///notes/#fn1"))

      #expect(PageAddress.file(at: link)?.absoluteString == "file:///notes/#fn1")
    }

    @Test
    func `a web address isn't a file`() throws {
      #expect(PageAddress.file(at: try #require(URL(string: "https://example.com/red.png"))) == nil)
    }

    @Test
    func `an address naming a host isn't a file`() throws {
      #expect(PageAddress.file(at: try #require(URL(string: "viewmaster-file://elsewhere/red.png"))) == nil)
    }
  }

  struct Versions {
    @Test
    func `another version is another address`() {
      #expect(PageAddress.address(of: file, version: "1") != PageAddress.address(of: file, version: "2"))
    }

    @Test(arguments: ["red.png", "what?.png", "#1 100%.png"])
    func `a versioned address leads back to its file, whatever the name has in it`(name: String) {
      let named = folder.appendingPathComponent(name)

      #expect(PageAddress.file(at: PageAddress.address(of: named, version: "1-2")) == named)
    }
  }

  struct MIMETypes {
    @Test
    func `a stylesheet is served as CSS`() {
      #expect(PageAddress.mimeType(of: URL(fileURLWithPath: "/theme/github.css")) == "text/css")
    }

    @Test
    func `a script is served as JavaScript`() {
      #expect(PageAddress.mimeType(of: URL(fileURLWithPath: "/theme/viewmaster.js")) == "text/javascript")
    }

    @Test
    func `the page is served as HTML`() {
      #expect(PageAddress.mimeType(of: URL(fileURLWithPath: "/caches/page.html")) == "text/html")
    }

    @Test
    func `an image is served as its own type`() {
      #expect(PageAddress.mimeType(of: file) == "image/png")
    }

    @Test
    func `a file of no known type is served as plain bytes`() {
      #expect(PageAddress.mimeType(of: URL(fileURLWithPath: "/notes/blob.zzqq")) == "application/octet-stream")
    }
  }

  // MARK: Private

  private static let file = URL(fileURLWithPath: "/Volumes/Notes/red.png")
  private static let folder = URL(fileURLWithPath: "/Volumes/Notes/My Projects", isDirectory: true)

}
