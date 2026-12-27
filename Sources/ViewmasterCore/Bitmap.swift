import Foundation
import ImageIO
import UniformTypeIdentifiers

/// A bitmap file's pictures, for telling whether it can be drawn and for getting one WebKit can draw.
///
/// The Mac calls a photo that was cut short complete, so that isn't noticed: as much of it as there is
/// shows (spec 008, research).
struct Bitmap {

  // MARK: Lifecycle

  /// `data` is a file's bytes, whatever its name says it is.
  init(_ data: Data) throws(PictureProblem) {
    let source = CGImageSourceCreateWithData(data as CFData, nil)
    let widths = source.map(Self.widths) ?? []

    guard let source, let widest = widths.max(), widest > 0 else {
      throw .notBitmap
    }

    self.source = source
    largest = widths.firstIndex(of: widest) ?? 0
  }

  // MARK: Internal

  /// The largest picture as another type, its colors and the way up its camera recorded kept: an icon
  /// file holds the same picture at many sizes.
  func largest(as type: UTType) throws(PictureProblem) -> Data {
    let converted = NSMutableData()
    let destination = CGImageDestinationCreateWithData(converted, type.identifier as CFString, 1, nil)
    destination.map { CGImageDestinationAddImageFromSource($0, source, largest, nil) }

    guard destination.map(CGImageDestinationFinalize) == true else {
      throw .notBitmap
    }

    return converted as Data
  }

  // MARK: Private

  private let source: CGImageSource
  private let largest: Int

  /// How wide each picture is, read from its header without decoding it; 0 when there's none.
  private static func widths(in source: CGImageSource) -> [Int] {
    (0..<CGImageSourceGetCount(source)).map { index in
      let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any]
      return properties?[kCGImagePropertyPixelWidth] as? Int ?? 0
    }
  }

}
