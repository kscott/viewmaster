/*
 * Viewmaster's find script: looks for a pattern in the page's text as it reads on screen, and
 * marks what it finds (spec 004, contracts/page-script.md). Core decides what to look for and
 * which match is current. Matches are painted with the CSS Custom Highlight API, so no element is
 * added or changed (constitution I).
 */
(function () {
  "use strict";

  // Between two blocks of text. No pattern matches it, so a match never joins two paragraphs.
  var blockBreak = "\u0000";

  // Marking costs more the more there is, so in a page with very many matches only these many
  // before and after the top of the screen are marked, and again as it scrolls.
  var markedBefore = 1000;
  var markedAfter = 2000;

  // The page's text in one string, and the text nodes it came from; null until needed.
  var index = null;
  var matches = [];
  var marked = { from: 0, to: 0 };
  var isSelected = false;

  // The current match's range, while one is marked.
  var current = null;

  // Whether matches are marked, so a page that changes itself has to be searched again.
  var isMarking = false;

  // How often a page that keeps changing itself is searched again, in milliseconds.
  var changePause = 500;
  var changeTimer = null;

  // MARK: Reading the page

  function buildIndex() {
    var walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT | NodeFilter.SHOW_ELEMENT);
    var blocks = new Map();
    var parts = [];
    var starts = [];
    var nodes = [];
    var length = 0;
    var lastBlock = null;

    // The nearest element that isn't inline, or null for one that isn't shown.
    function blockOf(element) {
      if (!blocks.has(element)) {
        var display = getComputedStyle(element).display;
        var block = element;
        if (display === "none") {
          block = null;
        } else if (element !== document.body) {
          var outer = blockOf(element.parentElement);
          block = outer && (display.startsWith("inline") || display === "contents") ? outer : outer && element;
        }
        blocks.set(element, block);
      }
      return blocks.get(element);
    }

    function breakText() {
      parts.push(blockBreak);
      length += 1;
    }

    while (walker.nextNode()) {
      var node = walker.currentNode;
      if (node.nodeType !== Node.TEXT_NODE) {
        if (node.tagName === "BR") {
          breakText();
        }
        continue;
      }
      var block = blockOf(node.parentElement);
      if (!block) {
        continue;
      }
      if (lastBlock && block !== lastBlock) {
        breakText();
      }
      lastBlock = block;
      starts.push(length);
      nodes.push(node);
      parts.push(node.data);
      length += node.data.length;
    }

    return { text: parts.join(""), starts: starts, nodes: nodes };
  }

  // Each match as where it starts and ends in the index's text. A page can have a great many, so
  // ranges are made only for those that are drawn or measured.
  function findMatches(pattern) {
    index = index || buildIndex();
    return Array.from(index.text.matchAll(pattern), function (match) {
      return { start: match.index, end: match.index + match[0].length };
    });
  }

  // MARK: Where matches are

  // The first of `count` places `isReached` is true for, given that it's true for every later one.
  function firstPlace(count, isReached) {
    var low = 0;
    var high = count;
    while (low < high) {
      var middle = (low + high) >> 1;
      if (isReached(middle)) {
        high = middle;
      } else {
        low = middle + 1;
      }
    }
    return low;
  }

  // The last text node that starts before `offset` in the index's text, or at it if `isStart`.
  function nodeAt(offset, isStart) {
    return firstPlace(index.starts.length, function (at) {
      return isStart ? index.starts[at] > offset : index.starts[at] >= offset;
    }) - 1;
  }

  function rangeOf(match) {
    var first = nodeAt(match.start, true);
    var last = nodeAt(match.end, false);
    var range = document.createRange();
    range.setStart(index.nodes[first], match.start - index.starts[first]);
    range.setEnd(index.nodes[last], match.end - index.starts[last]);
    return range;
  }

  function staticRangeOf(match) {
    return new StaticRange(rangeOf(match));
  }

  function firstOnScreen() {
    return firstPlace(matches.length, function (at) {
      return rangeOf(matches[at]).getBoundingClientRect().bottom > 0;
    });
  }

  // The match that starts inside the selection, or null.
  function selectedMatch() {
    var selection = getSelection();
    if (!selection.rangeCount || selection.isCollapsed) {
      return null;
    }
    var selected = selection.getRangeAt(0);

    // Before the selection, inside it or after it: -1, 0 or 1.
    function side(at) {
      var range = rangeOf(matches[at]);
      return selected.comparePoint(range.startContainer, range.startOffset);
    }

    var found = firstPlace(matches.length, function (at) {
      return side(at) >= 0;
    });
    return found < matches.length && side(found) === 0 ? found : null;
  }

  // MARK: Marking

  function mark() {
    var first = firstOnScreen();
    marked = {
      from: Math.max(0, first - markedBefore),
      to: Math.min(matches.length, first + markedAfter),
    };
    var highlight = new Highlight();
    for (var at = marked.from; at < marked.to; at += 1) {
      highlight.add(staticRangeOf(matches[at]));
    }
    CSS.highlights.set("viewmaster-match", highlight);
  }

  // Marks again once scrolling has used up half of what was marked on either side.
  function didScroll() {
    if (!CSS.highlights.has("viewmaster-match") || matches.length <= markedBefore) {
      return;
    }
    var first = firstOnScreen();
    var nearStart = marked.from > 0 && first - marked.from < markedBefore / 2;
    var nearEnd = marked.to < matches.length && marked.to - first < markedAfter / 2;
    if (nearStart || nearEnd) {
      mark();
    }
  }

  function unmark() {
    CSS.highlights.delete("viewmaster-match");
    CSS.highlights.delete("viewmaster-current-match");
    current = null;
  }

  // MARK: Scrolling to a match

  // Brings `range` into view if it isn't, a third of the way down; sideways too, in wide code.
  function reveal(range) {
    var element = range.startContainer.parentElement;
    for (; element && element !== document.body; element = element.parentElement) {
      if (element.scrollWidth > element.clientWidth && getComputedStyle(element).overflowX !== "visible") {
        var box = element.getBoundingClientRect();
        var inner = range.getBoundingClientRect();
        if (inner.left < box.left || inner.right > box.right) {
          element.scrollLeft += inner.left - box.left - element.clientWidth / 3;
        }
      }
    }

    // The page itself scrolls sideways when it's a whole file of code or a wide table.
    var place = range.getBoundingClientRect();
    var isAcross = place.left >= 0 && place.right <= document.documentElement.clientWidth;
    var isDown = place.top >= 0 && place.bottom <= window.innerHeight;
    if (!isAcross || !isDown) {
      window.scrollBy({
        left: isAcross ? 0 : place.left - window.innerWidth / 3,
        top: isDown ? 0 : place.top - window.innerHeight / 3,
        behavior: "instant",
      });
    }
  }

  // MARK: Telling the app

  function tell(name, body) {
    var handlers = window.webkit && window.webkit.messageHandlers;
    if (handlers && handlers[name]) {
      handlers[name].postMessage(body);
    }
  }

  function reportSelection() {
    var isSelectedNow = !getSelection().isCollapsed;
    if (isSelectedNow === isSelected) {
      return;
    }
    isSelected = isSelectedNow;
    tell("viewmasterSelection", { isSelected: isSelected });
  }

  // The text read earlier is out of date. While matches are marked the app looks again, but not for every
  // step of something that moves.
  function didChangeItself() {
    if (!isMarking) {
      index = null;
    } else if (changeTimer === null) {
      changeTimer = setTimeout(function () {
        changeTimer = null;
        tell("viewmasterChange", {});
      }, changePause);
    }
  }

  window.viewmasterFind = {
    // An HTML file's own script can change its text, or show and hide parts of it.
    watch: function () {
      new MutationObserver(didChangeItself).observe(document, {
        childList: true,
        characterData: true,
        subtree: true,
        attributes: true,
        attributeFilter: ["class", "style", "hidden", "open"],
      });
    },

    search: function (source, flags, marks) {
      isMarking = marks;
      unmark();
      matches = findMatches(new RegExp(source, flags));
      if (marks && matches.length) {
        mark();
      }
      return { count: matches.length, firstOnScreen: firstOnScreen(), selected: selectedMatch() };
    },

    show: function (at, scrolls) {
      if (!matches[at]) {
        return;
      }
      var range = rangeOf(matches[at]);
      var highlight = new Highlight(staticRangeOf(matches[at]));
      highlight.priority = 1;
      CSS.highlights.set("viewmaster-current-match", highlight);
      current = range;
      if (scrolls) {
        reveal(range);
      }
    },

    select: function (at) {
      var range = rangeOf(matches[at]);
      getSelection().removeAllRanges();
      getSelection().addRange(range);
      reveal(range);
    },

    clear: function () {
      isMarking = false;
      unmark();
      matches = [];
    },

    pageChanged: function () {
      index = null;
      matches = [];
      current = null;
    },

    // The current match's range if any of it is on screen, otherwise null.
    currentOnScreen: function () {
      var place = current && current.getBoundingClientRect();
      return place && place.bottom > 0 && place.top < window.innerHeight ? current : null;
    },

    selectedText: function () {
      return getSelection().toString();
    },

    showSelection: function () {
      if (getSelection().rangeCount) {
        reveal(getSelection().getRangeAt(0));
      }
    },
  };

  window.addEventListener("scroll", didScroll, { passive: true });
  document.addEventListener("selectionchange", reportSelection);
})();
