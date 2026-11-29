# use-camel-case

**Use UpperCamelCase for type and protocol names, and lowerCamelCase for everything else.**

```swift
protocol SpaceThing {
  ...
}

class SpaceFleet: SpaceThing {

  enum Formation {
    ...
  }

  class Spaceship {
    ...
  }

  var ships: [Spaceship] = []
  static let worldName: String = "Earth"

  func addShip(_ ship: Spaceship) {
    ...
  }
}

let myFleet = SpaceFleet()
```

_Exception: You may prefix a private property with an underscore if it is backing an identically-named property or method with a higher access level._

#### Why?

There are specific scenarios where a backing property or method that is prefixed with an underscore could be easier to read than using a more descriptive name.
- Type erasure

```swift
public final class AnyRequester<ModelType>: Requester {

  public init<T: Requester>(_ requester: T) where T.ModelType == ModelType {
    _executeRequest = requester.executeRequest
  }

  @discardableResult
  public func executeRequest(
    _ request: URLRequest,
    onSuccess: @escaping (ModelType, Bool) -> Void,
    onFailure: @escaping (Error) -> Void
  ) -> URLSessionCancellable {
    return _executeRequest(request, onSuccess, onFailure)
  }

  private let _executeRequest: (
    URLRequest,
    @escaping (ModelType, Bool) -> Void,
    @escaping (Error) -> Void
  ) -> URLSessionCancellable
}
```

- Backing a less specific type with a more specific type

```swift
final class ExperiencesViewController: UIViewController {
  // We can't name this view since UIViewController has a view: UIView property.
  private lazy var _view = CustomView()

  loadView() {
    self.view = _view
  }
}
```
