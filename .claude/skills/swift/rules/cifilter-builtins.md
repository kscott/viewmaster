# cifilter-builtins

**Prefer CIFilter's typed factory methods (via `CIFilterBuiltins`) over the string-based `CIFilter(name:)` initializer and KVO `setValue(_:forKey:)`.**

#### Why?

The typed factory methods introduced in iOS 14 (`import CoreImage.CIFilterBuiltins`) return non-optional, concrete filter objects with strongly-typed properties. This eliminates:

- The failable `CIFilter(name:)` initializer, which returns `nil` for typos and requires a `guard`/`if-let`.
- `setValue(_:forKey:)` calls that accept `Any?` and crash at runtime on wrong types or misspelled keys.

Using the built-in protocol conformances gives you compile-time type safety and autocompletion for every parameter.

> **Note:** You must add `import CoreImage.CIFilterBuiltins` (a submodule import) to access the factory methods, as it's not included in the general `CoreImage` header.

```swift
// WRONG
import CoreImage

guard
  let kMeansFilter = CIFilter(name: "CIKMeans")
else { return nil }

kMeansFilter.setValue(ciImage, forKey: kCIInputImageKey)
kMeansFilter.setValue(CIVector(cgRect: ciImage.extent), forKey: "inputExtent")
kMeansFilter.setValue(1, forKey: "inputCount")
kMeansFilter.setValue(5, forKey: "inputPasses")
```

```swift
// RIGHT
import CoreImage.CIFilterBuiltins

let kMeansFilter = CIFilter.kMeans()
kMeansFilter.inputImage = ciImage
kMeansFilter.extent = CIVector(cgRect: ciImage.extent)
kMeansFilter.count = 1
kMeansFilter.passes = 5
```
