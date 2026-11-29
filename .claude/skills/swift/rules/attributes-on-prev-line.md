# attributes-on-prev-line

**Place attributes for functions, types, and computed properties on the line above the declaration**.

```swift
// WRONG
@objc class Spaceship {

  @ContentBuilder var controlPanel: some View {
    ...
  }

  @discardableResult func fly() -> Bool {
    ...
  }

}

// RIGHT
@objc
class Spaceship {

  @ContentBuilder
  var controlPanel: some View {
    ...
  }

  @discardableResult
  func fly() -> Bool {
    ...
  }

}
```
