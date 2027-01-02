import Foundation
import Testing
@testable import ViewmasterCore

enum PDFFileSpec {
  struct Opening {
    @Test
    func `a PDF says how many pages it has`() throws {
      #expect(try PDFFile(SamplePDF.data(pageCount: 3)) == .readable(pageCount: 3))
    }

    @Test
    func `text named as a PDF is damaged`() {
      #expect(PDFFile(Data("Dear Sir".utf8)) == .damaged)
    }

    @Test
    func `a PDF cut off near its start is damaged`() throws {
      #expect(try PDFFile(SamplePDF.data().prefix(60)) == .damaged)
    }
  }

  struct Passwords {
    @Test(arguments: [nil, "", "sesame seed"])
    func `a PDF with a password stays locked without the right one`(password: String?) throws {
      #expect(try PDFFile(SamplePDF.data(password: "sesame"), password: password) == .locked)
    }

    @Test
    func `the right password opens it`() throws {
      #expect(try PDFFile(SamplePDF.data(password: "sesame"), password: "sesame") == .readable(pageCount: 1))
    }

    @Test
    func `a password it didn't ask for does no harm`() throws {
      #expect(try PDFFile(SamplePDF.data(), password: "sesame") == .readable(pageCount: 1))
    }
  }
}
