/*
 * Viewmaster's page script. Display only: it never changes what Apex produced, beyond
 * highlighting code and standing in for images that didn't load (constitution I, as Ken read it).
 *
 * - Light or dark: sets Marked's body.inverted from the system appearance, live (FR-012).
 * - Code: highlights fenced blocks Apex marked with <pre lang="…">, and a whole file shown as source: a
 *   short one as it loads, a long one beside the page, within the limits Core gives (spec 007).
 * - Images: one that fails to load (missing, or unreachable on the web) becomes an icon whose hover gives its
 *   alt text and source (FR-020, FR-021).
 * - viewmaster.update(html): replaces the page body in place, keeping the scroll position (FR-018).
 * - Scrolling: once it has stopped, tells the app how far down the page is, so a relaunch can go
 *   back there (spec 003, FR-011).
 * - viewmaster.setTextSize(percent): makes the text bigger or smaller, keeping what's being read on
 *   screen (spec 005). Core decides the sizes.
 * - viewmaster.place(), viewmaster.start(…): say how far down the page is, and move it to a place or a
 *   heading (spec 006).
 * - Links: tells the app which one the pointer is on, and about clicks WebKit drops (spec 006). Core
 *   decides where they lead.
 */
(function () {
  "use strict";

  var darkMode = window.matchMedia("(prefers-color-scheme: dark)");

  function applyAppearance() {
    document.body.classList.toggle("inverted", darkMode.matches);
    document.body.classList.toggle("normal", !darkMode.matches);
  }

  function highlightCode(root) {
    if (!window.hljs) {
      return;
    }
    root.querySelectorAll("pre[lang]:not(.viewmaster-source) > code").forEach(function (code) {
      code.classList.add("language-" + code.parentElement.getAttribute("lang"));
      window.hljs.highlightElement(code);
    });
  }

  // The worker is in the folder this script is in.
  var workerAddress = new URL("color-worker.js", document.currentScript.src).href;

  // Stops the coloring under way beside the page; null when there's none.
  var stopColoring = null;

  // Colors the file shown as source in `root`, if there is one. `completion` is called once it's as
  // colored as it will be: at once for a short file, later for a long one.
  function colorSource(root, completion) {
    var source = root.querySelector("pre.viewmaster-source[lang]");
    if (!source || !window.hljs) {
      completion();
      return;
    }

    var code = source.firstElementChild;
    var language = source.getAttribute("lang");
    if (code.textContent.length <= Number(source.dataset.colorNow)) {
      code.innerHTML = window.hljs.highlight(code.textContent, { language: language, ignoreIllegals: true }).value;
      completion();
      return;
    }

    var allowed = Number(source.dataset.colorTime) * 1000;
    var started = performance.now();
    var worker = new Worker(workerAddress);
    var timer = setTimeout(giveUp, allowed);

    stopColoring = function () {
      clearTimeout(timer);
      worker.terminate();
      stopColoring = null;
      tell("viewmasterColoring", { isBusy: false });
    };

    function giveUp() {
      var note = document.createElement("p");
      note.className = "viewmaster-page-note";
      note.textContent = source.dataset.noColors;
      var top = source.getBoundingClientRect().top;
      source.before(note);
      // What he's reading stays where it is, with the note above it.
      if (window.scrollY > 0) {
        window.scrollBy({ top: source.getBoundingClientRect().top - top, behavior: "instant" });
      }
      completion();
      stopColoring();
    }

    // Putting the colors in can't be interrupted, so what it will take is worked out first.
    worker.onmessage = function (event) {
      var toCome = event.data.pieces * Number(source.dataset.pieceTime) * 1000;
      if (performance.now() - started + toCome > allowed) {
        giveUp();
        return;
      }
      code.innerHTML = event.data.html;
      letGo();
      completion();
      stopColoring();
    };
    worker.onerror = giveUp;

    tell("viewmasterColoring", { isBusy: true });
    worker.postMessage({ text: code.textContent, language: language });
  }

  function replaceBrokenImage(image) {
    var alt = image.getAttribute("alt") || "";
    var source = image.getAttribute("src") || "";
    var stand = document.createElement("span");
    stand.className = "viewmaster-broken-image";
    stand.title = alt ? alt + "\n" + source : source;
    stand.setAttribute("role", "img");
    stand.setAttribute("aria-label", stand.title);
    image.replaceWith(stand);
  }

  function watchImages(root) {
    root.querySelectorAll("img").forEach(function (image) {
      if (image.complete && image.naturalWidth === 0) {
        replaceBrokenImage(image);
        return;
      }
      image.addEventListener("error", function () {
        replaceBrokenImage(image);
      });
    });
  }

  function prepare(root) {
    highlightCode(root);
    watchImages(root);
  }

  // How long scrolling has to have stopped before it's reported, in milliseconds.
  var scrollPause = 250;
  var scrollTimer;

  function tell(name, body) {
    var handlers = window.webkit && window.webkit.messageHandlers;
    if (handlers && handlers[name]) {
      handlers[name].postMessage(body);
    }
  }

  function reportScroll() {
    tell("viewmasterScroll", { offset: window.scrollY });
  }

  function didScroll() {
    clearTimeout(scrollTimer);
    scrollTimer = setTimeout(reportScroll, scrollPause);
  }

  // A point just inside the page's text, near the top left of the screen.
  var insideText = 60;
  var nearTop = 8;

  // What a change of text size keeps in place (a range or an image), how far down the screen, and
  // the scroll that put it there. Kept until he scrolls, so pressing ⌘+ again and again doesn't drift.
  var held = null;

  function isOnScreen(anchor) {
    var place = anchor.getBoundingClientRect();
    return place.height > 0 && place.bottom > 0 && place.top < window.innerHeight;
  }

  // The first text down from the top of the screen, or the image that fills it; null for neither.
  function firstReadable() {
    for (var down = nearTop; down < window.innerHeight; down += 24) {
      var caret = document.caretRangeFromPoint(insideText, down);
      if (caret && caret.startContainer.nodeType === Node.TEXT_NODE && isOnScreen(caret)) {
        return caret;
      }
    }
    var middle = document.elementFromPoint(window.innerWidth / 2, window.innerHeight / 2);
    return middle && middle.tagName === "IMG" ? middle : null;
  }

  function hold(anchor) {
    var place = anchor && anchor.getBoundingClientRect();
    held = anchor && {
      anchor: anchor,
      top: place.top,
      // Code and wide tables scroll sideways too; a page at its left edge stays there.
      left: window.scrollX > 0 ? place.left : null,
      scroll: window.scrollY,
    };
  }

  // How far the held place has moved on screen.
  function drift() {
    var place = held.anchor.getBoundingClientRect();
    return { top: place.top - held.top, left: held.left === null ? 0 : place.left - held.left };
  }

  // Find's current match if it's on screen, otherwise what's at the top. The top of the page stays
  // the top.
  function chooseHeld() {
    var match = window.viewmasterFind && window.viewmasterFind.currentOnScreen();
    if (match) {
      hold(match);
    } else if (!held || Math.abs(window.scrollY - held.scroll) >= 2) {
      hold(window.scrollY > 0 ? firstReadable() : null);
    }
  }

  function scrollToHeld() {
    var by = drift();
    window.scrollBy({ top: by.top, left: by.left, behavior: "instant" });
    held.scroll = window.scrollY;
  }

  // The trial once lost a scroll made right after the text changed size, so the place is checked
  // again over the next frames (spec 005, research).
  function recheckHeld(wasHeld, framesLeft) {
    requestAnimationFrame(function () {
      if (held !== wasHeld) {
        return;
      }
      var by = drift();
      if (Math.abs(by.top) >= 2 || Math.abs(by.left) >= 2) {
        scrollToHeld();
      }
      if (framesLeft > 1) {
        recheckHeld(wasHeld, framesLeft - 1);
      }
    });
  }

  function letGo() {
    held = null;
  }

  function applyTextSize(percent) {
    document.documentElement.style.setProperty("--viewmaster-text-size", percent + "%");
  }

  // Gives back how far down the page is now, to be remembered with the size.
  function setTextSize(percent) {
    chooseHeld();
    applyTextSize(percent);
    if (held) {
      scrollToHeld();
      recheckHeld(held, 3);
    }
    return window.scrollY;
  }

  // Apex puts IDs on headings and footnotes; a note's own HTML may name a place the older way.
  function target(id) {
    return document.getElementById(id) || document.getElementsByName(id)[0] || null;
  }

  // The link the pointer is on, as last told; null for none.
  var pointedAt = null;

  function linkAt(node) {
    return node && node.closest ? node.closest("a[href]") : null;
  }

  function point(link) {
    var href = link ? link.href : null;
    if (href !== pointedAt) {
      pointedAt = href;
      tell("viewmasterLink", { href: href });
    }
  }

  // WebKit never asks the app about a link to file:, so this does.
  function didClick(event) {
    var link = linkAt(event.target);
    if (link && link.protocol === "file:") {
      event.preventDefault();
      tell("viewmasterFileLink", { href: link.href });
    }
  }

  window.viewmaster = {
    // A long file's old text stays until the new one is colored, rather than lose its colors on every save.
    update: function (html) {
      var fresh = document.createElement("div");
      fresh.innerHTML = html;
      if (stopColoring) {
        stopColoring();
      }
      colorSource(fresh, function () {
        var wrapper = document.getElementById("wrapper");
        var parts = document.createDocumentFragment();
        while (fresh.firstChild) {
          parts.appendChild(fresh.firstChild);
        }
        wrapper.replaceChildren(parts);
        letGo();
        point(null);
        prepare(wrapper);
      });
    },

    setTextSize: setTextSize,

    place: function () {
      return window.scrollY;
    },

    // `start` has the size the text ends up at (`showing`), and either a heading's ID or an offset with
    // the size it was read at. A place is found at its own size and then held as the text changes to
    // the other: the same offset is somewhere else at another size.
    start: function (start) {
      var place = start.heading ? target(start.heading) : null;
      letGo();
      applyTextSize(start.size || start.showing);
      if (place) {
        place.scrollIntoView({ behavior: "instant" });
      } else {
        window.scrollTo({ top: start.offset || 0, behavior: "instant" });
      }
      if (start.size && start.size !== start.showing) {
        setTextSize(start.showing);
      }
    },
  };

  applyAppearance();
  darkMode.addEventListener("change", applyAppearance);
  window.addEventListener("scroll", didScroll, { passive: true });
  window.addEventListener("resize", letGo);
  document.addEventListener("click", didClick);
  document.addEventListener("mouseover", function (event) {
    point(linkAt(event.target));
  });
  document.documentElement.addEventListener("mouseleave", function () {
    point(null);
  });
  colorSource(document.getElementById("wrapper"), function () { });
  prepare(document.getElementById("wrapper"));
})();
