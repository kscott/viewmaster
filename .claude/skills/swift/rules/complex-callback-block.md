# complex-callback-block

**Extract complex callback blocks into methods** to reduced nestedness.

```swift
// WRONG
final class MyClass {

  func performRequest() {
    API.request { [weak self] response in
      guard let self else { return }
      // Complicated processing and side effects...
    }
  }
}

// RIGHT
final class MyClass {

  func performRequest() {
    API.request { [weak self] response in
      guard let self else { return }
      handleResponse(response: response)
    }
  }

  func handleResponse(_ response: SomeResponseClass) {
    // Complicated processing and side effects...
  }
}
```
