import Foundation

/// How Viewmaster displays a file, decided from its extension (docs/spec.md, Requirements).
public enum FileKind: Equatable, Sendable {
    /// Rendered with Apex in the Marked theme.
    case markdown
    /// Rendered as a table.
    case delimited(Delimiter)
    /// Shown as highlighted source. `language` is a highlight.js language name.
    case code(language: String)
    /// Shown in the Mac's PDF viewer.
    case pdf
    /// Handed to Quick Look.
    case other

    public enum Delimiter: Equatable, Sendable {
        case comma
        case tab
    }

    public init(fileName: String) {
        let ext = (fileName as NSString).pathExtension.lowercased()
        if Self.markdownExtensions.contains(ext) {
            self = .markdown
        } else if ext == "csv" {
            self = .delimited(.comma)
        } else if ext == "tsv" {
            self = .delimited(.tab)
        } else if ext == "pdf" {
            self = .pdf
        } else if let language = Self.codeLanguages[ext] {
            self = .code(language: language)
        } else {
            self = .other
        }
    }

    static let markdownExtensions: Set<String> = ["md", "markdown", "mdown", "mkd", "mmd"]

    /// Extension → highlight.js language. Anything not listed goes to Quick Look.
    static let codeLanguages: [String: String] = [
        "json": "json",
        "yaml": "yaml",
        "yml": "yaml",
        "toml": "ini",
        "sh": "bash",
        "bash": "bash",
        "zsh": "bash",
        "swift": "swift",
        "py": "python",
        "rb": "ruby",
        "js": "javascript",
        "ts": "typescript",
        "css": "css",
        "sql": "sql",
        "c": "c",
        "h": "c",
        "go": "go",
        "rs": "rust",
    ]
}
