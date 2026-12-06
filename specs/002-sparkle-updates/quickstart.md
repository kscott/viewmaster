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
   (with the enclosure URL rewritten to the local server, into a new file). Verified
   2026-12-05: Sparkle honors the `SUFeedURL` default over `Info.plist` and accepts an HTTP
   feed and download on `127.0.0.1`. The test copy shares the real app's defaults domain:
   quit the running Viewmaster first.
   Launch the test copy with its quarantine removed: a translocated copy shows pages
   unstyled (#27), which is unrelated to updating.
4. Launch N. Expected: the dialog shows N+1's notes with Install, Later, Skip This Version and
   the "automatically" checkbox. Install. The app relaunches as N+1 (About shows it), with the
   windows it had open.
5. Choose "Check for Updates…" on N+1: "up to date".
6. Stop the server and check again by menu: a failure message. Launch with the server stopped:
   no message.
7. Give the feed a signature that doesn't match the `.dmg` (`sign_update --verify` confirms
   it doesn't): the update is refused, "The update is improperly signed and could not be
   validated." A byte appended to the `.dmg` is refused too, but as an extraction error,
   before the signature is checked, so it doesn't prove the signature check.
8. A feed listing only a lower version: "up to date". An app run from the mounted `.dmg`:
   "can't be updated because it was opened from a read-only or a temporary location".
9. Delete every `SU*` key Sparkle wrote (`SUFeedURL`, `SULastCheckTime`,
   `SUUpdateGroupIdentifier`, `NSWindow Frame SUUpdateAlert2`) and remove the test copies.

Result 2026-12-05 on primo, notarized 0.1.0 → 0.2.0: every step above passed, and
`~/Notes`, the open folder, was unchanged (FR-009).

## 5. Live review (Ken)

Steps 4.4–4.6 on primo. Release read-back (FR-010) is checked on the first real release.
