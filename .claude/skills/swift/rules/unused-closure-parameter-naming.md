# unused-closure-parameter-naming

**Name unused closure parameters as underscores (`_`).**

#### Why?

Naming unused closure parameters as underscores reduces the cognitive overhead required to read
closures by making it obvious which parameters are used and which are unused.

```swift
// WRONG
someAsyncThing() { argument1, argument2, argument3 in
  print(argument3)
}

// RIGHT
someAsyncThing() { _, _, argument3 in
  print(argument3)
}
```
