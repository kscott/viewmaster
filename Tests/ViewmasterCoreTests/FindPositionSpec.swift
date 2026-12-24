import Testing
@testable import ViewmasterCore

enum FindPositionSpec {
  struct Words {
    @Test
    func `the current match is counted from one`() {
      #expect(FindPosition(count: 5, current: 2).label == "3 of 5")
    }

    @Test
    func `no matches says so`() {
      #expect(FindPosition(count: 0, current: nil).label == "Not found")
    }
  }

  struct Starting {
    @Test
    func `with matches, one is always current`() {
      #expect(FindPosition(count: 5, current: nil).current == 0)
    }

    @Test
    func `with no matches, none is current`() {
      #expect(FindPosition(count: 0, current: 3).current == nil)
    }

    @Test
    func `a match past the last is the last`() {
      #expect(FindPosition(count: 5, current: 9).current == 4)
    }

    @Test
    func `a match before the first is the first`() {
      #expect(FindPosition(count: 5, current: -1).current == 0)
    }

    @Test
    func `a count below zero is no matches`() {
      #expect(FindPosition(count: -1, current: 0) == FindPosition(count: 0, current: nil))
    }
  }

  struct Arriving {
    @Test
    func `a search starts at the first match on screen`() {
      #expect(FindPosition(count: 5, firstOnScreen: 2, selected: nil).current == 2)
    }

    @Test
    func `with every match above the screen, it starts at the last`() {
      #expect(FindPosition(count: 5, firstOnScreen: 5, selected: nil).current == 4)
    }

    @Test
    func `typing doesn't start from the selection`() {
      #expect(FindPosition(count: 5, firstOnScreen: 2, selected: 4).current == 2)
    }

    @Test
    func `next with the bar closed goes to the match after the selected one`() {
      #expect(FindPosition(count: 5, firstOnScreen: 0, selected: 2, step: .next).current == 3)
    }

    @Test
    func `previous with the bar closed goes to the match before the selected one`() {
      #expect(FindPosition(count: 5, firstOnScreen: 0, selected: 2, step: .previous).current == 1)
    }

    @Test
    func `next with nothing selected goes to the first match on screen`() {
      #expect(FindPosition(count: 5, firstOnScreen: 2, selected: nil, step: .next).current == 2)
    }

    @Test
    func `previous with nothing selected goes to the match above the screen`() {
      #expect(FindPosition(count: 5, firstOnScreen: 2, selected: nil, step: .previous).current == 1)
    }
  }

  struct Stepping {
    @Test
    func `next goes to the match after`() {
      #expect(FindPosition(count: 5, current: 1).moved(.next, wrappingAround: true).current == 2)
    }

    @Test
    func `previous goes to the match before`() {
      #expect(FindPosition(count: 5, current: 1).moved(.previous, wrappingAround: true).current == 0)
    }

    @Test
    func `next from the last wraps to the first`() {
      #expect(FindPosition(count: 5, current: 4).moved(.next, wrappingAround: true).current == 0)
    }

    @Test
    func `previous from the first wraps to the last`() {
      #expect(FindPosition(count: 5, current: 0).moved(.previous, wrappingAround: true).current == 4)
    }

    @Test
    func `without wrapping, next stays on the last`() {
      #expect(FindPosition(count: 5, current: 4).moved(.next, wrappingAround: false).current == 4)
    }

    @Test
    func `without wrapping, previous stays on the first`() {
      #expect(FindPosition(count: 5, current: 0).moved(.previous, wrappingAround: false).current == 0)
    }

    @Test(arguments: [FindPosition.Step.next, .previous])
    func `the only match stays current`(step: FindPosition.Step) {
      #expect(FindPosition(count: 1, current: 0).moved(step, wrappingAround: true).current == 0)
    }

    @Test(arguments: [FindPosition.Step.next, .previous])
    func `with no matches there's nowhere to go`(step: FindPosition.Step) {
      #expect(FindPosition(count: 0, current: nil).moved(step, wrappingAround: true).current == nil)
    }

    @Test
    func `going forward visits every match once before starting over`() {
      let visited = sequence(first: FindPosition(count: 4, current: 0)) { $0.moved(.next, wrappingAround: true) }
        .prefix(5)
        .map(\.current)

      #expect(visited == [0, 1, 2, 3, 0])
    }
  }

  struct NoteChangedOnDisk {
    @Test
    func `the current match keeps its number`() {
      #expect(FindPosition(count: 5, current: 2).updated(count: 8) == FindPosition(count: 8, current: 2))
    }

    @Test
    func `with too few left, the last is current`() {
      #expect(FindPosition(count: 5, current: 4).updated(count: 2) == FindPosition(count: 2, current: 1))
    }

    @Test
    func `with none left, none is current`() {
      #expect(FindPosition(count: 5, current: 2).updated(count: 0).current == nil)
    }

    @Test
    func `the first match to appear is current`() {
      #expect(FindPosition(count: 0, current: nil).updated(count: 3).current == 0)
    }
  }
}
