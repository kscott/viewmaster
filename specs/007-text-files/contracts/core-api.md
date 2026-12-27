# Contract: Core API

Shapes, not final code. Fields and rules are in [data-model.md](../data-model.md).

```swift
public enum FileKind: Equatable, Hashable, Sendable {
  case markdown
  case delimited(Delimiter)
  case source(SourceLanguage)
  case plainText
  case picture
  case undetermined
  case pdf
  case other

  public init(fileName: String)
}

public struct SourceLanguage: Equatable, Hashable, Sendable {
  public let name: String
  public let wrapsLines: Bool

  /// The language of a file whose name doesn't say, from its text.
  init(firstLineOf text: String)
}

public struct PageID: Equatable, Hashable, Sendable {
  public enum Form { case page, source }
  public let item: String
  public let form: Form
}

/// What a file's text becomes on the page.
enum SourceFragment { static func html(from text: String, language: SourceLanguage?, limits: RenderLimits) -> String }
enum TableFragment { static func html(from rows: [[String]]) -> String }
enum PictureFragment { static func html(from data: Data) throws(PictureProblem) -> String }

enum DelimitedText { static func rows(in text: String, delimiter: FileKind.Delimiter) -> [[String]] }

/// The text itself when it isn't one line of valid JSON.
enum JSONLayout { static func spreadOut(_ text: String) -> String }

public struct RenderLimits: Equatable, Sendable {
  public static let standard: RenderLimits
}

extension SelectionPreview {
  /// Safe off the main thread. Nil when the task was cancelled before it had an answer.
  public static func content(
    for selection: URL?,
    form: PageID.Form,
    in tree: FolderTree?,
    reader: FolderReader,
    theme: Result<ThemeFiles, PaneProblem>,
    limits: RenderLimits
  ) -> PaneContent?

  /// Whether Show Source applies to what's selected.
  public static func hasSource(_ content: PaneContent) -> Bool
}

public struct FileFacts {
  /// `shown` is any file Viewmaster shows, a script included.
  public enum Kind { case folder, shown, runnable, other }
}
```

## Tests that define it

- **`FileKind`**: every row of the table; capitals; a name that only looks like an extension; `.html` still `other`.
- **`SourceLanguage`**: `#!/usr/bin/env python3`, `#!/bin/sh`, options after the program, no `#!`, an empty file.
- **`FileFacts` and `LinkTarget`**: a script shows; a program without an extension, an app and a `.terminal` file go to
  Finder; a PDF opens in its app; a symlink to a note shows.
- **`DelimitedText`**: quoted delimiters, doubled quotation marks, line breaks in cells, Windows line endings, a byte
  order mark, no last line break, an unclosed quotation mark, short rows filled out.
- **`JSONLayout`**: strings holding brackets and escaped quotation marks; long numbers; key order; empty objects;
  invalid JSON; JSON already on several lines.
- **Fragments**: markup in the text comes out as characters.
- **`SelectionPreview`**: each kind; page and source; empty, too big and not text; past each limit; a cancelled task.
- **`SidebarSymbol`**: every icon it gives today stays the same.
