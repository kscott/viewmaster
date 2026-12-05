# Data model: Sparkle updates (002)

Core values, each in its own file in `Sources/ViewmasterCore/` (flat, like every Core file today)
with a matching `Tests/ViewmasterCoreTests/<Name>Spec.swift`. All pure: strings and data in, values out.
No AppKit, SwiftUI, Sparkle or network.

## AppVersion

A release version, `major.minor.patch`, as `VERSION` holds it.

- `init?(_ text: String)`: three non-negative integers separated by dots; whitespace and a
  trailing newline trimmed; anything else is `nil`.
- `Comparable`: part by part, numerically (`0.10.0` > `0.9.0`).
- `description`: the canonical text (`0.2.0`).
- Used by: the release's "versions must rise" check (R11), the feed and its check.

## UpdaterSetup

Whether the app starts Sparkle (R8).

- `init(info: [String: Any])` reads `SUFeedURL` and `SUPublicEDKey`.
- `.start` when both are present and the feed is `https`; `.off` otherwise (a `swift run`
  build, or a bundle missing either key). Sparkle reads the feed and key from the bundle itself,
  so the value carries neither.

## ReleaseNotes

The approved "what's new" for one version (FR-011).

- `init(markdown: String, version: AppVersion, folder: URL) throws`: empty or whitespace-only
  notes throw `ReleaseProblem.notesEmpty(version)`. `folder` is where the notes file lives, so
  Apex resolves anything it links beside it.
- `markdown`: as written, for the GitHub Release body.
- `html`: rendered through `MarkdownRenderer` (Apex), for the feed's `<description>`.

## AppcastItem

One release as the feed lists it.

- `version: AppVersion`, `downloadURL: URL` (the release's `.dmg` asset), `length: Int` (bytes),
  `signature: String` (EdDSA, base64, from `sign_update`), `notes: ReleaseNotes`,
  `publishedAt: Date` (passed in, constitution III), `minimumSystemVersion: String` (`26.0`).
- Validation: `length` > 0; `signature` non-empty; `downloadURL` is `https`.

## Appcast

The feed: a channel titled "Viewmaster" holding one `AppcastItem`.

- `xml: String`: Sparkle's RSS format (see `contracts/appcast.md`): `sparkle:version` and
  `sparkle:shortVersionString` both the version; the notes HTML inside `<description>` as CDATA
  (a `]]>` in the notes is split so it can't end the section early); dates RFC 822, `en_US_POSIX`,
  UTC.
- `static func lists(_ version: AppVersion, downloadURL: URL, in xml: Data) -> FeedCheck`:
  parses with Foundation's `XMLParser` (no AppKit).

## FeedCheck

What reading the published feed back found (FR-010).

- `.listed`: an item with that version and that enclosure URL.
- `.missing(found: [String])`: parsed, but not listing it; carries the versions it did list.
- `.unreadable`: not a feed (an HTML error page, empty body, bad XML).
- `message(version:downloadURL:) -> String?`: what the release prints on failure, written in
  Core like `PaneProblem`; nil for `.listed`. A function, since the message names what was
  looked for.

## ReleaseProblem

Errors the release tool reports, each with its message: `notesEmpty(AppVersion)`,
`notesMissing(path:)`, `versionNotRising(new:, published:)`, `badVersion(String)`,
`badArgument(name:, reason:)` (an `AppcastItem` value that fails its validation),
`feedCheckFailed(String)` (carrying `FeedCheck`'s message).

## State transitions

None stored by Viewmaster. Sparkle keeps its own state (last check, skipped version, the
automatic-install choice) in the app's own defaults and caches, never in the viewed folder
(FR-009).
