import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers

/// Small image files made on the spot, so no test needs one from disk.
enum SampleImage {

  // MARK: Internal

  /// One file holding a square picture of each width in `widths`.
  static func data(_ type: UTType = .png, widths: [Int] = [4]) throws -> Data {
    let data = NSMutableData()
    let destination = try #require(
      CGImageDestinationCreateWithData(data, type.identifier as CFString, widths.count, nil)
    )

    for width in widths {
      CGImageDestinationAddImage(destination, try square(width), nil)
    }

    try #require(CGImageDestinationFinalize(destination))
    return data as Data
  }

  /// How wide the first picture in `data` is.
  static func width(of data: Data) throws -> Int {
    let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
    return try #require(CGImageSourceCreateImageAtIndex(source, 0, nil)).width
  }

  // MARK: Private

  private static func square(_ width: Int) throws -> CGImage {
    let context = try #require(CGContext(
      data: nil,
      width: width,
      height: width,
      bitsPerComponent: 8,
      bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    ))

    context.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: width, height: width))
    return try #require(context.makeImage())
  }

}
