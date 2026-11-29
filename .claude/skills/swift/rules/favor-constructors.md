# favor-constructors

**Use constructors instead of Make() functions for NSRange and others.**

```swift
// WRONG
let range = NSMakeRange(10, 5)

// RIGHT
let range = NSRange(location: 10, length: 5)
```
