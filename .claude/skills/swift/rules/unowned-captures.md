# unowned-captures

**Avoid using `unowned` captures.** Instead prefer safer alternatives like `weak` captures, or capturing variables directly.

`unowned` captures are unsafe because they will cause the application to crash if the referenced object has been deallocated.

```swift
// WRONG: Crashes if `self` has been deallocated when closures are called.
final class SpaceshipNavigationService {
  let spaceship: Spaceship
  let planet: Planet

  func colonizePlanet() {
    spaceship.travel(to: planet, onArrival: { [unowned self] in
      planet.colonize()
    })
  }

  func exploreSystem() {
    spaceship.travel(to: planet, nextDestination: { [unowned self] in
      planet.moons?.first
    })
  }
}
```

`weak` captures are safer because they require the author to explicitly handle the case where the referenced object no longer exists.

```swift
// RIGHT: Uses a `weak self` capture and explicitly handles the case where `self` has been deallocated
final class SpaceshipNavigationService {
  let spaceship: Spaceship
  let planet: Planet

  func colonizePlanet() {
    spaceship.travel(to: planet, onArrival: { [weak self] in
        guard let self else { return }
        planet.colonize()
      }
    )
  }

  func exploreSystem() {
    spaceship.travel(to: planet, nextDestination: { [weak self] in
        guard let self else { return nil }
        return planet.moons?.first
      }
    )
  }
}
```

Alternatively, consider directly capturing the variables that are used in the closure. This lets you avoid having to handle the case where `self` is nil, since you don't even need to reference `self`:

```swift
// RIGHT: Explicitly captures `planet` instead of capturing `self`
final class SpaceshipNavigationService {
  let spaceship: Spaceship
  let planet: Planet

  func colonizePlanet() {
    spaceship.travel(to: planet, onArrival: { [planet] in
        planet.colonize()
      }
    )
  }

  func exploreSystem() {
    spaceship.travel(to: planet, nextDestination: { [planet] in
        planet.moons?.first
      }
    )
  }
}
```
