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
    let language = language(of: text, kind: kind)
    let drawing: TextDrawing

    do {
      drawing = id.form == .source
        ? TextDrawing(source: text, language, limits: limits, hasSource: true)
        : try self.drawing(of: text, in: file, kind: kind, language: language)
    } catch {
      return .problem(PaneProblem(itemName: file.lastPathComponent, kind: .unreadable(reason: error.reason)))
    }

    var page = PageBuilder.page(fragment: drawing.fragment, file: file, id: id, theme: theme)
    page.hasSource = drawing.hasSource
    page.sizing = drawing.sizing
    return .page(page)
  }

  private func drawing(
    of text: String,
    in file: URL,
    kind: FileKind,
    language: SourceLanguage?,
  ) throws(PictureProblem) -> TextDrawing {
    func asItIs() -> TextDrawing {
      TextDrawing(source: text, language, limits: limits)
    }

    switch kind {
    case .markdown where text.utf8.count > limits.noteBytes:
      return asItIs().noting(.noPage)

    case .markdown:
      return TextDrawing(interpreted: MarkdownRenderer.html(from: MarkdownSource(text: text, file: file)))

    case .picture(let format):
      let picture = try PictureFragment.html(from: text, name: file.lastPathComponent)
      return TextDrawing(interpreted: picture, sizing: .picture(format))

    case .delimited(let named):
      return table(text, named: named).map { TextDrawing(interpreted: $0) } ?? asItIs().noting(.noTable)

    case .source(let language) where language.name == "json":
      let shown = JSONLayout.spreadOut(text)
      return TextDrawing(source: shown, language, limits: limits, hasSource: shown != text)

    case .source,
         .undetermined,
         .plainText,
         .webPage,
         .pdf,
         .other:
      return asItIs()
    }
  }

  private func language(of text: String, kind: FileKind) -> SourceLanguage? {
    switch kind {
    case .markdown: .markdown
    case .picture: .svg
    case .source(let language): language
    case .undetermined: SourceLanguage(firstLineOf: text)
    case .webPage: .html
    case .delimited,
         .plainText,
         .pdf,
         .other: nil
    }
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
      let text = try MarkupText.text(from: reader.data(of: file))
      let fragment = SourceFragment.html(from: text, language: .html, limits: limits)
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

  /// Nil when it has too many cells to show as a table.
  private func table(_ text: String, named: Delimiter) -> String? {
    let rows = DelimitedText.rows(in: text, named: named)
    guard rows.count * (rows.first?.count ?? 0) <= limits.tableCells else {
      return nil
    }

    return TableFragment.html(from: rows)
  }

}
