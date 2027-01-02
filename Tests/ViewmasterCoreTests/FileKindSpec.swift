import Testing
@testable import ViewmasterCore

enum FileKindSpec {
  struct MarkdownFiles {
    @Test
    func `a .md file is rendered as Markdown`() {
      #expect(FileKind(fileName: "projects.md") == .markdown)
    }

    @Test
    func `the extension is matched regardless of case`() {
      #expect(FileKind(fileName: "README.MD") == .markdown)
    }

    @Test
    func `a MultiMarkdown .mmd file is rendered as Markdown`() {
      #expect(FileKind(fileName: "notes.mmd") == .markdown)
    }
  }

  struct DelimitedFiles {
    @Test
    func `a .csv file is a comma-delimited table`() {
      #expect(FileKind(fileName: "movies-to-acquire.csv") == .delimited(.comma))
    }

    @Test
    func `a .tsv file is a tab-delimited table`() {
      #expect(FileKind(fileName: "export.tsv") == .delimited(.tab))
    }
  }

  struct CodeFiles {
    @Test
    func `a .json file is highlighted as JSON`() {
      #expect(FileKind(fileName: "config.json") == .source(SourceLanguage("json")))
    }

    @Test
    func `a .yml file is highlighted as YAML`() {
      #expect(FileKind(fileName: "ci.yml") == .source(SourceLanguage("yaml")))
    }

    @Test
    func `a .zsh file is highlighted as bash`() {
      #expect(FileKind(fileName: "prompt.zsh") == .source(.shell))
    }

    @Test(arguments: ["Info.plist", "Viewmaster.entitlements", "feed.xml"])
    func `a property list is highlighted as the XML it is`(name: String) {
      #expect(FileKind(fileName: name) == .source(SourceLanguage("xml")))
    }

    @Test
    func `Swift's list of resolved packages is JSON`() {
      #expect(FileKind(fileName: "Package.resolved") == .source(SourceLanguage("json")))
    }

    @Test(arguments: [("Makefile", "makefile"), ("Brewfile", "ruby"), ("DOCKERFILE", "dockerfile")])
    func `a known name says the language, in any capitals`(name: String, language: String) {
      #expect(FileKind(fileName: name) == .source(SourceLanguage(language)))
    }

    @Test
    func `a known name counts for more than its extension`() {
      #expect(FileKind(fileName: "CMakeLists.txt") == .source(SourceLanguage("cmake")))
    }
  }

  struct PlainText {
    @Test(arguments: ["todo.txt", "server.log", "LICENSE", "README", "VERSION"])
    func `plain text goes by its extension or a known name`(name: String) {
      #expect(FileKind(fileName: name) == .plainText)
    }
  }

  struct Pictures {
    @Test
    func `an .svg file is a picture made from its text`() {
      #expect(FileKind(fileName: "AppIcon.svg") == .picture(.svg))
    }

    @Test(arguments: ["a.png", "a.jpg", "a.JPEG", "a.heic", "a.gif", "a.tif", "a.tiff", "a.webp", "a.bmp", "a.icns"])
    func `an image is a picture made of pixels`(name: String) {
      #expect(FileKind(fileName: name) == .picture(.bitmap))
    }
  }

  struct Undetermined {
    @Test(arguments: ["build-app", ".gitignore"])
    func `a file with no extension and no known name waits to be opened`(name: String) {
      #expect(FileKind(fileName: name) == .undetermined)
    }
  }

  struct WebPages {
    @Test(arguments: ["mockup.html", "OLD.HTM", "strict.xhtml"])
    func `an HTML file is a page of its own`(name: String) {
      #expect(FileKind(fileName: name) == .webPage)
    }
  }

  struct PDFs {
    @Test
    func `a .pdf file goes to the PDF viewer`() {
      #expect(FileKind(fileName: "minutes.pdf") == .pdf)
    }
  }

  struct EverythingElse {
    @Test(arguments: ["swatch.dng", "poster.psd"])
    func `a camera's raw file and a Photoshop document go to Quick Look`(name: String) {
      #expect(FileKind(fileName: name) == .other)
    }

    @Test
    func `an extension that isn't on the list goes to Quick Look`() {
      #expect(FileKind(fileName: "design.sketch") == .other)
    }
  }

  struct Showing {
    @Test(arguments: ["plan.md", "films.csv", "App.swift", "LICENSE", "run", "icon.svg", "photo.jpg", "page.html", "a.pdf"])
    func `Viewmaster shows text, pictures, HTML pages and PDFs itself`(name: String) {
      #expect(FileKind(fileName: name).isShown)
    }

    @Test(arguments: ["photo.dng", "budget.xlsx"])
    func `it doesn't show anything else yet`(name: String) {
      #expect(!FileKind(fileName: name).isShown)
    }

    @Test(arguments: ["photo.jpg", "mockup.html", "bill.pdf"])
    func `an image, an HTML file and a PDF aren't made from their text`(name: String) {
      #expect(!FileKind(fileName: name).isText)
    }
  }
}
