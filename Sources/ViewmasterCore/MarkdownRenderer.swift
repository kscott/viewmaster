import Apex
import Foundation

/// Turns a Markdown file into Apex's HTML body fragment, exactly as Apex produces it.
public enum MarkdownRenderer {
  public static func html(from source: MarkdownSource, settings: RenderSettings = .marked) -> String {
    settings.withOptions(folder: source.folder) { options in
      source.text.withCString { markdown in
        guard let html = apex_markdown_to_html(markdown, strlen(markdown), &options) else {
          return ""
        }

        defer { apex_free_string(html) }
        return String(cString: html)
      }
    }
  }
}
