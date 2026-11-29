---
name: swift
description: Always use when creating and editing Swift files (*.swift)
---

# Airbnb Swift Style Guide

The Airbnb Swift Style Guide defines conventions and best practices for writing clear, consistent Swift code.

Each rule summary starts with `[rule-id]`, referring to `rules/<rule-id>.md` relative to this file.

Read the relevant rule files when applying or reviewing a rule to load its full explanation, examples, and exceptions.

Load only the rules needed for the current task. The `rules/` directory also includes rules that are omitted from this summary because they are automatically enforced by code formatting.

## Naming

[use-camel-case] Use UpperCamelCase for type and protocol names, and lowerCamelCase for everything else.

[bool-names] Name booleans like `isSpaceship`, `hasSpacesuit`, etc. This makes it clear that they are booleans and not other types.

[capitalize-acronyms] Acronyms in names (`ID`, `URL`, etc) should be all-caps except when it’s the start of a name that would otherwise be lowerCamelCase, in which case it should be uniformly lower-cased.

[past-tense-events] Event-handling functions should be named like past-tense sentences (e.g. `didTap`, not `handleTap`). The subject can be omitted if it's not needed for clarity.

[avoid-class-prefixes] Avoid Objective-C-style acronym prefixes. This is not needed to avoid naming conflicts in Swift.

## Style

[use-implicit-types] Don't include types where they can be easily inferred.

[infer-property-types] Prefer letting the type of a variable or property be inferred from the right-hand-side value rather than writing the type explicitly on the left-hand side.

[omit-self] Don't use `self` unless it's necessary for disambiguation or required by the language.

[name-tuple-elements] Name members of tuples for extra clarity. Rule of thumb: if you've got more than 3 fields, you should probably be using a struct.

[prefer-if-let-shorthand] When unwrapping an optional, prefer reusing the existing identifier rather than introducing a new one. However, it's fine to introduce a new name when doing so improves clarity at the use site.

[prefer-if-expressions-over-ternary-operators] Prefer `if` expressions over ternary operators for single-expression return values. Use ternary operators for conditions nested in other expressions, such as SwiftUI modifier conditions. Generally prefer `if` expressions for assignments after `=` operators.

[prefer-for-loop-over-forEach] Prefer using `for` loops over the functional `forEach(…)` method, unless using `forEach(…)` as the last element in a functional chain.

### Closures

[unowned-captures] Avoid using `unowned` captures. Instead prefer safer alternatives like `weak` captures, or capturing variables directly.

### Operators

[prefer-bound-generic-extension-shorthand] When extending bound generic types, prefer using generic bracket syntax (`extension Collection<Planet>`), or sugared syntax for applicable standard library types (`extension [Planet]`) instead of generic type constraints.

## Patterns

[implicitly-unwrapped-optionals] Prefer initializing properties at `init` time whenever possible, rather than using implicitly unwrapped optionals. A notable exception is UIViewController's `view` property.

[time-intensive-init] Avoid performing any meaningful or time-intensive work in `init()`. Avoid doing things like opening database connections, making network requests, reading large amounts of data from disk, etc. Create something like a `start()` method if these things need to be done before an object is ready for use.

[omit-redundant-memberwise-init] Omit redundant memberwise initializers. The compiler synthesizes `internal` memberwise initializers for structs, so explicit `internal` initializers equivalent to the synthesized initializer should be omitted.

[complex-property-observers] Extract complex property observers into methods. This reduces nestedness and separates side-effects from property declarations.

[complex-callback-block] Extract complex callback blocks into methods to reduced nestedness.

[guards-at-top] When validating preconditions at the start of a scope, prefer using `guard` statements over `if` statements. This reduces nesting, and allows the compiler to verify that the `return` statement is present.

[avoid-global-functions] Avoid global functions whenever possible. Prefer methods within type definitions.

[prefer-immutable-values] Prefer immutable values whenever possible. Use `map` and `compactMap` instead of appending to a new collection. Use `filter` instead of removing elements from a mutable collection.

[prefer-immutable-statics] Prefer immutable or computed static properties over mutable ones whenever possible. Use stored `static let` properties or computed `static var` properties over stored `static var` properties whenever possible, as stored `static var` properties are global mutable state.

