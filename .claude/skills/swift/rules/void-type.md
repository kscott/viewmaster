# void-type

**Avoid using `()` as a type**. Prefer `Void`.

```swift
// WRONG
let result: Result<(), Error>

// RIGHT
let result: Result<Void, Error>
```
