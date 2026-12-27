/*
 * Colors one long file beside the page, so the page can be read, and left, meanwhile
 * (specs/007-text-files/contracts/page-script.md). Gets { text, language }; answers { html, pieces },
 * the pieces being how many colored parts the page would have to lay out.
 */
importScripts("highlight.min.js");

onmessage = function (event) {
  "use strict";

  var html = self.hljs.highlight(event.data.text, { language: event.data.language, ignoreIllegals: true }).value;
  postMessage({ html: html, pieces: html.split("<span").length - 1 });
};
