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
      #expect(FileKind(fileName: "config.json") == .code(language: "json"))
    }

    @Test
    func `a .yml file is highlighted as YAML`() {
      #expect(FileKind(fileName: "ci.yml") == .code(language: "yaml"))
    }

    @Test
    func `a .zsh file is highlighted as bash`() {
      #expect(FileKind(fileName: "prompt.zsh") == .code(language: "bash"))
    }
  }

  struct PDFs {
    @Test
    func `a .pdf file goes to the PDF viewer`() {
      #expect(FileKind(fileName: "minutes.pdf") == .pdf)
    }
  }

  struct EverythingElse {
    @Test
    func `an image goes to Quick Look`() {
      #expect(FileKind(fileName: "swatch.heic") == .other)
    }

    @Test
    func `a file with no extension goes to Quick Look`() {
      #expect(FileKind(fileName: "Makefile") == .other)
    }

    @Test
    func `a dotfile with no extension goes to Quick Look`() {
      #expect(FileKind(fileName: ".gitignore") == .other)
    }
  }
}
