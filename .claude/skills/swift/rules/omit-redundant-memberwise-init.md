# omit-redundant-memberwise-init

**Omit redundant memberwise initializers.** The compiler synthesizes `internal` memberwise initializers for structs, so explicit `internal` initializers equivalent to the synthesized initializer should be omitted.

#### Why?

Removing redundant memberwise initializers reduces boilerplate and makes it easier to add more properties in the future.

```swift
// WRONG
struct Planet {
  let name: String
  let mass: Double

  init(name: String, mass: Double) {
    self.name = name
    self.mass = mass
  }
}

// RIGHT
struct Planet {
  let name: String
  let mass: Double
}

// ALSO RIGHT: Custom logic in initializer makes it non-redundant
struct Planet {
  let name: String
  let mass: Double

  init(name: String, mass: Double) {
    self.name = name.capitalized
    self.mass = max(0, mass)
  }
}

// ALSO RIGHT: Public initializer is not redundant since compiler-synthesized
// memberwise initializers are always internal
public struct Planet {
  public let name: String
  public let mass: Double

  public init(name: String, mass: Double) {
    self.name = name
    self.mass = mass
  }
}
```

Parameters using result builders like `@ContentBuilder` can be replaced with the equivalent behavior by adding the result builder attribute to the stored property:

```swift
/// WRONG
struct DashboardView<Instrument: View>: View {
  let instrument: Instrument

  init(@ContentBuilder instrument: () -> Instrument) {
    instrument = instrument()
  }

  var content: some View {
    instrument
  }
}

// RIGHT
struct DashboardView<Instrument: View>: View {
  @ContentBuilder let instrument: Instrument

  var content: some View {
    instrument
  }
}
```
