/*
 * Viewmaster's page script. Display only: it never changes what Apex produced, beyond
 * highlighting code and standing in for images that didn't load (constitution I, as Ken read it).
 *
 * - Light or dark: sets Marked's body.inverted from the system appearance, live (FR-012).
 * - Code: highlights fenced blocks Apex marked with <pre lang="…">.
 * - Images: one that fails to load (missing, or unreachable on the web) becomes an icon whose hover gives its
 *   alt text and source (FR-020, FR-021).
 * - viewmaster.update(html): replaces the page body in place, keeping the scroll position (FR-018).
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

  window.viewmaster = {
    update: function (html) {
      var wrapper = document.getElementById("wrapper");
      wrapper.innerHTML = html;
      prepare(wrapper);
    },
  };

  applyAppearance();
  darkMode.addEventListener("change", applyAppearance);
  prepare(document.getElementById("wrapper"));
})();
