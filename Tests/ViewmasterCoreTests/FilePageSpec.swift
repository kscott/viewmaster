import Foundation
import Testing
@testable import ViewmasterCore

enum FilePageSpec {

  // MARK: Internal

  struct Kinds {
    @Test(arguments: [
      ("App.swift", "let a = 1", "lang=\"swift\""),
      ("run", "#!/usr/bin/env python3", "lang=\"python\""),
      ("Makefile", "all:", "lang=\"makefile\""),
      ("LICENSE", "MIT", "<pre class=\"viewmaster-source viewmaster-wraps\"><code>MIT"),
      ("films.csv", "Film\nHeat", "<table class=\"viewmaster-table\">"),
      ("data.json", "[1]", "[\n  1\n]"),
      ("plan.md", "# Plan", "<h1"),
      ("icon.svg", FilePageSpec.svg, "<img class=\"viewmaster-picture\""),
    ])
    func `each kind of file is drawn its own way`(name: String, text: String, expected: String) throws {
      #expect(try page(name, text).fragment.contains(expected))
    }

    @Test
    func `a kind Viewmaster doesn't show has no preview`() throws {
      #expect(try content("budget.xlsx", "text") == .noPreview(name: "budget.xlsx"))
    }

    @Test(arguments: ["tool", "movie.ts"])
    func `a file that isn't text, whatever its name says, has no preview`(name: String) throws {
      #expect(try content(name, "\u{0}\u{1}") == .noPreview(name: name))
    }
  }

  struct Source {
    @Test
    func `a note's source is its Markdown`() throws {
      #expect(try page("plan.md", "# Plan", form: .source).fragment.contains("<code># Plan</code>"))
    }

    @Test
    func `a picture's source is its markup`() throws {
      #expect(try page("icon.svg", svg, form: .source).fragment.contains("lang=\"xml\""))
    }

    @Test(arguments: ["films.csv", "films.tsv"])
    func `a table's source is its text as it is, quotation marks and all`(name: String) throws {
      let fragment = try page(name, "\"Film\"|\"Year\"\n\"Heat\"|\"1995\"", form: .source).fragment

      #expect(fragment.contains("<code>&quot;Film&quot;|&quot;Year&quot;\n&quot;Heat&quot;|&quot;1995&quot;</code>"))
    }

    @Test(arguments: ["plan.md", "icon.svg", "films.csv", "films.tsv"], [PageID.Form.page, .source])
    func `a note, a picture and a table can switch to their source and back`(name: String, form: PageID.Form) throws {
      #expect(try page(name, svg, form: form).hasSource)
    }

    @Test
    func `the source of JSON squeezed onto one line is that line`() throws {
      #expect(try page("data.json", "[1,2]", form: .source).fragment.contains("[1,2]"))
    }

    @Test(arguments: [PageID.Form.page, .source])
    func `JSON spread out to read can switch to its source and back`(form: PageID.Form) throws {
      #expect(try page("data.json", "[1,2]", form: form).hasSource)
    }

    @Test
    func `JSON shown as it is has no source to switch to`() throws {
      #expect(try !page("data.json", "[\n  1\n]").hasSource)
    }

    @Test(arguments: ["App.swift", "todo.txt"])
    func `nothing else has a source to switch to`(name: String) throws {
      #expect(try !page(name, "a").hasSource)
    }
  }

  struct Sizing {
    @Test
    func `an SVG zooms`() throws {
      #expect(try page("icon.svg", svg).sizing == .picture(.svg))
    }

    @Test(arguments: [("icon.svg", PageID.Form.source), ("plan.md", .page)])
    func `a picture's source, like any text, changes its text's size`(name: String, form: PageID.Form) throws {
      #expect(try page(name, svg, form: form).sizing == .text)
    }
  }

  struct Bitmaps {
    @Test
    func `an image is loaded by its address`() throws {
      let folder = try TemporaryFolder()
      let photo = try folder.data("red dot.png", SampleImage.data())

      #expect(try page(of: photo).fragment.contains("src=\"\(PageAddress.address(of: photo).absoluteString)?version="))
    }

    @Test
    func `an image zooms`() throws {
      let folder = try TemporaryFolder()

      #expect(try page(of: folder.data("photo.png", SampleImage.data())).sizing == .picture(.bitmap))
    }

