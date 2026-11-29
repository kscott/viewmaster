# redundant-empty-view

**In SwiftUI view builders, omit redundant `else { EmptyView() }` branches.** An `if` statement without an `else` branch implicitly produces no content when the condition is false, making an explicit `else { EmptyView() }` unnecessary.

```swift
// WRONG
var body: some View {
  if condition {
    Text("Launch")
  } else {
    EmptyView()
  }
}

// RIGHT
var body: some View {
  if condition {
    Text("Launch")
  }
}
```
