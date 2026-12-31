import Testing
@testable import ViewmasterCore

enum PageContentsSpec {

  // MARK: Internal

  struct Built {
    @Test
    func `a page made again the same has nothing to change`() {
      #expect(built("<p>a</p>").change(from: built("<p>a</p>")) == .none)
    }

    @Test
    func `a page whose body changed is updated in place`() {
      #expect(built("<p>b</p>").change(from: built("<p>a</p>")) == .update(fragment: "<p>b</p>"))
    }
  }

  struct Files {
    @Test
    func `an HTML file that wasn't saved again has nothing to change`() {
      #expect(file("1").change(from: file("1")) == .none)
    }

    @Test
    func `an HTML file saved again is loaded again`() {
      #expect(file("2").change(from: file("1")) == .load)
    }
  }

  struct Kinds {
    @Test
    func `a page that becomes an HTML file is loaded`() {
      #expect(file("1").change(from: built("")) == .load)
    }

    @Test
    func `an HTML file that becomes a page Viewmaster wrote is loaded`() {
      #expect(built("").change(from: file("1")) == .load)
    }
  }

  // MARK: Private

  private static func built(_ fragment: String) -> PageContents {
    .built(html: "<html>\(fragment)</html>", fragment: fragment)
  }

  private static func file(_ version: String) -> PageContents {
    .file(version: version, script: "")
  }

}
