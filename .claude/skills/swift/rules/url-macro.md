# url-macro

**If available in your project, prefer using a `#URL(_:)` macro instead of force-unwrapping `URL(string:)!` initializer**.

#### Why?

The `#URL` macro provides compile-time validation of URL strings, eliminating runtime crashes from invalid URLs while maintaining clean syntax for static URL creation.

```swift
// WRONG
let url = URL(string: "https://example.com")!

// RIGHT
let url = #URL("https://example.com")
```
