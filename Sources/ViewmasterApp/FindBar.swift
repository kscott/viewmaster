import SwiftUI

/// Puts the find bar in the status bar, as wide as there's room for between its limits.
struct FindBar: NSViewControllerRepresentable {
  let finder: PageFinder

  func makeNSViewController(context _: Context) -> FindBarController {
    FindBarController(finder: finder)
  }

  func updateNSViewController(_: FindBarController, context _: Context) { }

  func sizeThatFits(_ proposal: ProposedViewSize, nsViewController: FindBarController, context _: Context) -> CGSize? {
    let widths = nsViewController.widths
    let width = min(max(proposal.width ?? widths.upperBound, widths.lowerBound), widths.upperBound)
    return CGSize(width: width, height: nsViewController.view.fittingSize.height)
  }
}
