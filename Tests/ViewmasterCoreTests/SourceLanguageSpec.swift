import Foundation
import JavaScriptCore
import Testing
@testable import ViewmasterCore

enum SourceLanguageSpec {
  struct FirstLine {
    @Test(arguments: [
      ("#!/usr/bin/env python3\nprint(1)", "python"),
      ("#!/usr/bin/python3.12", "python"),
      ("#!/usr/bin/env -S node --test", "javascript"),
      ("#!/usr/bin/ruby -w", "ruby"),
      ("#! /usr/bin/perl", "perl"),
      ("#!/usr/bin/env swift", "swift"),
      ("#!/bin/zsh\r\necho", "bash"),
    ])
    func `the program a #! line names gives the language`(text: String, language: String) {
      #expect(SourceLanguage(firstLineOf: text).name == language)
    }

    @Test(arguments: ["#!/opt/bin/unheard-of", "#!", "#!/usr/bin/env", "# a comment\n#!/usr/bin/ruby", ""])
    func `anything else is shell`(text: String) {
      #expect(SourceLanguage(firstLineOf: text) == .shell)
    }
  }

  struct Wrapping {
    @Test
    func `a note's source wraps, its paragraphs being single long lines`() {
      #expect(SourceLanguage.markdown.wrapsLines)
    }

    @Test
    func `code doesn't wrap`() {
      #expect(!SourceLanguage("swift").wrapsLines)
    }
  }

  struct Highlighter {
    @Test
    func `the bundled highlighter knows every language used`() throws {
      let resources = Bundle.module.bundleURL.deletingLastPathComponent()
      let files = try ThemeFiles(theme: .github, resources: resources)
      let context = try #require(JSContext())
      try context.evaluateScript(String(contentsOf: files.highlighter, encoding: .utf8))
      let used = Set([SourceLanguage.byExtension, SourceLanguage.byName].flatMap(\.values).map(\.name)).union(["markdown", "xml"])

      #expect(used.filter { context.evaluateScript("hljs.getLanguage('\($0)') !== undefined")?.toBool() != true } == [])
    }
  }
}
