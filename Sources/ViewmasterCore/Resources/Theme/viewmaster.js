/*
 * Viewmaster's page script. Display only: it never changes what Apex produced, beyond
 * highlighting code and standing in for images that didn't load (constitution I, as Ken read it).
 *
 * - Light or dark: sets Marked's body.inverted from the system appearance, live (FR-012).
 * - Code: highlights fenced blocks Apex marked with <pre lang="…">.
 * - Images: one that fails to load (missing, or unreachable on the web) becomes an icon whose hover gives its
 *   alt text and source (FR-020, FR-021).
 * - viewmaster.update(html): replaces the page body in place, keeping the scroll position (FR-018).
 * - Scrolling: once it has stopped, tells the app how far down the page is, so a relaunch can go
 *   back there (spec 003, FR-011).
 * - viewmaster.setTextSize(percent): makes the text bigger or smaller, keeping what's being read on
 *   screen (spec 005). Core decides the sizes.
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
    root.querySelectorAll("pre[lang] > code").forEach(function (code) {
      code.classList.add("language-" + code.parentElement.getAttribute("lang"));
      window.hljs.highlightElement(code);
    });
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

  function reportScroll() {
    var handlers = window.webkit && window.webkit.messageHandlers;
    if (handlers && handlers.viewmasterScroll) {
      handlers.viewmasterScroll.postMessage({ offset: window.scrollY });
    }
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
    held = anchor && { anchor: anchor, top: anchor.getBoundingClientRect().top, scroll: window.scrollY };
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
    window.scrollBy({ top: held.anchor.getBoundingClientRect().top - held.top, behavior: "instant" });
    held.scroll = window.scrollY;
  }

  // The trial once lost a scroll made right after the text changed size, so the place is checked
  // again over the next frames (spec 005, research).
  function recheckHeld(wasHeld, framesLeft) {
    requestAnimationFrame(function () {
      if (held !== wasHeld) {
        return;
      }
      if (Math.abs(held.anchor.getBoundingClientRect().top - held.top) >= 2) {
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

  window.viewmaster = {
    update: function (html) {
      var wrapper = document.getElementById("wrapper");
      wrapper.innerHTML = html;
      letGo();
      prepare(wrapper);
    },

    // Gives back how far down the page is now, to be remembered with the size.
    setTextSize: function (percent) {
      chooseHeld();
      document.documentElement.style.setProperty("--viewmaster-text-size", percent + "%");
      if (held) {
        scrollToHeld();
        recheckHeld(held, 3);
      }
      return window.scrollY;
    },
  };

  applyAppearance();
  darkMode.addEventListener("change", applyAppearance);
  window.addEventListener("scroll", didScroll, { passive: true });
  window.addEventListener("resize", letGo);
  prepare(document.getElementById("wrapper"));
})();
