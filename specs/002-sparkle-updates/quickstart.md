# Quickstart: validating Sparkle updates (002)

Nothing is published to test this: Ken hasn't approved a release. The end-to-end test uses a
local feed served from primo.

## Prerequisites

- primo, with the Developer ID identity and the `apple-notary` profile (#23).
- The update signing key made once: `generate_keys` (R6), its public key in `Info.plist`.

## 1. Gates

`./scripts/format`, `./scripts/lint`, `./scripts/coverage`: zero warnings, Core ≥ 98%, the new
`*Spec.swift` files passing.

## 2. The app bundle

`./scripts/build-app`, then:

- `codesign --verify --deep --strict .build/Viewmaster.app` passes.
- `Contents/Frameworks/Sparkle.framework` is present, without `XPCServices`.
- The app launches; the Viewmaster menu shows "Check for Updates…" under About.

## 3. Notarization

`./scripts/release --dry-run` with `Distribution/release-notes/<VERSION>.md` present:

- both notarizations accepted; Gatekeeper "Notarized Developer ID";
- `.build/appcast.xml` written and `viewmaster-release verify-feed` accepts it;
- without the notes file, the dry run stops before building, naming the missing file.

## 4. An update, end to end (local feed)

1. Build and dry-run version N (e.g. `0.1.0`); install it from its `.dmg` into a test folder
   under `/tmp` and quarantine it as a download would be (as in #23's test).
2. Raise `VERSION` to N+1 on a scratch branch, add its notes, dry-run again.
3. Serve `.build` with `python3 -m http.server` and point the installed N at it:
   `defaults write com.kenscott.viewmaster SUFeedURL http://127.0.0.1:8000/appcast.xml`
   (with the enclosure URL rewritten to the local server for the test). Unverified until
   implement: that Sparkle honors a `SUFeedURL` default over `Info.plist` and accepts a
   `127.0.0.1` HTTP feed. If not, the test builds N with `build-app` stamping the local URL
   into its `Info.plist` instead.
4. Launch N. Expected: the dialog shows N+1's notes with Install, Later, Skip This Version and
   the "automatically" checkbox. Install. The app relaunches as N+1 (About shows it), with the
   windows it had open.
5. Choose "Check for Updates…" on N+1: "up to date".
6. Stop the server and check again by menu: a failure message. Launch with the server stopped:
   no message.
7. Tamper with the `.dmg` (one byte) or its signature in the feed: the update is refused.
8. `defaults delete com.kenscott.viewmaster SUFeedURL` and remove the test copies.

## 5. Live review (Ken)

Steps 4.4–4.6 on primo. Release read-back (FR-010) is checked on the first real release.
