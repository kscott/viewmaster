# Quickstart: checking links between notes

**Set up:** `./scripts/lint`, `./scripts/coverage`, then `./scripts/build-app` (`SIGN_IDENTITY=-` on a Mac
without the Developer ID). Use a throwaway folder: notes linking to each other across subfolders, with headings
and a footnote; a PDF, a script and an app to link to; a link to a missing file; a note outside the folder.

**Before Ken looks:** Claude walks every step below in the built app, in order, and checks that every link
between notes in `~/Notes` that names a real file reaches it (SC-002), by reading only.

## Live review

1. Click a link to a note in a closed subfolder. It shows, and the sidebar opens down to it.
1. Click a link to a heading in another note. It shows at that heading.
1. Scroll partway down a note and click a link straight away. Press ⌘[. You're back at the same line.
1. Do that again with the text made bigger first. Same line, at normal size.
1. Pick two notes in the sidebar, then use the arrows in the title bar to go back and forward.
1. Hold the down arrow past several notes, then press ⌘[. It skips the ones you passed.
1. Click a footnote link, then ⌘[. You're back at the sentence.
1. Look at the bottom of the window. The path is there; double-click a folder in it.
1. Point at links of each kind. The status bar says where each goes, and the path stays.
1. Click the link to the missing file. The bar says so and the note stays.
1. Click the links to the PDF, the script and the app. The first opens in its app; the others show in Finder.
1. Right-click a link and choose Open Link. The same as clicking it.
1. Click the link to the note outside the folder. A new window opens on its folder.
1. View > Hide Status Bar, then ⌘/ to bring it back. The same with Hide Path Bar and ⌥⌘P.
1. Quit with two windows open on one folder, each on a different note. Both come back as they were.
1. Make the window as narrow as it goes and press ⌘F. The arrows, the name and the find bar all fit.
1. Light, dark and full screen.
1. **Are two pairs of arrows in the title bar, one for Back and one for Find, clear enough?**
