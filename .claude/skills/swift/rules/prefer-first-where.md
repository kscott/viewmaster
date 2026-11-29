# prefer-first-where

**Prefer using `first(where: { ... })` over `filter { ... }.first`**.

#### Why?

`filter { ... }.first` builds a filtered collection just to take its first element. `first(where:)` finds that element directly and stops at the first match.

```swift
// WRONG
let firstActive = items.filter { $0.isActive }.first

// RIGHT
let firstActive = items.first(where: { $0.isActive })
```
