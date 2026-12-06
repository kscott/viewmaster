# Research: Sparkle updates (002)

Facts checked 2026-12-05 against Sparkle's latest release (2.10.1, 2026-10-25) and its
`Sparkle-for-Swift-Package-Manager.zip`, plus this repo's scripts. Each entry: decision,
rationale, alternatives.

## R1. Sparkle version and how it comes in

- **Decision**: Sparkle 2.10.1 from `github.com/sparkle-project/Sparkle`, pinned `exact:` in
  `Package.swift`, a dependency of `ViewmasterApp` only. MIT license. Logged in
  `ARCHITECTURE.md`'s decision log (constitution: dependencies).
- **Rationale**: the SPM package is a binary target (`Sparkle.xcframework`) and its zip also
  carries `bin/sign_update` and `bin/generate_keys`, so the tools are pinned with the framework
  and land in `.build/artifacts`, where `scripts/airbnb-tools` already finds pinned tools.
  `exact:` because the release flow depends on the tools' output format.
- **Alternatives**: vendoring the framework (constitution says pinned Swift packages); a range
  pin (a tool change could break a release silently).

## R2. Embedding the framework without Xcode

- **Decision**: `scripts/build-app` creates `Contents/Frameworks`, copies `Sparkle.framework`
  from the build products with `ditto` (keeps its symlinks), and drops its `XPCServices` folder.
  The executable gets an `@executable_path/../Frameworks` rpath through `linkerSettings` on the
  `ViewmasterApp` target in `Package.swift`.
- **Rationale**: SwiftPM links the framework but never bundles it. The XPC services exist for
  sandboxed apps; Viewmaster isn't sandboxed (constitution), so they're dead weight and two
  more things to sign. A declared linker setting is visible in `Package.swift`; patching the
  binary with `install_name_tool` in a script isn't.
- **Alternatives**: `install_name_tool -add_rpath` in `build-app`; keeping the XPC services and
  signing them too (Sparkle's documented order supports it, so it's the fallback if stripping
  them fails notarization or the live test).

## R3. Signing Sparkle's nested code

- **Decision**: inside out, each with Ken's Developer ID, `--options runtime --timestamp`:
  `Sparkle.framework/Versions/B/Autoupdate`, then `Versions/B/Updater.app`, then the framework,
  then the app (as today). The final `codesign --verify --deep --strict` stays.
- **Rationale**: a hardened-runtime app refuses to load a framework signed by another team
  (library validation), and notarization rejects unsigned or unhardened nested code. `--deep`
  signing is deprecated and gets nested order wrong.
- **Alternatives**: disabling library validation through an entitlement (weakens the app to
  avoid four lines).

## R4. Where the feed lives

- **Decision**: `appcast.xml` is an asset on each GitHub Release. `SUFeedURL` is
  `https://github.com/kscott/viewmaster/releases/latest/download/appcast.xml`. The enclosure
  points at that release's `.dmg` asset.
