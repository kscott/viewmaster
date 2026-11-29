# wrap-multiline-conditional-assignment

**Add a line break after the assignment operator (`=`) before an `if` or `switch` expression**, and indent the following `if` / `switch` expression.

#### Why?

This makes it so that `if` and `switch` expressions always have the same "shape" as standard `if` and `switch` statements, where:
1. The `if` / `switch` keyword is always the left-most token on a dedicated line of code.
2. The conditional branches are always to the right of and below the `if` / `switch` keyword.

This is most consistent with how the `if` / `switch` keywords are used for control flow, and thus makes it easier to recognize that the code is using an `if` or `switch` expression at a glance.

```swift
// WRONG. Should have a line break after the first `=`.
let planetLocation = if let star = planet.star {
  "The \(star.name) system"
 } else {
  "Rogue planet"
}

// WRONG. The first `=` should be on the line of the variable being assigned.
let planetLocation
  = if let star = planet.star {
    "The \(star.name) system"
  } else {
    "Rogue planet"
  }

// WRONG. `switch` expression should be indented.
let planetLocation =
switch planet {
case .mercury, .venus, .earth, .mars:
  .terrestrial
case .jupiter, .saturn, .uranus, .neptune:
  .gasGiant
}

// RIGHT
let planetLocation =
  if let star = planet.star {
    "The \(star.name) system"
  } else {
    "Rogue planet"
  }

// RIGHT
let planetType: PlanetType =
  switch planet {
  case .mercury, .venus, .earth, .mars:
    .terrestrial
  case .jupiter, .saturn, .uranus, .neptune:
    .gasGiant
  }
```
