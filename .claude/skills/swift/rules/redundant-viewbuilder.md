# redundant-viewbuilder

**Omit `@ContentBuilder` when it is not required.** `@ContentBuilder` is implicit on `View.body` properties and `ViewModifier.body(content:)` functions, and is unnecessary on single-expression properties or functions.

#### Why?

`@ContentBuilder` is automatically applied by the compiler to `View.body` and `ViewModifier.body(content:)`, so adding it explicitly is redundant. Similarly, single-expression properties and functions don't need `@ContentBuilder` since there's only one view being returned.

```swift
// WRONG
struct PlanetView: View {
  @ContentBuilder
  var body: some View {
    Text("Hello, World!")
  }

  @ContentBuilder
  var subtitle: some View {
    Text("Subtitle")
  }
}

// RIGHT
struct PlanetView: View {
  var body: some View {
    Text("Hello, World!")
  }

  var subtitle: some View {
    Text("Subtitle")
  }
}

// ALSO RIGHT: @ContentBuilder is necessary for conditionals
struct ConditionalView: View {
  var showDetails: Bool

  var body: some View {
    title
  }

  @ContentBuilder
  var title: some View {
    if showDetails {
      Text("Details")
    } else {
      Text("Summary")
    }
  }
}
```
