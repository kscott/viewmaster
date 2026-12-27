import QuickLookUI
import SwiftUI

/// Throwaway trial, never merged: the Mac's own Quick Look view in the pane (#59).
struct QuickLookTrial: NSViewRepresentable {
  let file: URL

  func makeNSView(context _: Context) -> NSView {
    QLPreviewView(frame: .zero, style: .normal) ?? NSView()
  }

  func updateNSView(_ view: NSView, context _: Context) {
    guard let preview = view as? QLPreviewView else { return }

    if (preview.previewItem as? NSURL) as URL? != file {
      preview.previewItem = file as NSURL
    }
  }

  static func dismantleNSView(_ view: NSView, coordinator _: ()) {
    (view as? QLPreviewView)?.close()
  }
}
