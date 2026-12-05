import Foundation
import Testing
@testable import ViewmasterCore

enum OpenDialogStartSpec {

  // MARK: Internal

  struct Folder {
    @Test
    func `the dialog starts at the default folder`() {
      #expect(OpenDialogStart.folder(defaultFolder: notes, defaultFolderExists: true, home: home) == notes)
    }

    @Test
    func `with no default folder the dialog starts at home`() {
      #expect(OpenDialogStart.folder(defaultFolder: nil, defaultFolderExists: false, home: home) == home)
    }

    @Test
    func `a default folder that's gone starts the dialog at home`() {
      #expect(OpenDialogStart.folder(defaultFolder: notes, defaultFolderExists: false, home: home) == home)
    }
  }

  // MARK: Private

  private static let home = URL(fileURLWithPath: "/Users/ken", isDirectory: true)
  private static let notes = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)

}
