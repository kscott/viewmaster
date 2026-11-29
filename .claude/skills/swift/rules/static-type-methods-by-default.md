# static-type-methods-by-default

**When defining type functions in classes, prefer `static func` over `class func`.**

#### Why?

`static func` and `class func` have the same behavior unless the class is subclassed and a subclass needs to override the declaration.

If a method needs to be overridden, the author should opt into that functionality by using the `class` keyword instead.

```swift
// WRONG
class Fruit {
  class func eatFruits(_ fruits: [Fruit]) { ... }
}

// RIGHT
class Fruit {
  static func eatFruits(_ fruits: [Fruit]) { ... }
}
```
