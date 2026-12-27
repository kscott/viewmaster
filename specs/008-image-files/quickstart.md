# Quickstart: checking image files

**Set up:** `./scripts/lint`, `./scripts/coverage`, then `./scripts/build-app` (`SIGN_IDENTITY=-` on a Mac without the
Developer ID). Use `~/Notes`, this project's folder, and a throwaway folder in `/tmp` with one image of each type, a
moving GIF, a tiny picture, a dark and a white drawing on clear backgrounds, an empty `.png`, text named `.png`, and
a note linking to a photo.

**Before Ken looks:** Claude walks every step below in the built app, in order. Claude also times the largest photos
several times against SC-002, and checks that every image in `~/Notes` and this project shows (SC-001).

## Live review

1. Click a photo in `homelab/photos`. All of it shows, the right way up. Resize the window; it follows.
1. Press ⌘0. It's at full size. Scroll to each corner.
1. Press ⌘− a few times, then ⌘+. The middle of what you're looking at stays put.
1. Press ⌘9. All of it shows again.
1. Click the tiny picture. It's at its own size. ⌘9 enlarges it, and ⌘0 puts it back.
1. Click the app icon's SVG, then `AppIcon.icns`. ⌘0 and ⌘9 do the same on the SVG.
1. Open the View menu on a picture, then on a note. The items name what they do to each.
1. In dark mode, click the dark drawing, the white one, then a photo. The drawings have a pale backing; the photo has
   none, not even at its edges.
1. **Which backing is right, the grey or the cream?** Both are ready to compare.
1. Switch to light mode. The page follows, and the backing goes.
1. Click the link to the photo in the note, zoom in, press ⌘[, then ⌘]. You're back where you were in each.
1. Zoom in on a photo, quit and reopen. It's as you left it.
1. Replace an image with another while it's showing. The new one shows.
1. File > Open… a photo, then `open -a` one. Finder offers Viewmaster under Open With, not as the default.
1. Click the moving GIF. It moves.
1. Click the empty file and the text named `.png`. Each says what's wrong.
