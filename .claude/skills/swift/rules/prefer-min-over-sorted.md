# prefer-min-over-sorted

**Prefer using `min()` over `sorted().first`**.

#### Why?

`sorted().first` sorts the entire sequence — `O(n log n)` plus a full copy — just to take the smallest element. `min()` finds it in a single `O(n)` pass with no allocation. `sorted(by:).first` likewise becomes `min(by:)`.

```swift
// WRONG
let smallest = values.sorted().first
let earliest = events.sorted(by: { $0.date < $1.date }).first

// RIGHT
let smallest = values.min()
let earliest = events.min(by: { $0.date < $1.date })
```