- **Rationale**: the release runs on a clean, pushed main (#23's guard), so it can't commit a
  feed afterwards; an asset is published in the same `gh release create` call (FR-008). GitHub's
  "latest" redirect always serves the newest release's feed, so a one-item feed is enough.
- **Alternatives**: a committed `appcast.xml` (breaks the clean-main rule, needs a second
  commit); GitHub Pages (another thing to host); `generate_appcast` over a folder of every past
  archive (keeps history nobody reads; its notes handling is its own).

## R5. The update archive and its signature

- **Decision**: the update is the same stapled `.dmg` the installer is. `sign_update` signs it
  with the EdDSA key **after** `stapler staple`, and gives the signature and length for the
  feed.
- **Rationale**: one artifact per release; Sparkle installs from a `.dmg`. Stapling rewrites
  the file, so a signature made earlier fails on every installed Mac.
- **Alternatives**: a separate `.zip` of the app for updates (two artifacts to keep in step).

## R6. The update signing key

- **Decision**: made 2026-12-05 with `generate_keys` on primo, under Sparkle's default keychain
  account (`ed25519`), so `sign_update` needs no flag and Get Clear could share it, as it shares
  `apple-notary`. The private key stays in primo's login keychain. The public key
  (`darIHBtk92tG1B/VWSRMaWFxVkpDHKjk846RLn0SnE0=`) goes in `Info.plist` as `SUPublicEDKey`.
  Backup: exported with `generate_keys -x` into Ken's encrypted `Secure Documents.dmg`. To
  restore on a new Mac: `generate_keys -f <file>`.
- **Rationale**: FR-003; credentials stay on primo, never in CI (#23).
- **Alternatives**: key in a file in the repo (secret in a public repo); key in CI (no).

## R7. Checking at launch and daily

- **Decision**: `Info.plist`: `SUEnableAutomaticChecks` = YES (no permission prompt; checks
  aren't optional, FR-005), `SUScheduledCheckInterval` = 86400, `SUAllowsAutomaticUpdates` = YES
  (Sparkle's "install automatically in the future" checkbox, FR-006). At launch the app calls
  the updater's background check once, since the scheduler alone waits out the interval.
- **Rationale**: Sparkle's standard driver already gives FR-006's dialog (what's new, Install /
  Later / Skip This Version, the automatic checkbox) and FR-007's split: a check Ken starts
  reports a failure, a background one doesn't.
- **Alternatives**: a custom user driver (rebuilds what Sparkle already does, against
  constitution IV's "use the native one").

## R8. When the updater starts

- **Decision**: the app starts Sparkle only when its bundle carries a feed URL and a public key.
  `swift run` has no bundle `Info.plist`, so it doesn't start there. The decision is a Core value
  (`UpdaterSetup`) built from the info dictionary's strings.
- **Rationale**: a started updater with no feed shows an error at every launch; the decision is
  logic, so it belongs in Core (constitution III).

## R9. Release logic in Core, run by a small tool

- **Decision**: a new executable target `ViewmasterRelease` (product `viewmaster-release`),
  depending on Core, with three commands the release script calls: `notes` (approved Markdown →
  HTML), `appcast` (builds the feed), `verify-feed` (does a fetched feed list version N). The
  decisions are Core types with `*Spec.swift`; the tool only reads arguments and files and
  writes output.
- **Rationale**: in bash these decisions would sit outside the tests and the 98% gate. The notes
  HTML reuses `MarkdownRenderer` (Apex), not a second converter.
- **Alternatives**: bash or Python with `xmllint` (untested); `generate_appcast` (R4).

## R10. Release notes

- **Decision**: approved notes are `Distribution/release-notes/<version>.md`, committed and
  merged before a release. Claude drafts them from the PRs merged since the last release, in
  terms of what changed for someone using the app; Ken approves by merging. `scripts/release`
  refuses to run without the file (FR-011). The same Markdown is the GitHub Release body and,
  rendered, the feed's `<description>`.
- **Rationale**: the release needs a clean, pushed main, so approval is a commit on main; a file
  per version makes "no notes, no release" checkable.
- **Alternatives**: notes typed at release time (Ken writes them, which he doesn't want); a
  running `CHANGES.md` (harder to tell whether this version's section was approved).

## R11. Versions must rise

- **Decision**: `CFBundleVersion` stays equal to `VERSION`. The release refuses a `VERSION` not
  greater than the newest published release, compared as numbers part by part (`AppVersion` in
  Core).
- **Rationale**: Sparkle offers an update only when the feed's version is newer; publishing an
  equal or lower one silently reaches nobody.

## R12. Reading the feed back

- **Decision**: after `gh release create`, the script fetches `SUFeedURL` with `curl -fsSL`,
  retrying up to 10 times 15 s apart, and passes the body to `viewmaster-release verify-feed`;
  the release fails loudly if it never lists the new version with the right download URL
  (FR-010).
- **Rationale**: GitHub's `latest` redirect and CDN can trail a fresh release by seconds to a
  minute.

## R13. CI

- **Decision**: CI also runs `scripts/build-app` ad-hoc signed (`SIGN_IDENTITY=-`, no
  timestamp), then `codesign --verify --deep --strict` and a check that the executable loads its
  framework (`otool -L` path resolves in the bundle).
- **Rationale**: embedding and rpath breaks would otherwise surface only on primo at release
  time. CI never gets the real identity (#23).
