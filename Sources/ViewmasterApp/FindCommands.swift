import SwiftUI

/// Edit > Find, acting on the folder window in front (FR-006, FR-007).
struct FindCommands: Commands {

  // MARK: Internal

  let frontWindow: FrontFolderWindow

  var body: some Commands {
    CommandGroup(replacing: .textEditing) {
      Menu("Find") {
        Button("Find…") { finder?.open() }
          .keyboardShortcut("f")
          .disabled(!isPageShown)

        Button("Find Next") { finder?.step(.next) }
          .keyboardShortcut("g")
          .disabled(!canStep)

        Button("Find Previous") { finder?.step(.previous) }
          .keyboardShortcut("g", modifiers: [.command, .shift])
          .disabled(!canStep)

        Divider()

        Button("Use Selection for Find") { finder?.useSelection() }
          .keyboardShortcut("e")
          .disabled(!hasSelection)

        Button("Jump to Selection") { finder?.jumpToSelection() }
          .keyboardShortcut("j")
          .disabled(!canJump)
      }
    }
  }

  // MARK: Private

  private var finder: PageFinder? {
    frontWindow.model?.finder
  }

  private var isPageShown: Bool {
    finder?.isPageShown ?? false
  }

  private var canStep: Bool {
    finder?.canStep ?? false
  }

  private var canJump: Bool {
    finder?.canJump ?? false
  }

  private var hasSelection: Bool {
    finder?.hasSelection ?? false
  }

}
