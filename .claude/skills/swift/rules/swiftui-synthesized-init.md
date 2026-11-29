# swiftui-synthesized-init

**For internal SwiftUI views, prefer using the synthesized memberwise init** by defining internal properties rather than private properties. However, SwiftUI dynamic properties like `@State` should stay private.

#### Why?

Using `internal` properties allows the compiler to synthesize the default internal memberwise initializer, reducing boilerplate.

```swift
// WRONG
struct PlanetView: View {

  // MARK: Lifecycle

  init(planet: Planet, star: Star) {
    self.planet = planet
    self.star = star
  }

  // MARK: Internal

  var body: some View {
    ...
  }

  // MARK: Private

  private let planet: Planet
  private let star: Star

}

// RIGHT
struct PlanetView: View {
  let planet: Planet
  let star: Star

  var body: some View {
    ...
  }
}
```

This doesn't apply to SwiftUI dynamic properties, which should always be left private.

```swift
// RIGHT
struct PlanetView: View {

  // MARK: Internal

  let planet: Planet
  let star: Star

  var body: some View {
    ...
  }

  // MARK: Private

  @State private var isRotating = false
  @Environment(\.dismiss) private var dismiss

}
```
