# MusicDNA 0.1.5 (19) — Persona report parity candidate

Tracking: [AB-95](https://youtrack.thegig.agency/issue/AB-95).
Mobile base: main `1af7432f269608142bd33dd2663debf886332d28` (0.1.4 build18).
Web contract/source: `68226eefedfee7809c6ba9db5ebfb9e24aca97ef`.

## Changes

Both the reveal and saved-reading UI render the backend's optional archetype
`description` immediately below the name, using the existing report mapper/model
and shared report widget. `copy_version` travels with that text but is not exposed
as internal UI jargon. Profile/copy version numbers remain metadata. No approved
descriptions are hardcoded into app code.

Frozen description/version win when saved. Older saved matches may use editorial
annotations from the same envelope only when name and confirmed/leaning status
match the already-saved identity. Missing or malformed optional text does not hide
the reading; unavailable annotations cannot supply new copy. Emerging and never-
saved identities gain no archetype. The six launch archetypes stay supported;
approving Bible wording for all ten is not activation of the four deferred profiles.

The backend owns copy, scores, matching and history. New backend editorial text can
flow to new readings without a copy-only mobile release; existing frozen descriptions
still replay their saved wording. Reopening uses the existing owner-only GET report,
without an extra model call, publication, rating or write. Optional copy does not
change the frozen Critic prose, response timing, checkpoint/quips, opener search,
Refine, Decades, guest-save or sharing behavior.

Report layout matches the implemented web order: archetype illustration/name/
description, saved Critic prose, dimensions, evidence and actions. The separate
proposal to move a song receipt/findings above a new “The critic’s take” section
has not been implemented on web and is not claimed in this mobile release.

## Validation

- Flutter analyzer clean.
- 397 tests passed; one existing optional live-contract check skipped.
- Ten new tests cover both response paths; description/version state equality;
  frozen-copy precedence; older same-identity annotations; mismatched name/status;
  missing/malformed/unavailable fields; emerging/unsaved identities; and confirmed/
  leaning descriptions above Critic prose at phone size and at 200% text scale.
- The sample report fixture is copied byte-for-byte from the current web contract.
- Native iPhone17Pro/iOS26.4 Simulator preview rendered the labeled server fixture
  with the description below the archetype name and above the Critic text. The
  production archive and App Store IPA were exported and their effective version,
  build, iOS15 minimum, exempt-encryption declaration and Apple Distribution
  signature verified. The release entry point is lib/main.dart, with no debug
  fixture define. See [release receipt](build19-release-receipt.json). Apple upload,
  processing and tester-group verification remain pending.
- No fresh physical-device run or live signed-in new-field acceptance is implied.

## Deployment dependency and release boundary

Web main's gateway dependency was updated without its npm lockfile; Vercel is still
serving 73dbe5c at inspection. A separate web feature PR repairs the lockfile and
required source fingerprint. Public live revision and signed-in persona fields
must be checked after that merge/deployment. Until then, mobile remains compatible
but the new description may be absent. No migration or flag changes are required.

Alan retains merges. The current user request authorizes internal TestFlight upload
for this parity release, after the reviewed mobile candidate is merged and signing/
release checks pass. It does not authorize a public App Review submission. Check
App Store Connect for consumed build numbers before upload; build19 is the prepared
next candidate after the recorded build18 upload. The browser Apple session currently
requires sign-in before processing/group verification can be completed.

## Apple draft text

What's New: Get a clearer introduction to your MusicDNA archetype, with descriptions
shared with the website. Includes improvements to consistency when reopening saved
readings.

What to Test: Finish a reading and check the description under your archetype name.
Reopen it from My readings and confirm the description and Critic text remain
consistent. Check confirmed and leaning matches, an older reading without a saved
description, and large text settings. The copy must not appear on emerging results.
