# capitalize-acronyms

**Acronyms in names (`ID`, `URL`, etc) should be all-caps except when it’s the start of a name that would otherwise be lowerCamelCase, in which case it should be uniformly lower-cased.**

```swift
// WRONG
class UrlValidator {

  func isValidUrl(_ URL: URL) -> Bool {
    ...
  }

  func isProfileUrl(_ URL: URL, for userId: String) -> Bool {
    ...
  }
}

let URLValidator = UrlValidator()
let isProfile = URLValidator.isProfileUrl(URLToTest, userId: IDOfUser)

// RIGHT
class URLValidator {

  func isValidURL(_ url: URL) -> Bool {
    ...
  }

  func isProfileURL(_ url: URL, for userID: String) -> Bool {
    ...
  }
}

let urlValidator = URLValidator()
let isProfile = urlValidator.isProfileURL(urlToTest, userID: idOfUser)
```
