import Foundation
import Testing
@testable import ViewmasterCore

enum SidebarSymbolSpec {

  // MARK: Internal

  struct Folders {
    @Test
    func `a folder shows the folder symbol`() {
      let url = URL(fileURLWithPath: "/notes/Projects", isDirectory: true)
      let item = FolderItem(entry: FolderEntry(url: url, isFolder: true, resolvedURL: url))

      #expect(SidebarSymbol.name(for: item) == "folder")
    }

    @Test
    func `a folder named like a file still shows the folder symbol`() {
      let url = URL(fileURLWithPath: "/notes/Archive.zip", isDirectory: true)
      let item = FolderItem(entry: FolderEntry(url: url, isFolder: true, resolvedURL: url))

      #expect(SidebarSymbol.name(for: item) == "folder")
    }
  }

  struct GitsOwn {
    @Test(arguments: [true, false])
    func `git's own shows a line with a branch, whether it's a folder or a worktree's file`(isFolder: Bool) {
      let url = URL(fileURLWithPath: "/notes/.git", isDirectory: isFolder)
      let item = FolderItem(entry: FolderEntry(url: url, isFolder: isFolder, resolvedURL: url))

      #expect(SidebarSymbol.name(for: item) == "arrow.triangle.pull")
    }
  }

  struct Kinds {
    @Test
    func `a Markdown note shows a page of text`() {
      #expect(symbol("plan.md") == "doc.text")
    }

    @Test
    func `a plain text file shows a plain page`() {
      #expect(symbol("todo.txt") == "doc.plaintext")
    }

    @Test
    func `a delimited file shows a table`() {
      #expect(symbol("budget.csv") == "tablecells")
    }

    @Test
    func `a spreadsheet shows a table, like a delimited file`() {
      #expect(symbol("budget.xlsx") == "tablecells")
    }

    @Test(arguments: ["diagram.png", "AppIcon.icns"])
    func `an image shows a photo`(name: String) {
      #expect(symbol(name) == "photo")
    }

    @Test
    func `a PDF shows a rich page`() {
      #expect(symbol("manual.pdf") == "doc.richtext")
    }

    @Test
    func `a word-processing document shows a rich page`() {
      #expect(symbol("letter.docx") == "doc.richtext")
    }

    @Test
    func `a JSON file shows braces`() {
      #expect(symbol("config.json") == "curlybraces")
    }

    @Test
    func `source code shows braces`() {
      #expect(symbol("main.swift") == "curlybraces")
    }

    @Test(arguments: ["mockup.html", "old.htm", "strict.xhtml"])
    func `an HTML page shows braces, whichever extension it has`(name: String) {
      #expect(symbol(name) == "curlybraces")
    }

    @Test
    func `an SVG shows a photo, though its text is code`() {
      #expect(symbol("AppIcon.svg") == "photo")
    }

    @Test
    func `an archive shows a zipped page`() {
      #expect(symbol("backup.zip") == "doc.zipper")
    }

    @Test
    func `a video shows a play button`() {
      #expect(symbol("demo.mov") == "play.rectangle")
    }

    @Test
    func `audio shows a waveform`() {
      #expect(symbol("memo.m4a") == "waveform")
    }
  }

  struct Unlisted {
    @Test
    func `a kind not on the list shows a plain page`() {
      #expect(symbol("design.sketch") == "doc")
    }

    @Test
    func `a file with no extension shows a plain page`() {
      #expect(symbol("Makefile") == "doc")
    }

    @Test
    func `an extension in capitals is the same kind`() {
      #expect(symbol("PHOTO.JPG") == "photo")
    }
  }

  // MARK: Private

  private static func symbol(_ name: String) -> String {
    let url = URL(fileURLWithPath: "/notes").appendingPathComponent(name)
    return SidebarSymbol.name(for: FolderItem(entry: FolderEntry(url: url, isFolder: false, resolvedURL: url)))
  }

}
