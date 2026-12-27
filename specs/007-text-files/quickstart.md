# Quickstart: checking text files

**Set up:** `./scripts/lint`, `./scripts/coverage`, then `./scripts/build-app` (`SIGN_IDENTITY=-` on a Mac without
the Developer ID). Use this project's own folder, and a throwaway folder in `/tmp` with a wide CSV with quoted commas
and line breaks, a line of minified JSON, an empty file, a broken SVG, a program with no extension, and made-up JSON
and CSV files big enough to pass each limit in [research.md](research.md).

**Before Ken looks:** Claude walks every step below in the built app, in order, and clicks every text file in this
project's folder, HTML aside, to see that none says "No preview available" (SC-001).

## Live review

1. Click a Swift file, a script with no extension, a settings file and `Package.resolved`. Each is colored, with no
   box, and looks like it belongs beside the notes.
1. Go back and forth between a note and a code file. Only the text changes.
1. In a file with a long line, scroll sideways from the middle of the file.
1. Press ⌘F and look for something at the end of that long line. The page moves to it.
1. Press ⌘+, ⌘− and ⌘0 in a code file and in a table.
1. Scroll down a code file, then change and save it in an editor. It updates and stays put.
1. Click a link to a code file in this project's [plan](plan.md), then press ⌘[. You're back in the plan.
1. Click a link to a script. It shows, and doesn't run. A link to a program shows it in Finder.
1. Click the minified JSON. It's spread out, and `git status` shows no change.
1. Click a CSV. It looks like a table in a note. Scroll to its last column.
1. Click the app icon's SVG. You see the icon.
1. Choose View > Show Source on the icon, then on a note. Choose it again to go back to the page, at the same place.
1. Show a note's source, go to another file and back. The note is a page again.
1. File > Open… a script. Then `open -a` a code file.
1. Click the big JSON. A spinner shows. Click another file while it's working. It shows right away.
1. Click the files past the limits, the empty file and the broken SVG. Each says what's wrong.
1. Light, dark and full screen, on a code file and a table.
1. **Does the spinner come at the right moment, and is about 5 seconds the right time to give up on colors?**
