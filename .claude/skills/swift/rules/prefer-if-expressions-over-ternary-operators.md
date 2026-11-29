# prefer-if-expressions-over-ternary-operators

**Prefer `if` expressions over ternary operators for single-expression return values.** Use ternary operators for conditions nested in other expressions, such as SwiftUI modifier conditions. Generally prefer `if` expressions for assignments after `=` operators.

#### Why?

If expressions are more readable than ternary expressions, especially for multiple nested conditions or multi-line values.

```swift
// WRONG
var destination: Planet {
  spaceship.hasWarpDrive
    ? .proximaCentauri
    : .mars
}

// RIGHT
var destination: Planet {
  if spaceship.hasWarpDrive {
    .proximaCentauri
  } else {
    .mars
  }
}

// ALSO RIGHT. Single-line ternaries are permitted.
var color: Color {
  spaceship.velocity > 0 ? .orange : .blue
}

// ALSO RIGHT. Use ternaries for conditions nested in other expressions,
// like SwiftUI modifier conditions.
Image(.spaceship)
  .foregroundStyle(spaceship.velocity > 0 ? .orange : .blue)

// PREFERRED. `if` expressions are also generally preferred over ternaries for assignments.
let destination: Planet =
  if spaceship.hasWarpDrive {
    .proximaCentauri
  } else {
    .mars
  }
```
