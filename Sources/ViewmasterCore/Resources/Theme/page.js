/*
 * Viewmaster's script for any page: one it wrote, or an HTML file, where it runs in a world of its own
 * that the page can't see (spec 011, contracts/page-script.md).
 *
 * - viewmaster.place(), viewmaster.start(…): say how far down and across the page is, and move it to a
 *   place or a heading (spec 006).
 * - Scrolling: once it has stopped, tells the app where the page is, so a relaunch can go back there
 *   (spec 003, FR-011).
 * - Links: tells the app which one the pointer is on, and about clicks WebKit drops (spec 006). Core decides
 *   where they lead.
 * - Clicks and key presses: tells the app about real ones, never a script's, so a page can't go anywhere by
 *   itself (spec 011, FR-006).
 * - viewmaster.begin(…): on an HTML file, says when it can be seen, and puts a tint behind it in dark mode when
 *   it has no background of its own (spec 011, FR-013).
 */
(function () {
  "use strict";

  function tell(name, body) {
    var handlers = window.webkit && window.webkit.messageHandlers;
    if (handlers && handlers[name]) {
      handlers[name].postMessage(body);
    }
  }

  // MARK: Links and clicks

  // The link an event is in, or null.
  function linkAt(event) {
    return event.composedPath().find(function (node) {
      return node.matches && node.matches("a[href], a[*|href]");
    }) || null;
  }

  // A link in a drawing keeps its address another way.
  function addressOf(link) {
    if (!link) {
      return null;
    }
    return typeof link.href === "string" ? link.href : new URL(link.href.baseVal, document.baseURI).href;
  }

  // He did something in the page, which may lead somewhere. It says where the page was, for Back: once WebKit
  // goes to another place in the page, it's too late to ask.
  function didAct(event) {
    if (event.isTrusted && !event.metaKey) {
      tell("viewmasterAction", { place: place() });
    }
  }

  // The menu's Open Link comes whenever he picks it, so the app is told which link that is.
  function didOpenMenu(event) {
    if (event.isTrusted) {
      tell("viewmasterAction", { href: addressOf(linkAt(event)), place: place() });
    }
  }

  // Before the page's own scripts hear of it.
  ["pointerdown", "click", "keydown", "change"].forEach(function (name) {
    window.addEventListener(name, didAct, true);
  });
  window.addEventListener("contextmenu", didOpenMenu, true);

  // The rest is about the page, not the frames in it.
  if (window !== window.top) {
    return;
  }

  // The link the pointer is on, as last told; null for none.
  var pointedAt = null;

  function point(address) {
    if (address !== pointedAt) {
      pointedAt = address;
      tell("viewmasterLink", { href: address });
    }
  }

  // WebKit never asks the app about a link to file: on a page of Viewmaster's, nor on an HTML file about one to
  // a file that isn't there, so this does. A place in the page and a frame in it are left to WebKit.
  function didClick(event) {
    var link = linkAt(event);
    var address = addressOf(link);
    if (!event.isTrusted || event.defaultPrevented || !address || !address.startsWith("file:")) {
      return;
    }
    var frame = link.getAttribute("target") || "";
    var isInPage = location.protocol === "file:" && new URL(address).pathname === location.pathname;
    if (!isInPage && (frame === "" || frame.startsWith("_"))) {
      event.preventDefault();
      tell("viewmasterFileLink", { href: address });
    }
  }

  window.addEventListener("click", didClick);
  window.addEventListener("mouseover", function (event) {
    point(addressOf(linkAt(event)));
  });
  document.documentElement.addEventListener("mouseleave", function () {
    point(null);
  });

  // MARK: Places

  // How long scrolling has to have stopped before it's reported, in milliseconds.
  var scrollPause = 250;
  var scrollTimer;

  function place() {
    return { down: window.scrollY, across: window.scrollX };
  }

  function isAt(place) {
    return Math.abs(window.scrollY - place.down) < 2 && Math.abs(window.scrollX - place.across) < 2;
  }

  window.addEventListener("scroll", function () {
    clearTimeout(scrollTimer);
    scrollTimer = setTimeout(function () {
      tell("viewmasterScroll", place());
    }, scrollPause);
  }, { passive: true });

  // Apex puts IDs on headings and footnotes; a page's own HTML may name a place the older way.
  function target(id) {
    return document.getElementById(id) || document.getElementsByName(id)[0] || null;
  }

  // To the heading `start` names, or as far down and across as it says.
  function go(start) {
    var heading = start.heading ? target(start.heading) : null;
    if (heading) {
      heading.scrollIntoView({ behavior: "instant" });
    } else {
      window.scrollTo({ top: start.down || 0, left: start.across || 0, behavior: "instant" });
    }
  }

  // Pictures still to come make the page longer, so it goes there again once they're in, unless he has
  // scrolled since.
  function start(start) {
    go(start);
    if (document.readyState !== "complete") {
      var reached = place();
      window.addEventListener("load", function () {
        if (isAt(reached)) {
          go(start);
        }
      }, { once: true });
    }
  }

  // MARK: An HTML file

  var darkMode = window.matchMedia("(prefers-color-scheme: dark)");

  function adopt(text) {
    var sheet = new CSSStyleSheet();
    sheet.replaceSync(text);
    document.adoptedStyleSheets.push(sheet);
    return sheet;
  }

  function hasBackground(element) {
    var style = element && getComputedStyle(element);
    return Boolean(style) && (style.backgroundColor !== "rgba(0, 0, 0, 0)" || style.backgroundImage !== "none");
  }

  // Keeps `tint` behind the page while it's dark and nothing else is: neither a background of the page's
  // own, nor the dark one WebKit gives a page that says it has a dark look.
  function keepTint(tint) {
    // The color of a page with nothing on it, read through a property nobody uses on the whole page.
    var empty = adopt(":root { column-rule-color: Canvas !important; }");
    empty.disabled = true;

    function update() {
      tint.disabled = true;
      if (!darkMode.matches) {
        return;
      }
      empty.disabled = false;
      var isWhite = getComputedStyle(document.documentElement).columnRuleColor === "rgb(255, 255, 255)";
      empty.disabled = true;
      tint.disabled = !isWhite || hasBackground(document.documentElement) || hasBackground(document.body);
    }

    update();
    darkMode.addEventListener("change", update);

    // A page can get its background later, or change it.
    window.addEventListener("load", update);
    window.addEventListener("transitionend", function (event) {
      if (event.target === document.body || event.target === document.documentElement) {
        update();
      }
    });
    var changes = new MutationObserver(update);
    [document.documentElement, document.body].filter(Boolean).forEach(function (element) {
      changes.observe(element, { attributes: true });
    });
    if (document.head) {
      changes.observe(document.head, { childList: true });
    }
  }

  // `findStyles` colors what Find found; `tintStyles` is the tint. The page can be seen once its own content
  // is in, whatever the web is still sending.
  function begin(findStyles, tintStyles) {
    adopt(findStyles);
    var tint = adopt(tintStyles);
    tint.disabled = true;
    document.addEventListener("DOMContentLoaded", function () {
      keepTint(tint);
      tell("viewmasterReady", {});
    });
  }

  window.viewmaster = {
    begin: begin,
    place: place,
    start: start,

    // For viewmaster.js, on the pages Viewmaster writes.
    go: go,
    isAt: isAt,
    point: point,
    tell: tell,
  };
})();