[preconditions-and-asserts] Handle an unexpected but recoverable condition with an `assert` method combined with the appropriate logging in production. If the unexpected condition is not recoverable, prefer a `precondition` method or `fatalError()`. This strikes a balance between crashing and providing insight into unexpected conditions in the wild. Only prefer `fatalError` over a `precondition` method when the failure message is dynamic, since a `precondition` method won't report the message in the crash report.

[final-classes-by-default] Default classes to `final`.

[static-type-methods-by-default] When defining type functions in classes, prefer `static func` over `class func`.

[switch-avoid-default] When switching over an enum, generally prefer enumerating all cases rather than using the `default` case.

[optional-nil-check] Check for nil rather than using optional binding if you don't need to use the value.

[no-direct-standard-out-logs] Prefer dedicated logging systems like `os_log` or `swift-log` over writing directly to standard out using `print(…)`, `debugPrint(…)`, or `dump(…)`.

[no-file-literal] Don't use `#file`. Use `#fileID` or `#filePath` as appropriate.

[no-filepath-literal] Don't use `#filePath` in production code. Use `#fileID` instead.

[prefer-opaque-generic-parameters] Prefer using opaque generic parameters (with `some`) over verbose named generic parameter syntax where possible.

[unchecked-sendable] Prefer to avoid using `@unchecked Sendable`. Use a standard `Sendable` conformance instead where possible. If working with a type from a module that has not yet been updated to support Swift Concurrency, suppress concurrency-related errors using `@preconcurrency import`.

[redundant-equatable-implementation] Prefer using a generated Equatable implementation when comparing all properties of a type. For structs, prefer using the compiler-synthesized Equatable implementation when possible.

[url-macro] If available in your project, prefer using a `#URL(_:)` macro instead of force-unwrapping URL(string:)! initializer.

## SwiftUI

[swiftui-synthesized-init] For internal SwiftUI views, prefer using the synthesized memberwise init by defining internal properties rather than private properties. However, SwiftUI dynamic properties like `@State` should stay private.

## Testing

[prefer-swift-testing] Prefer Swift Testing over XCTest for new test suites.

[swift-testing-test-case-names] In Swift Testing, name test cases as sentences using raw identifiers, rather than using lowerCamelCase. Don't prefix test case names with "`test`". Use UpperCamelCase for test suite names. Always omit the display name string from the `@Test` or `@Suite` macro.

[avoid-redundant-expectation-comments] - In Swift Testing, avoid expectation message strings that trivially restate the expectation condition without adding additional context. Unlike `XCTAssert`, the Swift Testing `#expect` macro generates detailed failure messages that include the expectation condition.

[avoid-guard-in-tests] Avoid `guard` statements in unit tests. XCTest and Swift Testing have APIs for unwrapping an optional and failing the test, which are much simpler than unwrapping the optionals yourself. Use assertions instead of guarding on boolean conditions.

[test-suite-access-control] In test suites, test cases should be `internal`, and helper methods and properties should be `private`.

[avoid-force-unwrap-in-tests] Avoid force-unwrapping in unit tests. Force-unwrapping (!) will crash your test suite. Use safe alternatives like `try XCTUnwrap` or `try #require`, which will throw an error instead, or standard optional unwrapping (`?`).

## Performance

[count-where] Prefer using `count(where: { ... })` over `filter { ... }.count`.

[is-empty] Prefer using `isEmpty` over comparing `count` against zero.

[prefer-flatmap] Prefer using `flatMap { ... }` over `map { ... }.reduce([], +)`.

[prefer-contains] Prefer using `contains` over `filter(_:).isEmpty`, `first(where:) != nil`, and `range(of:) != nil`.

[prefer-first-where] Prefer using `first(where: { ... })` over `filter { ... }.first`.

[prefer-min-over-sorted] Prefer using `min()` over `sorted().first`.

[prefer-lazy-map] Prefer `lazy.map` over `map` when the chain reduces to a single result (`joined(separator:)`, `min`, `max`, `reduce`, `contains`, etc).

## Apple Frameworks

[favor-constructors] Use constructors instead of Make() functions for NSRange and others.

[cifilter-builtins] Prefer CIFilter's typed factory methods (via `CIFilterBuiltins`) over the string-based `CIFilter(name:)` initializer and KVO `setValue(_:forKey:)`.

