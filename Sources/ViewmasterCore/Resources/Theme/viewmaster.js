/*
 * Viewmaster's page script. Display only: it never changes what Apex produced, beyond
 * highlighting code, showing task checkboxes at full strength, and standing in for images that didn't
 * load (constitution I, as Ken read it).
 *
 * - Light or dark: sets Marked's body.inverted from the system appearance, live (FR-012).
 * - Code: highlights fenced blocks Apex marked with <pre lang="…">, and a whole file shown as source: a
 *   short one as it loads, a long one beside the page, within the limits Core gives (spec 007).
 * - Images: one that fails to load (missing, or unreachable on the web) becomes an icon whose hover gives its
 *   alt text and source (FR-020, FR-021).
 * - viewmaster.update(html): replaces the page body in place, keeping the scroll position (FR-018).
 * - Scrolling: once it has stopped, tells the app how far down and across the page is, so a relaunch
 *   can go back there (spec 003, FR-011).
 * - viewmaster.setTextSize(percent): makes the text bigger or smaller, keeping what's being read on
 *   screen (spec 005). Core decides the sizes.
 * - viewmaster.setZoom(zoom): draws a picture file fitted, or at a percentage of its full size, keeping
 *   the middle of what's on screen there; and tells the app the size it's drawn at (spec 008). Core
 *   decides the zoom.
 * - viewmaster.place(), viewmaster.start(…): say how far down and across the page is, and move it to a
 *   place or a heading (spec 006).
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

  // Apex turns a task's checkbox off, and the Mac dims one that's off. It's shown at full strength, to be
  // read at a glance (Ken, 2026-12-29), though it can't be checked off yet (#43).
  function showTasks(root) {
    root.querySelectorAll('li > input[type="checkbox"]:disabled').forEach(function (checkbox) {
      checkbox.disabled = false;
      checkbox.tabIndex = -1;
      checkbox.ariaDisabled = "true";
      checkbox.addEventListener("click", function (event) {
        event.preventDefault();
      });
    });
  }

  function prepare(root) {
    highlightCode(root);
    showTasks(root);
    watchImages(root);
    preparePicture();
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

  function place() {
    return { down: window.scrollY, across: window.scrollX };
  }

  function reportScroll() {
    tell("viewmasterScroll", place());
  }

  function didScroll() {
    clearTimeout(scrollTimer);
    scrollTimer = setTimeout(reportScroll, scrollPause);
  }

  // A point just inside the page's text, near the top left of the screen.
  var insideText = 60;
  var nearTop = 8;

  // What a change of size keeps in place (a range or an image), the point in it that's kept, where on
  // screen that is, and the scroll that put it there. Kept until he scrolls, so pressing ⌘+ again and
  // again doesn't drift.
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
      // The top left corner, as shares of its size.
      point: { down: 0, across: 0 },
      top: place.top,
      // Code and wide tables scroll sideways too; a page at its left edge stays there.
      left: window.scrollX > 0 ? place.left : null,
      scroll: window.scrollY,
      scrollAcross: window.scrollX,
    };
  }

  // Holds the point of the picture that's in the middle of the screen, or the nearest one to it.
  function holdMiddle(image) {
    var place = image.getBoundingClientRect();
    var point = {
      down: Math.min(Math.max((window.innerHeight / 2 - place.top) / place.height, 0), 1),
      across: Math.min(Math.max((window.innerWidth / 2 - place.left) / place.width, 0), 1),
    };
    held = {
      anchor: image,
      point: point,
      top: place.top + point.down * place.height,
      left: place.left + point.across * place.width,
      scroll: window.scrollY,
      scrollAcross: window.scrollX,
    };
  }

  // How far the held place has moved on screen.
  function drift() {
    var place = held.anchor.getBoundingClientRect();
    var top = place.top + held.point.down * place.height;
    var left = place.left + held.point.across * place.width;
    return { top: top - held.top, left: held.left === null ? 0 : left - held.left };
  }

  function isAt(place) {
    return Math.abs(window.scrollY - place.down) < 2 && Math.abs(window.scrollX - place.across) < 2;
  }

  function hasScrolledSinceHeld() {
    return !isAt({ down: held.scroll, across: held.scrollAcross });
  }

  // Find's current match if it's on screen, otherwise what's at the top. The top of the page stays
  // the top.
  function chooseHeld() {
    var match = window.viewmasterFind && window.viewmasterFind.currentOnScreen();
    if (match) {
      hold(match);
    } else if (!held || hasScrolledSinceHeld()) {
      hold(window.scrollY > 0 ? firstReadable() : null);
    }
  }

  function scrollToHeld() {
    var by = drift();
    window.scrollBy({ top: by.top, left: by.left, behavior: "instant" });
    held.scroll = window.scrollY;
    held.scrollAcross = window.scrollX;
  }

  // The trial once lost a scroll made right after the text changed size, so the place is checked
  // again over the next frames (spec 005, research). A lost scroll leaves the page where it was `before`
  // the change; anywhere else, he has scrolled since, and stays where he went (#140).
  function recheckHeld(wasHeld, before, framesLeft) {
    requestAnimationFrame(function () {
      if (held !== wasHeld || (hasScrolledSinceHeld() && !isAt(before))) {
        return;
      }
      var by = drift();
      if (Math.abs(by.top) >= 2 || Math.abs(by.left) >= 2) {
        scrollToHeld();
      }
      if (framesLeft > 1) {
        recheckHeld(wasHeld, before, framesLeft - 1);
      }
    });
  }

  function letGo() {
    held = null;
  }

  function applyTextSize(percent) {
    document.documentElement.style.setProperty("--viewmaster-text-size", percent + "%");
  }

  // `before` is where the page was before its size changed.
  function keepHeld(before) {
    if (held) {
      scrollToHeld();
      recheckHeld(held, before, 3);
    }
  }

  // Gives back where the page is now, to be remembered with the size.
  function setTextSize(percent) {
    var before = place();
    chooseHeld();
    applyTextSize(percent);
    keepHeld(before);
    return place();
  }

  // How large a picture file is drawn: "automatic" (its own size, or shrunk to fit), "fit", or a
  // percentage of its full size. The page's, not the picture's, so a saved change keeps it.
  var zoom = "automatic";

  // The percentage last told to the app.
  var toldPercent = null;

  // Null on any other page, and until the picture has loaded.
  function loadedPicture() {
    var image = document.querySelector("#wrapper > .viewmaster-picture");
    return image && image.naturalWidth > 0 && image.naturalHeight > 0 ? image : null;
  }

  // The picture last drawn, with the size it gives itself.
  var measured = { image: null, width: 0, height: 0 };

  // Read once, before the picture is first laid out, which the stylesheet puts off until it's drawn:
  // after that, macOS 26 gives the size an SVG was last laid out at instead (#128, #135).
  function ownSize(image) {
    if (measured.image !== image) {
      measured = { image: image, width: image.naturalWidth, height: image.naturalHeight };
    }
    return measured;
  }

  // The window less the page's margins. Above and below, the body's and the wrapper's overlap.
  function roomForPicture() {
    var body = getComputedStyle(document.body);
    var wrapper = getComputedStyle(document.getElementById("wrapper"));
    function across(side) {
      return parseFloat(body["margin" + side]) + parseFloat(wrapper["margin" + side]) + parseFloat(wrapper["padding" + side]);
    }
    function down(side) {
      return Math.max(parseFloat(body["margin" + side]), parseFloat(wrapper["margin" + side])) + parseFloat(wrapper["padding" + side]);
    }
    return {
      width: window.innerWidth - across("Left") - across("Right"),
      height: window.innerHeight - down("Top") - down("Bottom"),
    };
  }

  // Full size is one of a bitmap's pixels to one of the screen's (FR-012); an SVG has none, so it's the
  // size it gives itself.
  function drawPicture() {
    var image = loadedPicture();
    if (!image) {
      return;
    }
    var pixel = image.hasAttribute("data-pixels") ? 1 / window.devicePixelRatio : 1;
    var own = ownSize(image);
    var width = own.width * pixel;
    var height = own.height * pixel;
    var room = roomForPicture();
    var fit = Math.max(Math.min(room.width / width, room.height / height), 0.001);
    var scale = zoom === "fit" ? fit : zoom === "automatic" ? Math.min(fit, 1) : zoom / 100;

    image.style.setProperty("--viewmaster-picture-width", width * scale + "px");
    image.style.setProperty("--viewmaster-picture-height", height * scale + "px");
    image.classList.add("viewmaster-drawn");

    if (scale * 100 !== toldPercent) {
      toldPercent = scale * 100;
      tell("viewmasterPicture", { percent: toldPercent });
    }
  }

  function preparePicture() {
    var image = document.querySelector("#wrapper > .viewmaster-picture");
    if (image && !image.complete) {
      image.addEventListener("load", drawPicture);
    }
    drawPicture();
  }

  // Gives back where the page is now, to be remembered with the zoom.
  function setZoom(next) {
    var image = loadedPicture();
    var before = place();
    zoom = next;
    if (image) {
      if (!held || hasScrolledSinceHeld()) {
        holdMiddle(image);
      }
      drawPicture();
      keepHeld(before);
    }
    return place();
  }

  // The window moved to a screen with other pixels. Each screen's query only tells of leaving it.
  function watchScreen() {
    var screen = window.matchMedia("(resolution: " + window.devicePixelRatio + "dppx)");
    screen.addEventListener("change", function () {
      drawPicture();
      watchScreen();
    }, { once: true });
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

  function replaceBody(fresh) {
    var wrapper = document.getElementById("wrapper");
    var parts = document.createDocumentFragment();
    while (fresh.firstChild) {
      parts.appendChild(fresh.firstChild);
    }
    wrapper.replaceChildren(parts);
    letGo();
    point(null);
    prepare(wrapper);
  }

  // The latest update, so a picture that's slow to load doesn't replace a later one.
  var latest = null;

  window.viewmaster = {
    // A long file's old text stays until the new one is colored, rather than lose its colors on every
    // save; and an old picture until the new one can be drawn, rather than lose its place.
    update: function (html) {
      var fresh = document.createElement("div");
      fresh.innerHTML = html;
      latest = fresh;
      if (stopColoring) {
        stopColoring();
      }

      var image = fresh.querySelector(".viewmaster-picture");
      if (image) {
        var replace = function () {
          if (latest === fresh) {
            // The page is short for a moment, until the new picture is drawn, and loses its place.
            var kept = place();
            replaceBody(fresh);
            window.scrollTo({ top: kept.down, left: kept.across, behavior: "instant" });
          }
        };
        image.decode().then(replace, replace);
        return;
      }

      colorSource(fresh, function () {
        replaceBody(fresh);
      });
    },

    setTextSize: setTextSize,
    setZoom: setZoom,
    place: place,

    // `start` has the size the text ends up at (`showing`), a picture's zoom, and either a heading's ID or
    // how far down and across to go, with the size it was read at. A place is found at its own size and
    // then held as the text changes to the other: the same offset is somewhere else at another size.
    start: function (start) {
      var heading = start.heading ? target(start.heading) : null;
      letGo();
      applyTextSize(start.size || start.showing);
      zoom = start.zoom;
      drawPicture();
      if (heading) {
        heading.scrollIntoView({ behavior: "instant" });
      } else {
        window.scrollTo({ top: start.down || 0, left: start.across || 0, behavior: "instant" });
      }
      if (start.size && start.size !== start.showing) {
        setTextSize(start.showing);
      }
    },
  };

  applyAppearance();
  darkMode.addEventListener("change", applyAppearance);
  window.addEventListener("scroll", didScroll, { passive: true });
  window.addEventListener("resize", function () {
    letGo();
    drawPicture();
  });
  watchScreen();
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
