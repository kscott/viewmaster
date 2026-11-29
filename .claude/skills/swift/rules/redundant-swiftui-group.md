# redundant-swiftui-group

**Omit SwiftUI `Group` wrappers where redundant, and prefer `@ContentBuilder` over `Group` where equivalent.** Inside a `@ContentBuilder` context (like a `View.body` or a `@ContentBuilder` property), a `Group` that wraps the entire content and applies no modifiers is unnecessary and adds an extra layer of nesting.

#### Why?

The body of a `View` is implicitly a `@ContentBuilder`, so a `Group` that wraps the entire body and has no modifiers applied to it is completely redundant. In a `@ContentBuilder` property, `Group` and `@ContentBuilder` are equivalent, but `@ContentBuilder` is more idiomatic and reduces nesting.

```swift
// WRONG
struct SpacecraftView: View {
  var body: some View {
    Group {
      Text("Voyager")
      instruments
    }
  }

  var instruments: some View {
    Group {
      Text("Altimeter")
      Text("Gyroscope")
    }
  }
}

// RIGHT
struct SpacecraftView: View {
  var body: some View {
    Text("Voyager")
    instruments
  }

  @ContentBuilder
  var instruments: some View {
    Text("Altimeter")
    Text("Gyroscope")
  }
}

// ALSO RIGHT: Group is not redundant when a modifier is applied to it
struct SpacecraftView: View {
  var body: some View {
    Group {
      Text("Voyager")
      instruments
    }
    .padding()
  }
}
```
