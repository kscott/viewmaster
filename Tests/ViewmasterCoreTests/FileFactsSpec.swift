import Foundation
import Testing
@testable import ViewmasterCore

enum FileFactsSpec {

  // MARK: Internal

  struct Folders {
    @Test
    func `a plain folder is a folder`() throws {
      #expect(try kind(ofFolder: "Projects") == .folder)
    }

    @Test
    func `an app is something that would run`() throws {
      #expect(try kind(ofFolder: "Reader.app") == .runnable)
    }

    @Test
    func `a document that's a folder on disk isn't a folder`() throws {
      #expect(try kind(ofFolder: "letter.rtfd") == .other)
    }
  }

  struct Files {
    @Test(arguments: ["plan.md", "plan.markdown"])
    func `a Markdown file is a note`(name: String) throws {
      #expect(try kind(ofFile: name) == .note)
    }

    @Test(arguments: [
      "run.sh",
      "run.command",
      "run.tool",
      "run.py",
      "run.rb",
      "run.js",
      "run.scpt",
      "run.applescript",
      "run.jar",
    ])
    func `a script is something that would run`(name: String) throws {
      #expect(try kind(ofFile: name) == .runnable)
    }

    @Test(arguments: ["settings.terminal", "shortcut.fileloc", "place.INETLOC"])
    func `a file that can hold a command or lead to an app is something that would run`(name: String) throws {
      #expect(try kind(ofFile: name) == .runnable)
    }

    @Test(arguments: ["bill.pdf", "notes.txt", "page.html", "data.json", "App.swift", "photo.png", "budget.xlsx", "LICENSE"])
    func `any other file is just a file`(name: String) throws {
      #expect(try kind(ofFile: name) == .other)
    }
  }

  struct Permissions {
    @Test
    func `a program with no extension is something that would run`() throws {
      #expect(try kind(ofExecutable: "tool") == .runnable)
    }

    @Test
    func `a text file marked executable is still just a file`() throws {
      #expect(try kind(ofExecutable: "notes.txt") == .other)
    }
  }

  // MARK: Private

  private static func kind(ofFolder name: String) throws -> FileFacts.Kind? {
    let folder = try TemporaryFolder()
    return FolderReader().facts(at: try folder.folder(name))?.kind
  }

  private static func kind(ofFile name: String) throws -> FileFacts.Kind? {
    let folder = try TemporaryFolder()
    return FolderReader().facts(at: try folder.file(name))?.kind
  }

  private static func kind(ofExecutable name: String) throws -> FileFacts.Kind? {
    let folder = try TemporaryFolder()
    let file = try folder.file(name, "#!/bin/sh")
    try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: file.path)
    return FolderReader().facts(at: file)?.kind
  }

}