    @Test
    func `an image has no source to switch to`() throws {
      let folder = try TemporaryFolder()

      #expect(try !page(of: folder.data("photo.png", SampleImage.data())).hasSource)
    }

    @Test
    func `an image saved again is another page`() throws {
      let folder = try TemporaryFolder()
      let before = try page(of: folder.data("photo.png", SampleImage.data(widths: [4])))
      let after = try page(of: folder.data("photo.png", SampleImage.data(widths: [64])))

      #expect(before.fragment != after.fragment)
    }

    @Test
    func `a link's image is loaded as its target, whose name says its type`() throws {
      let folder = try TemporaryFolder()
      let link = try folder.symlink("cover", to: folder.data("photo.png", SampleImage.data()))

      #expect(try page(of: link).fragment.contains("photo.png?version="))
    }

    @Test
    func `text named as an image says there's no picture in it`() throws {
      let problem = PaneProblem(itemName: "a.png", kind: .unreadable(reason: PictureProblem.notBitmap.reason))

      #expect(try content("a.png", "text") == .problem(problem))
    }
  }

  struct WebPages {
    @Test
    func `an HTML file is its own page`() throws {
      #expect(try page("mockup.html", "<p>Hi").drawing == .webFile)
    }

    @Test
    func `its page zooms, and has a source to switch to`() throws {
      let page = try page("mockup.html", "<p>Hi")

      #expect(page.sizing == .page && page.hasSource)
    }

    @Test
    func `its source is its markup, in the encoding it names`() throws {
      let folder = try TemporaryFolder()
      let markup = try #require("<meta charset=\"shift_jis\">日本".data(using: .shiftJIS))
      let file = try folder.data("old.html", markup)

      #expect(try page(of: file, kind: .webPage, form: .source).fragment.contains("日本"))
    }

    @Test
    func `an HTML file saved again is loaded again`() throws {
      let folder = try TemporaryFolder()
      let before = try page(of: folder.file("mockup.html", "<p>Hi"), kind: .webPage)
      let after = try page(of: folder.file("mockup.html", "<p>Hello"), kind: .webPage)

      #expect(after.change(from: before) == .load)
    }

    @Test
    func `a link by another name is loaded as its target, whose name says what it is`() throws {
      let folder = try TemporaryFolder()
      let link = try folder.symlink("latest", to: folder.file("mockup.html", "<p>Hi"))

      #expect(try page(of: link, kind: .webPage).file.lastPathComponent == "mockup.html")
    }
  }

  struct PDFs {

    // MARK: Internal

    @Test
    func `a PDF is handed on as it is, and zooms`() throws {
      let folder = try TemporaryFolder()
      let bill = try SamplePDF.data()
      let page = try page(of: folder.data("bill.pdf", bill), kind: .pdf)

      #expect(page.drawing == .pdf && page.sizing == .pdf && !page.hasSource)
    }

    @Test
    func `a PDF saved again is loaded again`() throws {
      let folder = try TemporaryFolder()
      let before = try page(of: folder.data("bill.pdf", SamplePDF.data()), kind: .pdf)
      let after = try page(of: folder.data("bill.pdf", SamplePDF.data(pageCount: 2)), kind: .pdf)

      #expect(after.change(from: before) == .load)
    }

    @Test
    func `a PDF that's the same as before isn't loaded again`() throws {
      let folder = try TemporaryFolder()
      let bill = try folder.data("bill.pdf", SamplePDF.data())
      let before = try page(of: bill, kind: .pdf)

      #expect(try page(of: bill, kind: .pdf).change(from: before) == .none)
    }

    @Test(arguments: [nil, "wrong"])
    func `a PDF with a password asks for it, and says when the one given didn't work`(password: String?) throws {
      let folder = try TemporaryFolder()
      let bill = try folder.data("bill.pdf", SamplePDF.data(password: "sesame"))

      #expect(try content(of: bill, password: password) == .locked(name: "bill.pdf", wasWrong: password != nil))
    }

    @Test
    func `its password opens it`() throws {
      let folder = try TemporaryFolder()
      let bill = try folder.data("bill.pdf", SamplePDF.data(password: "sesame"))

      #expect(try content(of: bill, password: "sesame").showsPage)
    }

    @Test
    func `text named as a PDF says it isn't one`() throws {
      let problem = PaneProblem(itemName: "bill.pdf", kind: .unreadable(reason: "It’s damaged, or it isn’t a PDF."))

      #expect(try FilePageSpec.content("bill.pdf", "text") == .problem(problem))
    }

