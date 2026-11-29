import Testing
@testable import ViewmasterCore

@Suite("FileKind")
struct FileKindSpec {
    @Suite("Markdown files")
    struct Markdown {
        @Test("a .md file is rendered as Markdown")
        func md() {
            #expect(FileKind(fileName: "projects.md") == .markdown)
        }

        @Test("the extension is matched regardless of case")
        func uppercase() {
            #expect(FileKind(fileName: "README.MD") == .markdown)
        }

        @Test("a MultiMarkdown .mmd file is rendered as Markdown")
        func mmd() {
            #expect(FileKind(fileName: "notes.mmd") == .markdown)
        }
    }

    @Suite("Delimited files")
    struct Delimited {
        @Test("a .csv file is a comma-delimited table")
        func csv() {
            #expect(FileKind(fileName: "movies-to-acquire.csv") == .delimited(.comma))
        }

        @Test("a .tsv file is a tab-delimited table")
        func tsv() {
            #expect(FileKind(fileName: "export.tsv") == .delimited(.tab))
        }
    }

    @Suite("Code files")
    struct Code {
        @Test("a .json file is highlighted as JSON")
        func json() {
            #expect(FileKind(fileName: "config.json") == .code(language: "json"))
        }

        @Test("a .yml file is highlighted as YAML")
        func yml() {
            #expect(FileKind(fileName: "ci.yml") == .code(language: "yaml"))
        }

        @Test("a .zsh file is highlighted as bash")
        func zsh() {
            #expect(FileKind(fileName: "prompt.zsh") == .code(language: "bash"))
        }
    }

    @Suite("PDFs")
    struct PDF {
        @Test("a .pdf file goes to the PDF viewer")
        func pdf() {
            #expect(FileKind(fileName: "minutes.pdf") == .pdf)
        }
    }

    @Suite("Everything else")
    struct Other {
        @Test("an image goes to Quick Look")
        func image() {
            #expect(FileKind(fileName: "swatch.heic") == .other)
        }

        @Test("a file with no extension goes to Quick Look")
        func noExtension() {
            #expect(FileKind(fileName: "Makefile") == .other)
        }

        @Test("a dotfile with no extension goes to Quick Look")
        func dotfile() {
            #expect(FileKind(fileName: ".gitignore") == .other)
        }
    }
}
