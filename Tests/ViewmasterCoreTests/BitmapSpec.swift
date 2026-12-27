import Foundation
import Testing
import UniformTypeIdentifiers
@testable import ViewmasterCore

enum BitmapSpec {
  struct Checking {
    @Test(arguments: [UTType.png, .jpeg, .heic, .gif, .tiff, .bmp])
    func `an image can be drawn`(type: UTType) throws {
      let data = try SampleImage.data(type)

      #expect(throws: Never.self) { try Bitmap(data) }
    }

    @Test
    func `text named as an image can't`() {
      #expect(throws: PictureProblem.notBitmap) { try Bitmap(Data("not an image".utf8)) }
    }

    @Test
    func `an image's first few bytes can't`() throws {
      let data = try SampleImage.data(.jpeg).prefix(20)

      #expect(throws: PictureProblem.notBitmap) { try Bitmap(Data(data)) }
    }
  }

  struct Converting {
    @Test
    func `an icon file gives its largest picture`() throws {
      let icon = try Bitmap(try SampleImage.data(.icns, widths: [16, 128, 32]))

      #expect(try SampleImage.width(of: icon.largest(as: .png)) == 128)
    }

    @Test
    func `the picture is the type asked for`() throws {
      let icon = try Bitmap(try SampleImage.data(.icns, widths: [16]))

      #expect(try icon.largest(as: .png).starts(with: [0x89, 0x50, 0x4E, 0x47]))
    }

    @Test
    func `a type pictures can't be written as is a problem`() throws {
      let photo = try Bitmap(try SampleImage.data(.jpeg))

      #expect(throws: PictureProblem.notBitmap) { try photo.largest(as: .plainText) }
    }
  }
}
