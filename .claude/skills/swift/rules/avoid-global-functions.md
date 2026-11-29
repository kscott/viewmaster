# avoid-global-functions

**Avoid global functions whenever possible.** Prefer methods within type definitions.

```swift
// WRONG
func age(of person: Person, bornAt: TimeInterval) -> Int {
  ...
}

func jump(person: Person) {
  ...
}

// RIGHT
class Person {
  var bornAt: TimeInterval

  var age: Int {
    ...
  }

  func jump() {
    ...
  }
}
```
