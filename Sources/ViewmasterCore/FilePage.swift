import Foundation

/// Makes one file's page: chooses how its kind is drawn, and says so when it can't be (specs 007, 008, 011, 012).
struct FilePage {

  // MARK: Internal

  let reader: FolderReader
  let theme: ThemeFiles
  var limits = RenderLimits.standard

  /// What he gave for a PDF that takes a password.
  var password: String?

  /// `id` says which document the page is, and whether he asked for its source.
  func content(of file: URL, kind: FileKind, id: PageID) -> PaneContent {
    let name = file.lastPathComponent
    guard kind.isShown else {
      return .noPreview(name: name)
    }

    do {
      guard try reader.size(of: file) <= limits.fileBytes else {
        return .problem(PaneProblem(itemName: name, kind: .tooBig))
      }

      guard kind != .webPage else {
        return try webPage(file, id: id)
      }

      guard kind != .pdf else {
        return try pdf(file, id: id)
      }

      guard kind.isText else {
        return try bitmap(file, id: id)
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
    var sizing = PageSizing.text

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

    case .picture(let format):
      do {
        fragment = try PictureFragment.html(from: text, name: file.lastPathComponent)
      } catch {
        return .problem(PaneProblem(itemName: file.lastPathComponent, kind: .unreadable(reason: error.reason)))
      }

      hasSource = true
      sizing = .picture(format)

    case .delimited(let delimiter):
      fragment = table(text, delimiter: delimiter)

    case .source(let language):
      fragment = source(text, language)

    case .undetermined:
      fragment = source(text, SourceLanguage(firstLineOf: text))

    case .plainText,
         .webPage,
         .pdf,
         .other:
      fragment = source(text, nil)
    }

    var page = PageBuilder.page(fragment: fragment, file: file, id: id, theme: theme)
    page.hasSource = hasSource
    page.sizing = sizing
    return .page(page)
  }

  /// The page loads the picture by its address, but only once it's known to be one: a page can't say
  /// what's wrong with an image. A link's picture is loaded as its target, whose name says its type.
  private func bitmap(_ file: URL, id: PageID) throws(FolderReadError) -> PaneContent {
    let name = file.lastPathComponent
    let data = try reader.data(of: file)
    guard !data.isEmpty else {
      return .problem(PaneProblem(itemName: name, kind: .empty))
    }

    do {
      _ = try Bitmap(data)
    } catch {
      return .problem(PaneProblem(itemName: name, kind: .unreadable(reason: error.reason)))
    }

    let address = PageAddress.address(of: reader.resolvedURL(of: file), version: try reader.version(of: file))
    let fragment = PictureFragment.html(at: address, name: name)

    var page = PageBuilder.page(fragment: fragment, file: file, id: id, theme: theme)
    page.sizing = .picture(.bitmap)
    return .page(page)
  }

  /// An HTML file is its own page, which WebKit reads; only its source is made here. A link's page is loaded
  /// as its target when only the target's name says what it is.
  private func webPage(_ file: URL, id: PageID) throws(FolderReadError) -> PaneContent {
    guard try reader.size(of: file) > 0 else {
      return .problem(PaneProblem(itemName: file.lastPathComponent, kind: .empty))
    }

    var page: RenderedPage
    if id.form == .source {
      let fragment = try source(MarkupText.text(from: reader.data(of: file)), .html)
      page = PageBuilder.page(fragment: fragment, file: file, id: id, theme: theme)
    } else {
      let version = try reader.version(of: file)
      let script = try AddedScript.source(theme: theme, reader: reader)
      let shown = FileKind(fileName: file.lastPathComponent) == .webPage ? file : reader.resolvedURL(of: file)
      page = RenderedPage(id: id, contents: .file(version: version, script: script), file: shown)
      page.sizing = .page
    }

    page.hasSource = true
    return .page(page)
  }

  /// A PDF is handed on as it is, once it's known to open. The version is read first: a file saved between the
  /// two is then only read again.
  private func pdf(_ file: URL, id: PageID) throws(FolderReadError) -> PaneContent {
    let name = file.lastPathComponent
    let version = try reader.version(of: file)
    let data = try reader.data(of: file)
    guard !data.isEmpty else {
      return .problem(PaneProblem(itemName: name, kind: .empty))
    }

    switch PDFFile(data, password: password) {
    case .damaged:
      return .problem(PaneProblem(itemName: name, kind: .unreadable(reason: "It’s damaged, or it isn’t a PDF.")))

    case .locked:
      return .locked(name: name, wasWrong: password != nil)

    case .readable:
      let shown = FileKind(fileName: name) == .pdf ? file : reader.resolvedURL(of: file)
      var page = RenderedPage(id: id, contents: .pdf(version: version, data: data, password: password), file: shown)
      page.sizing = .pdf
      return .page(page)
    }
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
