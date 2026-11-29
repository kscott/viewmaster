# subsection-organization

**Within each top-level section, place content in the following order.** This allows a new reader of your code to more easily find what they are looking for.
- Nested types and type aliases
- Static properties
- Static property with body
- Class properties with body
- SwiftUI dynamic properties (@State, @Environment, @Binding, etc), grouped by type
- Instance properties
- Instance properties with body
- Static methods
- Class methods
- Instance methods

Computed properties and properties with property observers should appear at the end of the set of declarations of the same kind. (e.g. instance properties.)

```swift
// WRONG
class PlanetView: UIView {

  static var startOfTime { -CGFloat.greatestFiniteMagnitude / 0 }

  var atmosphere: Atmosphere {
     didSet {
       print("oh my god, the atmosphere changed")
     }
   }

  override class var layerClass: AnyClass {
    PlanetLayer.self
  }

  var gravity: CGFloat

  static let speedOfLight: CGFloat = 300_000
}

// RIGHT
class PlanetView: UIView {

  static let speedOfLight: CGFloat = 300_000
  static var startOfTime { -CGFloat.greatestFiniteMagnitude / 0 }

  override class var layerClass: AnyClass {
    PlanetLayer.self
  }

  var gravity: CGFloat
  var atmosphere: Atmosphere {
     didSet {
       print("oh my god, the atmosphere changed")
     }
   }
}
```

SwiftUI Properties are a special type of property that lives inside SwiftUI views. These views conform to the [`DynamicProperty`](https://developer.apple.com/documentation/swiftui/dynamicproperty) protocol and cause the view's body to re-compute. Given this common functionality and also a similar syntax, it is preferred to group them.

```swift
// WRONG

struct CustomSlider: View {

  // MARK: Internal

  var body: some View {
    ...
  }

  // MARK: Private

  @Binding private var value: Value
  private let range: ClosedRange<Double>
  @Environment(\.sliderStyle) private var style
  private let step: Double.Stride
  @Environment(\.layoutDirection) private var layoutDirection
}

// RIGHT

struct CustomSlider: View {

  // MARK: Internal

  var body: some View {
    ...
  }

  // MARK: Private

  @Environment(\.sliderStyle) private var style
  @Environment(\.layoutDirection) private var layoutDirection
  @Binding private var value: Value

  private let range: ClosedRange<Double>
  private let step: Double.Stride
}
```

Additionally, within the grouping of SwiftUI properties, it is preferred that the properties are also grouped by their dynamic property type. The group order applied by the formatter is determined by the first time a type appears:

```swift
// WRONG
struct CustomSlider: View {

  @Binding private var value: Value
  @State private var foo = Foo()
  @Environment(\.sliderStyle) private var style
  @State private var bar = Bar()
  @Environment(\.layoutDirection) private var layoutDirection

  private let range: ClosedRange<Double>
  private let step: Double.Stride
}

// RIGHT
struct CustomSlider: View {

  @Binding private var value: Value
  @State private var foo = Foo()
  @State private var bar = Bar()
  @Environment(\.sliderStyle) private var style
  @Environment(\.layoutDirection) private var layoutDirection

  private let range: ClosedRange<Double>
  private let step: Double.Stride
}
```
