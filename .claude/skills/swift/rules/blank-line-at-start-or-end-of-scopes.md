# blank-line-at-start-or-end-of-scopes

**Omit blank lines at the top and bottom of scopes.** Include a blank line at the bottom of a type body if and only if it starts with a blank line.

 

```swift
// WRONG
class Planet {
  func terraform() {

    generateAtmosphere()
    generateOceans()

  }
}

// RIGHT
class Planet {
  func terraform() {
    generateAtmosphere()
    generateOceans()
  }
}

// ALSO RIGHT
class Planet {

  func terraform() {
    generateAtmosphere()
    generateOceans()
  }

}

// WRONG: Not consistent
class Planet {
  func terraform() {
    generateAtmosphere()
    generateOceans()
  }

}

// WRONG: Not consistent
class Planet {

  func terraform() {
    generateAtmosphere()
    generateOceans()
  }
}
```
