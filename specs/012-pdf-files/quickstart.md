# Trying it: PDF files

```bash
./scripts/build-app && open .build/Viewmaster.app
```

With `~/Notes` open:

- **Read**: click each PDF. The page fills the width and keeps to it as the window changes. Scroll to the end.
- **Dark and light**: switch the Mac over. The pages and the thumbnails take the tint in dark mode.
- **Find**: ⌘F, a word, ⌘G, ⇧⌘G. Try a phrase that runs onto a second line, and a name with an apostrophe.
- **Zoom**: pinch, then ⌘−, ⌘0, ⌘9, and the magnifying glasses. Hold a printed page to the screen at ⌘0.
- **Thumbnails**: show them from the View menu, click one, scroll, pick a note, then another PDF. Quit and reopen.
- **Links**: from a note to a PDF, ⌘[ and ⌘]. Point at a link inside a PDF and read the status bar.
- **Saving again**: export a PDF over the one showing. It stays at the same place.
- **Password**: lock one in Preview (File > Export, Permissions). A wrong password, then the right one; go elsewhere
  and come back.
- **Nothing written**: `git -C ~/Notes status` is as it was.

The rest is in the tests: `./scripts/coverage`.
