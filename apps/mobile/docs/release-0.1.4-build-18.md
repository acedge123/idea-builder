# MusicDNA 0.1.4 (18) parity candidate

Release tracking: [AB-93](https://youtrack.thegig.agency/issue/AB-93).
Mobile base: `4565bee03483dc89f5458bfe33a51a5dde01d6a1` (main, build 17).
Web reference: `3aa2a3581ac41599e846f971102940c415a709e0` plus deployment repair [PR64](https://github.com/acedge123/music-dna/pull/64).

## Changes

All three opening-song slots use the web's public song identity search: 180ms debounce, up to five Title — Artist options, optional year and explicit confirmation. Editing removes confirmation immediately. Query cancellation and revision checks prevent old results appearing or being selected. Keyboard selection, 48-point option rows and scrolling at large text are supported. Unknown songs and search outages retain free-text Continue.

The app sends only the same three strings to opener. Recognition IDs are opaque and never become scored song IDs; no client scoring, ranking, lane or era logic was added. Public search uses a separate client without bearer/API/experience headers and without triggering AI consent. No package dependency, native entitlement, privacy collection, server flag or model changes.

Existing checkpoint/quips, report recovery, archetype art, saved readings, Refine, guest-save prompts and Instagram cards remain included from merged mobile PRs 34–40. Latest web pacing source is unchanged relative to the existing 315-case parity fixture. The final-reading speed proposal in web docs is not implemented behavior and is not claimed as a build-18 improvement.

## Verification

- 387 Flutter tests passed; one pre-existing optional deployed-contract check skipped. New tests cover debounce/cancellation, stale results and keyboard selection, exact confirmation, nullable years, public credential-free transport, distinct failure/empty states and large text at 390×844.
- Flutter analyzer: no issues.
- Web clean npm install, 884 Vitest plus three worker tests and production build passed locally. GitHub lifecycle run 46796448946 is green, including mandatory migration/native suites, TypeScript, lint, Deno, generated Edge bundle and build. Two pre-existing JSON type failures against the non-null schema were fixed on the same PR.
- Device archive compiled successfully as 0.1.4 (18), `fm.musicdna.app`, EK Enterprises `SK2W4373LK`; distribution IPA exported through Xcode with Cloud Managed Apple Distribution and strictly verified. The effective plist has encryption exemption false and minimum iOS15. No upload is implied by this export.
- Physical iPhone is currently unavailable. Simulator/public production searches and fresh guest/signed-in phone acceptance remain pending. Previous build-17 phone receipts remain historical, not new build-18 acceptance.

## Remaining acceptance and dependencies

1. Alan merges web PR64 after green checks. Verify the production version and public searches: Dreams/Fleetwood Mac, Bohemain Rhapsody/Queen, Bjork, an unknown query and a recognition-only null year.
2. Alan merges the mobile feature PR; verify archived executable/config matches reviewed code.
3. AB86: phone search selection for each opening slot, plain unknown text, navigation/resume, early-four/final-six reading and library smoke. Finish outstanding full Refine report, guest confirmation/cold restart and native sharing chooser/cancel/revoke checks; report untested cases accurately.
4. Verify Apple processing, encryption declaration and Friends of Music group after an approved upload. Public review/release is a separate action.

AB75's prior CI/migration work and AB84 opening/quip implementation are already merged. The new lockfile/fingerprint/type regression is repaired by PR64; no production migration should be rerun. MCP/catalog-admin tickets and future learning experiments do not block this client parity release. AB91 final provider/validation reliability remains separately tracked; tests are not proof that every future model request succeeds.

## Apple draft text

What's New: Find your opening songs more easily with title and artist suggestions. Confirm the right recording, keep typing songs we do not recognize yet, and enjoy the same Critic checkpoints and saved readings as MusicDNA on the web.

What to Test: Try known songs, artist names, typos and accents in all three opening slots. Select a suggestion, edit it, or continue with an unknown song. Complete a reading, reopen it from My readings and test both four-choice and six-choice paths. Check that older suggestions never return after changing a query.

New mobile usage analytics are outside this candidate pending Alan's preference; this release does not claim to add install/open tracking.
