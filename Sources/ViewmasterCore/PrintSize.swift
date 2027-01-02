/// How large a PDF has to be drawn to be the size it would print (spec 012, FR-006).
public enum PrintSize {

  // MARK: Public

  /// The screen's points for each point of the PDF, from the screen's width in both. One for one on a screen
  /// that doesn't know how wide it is, as a projector may not.
  public static func scale(screenPoints: Double, screenMillimeters: Double) -> Double {
    let inches = screenMillimeters / millimetersPerInch
    let scale = screenPoints / inches / pointsPerInch
    return scale.isFinite && scale > 0 ? scale : 1
  }

  // MARK: Private

  private static let millimetersPerInch = 25.4
  private static let pointsPerInch = 72.0

}