    @Test
    func `a link by another name is shown as its target, whose name says what it is`() throws {
      let folder = try TemporaryFolder()
      let link = try folder.symlink("latest", to: folder.data("bill.pdf", SamplePDF.data()))

      #expect(try page(of: link, kind: .pdf).file.lastPathComponent == "bill.pdf")
    }

    // MARK: Private

    private func content(of file: URL, password: String?) throws -> PaneContent {
      let theme = try ThemeFiles(theme: .github, resources: Bundle.module.bundleURL.deletingLastPathComponent())
      return FilePage(reader: FolderReader(), theme: theme, password: password)
        .content(of: file, kind: .pdf, id: PageID(item: file, form: .page))
    }

  }

  struct Problems {
    @Test(arguments: ["plan.md", "films.csv", "run", "photo.png", "mockup.html", "bill.pdf"])
    func `an empty file says it's empty`(name: String) throws {
      #expect(try content(name, "") == .problem(PaneProblem(itemName: name, kind: .empty)))
    }

    @Test
    func `a broken picture says what's wrong`() throws {
      let problem = PaneProblem(itemName: "icon.svg", kind: .unreadable(reason: PictureProblem.broken(line: 1).reason))

      #expect(try content("icon.svg", "<svg") == .problem(problem))
    }
  }

  struct Limits {
    @Test
    func `a file past the limit isn't read`() throws {
      let limits = RenderLimits(fileBytes: 3)

      #expect(try content("a.txt", "four", limits: limits) == .problem(PaneProblem(itemName: "a.txt", kind: .tooBig)))
    }

    @Test
    func `a table with too many cells is plain text that says why`() throws {
      let fragment = try page("a.csv", "a,b\n1,2", limits: RenderLimits(tableCells: 3)).fragment

      #expect(fragment.hasPrefix(PageNote.noTable.html + "<pre class=\"viewmaster-source viewmaster-wraps\"><code>a,b"))
    }

    @Test
    func `a table shown as its text for its size has no table to switch to`() throws {
      #expect(try !page("a.csv", "a,b\n1,2", limits: RenderLimits(tableCells: 3)).hasSource)
    }

    @Test
    func `a note too big for Apex is its source and says why`() throws {
      let fragment = try page("plan.md", "# Plan", limits: RenderLimits(noteBytes: 3)).fragment

      #expect(fragment.hasPrefix(PageNote.noPage.html + "<pre"))
    }

    @Test
    func `a note shown as its source for its size has no page to switch to`() throws {
      #expect(try !page("plan.md", "# Plan", limits: RenderLimits(noteBytes: 3)).hasSource)
    }
  }

  // MARK: Private

  private static let svg = "<svg xmlns=\"http://www.w3.org/2000/svg\"/>"

  private static func content(
    _ name: String,
    _ text: String,
    form: PageID.Form = .page,
    limits: RenderLimits = .standard,
  ) throws -> PaneContent {
    let folder = try TemporaryFolder()
    let file = try folder.file(name, text)
    let theme = try ThemeFiles(theme: .github, resources: Bundle.module.bundleURL.deletingLastPathComponent())
    return FilePage(reader: FolderReader(), theme: theme, limits: limits)
      .content(of: file, kind: FileKind(fileName: name), id: PageID(item: file, form: form))
  }

  private static func page(
    _ name: String,
    _ text: String,
    form: PageID.Form = .page,
    limits: RenderLimits = .standard,
  ) throws -> RenderedPage {
    try page(in: content(name, text, form: form, limits: limits))
  }

  /// The page of an image at `file`, or another kind, or a link to one.
  private static func page(
    of file: URL,
    kind: FileKind = .picture(.bitmap),
    form: PageID.Form = .page,
  ) throws -> RenderedPage {
    let theme = try ThemeFiles(theme: .github, resources: Bundle.module.bundleURL.deletingLastPathComponent())
    let maker = FilePage(reader: FolderReader(), theme: theme)
    return try page(in: maker.content(of: file, kind: kind, id: PageID(item: file, form: form)))
  }

  private static func page(in content: PaneContent) throws -> RenderedPage {
    let page: RenderedPage? =
      switch content {
      case .page(let page):
        page
      default:
        nil
      }

    return try #require(page)
  }

}
