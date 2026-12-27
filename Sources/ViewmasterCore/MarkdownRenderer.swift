import Apex
import Foundation
import Synchronization

/// Turns a Markdown file into Apex's HTML body fragment, exactly as Apex produces it.
public enum MarkdownRenderer {

  // MARK: Public

  /// One note at a time: Apex keeps shared state, so two renders at once aren't safe. Nobody's waiting
  /// for a cancelled task's note, so by its turn that one comes out empty rather than hold up the next.
  public static func html(from source: MarkdownSource, settings: RenderSettings = .marked) -> String {
    turn.withLock { _ in
      Task.isCancelled ? "" : render(source, settings: settings)
    }
  }

  // MARK: Private

  private static let turn = Mutex(())

  private static func render(_ source: MarkdownSource, settings: RenderSettings) -> String {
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
