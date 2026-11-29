# wrap-single-line-declaration-bodies

**Wrap function and property bodies onto multiple lines.**

 

```swift
// WRONG
var galaxy: String { "Milky Way" }

func launchRocket() { print("Launching") }

init() { self.value = 0 }

subscript(index: Int) -> Int { array[index] }

// RIGHT
var galaxy: String {
  "Milky Way"
}

func launchRocket() {
  print("Launching")
}

init() {
  self.value = 0
}

subscript(index: Int) -> Int {
  array[index]
}
```

_Exception: This rule does not affect protocol definitions._

```swift
// RIGHT
protocol SpaceshipEngine {
  func engage() -> Bool
  var fuelLevel: Double { get }
}
```
