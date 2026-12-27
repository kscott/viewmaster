import Foundation
import Testing
@testable import ViewmasterCore

enum PictureFragmentSpec {

  // MARK: Internal

  struct Pictures {
    @Test
    func `an SVG is an image that carries its own data`() throws {
      let html = try PictureFragment.html(from: circle, name: "icon.svg")

      #expect(html.hasSuffix("src=\"data:image/svg+xml;base64,\(Data(circle.utf8).base64EncodedString())\">"))
    }

    @Test
    func `the image is described by the file's name`() throws {
      #expect(try PictureFragment.html(from: circle, name: "\"a\".svg").contains("alt=\"&quot;a&quot;.svg\""))
    }
  }

  struct Bitmaps {
    @Test
    func `a bitmap is loaded by its address, and marked as made of pixels`() throws {
      let address = try #require(URL(string: "viewmaster-file:///a.png?version=1"))
      let html = "<img class=\"viewmaster-picture\" data-pixels alt=\"a.png\" src=\"viewmaster-file:///a.png?version=1\">"

      #expect(PictureFragment.html(at: address, name: "a.png") == html)
    }
  }

  struct Problems {
    @Test
    func `a broken SVG gives the line that's wrong`() {
      #expect(throws: PictureProblem.broken(line: 2)) {
        try PictureFragment.html(from: "<svg xmlns=\"http://www.w3.org/2000/svg\">\n<g></svg>", name: "icon.svg")
      }
    }

    @Test(arguments: ["<svg/>", "<html/>"])
    func `a document that isn't marked as an SVG can't be drawn`(text: String) {
      #expect(throws: PictureProblem.notSVG) {
        try PictureFragment.html(from: text, name: "icon.svg")
      }
    }

    @Test
    func `the reason names the line`() {
      #expect(PictureProblem.broken(line: 2).reason == "It isn’t a complete SVG: something is wrong on line 2.")
    }

    @Test
    func `a document that isn't an SVG says so`() {
      #expect(PictureProblem.notSVG.reason == "It isn’t an SVG picture.")
    }

    @Test
    func `a file with no image in it says so`() {
      #expect(PictureProblem.notBitmap.reason == "There’s no picture in it that can be drawn.")
    }
  }

  // MARK: Private

  private static let circle = "<svg xmlns=\"http://www.w3.org/2000/svg\"><circle r=\"4\"/></svg>"

}
