@testable import ViewmasterCore

/// What a page Viewmaster wrote is made of; empty for an HTML file, which is its own page.
extension RenderedPage {

  // MARK: Internal

  var html: String {
    built.html
  }

  var fragment: String {
    built.fragment
  }

  // MARK: Private

  private var built: (html: String, fragment: String) {
    switch contents {
    case .built(let html, let fragment): (html, fragment)
    case .file: ("", "")
    }
  }

}
