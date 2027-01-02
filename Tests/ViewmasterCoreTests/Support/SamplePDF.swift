import CoreGraphics
import Foundation
import Testing

/// Small PDFs of blank pages made on the spot, so no test needs one from disk.
enum SamplePDF {
  static func data(pageCount: Int = 1, password: String? = nil) throws -> Data {
    let data = NSMutableData()
    var box = CGRect(x: 0, y: 0, width: 612, height: 792)

    let options = password.map {
      [kCGPDFContextUserPassword: $0, kCGPDFContextOwnerPassword: $0 + " owner"] as CFDictionary
    }

    let consumer = try #require(CGDataConsumer(data: data))
    let context = try #require(CGContext(consumer: consumer, mediaBox: &box, options))

    for _ in 0..<pageCount {
      context.beginPage(mediaBox: &box)
      context.endPage()
    }

    context.closePDF()
    return data as Data
  }
}
