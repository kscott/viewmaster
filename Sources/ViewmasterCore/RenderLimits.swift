import Foundation

/// How much is too much to color, lay out or show, as measured in specs/007-text-files/research.md.
public struct RenderLimits: Equatable, Sendable {

  // MARK: Public

  public static let standard = RenderLimits()

  /// How long he waits before a spinner says something's coming, so a quick file never flashes one.
  public static let spinnerDelay = Duration.milliseconds(500)

  // MARK: Internal

  /// The longest text, in characters, colored as its page loads. A longer one is colored beside the page.
  var charactersColoredAtOnce = 100_000

  /// How long coloring may take in all, putting the colors on the page included.
  var secondsToColor = 5.0

  /// What putting one colored piece of text on the page takes.
  var secondsPerPiece = 0.000_003

  /// More cells than this show as plain text.
  var tableCells = 500_000

  /// A note bigger than this shows as its source: Apex can't be interrupted.
  var noteBytes = 2_000_000

  /// A file bigger than this isn't read.
  var fileBytes = 100_000_000

}
