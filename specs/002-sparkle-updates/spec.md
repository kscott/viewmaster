# Feature Specification: Sparkle updates

**Feature Branch**: `issue-25`

**Created**: 2026-12-05

**Status**: Draft

**Input**: User description: "Updates through an in-app feed (Sparkle): Viewmaster checks for new versions published as GitHub Releases on the public kscott/viewmaster repo and updates itself, so the work Mac and any other Mac running the installed app get each new version without a manual download. Draws from docs/spec.md's updates requirement and the distribution decisions in ARCHITECTURE.md (notarized .dmg via scripts/release; no Homebrew)."

**Sources**: `docs/spec.md` ("Updates come to the app. Installed by dragging a notarized `.dmg` to
Applications; new versions arrive through an in-app feed (Sparkle). Never Homebrew."); Ken,
2026-12-05: the `kscott/viewmaster` repo is public so the feed can be read from its Releases; no
release is published until Ken says the app is ready. Anything here not traced to those is marked
as Claude's default, to be confirmed in `/speckit-clarify` before it counts as a requirement.

## Clarifications

### Session 2026-12-05

- Q: Where should the "what's new" notes for each version come from? → A: Drafted at release
  time from what merged since the last release, written for someone using the app (what changed
  for them, not PR titles), by Claude, not Ken; Ken reviews and approves them before publishing.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - A new version reaches the installed app (Priority: P1)

Ken installed Viewmaster on a Mac from the `.dmg`. Later, a new version is published from primo
as a GitHub Release. The installed app learns there's a new version and, through the app itself,
replaces itself with it. Ken never goes back to GitHub, downloads a `.dmg` or drags anything.

**Why this priority**: it's the whole feature. Without it every Mac other than primo stays on
whatever version it was first given.

**Independent Test**: install an older build, publish a newer one to a test feed, and confirm the
installed app ends up running the newer version, its folder windows working as before.

**Acceptance Scenarios**:

1. **Given** version N is installed and N+1 is published, **When** the app checks for updates,
   **Then** it finds N+1 and can replace itself with it, and after relaunch reports version N+1.
2. **Given** the installed version is the newest published, **When** the app checks, **Then** it
   offers nothing and says it's up to date if Ken asked.
3. **Given** an update is found for the first time, **When** the app offers it, **Then** it shows
   what's new with Install, Later and Skip This Version, and a choice to update automatically.
4. **Given** Ken chose to update automatically, **When** a new version is found, **Then** it
   downloads without a dialog and is installed when the app quits.

---

### User Story 2 - Ken can check by hand (Priority: P2)

Ken wants to know now whether a newer version exists, without waiting for any automatic check.

**Why this priority**: the standard Mac pattern for apps that update themselves, and the way to
pull a just-published fix onto the work Mac at once.

**Independent Test**: with a newer version published, choose the check command and see it
offered; with none, see "up to date".

**Acceptance Scenarios**:

1. **Given** the app is running, **When** Ken chooses the check command in the Viewmaster menu,
   **Then** the check runs and reports what it found: a new version, up to date, or the failure.

---

### User Story 3 - Publishing feeds the update (Priority: P3)

When Ken approves a release, publishing it is the same one step as today (`scripts/release`):
the new version becomes available to installed copies without a second manual step.

**Why this priority**: a feed that has to be updated by hand will fall behind the Releases.

**Independent Test**: a dry run produces everything a release would publish, including what the
installed apps read, without publishing it.

**Acceptance Scenarios**:

1. **Given** a release is published, **When** an installed app next checks, **Then** it sees
   that version with no other step taken.
2. **Given** a dry run, **When** it finishes, **Then** nothing is published and the update
   material is left in `.build` to inspect.
3. **Given** a release is about to publish, **When** its notes are drafted, **Then** they
   describe what changed for someone using the app, and nothing publishes until Ken approves
   them.
4. **Given** a release was just published, **When** the published feed can't be read back or
   doesn't list the new version, **Then** the release fails with that message.

### Edge Cases

- The Mac is offline, or GitHub can't be reached, when a check runs: reported for a menu check,
  quiet for an automatic one (FR-007).
- A published update isn't genuinely from Ken (tampered, or signed by someone else): it is never
  installed.
- The app is running from somewhere it can't replace itself (the mounted `.dmg`, a read-only
  folder): it says so instead of failing quietly.
- Several folder windows are open when an update installs: after relaunch, the windows come back
  as they do after any relaunch.
- The installed version is newer than anything published (a dev build on primo): nothing is
  offered.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The installed app MUST be able to get new versions through the app itself, without
  Ken downloading or dragging a `.dmg` (docs/spec.md).
- **FR-002**: New versions MUST come from the GitHub Releases of `kscott/viewmaster`, published
  by `scripts/release` (Ken, 2026-12-05). Never Homebrew (docs/spec.md).
- **FR-003**: A version MUST be installed only if it's verifiably Ken's: signed with his
  Developer ID, notarized, and carrying the update signature Sparkle requires, made with a key
  kept on primo. Anything else is refused.
- **FR-004**: Ken MUST be able to check for updates on demand with "Check for Updates…" in the
  Viewmaster menu, where Mac apps put it.
- **FR-005**: The app MUST check for updates on its own, at launch and about daily while it runs,
  as well as when Ken asks (Ken, 2026-12-05, Q1).
- **FR-006**: The first time a newer version is found, the app MUST ask: show what's new, with
  Install, Later and Skip This Version, and a choice to install updates automatically from then
  on. Once Ken picks that, updates download quietly and install when the app quits (Ken,
  2026-12-05, Q2).
- **FR-007**: A check Ken starts from the menu that fails MUST say so, with what went wrong. An
  automatic check that fails says nothing and tries again at the next check (Ken, 2026-12-05,
  Q3).
- **FR-008**: Publishing a release MUST also publish what installed apps read to find it, in the
  same step; a dry run MUST publish neither.
- **FR-009**: Updating MUST NOT write anything into a folder being viewed (constitution II).
- **FR-010**: Right after publishing, the release MUST read the published feed back and fail
  loudly if it can't be reached or doesn't list the new version, so a broken feed is caught on
  primo when it breaks, not on an installed Mac (Ken, 2026-12-05).
- **FR-011**: Every release MUST carry "what's new" notes written for someone using the app:
  what changed for them, in plain terms, not PR titles or internal work. Claude drafts them from
  what merged since the last release; Ken reviews and approves them, and never has to write
  them. The update dialog shows them, and so does the GitHub Release. A release without approved
  notes for its version MUST NOT publish (Ken, 2026-12-05).

### Key Entities

- **Release**: one published version: its version number, the installer, the update itself, and
  its "what's new" notes, written for someone using the app (FR-011).
- **Feed**: the public list of releases the installed app reads to learn what's newest.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: An installed copy goes from version N to N+1 with no download or drag by Ken; at
  most the clicks settled in Q2.
- **SC-002**: After `scripts/release` publishes, an installed copy finds the new version on its
  next check, with no other step.
- **SC-003**: An update that isn't signed by Ken is refused in every test, and the refusal is
  shown when Ken checks from the menu (an automatic check stays quiet, FR-007).
- **SC-004**: A manual check reports its result (new version, up to date, or failure) every time.

## Assumptions

- Single user, Ken's own Macs (docs/spec.md). No staged rollouts, channels or analytics.
- Nothing is published until Ken says the app is ready (Ken, 2026-12-05); this feature is built
  and tested against local and test feeds until then.
- The release flow, signing and notarization of #23 stay as they are; this adds to them.
- Not sandboxed (constitution), so the app can replace itself in Applications.
