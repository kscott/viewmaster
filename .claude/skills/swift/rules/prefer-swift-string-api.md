# prefer-swift-string-api

**Prefer the standard library `String` `replacing(_:with:)` API over Foundation's `replacingOccurrences(of:with:)`**.

#### Why?

`replacingOccurrences(of:with:)` is an `NSString` method surfaced on `String` by Foundation. `replacing(_:with:)` is the modern replacement in the Swift standard library.

```swift
// WRONG
let callSign = spaceshipName.replacingOccurrences(of: " ", with: "-")

// RIGHT
let callSign = spaceshipName.replacing(" ", with: "-")
```

Only the two-argument `of:with:` form has a equivalent in the standard library. The `options:` and `range:` overloads (`.caseInsensitive`, `.regularExpression`, and friends) have no direct counterpart, so leave those as they are.

One behavioral difference to watch for when making this change by hand: an empty search string is a no-op in `replacingOccurrences(of: "", with: "-")`, but `"abc".replacing("", with: "-")` returns `"-a-b-c-"`.
