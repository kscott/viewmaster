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

  struct GitsOwn {
    @Test
    func `git's folder isn't a folder to open`() throws {
      #expect(try kind(ofFolder: ".git") == .gitFile)
    }

    @Test(arguments: [".git/config", ".git/hooks/pre-push.sh", ".git"])
    func `a file of git's isn't shown, run or handed to an app`(name: String) throws {
      #expect(try kind(ofFile: name) == .gitFile)
    }

    @Test(arguments: [".gitignore", ".github/ci.yml", ".zshrc"])
    func `any other hidden text file is shown`(name: String) throws {
      #expect(try kind(ofFile: name) == .shown)
    }
  }

  struct Files {
    @Test(arguments: ["plan.md", "notes.txt", "data.json", "App.swift", "budget.csv", "icon.svg", "LICENSE"])
    func `a text file is shown`(name: String) throws {
      #expect(try kind(ofFile: name) == .shown)
    }

    @Test(arguments: ["run.sh", "run.command", "run.py", "run.rb", "run.js", "run.applescript", "run"])
    func `a script is shown, as text`(name: String) throws {
      #expect(try kind(ofFile: name) == .shown)
    }

    @Test(arguments: ["run.tool", "run.scpt", "run.jar"])
    func `a script or program Viewmaster can't show is something that would run`(name: String) throws {
      #expect(try kind(ofFile: name) == .runnable)
    }

    @Test(arguments: ["settings.terminal", "shortcut.fileloc", "place.INETLOC"])
    func `a file that can hold a command or lead to an app is something that would run`(name: String) throws {
      #expect(try kind(ofFile: name) == .runnable)
    }

    @Test(arguments: ["photo.png", "page.html", "bill.pdf"])
    func `an image, an HTML page and a PDF are shown`(name: String) throws {
      #expect(try kind(ofFile: name) == .shown)
    }

    @Test(arguments: ["photo.dng", "budget.xlsx"])
    func `any other file is just a file`(name: String) throws {
      #expect(try kind(ofFile: name) == .other)
    }
  }

  struct Permissions {
    @Test
    func `a program with no extension is something that would run`() throws {
      #expect(try kind(ofExecutable: "tool", Data([0xCF, 0xFA, 0xED, 0xFE, 0x00])) == .runnable)
    }

    @Test
    func `a script with no extension is shown, though it's marked executable`() throws {
      #expect(try kind(ofExecutable: "build-app", Data("#!/bin/sh".utf8)) == .shown)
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

  private static func kind(ofExecutable name: String, _ contents: Data) throws -> FileFacts.Kind? {
    let folder = try TemporaryFolder()
    let file = try folder.data(name, contents)
    try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: file.path)
    return FolderReader().facts(at: file)?.kind
  }

}
