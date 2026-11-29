# void-instance

**Avoid using `Void()` as an instance of `Void`**. Prefer `()`.

```swift
let completion: (Result<Void, Error>) -> Void

// WRONG
completion(.success(Void()))

// RIGHT
completion(.success(()))
```
