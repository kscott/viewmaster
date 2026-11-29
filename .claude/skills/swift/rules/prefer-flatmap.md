# prefer-flatmap

**Prefer using `flatMap { ... }` over `map { ... }.reduce([], +)`**.

#### Why?

`map { ... }.reduce([], +)` builds an intermediate array of arrays and then flattens it by repeated concatenation, reallocating on each `+`. `flatMap { ... }` produces the same result directly, avoids the intermediate allocations, and reads more clearly.

```swift
// WRONG
let allItems = sections.map { $0.items }.reduce([], +)

// RIGHT
let allItems = sections.flatMap { $0.items }
```
