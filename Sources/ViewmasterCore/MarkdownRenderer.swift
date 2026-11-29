import Apex

/// Turns Markdown into an HTML fragment with Apex, the processor Marked 3 uses.
/// Wrapping it in a themed page is the app's job; this returns the body only.
public enum MarkdownRenderer {
    public static func html(from markdown: String) -> String {
        Apex.convert(markdown, mode: .unified, options: options)
    }

    /// Matching Marked's exact Apex settings is an open item (ARCHITECTURE.md, backlog).
    private static var options: ApexOptions {
        var options = ApexOptions()
        options.generateHeaderIDs = true
        options.unsafe = true
        return options
    }
}
