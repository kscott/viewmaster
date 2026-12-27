import Foundation
import Testing
@testable import ViewmasterCore

enum PageFileSpec {
  struct AsItIs {
    @Test
    func `a file is served as it is`() throws {
      let folder = try TemporaryFolder()
      let theme = try folder.file("github.css", "body {}")

      #expect(try PageFile(at: PageAddress.address(of: theme)).data == Data("body {}".utf8))
    }

    @Test
    func `a file is served as its own type`() throws {
      let folder = try TemporaryFolder()

      #expect(try PageFile(at: PageAddress.address(of: folder.file("github.css"))).mimeType == "text/css")
    }

    @Test
    func `a photo in a note is served as it is`() throws {
      let folder = try TemporaryFolder()
      let photo = try folder.data("photo.jpg", SampleImage.data(.jpeg))

      #expect(try PageFile(at: PageAddress.address(of: photo)).mimeType == "image/jpeg")
    }
  }

  struct Converted {
    @Test
    func `an icon file is served as PNG`() throws {
      let folder = try TemporaryFolder()
      let icon = try folder.data("App.ICNS", SampleImage.data(.icns, widths: [16]))

      #expect(try PageFile(at: PageAddress.address(of: icon)).mimeType == "image/png")
    }

    @Test
    func `an icon file's largest picture is what's served`() throws {
      let folder = try TemporaryFolder()
      let icon = try folder.data("App.icns", SampleImage.data(.icns, widths: [16, 32]))

      #expect(try SampleImage.width(of: PageFile(at: PageAddress.address(of: icon)).data) == 32)
    }

    @Test
    func `a photo on its own page is served as TIFF, which draws sooner`() throws {
      let folder = try TemporaryFolder()
      let photo = try folder.data("photo.jpg", SampleImage.data(.jpeg))

      #expect(try PageFile(at: PageAddress.address(of: photo, version: "1")).mimeType == "image/tiff")
    }

    @Test
    func `a photo that can't be converted is served as it is`() throws {
      let folder = try TemporaryFolder()
      let photo = try folder.file("photo.jpg", "not a photo")

      #expect(try PageFile(at: PageAddress.address(of: photo, version: "1")).mimeType == "image/jpeg")
    }
  }

  struct Problems {
    @Test
    func `a file that isn't there can't be served`() throws {
      let folder = try TemporaryFolder()
      let gone = PageAddress.address(of: folder.url.appendingPathComponent("gone.png"))

      #expect(throws: CocoaError.self) { try PageFile(at: gone) }
    }

    @Test
    func `an address on the web isn't served`() throws {
      let address = try #require(URL(string: "https://example.com/a.png"))

      #expect(throws: URLError(.unsupportedURL)) { try PageFile(at: address) }
    }
  }
}
