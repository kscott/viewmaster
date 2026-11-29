# limit-consecutive-whitespace

**Limit consecutive whitespace to one blank line or space**, excluding indentation.

 

```swift
// WRONG
struct Planet {

  let mass:          Double
  let hasAtmosphere: Bool

  func distance(to: Planet) { }

}

// RIGHT
struct Planet {

  let mass: Double
  let hasAtmosphere: Bool

  func distance(to: Planet) { }

}
```
