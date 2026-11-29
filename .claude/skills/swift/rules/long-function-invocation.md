# long-function-invocation

**[Long](https://swift.airbnb.tech/#column-width) function calls should also break on each argument.** Put the closing parenthesis on its own line.

```swift
// WRONG
universe.generateStars(at: location, count: 5, color: starColor, withAverageDistance: 4)

// WRONG
universe.generateStars(at: location,
                       count: 5,
                       color: starColor,
                       withAverageDistance: 4)

// WRONG
universe.generateStars(
  at: location,
  count: 5,
  color: starColor,
  withAverageDistance: 4)

// WRONG
universe.generate(5,
  .stars,
  at: location)

// RIGHT
universe.generateStars(
  at: location,
  count: 5,
  color: starColor,
  withAverageDistance: 4
)

// RIGHT
universe.generate(
  5,
  .stars,
  at: location
)
```
