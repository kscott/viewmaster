# omit-redundant-typed-throws

**Omit redundant typed `throws` annotations from function definitions.**

#### Why?

`throws(Never)` is equivalent to a non-throwing function, and `throws(Error)` is equivalent to non-typed `throws`. These redundant annotations add unnecessary complexity to function signatures.

```swift
// WRONG
func doSomething() throws(Never) -> Int {
  return 0
}

func doSomethingElse() throws(Error) -> Int {
  throw MyError.failed
}

// RIGHT
func doSomething() -> Int {
  return 0
}

func doSomethingElse() throws -> Int {
  throw MyError.failed
}
```
