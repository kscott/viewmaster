import SwiftUI
import ViewmasterCore

/// The bar above the path bar: where the link he points at goes, or what couldn't be found
/// (spec 006, FR-007, FR-013); empty otherwise. Centered, as Finder's is; at the left it read as part
/// of the page (Ken, 2026-12-25).
struct StatusBar: View {
  let navigator: PageNavigator
  let theme: Theme

  var body: some View {
    Text(navigator.statusLine?.text ?? "")
      .font(.callout)
      .foregroundStyle(.secondary)
      .lineLimit(1)
      .truncationMode(.middle)
      .frame(maxWidth: .infinity)
      .bottomBar(isOverPage: navigator.isShowingPage, isTopmost: true, theme: theme)
  }
}
