# no-spaces-around-function-parens

**For function calls and declarations, there should be no spaces before or inside the parentheses of the argument list.**

 

```swift
// WRONG
func install ( _ engine: Engine ) { }

install ( AntimatterDrive( ) )

// RIGHT
func install(_ engine: Engine) { }

install(AntimatterDrive())
```
