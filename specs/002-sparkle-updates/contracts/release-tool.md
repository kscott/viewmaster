# Contract: `viewmaster-release`

A command-line tool built from the `ViewmasterRelease` target, called only by `scripts/release`.
It reads arguments and files, asks Core, and writes to stdout. Every failure prints Core's
message to stderr and exits 1; nothing is ever half-written to stdout.

## `viewmaster-release notes <version> <notes.md>`

Checks that the approved notes for `<version>` exist and aren't empty.

- stdout: the notes rendered as HTML (for the feed).
- exit 1: version isn't `major.minor.patch`; file missing (`ReleaseProblem.notesMissing`);
  file empty (`notesEmpty`).

## `viewmaster-release rises <version> <published-version | none>`

Checks the new version is greater than the newest published release (R11).

- exit 0: rises, or `none` (the first release).
- exit 1: `versionNotRising(new:, published:)`, or either isn't a version.

## `viewmaster-release appcast --version V --url U --length N --signature S --notes notes.md --date ISO8601`

Writes the one-item feed (`contracts/appcast.md`) to stdout.

- exit 1: any argument invalid (`AppcastItem` validation), notes as above.

## `viewmaster-release verify-feed --version V --url U <feed.xml>`

Checks a fetched feed lists version V with download URL U (FR-010).

- exit 0: `FeedCheck.listed`.
- exit 1: `missing` (message names the versions found) or `unreadable`.
