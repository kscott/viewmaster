import Foundation
import Testing
@testable import ViewmasterCore

enum PictureZoomSpec {
  struct ActualSize {
    @Test
    func `a bitmap's is full size`() {
      #expect(PictureZoom.actualSize(of: .bitmap) == .percent(100))
    }

    @Test
    func `an SVG's is the window's`() {
      #expect(PictureZoom.actualSize(of: .svg) == .fit)
    }
  }

  struct Moving {
    @Test
    func `bigger adds a quarter to the size it's drawn at`() {
      #expect(PictureZoom.moved(.bigger, from: 16) == .percent(20))
    }

    @Test
    func `smaller undoes bigger`() {
      #expect(PictureZoom.moved(.smaller, from: 20) == .percent(16))
    }

    @Test(arguments: [(SizeStep.bigger, 90.0), (.smaller, 110.0)])
    func `full size is never stepped over`(step: SizeStep, from drawnPercent: Double) {
      #expect(PictureZoom.moved(step, from: drawnPercent) == .percent(100))
    }

    @Test(arguments: [100.0, 99.999, 100.001])
    func `a picture at full size, give or take a hair, moves on from it`(drawnPercent: Double) {
      #expect(PictureZoom.moved(.bigger, from: drawnPercent) == .percent(drawnPercent * 1.25))
    }
  }

  struct AtAnEnd {
    @Test
    func `the last step up stops at the largest`() {
      #expect(PictureZoom.moved(.bigger, from: 1500) == .percent(1600))
    }

    @Test
    func `the last step down stops at the smallest`() {
      #expect(PictureZoom.moved(.smaller, from: 1.1) == .percent(1))
    }

    @Test(arguments: [1599.995, 1600, 2400])
    func `the largest can't go bigger`(drawnPercent: Double) {
      #expect(PictureZoom.moved(.bigger, from: drawnPercent) == nil)
    }

    @Test(arguments: [0.4, 1, 1.005])
    func `the smallest can't go smaller`(drawnPercent: Double) {
      #expect(PictureZoom.moved(.smaller, from: drawnPercent) == nil)
    }

    @Test
    func `a huge picture fitted below the smallest steps up to it`() {
      #expect(PictureZoom.moved(.bigger, from: 0.4) == .percent(1))
    }
  }

  struct Storing {
    @Test(arguments: [PictureZoom.automatic, .fit, .percent(12.5)])
    func `a stored zoom reads back the same`(zoom: PictureZoom) throws {
      let stored = try JSONEncoder().encode([zoom])

      #expect(try JSONDecoder().decode([PictureZoom].self, from: stored) == [zoom])
    }

    @Test(arguments: ["\"huge\"", "0", "-40", "99999", "{}", "1e400"])
    func `a stored zoom that can't be read is how a picture opens`(stored: String) throws {
      #expect(try JSONDecoder().decode([PictureZoom].self, from: Data("[\(stored)]".utf8)) == [.automatic])
    }
  }
}
