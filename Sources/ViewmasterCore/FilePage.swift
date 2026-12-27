import Foundation

/// Makes one file's page: chooses how its kind is drawn, and says so when it can't be (spec 007).
struct FilePage {

  // MARK: Internal

  let reader: FolderReader
  let theme: ThemeFiles
  var limits = RenderLimits.standard

  /// `id` says which document the page is, and whether he asked for its source.
  func content(of file: URL, kind: FileKind, id: PageID) -> PaneContent {
    let name = file.lastPathComponent
    guard kind.isText else {
      return .noPreview(name: name)
    }

    do {
      guard try reader.size(of: file) <= limits.fileBytes else {
        return .problem(PaneProblem(itemName: name, kind: .tooBig))
      }

      guard reader.holdsText(file) else {
        return .noPreview(name: name)
      }

      let text = try reader.text(of: file)
      guard !text.isEmpty else {
        return .problem(PaneProblem(itemName: name, kind: .empty))
      }

      return page(of: text, in: file, kind: kind, id: id)
    } catch {
      return .problem(PaneProblem(error, missingKind: .missing))
    }
  }

  // MARK: Private

  private func page(of text: String, in file: URL, kind: FileKind, id: PageID) -> PaneContent {
    let fragment: String
    var hasSource = false
    var hasText = true

    switch kind {
    case .markdown where id.form == .source:
      fragment = source(text, .markdown)
      hasSource = true

    case .markdown where text.utf8.count > limits.noteBytes:
      fragment = PageNote.noPage.html + source(text, .markdown)

    case .markdown:
      fragment = MarkdownRenderer.html(from: MarkdownSource(text: text, file: file))
      hasSource = true

    case .picture where id.form == .source:
      fragment = source(text, .svg)
      hasSource = true

    case .picture:
      do {
        fragment = try PictureFragment.html(from: text, name: file.lastPathComponent)
      } catch {
        return .problem(PaneProblem(itemName: file.lastPathComponent, kind: .unreadable(reason: error.reason)))
      }

      hasSource = true
      hasText = false

    case .delimited(let delimiter):
      fragment = table(text, delimiter: delimiter)

    case .source(let language):
      fragment = source(text, language)

    case .undetermined:
      fragment = source(text, SourceLanguage(firstLineOf: text))

    case .plainText,
         .pdf,
         .other:
      fragment = source(text, nil)
    }

    var page = PageBuilder.page(fragment: fragment, file: file, id: id, theme: theme)
    page.hasSource = hasSource
    page.hasText = hasText
    return .page(page)
  }

  private func source(_ text: String, _ language: SourceLanguage?) -> String {
    let shown = language?.name == "json" ? JSONLayout.spreadOut(text) : text
    return SourceFragment.html(from: shown, language: language, limits: limits)
  }

  private func table(_ text: String, delimiter: FileKind.Delimiter) -> String {
    let rows = DelimitedText.rows(in: text, delimiter: delimiter)
    guard rows.count * (rows.first?.count ?? 0) <= limits.tableCells else {
      return PageNote.noTable.html + source(text, nil)
    }

    return TableFragment.html(from: rows)
  }

}
