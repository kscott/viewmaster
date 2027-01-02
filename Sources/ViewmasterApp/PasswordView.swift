import SwiftUI

/// Asks for a PDF's password in the pane, and says when the last one didn't open it (spec 012, FR-012).
struct PasswordView: View {

  // MARK: Internal

  let name: String
  let wasWrong: Bool
  let didEnter: (String) -> Void

  var body: some View {
    ContentUnavailableView {
      Label("“\(name)” needs a password", systemImage: "lock.doc")
    } description: {
      if wasWrong {
        Text("That password doesn’t open it.")
      }
    } actions: {
      HStack {
        SecureField("Password", text: $password)
          .textFieldStyle(.roundedBorder)
          .frame(width: 200)
          .focused($isFocused)
          .onSubmit(submit)

        Button("Open", action: submit)
          .disabled(password.isEmpty)
      }
    }
    .onAppear { isFocused = true }
  }

  // MARK: Private

  @State private var password = ""
  @FocusState private var isFocused: Bool

  private func submit() {
    if !password.isEmpty {
      didEnter(password)
      password = ""
      isFocused = true
    }
  }

}
