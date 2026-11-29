# is-empty

**Prefer using `isEmpty` over comparing `count` against zero**.

#### Why?

`isEmpty` states the intent directly and, unlike `count`, is guaranteed to be O(1) for every `Collection` (computing `count` can be O(n) for types like `String` or lazy sequences). Checking emptiness by comparing `count` against zero is both less clear and potentially slower.

```swift
// WRONG
if array.count == 0 { ... }
if array.count > 0 { ... }

// RIGHT
if array.isEmpty { ... }
if !array.isEmpty { ... }
```
