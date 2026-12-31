import Foundation

/// The language a file is highlighted as, from its extension, its name or its first line; never guessed
/// from the rest of it (spec 007, FR-004, FR-005).
public struct SourceLanguage: Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  /// `name` is highlight.js's own.
  init(_ name: String) {
    self.name = name
  }

  /// The language of a file whose name doesn't say: a `#!` line names the program that runs it. Anything
  /// else is shell (Ken, 2026-12-26).
  init(firstLineOf text: String) {
    let line = text.prefix { !$0.isNewline }
    guard line.hasPrefix("#!") else {
      self = .shell
      return
    }

    // `/usr/bin/env -S python3.12 -u` runs python3.12: past the options, `env` only finds the program.
    let programs = line.dropFirst(2)
      .split(separator: " ")
      .compactMap { $0.split(separator: "/").last }
      .filter { $0 != "env" && !$0.hasPrefix("-") }

    let program = (programs.first ?? "").prefix { $0.isLetter }
    self = Self.byProgram[String(program)] ?? .shell
  }

  // MARK: Public

  public let name: String

  // MARK: Internal

  static let markdown = SourceLanguage("markdown")
  static let shell = SourceLanguage("bash")
  static let svg = SourceLanguage("xml")
  static let html = SourceLanguage("xml")

  static let byExtension = languages([
    "applescript": ["applescript"],
    "asciidoc": ["adoc", "asciidoc"],
    "bash": ["sh", "bash", "zsh", "ksh", "command", "env"],
    "c": ["c", "h"],
    "clojure": ["clj", "cljs", "edn"],
    "cmake": ["cmake"],
    "cpp": ["cpp", "cc", "cxx", "hpp", "hh", "hxx"],
    "csharp": ["cs"],
    "css": ["css"],
    "dart": ["dart"],
    "diff": ["diff", "patch"],
    "dockerfile": ["dockerfile"],
    "dos": ["bat", "cmd"],
    "elixir": ["ex", "exs"],
    "erlang": ["erl"],
    "go": ["go"],
    "gradle": ["gradle"],
    "graphql": ["graphql", "gql"],
    "groovy": ["groovy"],
    "haskell": ["hs"],
    "ini": ["toml", "ini", "cfg", "conf", "editorconfig"],
    "java": ["java"],
    "javascript": ["js", "mjs", "cjs", "jsx"],
    "json": ["json", "jsonl", "geojson", "webmanifest", "resolved"],
    "julia": ["jl"],
    "kotlin": ["kt", "kts"],
    "latex": ["tex"],
    "less": ["less"],
    "lua": ["lua"],
    "makefile": ["mk", "make"],
    "nix": ["nix"],
    "objectivec": ["m", "mm"],
    "perl": ["pl", "pm"],
    "php": ["php"],
    "powershell": ["ps1"],
    "properties": ["properties"],
    "protobuf": ["proto"],
    "python": ["py", "pyi", "pyw"],
    "r": ["r"],
    "ruby": ["rb", "gemspec", "podspec", "rake"],
    "rust": ["rs"],
    "scala": ["scala"],
    "scss": ["scss"],
    "sql": ["sql"],
    "swift": ["swift"],
    "typescript": ["ts", "tsx", "mts", "cts"],
    "vim": ["vim"],
    "xml": ["xml", "plist", "entitlements", "xib", "storyboard", "xcscheme", "xsd", "xsl", "rss"],
    "yaml": ["yaml", "yml"],
  ])

  /// Files known by their whole name, in small letters.
  static let byName = languages([
    "cmake": ["cmakelists.txt"],
    "dockerfile": ["dockerfile", "containerfile"],
    "makefile": ["makefile", "gnumakefile"],
    "ruby": ["brewfile", "gemfile", "rakefile", "podfile", "fastfile", "vagrantfile"],
  ])

  /// Whether a long line wraps instead of scrolling sideways: a paragraph of Markdown is one long line.
  var wrapsLines: Bool {
    self == .markdown
  }

  // MARK: Private

  private static let byProgram = [
    "python": SourceLanguage("python"),
    "ruby": SourceLanguage("ruby"),
    "node": SourceLanguage("javascript"),
    "perl": SourceLanguage("perl"),
    "swift": SourceLanguage("swift"),
    "osascript": SourceLanguage("applescript"),
  ]

  /// Language → what names it, turned around so each name finds its language.
  private static func languages(_ namesByLanguage: [String: [String]]) -> [String: SourceLanguage] {
    Dictionary(uniqueKeysWithValues: namesByLanguage.flatMap { language, names in
      names.map { ($0, SourceLanguage(language)) }
    })
  }

}
