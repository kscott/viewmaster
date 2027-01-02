/// What parts the columns of a CSV or TSV, found in the file, since its name can be wrong (#153).
public enum Delimiter: CaseIterable, Equatable, Hashable, Sendable {
  case comma
  case semicolon
  case tab
  case pipe

  // MARK: Lifecycle

  /// The one that gives the most rows the same number of columns. When several do as well it's the one the file's
  /// name says, `named`, or else the one with the most columns; when none makes columns, it's `named`.
  init(in bytes: [UInt8], named: Delimiter) {
    let fits = Self.allCases.compactMap { Fit(of: $0, in: bytes, isNamed: $0 == named) }
    self = fits.max()?.delimiter ?? named
  }

  // MARK: Internal

  var byte: UInt8 {
    switch self {
    case .comma: UInt8(ascii: ",")
    case .semicolon: UInt8(ascii: ";")
    case .tab: UInt8(ascii: "\t")
    case .pipe: UInt8(ascii: "|")
    }
  }

  // MARK: Private

  /// How well one delimiter suits the file's first rows.
  private struct Fit: Comparable {

    // MARK: Lifecycle

    /// Nil when most rows have only one column.
    init?(of delimiter: Delimiter, in bytes: [UInt8], isNamed: Bool) {
      let rows = DelimitedText.rows(in: bytes, delimiter: delimiter, limit: Self.sampleSize).filter { $0 != [""] }
      let counts = Dictionary(grouping: rows, by: \.count).mapValues(\.count)

      guard let usual = counts.max(by: { ($0.value, $0.key) < ($1.value, $1.key) }), usual.key > 1 else {
        return nil
      }

      self.delimiter = delimiter
      self.isNamed = isNamed
      share = Double(usual.value) / Double(rows.count)
      columns = usual.key
    }

    // MARK: Internal

    let delimiter: Delimiter

    /// The share of rows alike counts first, then being the one the name says, then the columns.
    static func <(lhs: Fit, rhs: Fit) -> Bool {
      (lhs.share, lhs.isNamed ? 1 : 0, lhs.columns) < (rhs.share, rhs.isNamed ? 1 : 0, rhs.columns)
    }

    // MARK: Private

    /// Enough rows to tell, and quick in a file of any length.
    private static let sampleSize = 100

    private let isNamed: Bool
    private let share: Double
    private let columns: Int

  }
}
