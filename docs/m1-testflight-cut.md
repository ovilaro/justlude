# M1 — TestFlight cut: shipped on public TestFlight (2026-12-16)

The working plan for the M1 cut, written 2026-12-13. Machine-local facts (Apple accounts, team
IDs, certificates, device inventory) live in the gitignored `.machine/<hostname>.md`, not here —
this document is the public, sanitised copy.

**State:** the iOS slice IOS0a–IOS8a is complete. MosaicCore fast lane **119 tests** green,
contract verifier green (1,303 checks), `build-for-testing` (no signing) green after the
review/round-4/round-5 fixes; device suite green after round 5 — **68 unit + 10 UI tests, 0
failures** (16 December) — which is the device run the Linux reviews could not execute
themselves; hosted privacy URL live. Two external reviews (11 and 12 December) found **no
Critical or High defects**; their three code findings (§1b), the two round-4 QA items (§1c) and
round 5's three items are resolved — `0c5c02a`, `e59834b` and `6cf0798` — with the compile-only
test build green. **M1 is shipped** on 2026-12-16: §1 (repo/site fixes) and §2 (the owner's
visual pass on the round-5 build) are done; the app id is registered and the App Store Connect
record exists; **0.1.0 (1)** was archived, uploaded (expires around 2027-03-16) and installed from
TestFlight internally; the App Privacy answers are published ("Data Not Collected"); external
groups AD and FR exist; Beta App Review approved the build and the public link is live:
<https://testflight.apple.com/join/fTuqdZyM>. The cut date and expiry are recorded in
`docs/STATUS.md`. Every §1–§3 step and §4's README hero are done; only the deferred IOS9
decisions remain as noted in §6.

**Signing:** the paid team is set up on the development machine — membership, certificates and
`ios/Local.xcconfig` all in place (`xcodegen generate` run, the build resolves the new bundle id
and team). Nothing about Apple blocks the archive. Details in the machine note.

---

## 1. Repo fixes from the December review — ~2 h — **done**

These are the three findings plus the two documentation consequences. They need no Apple account
and can run at any point. Done in the same pass: the landing-page revamp (`site/index.html` with
one hero screenshot, `site/screenshots/shelf.jpg`) and the privacy contact address obfuscated in
`site/privacy/index.html` (`data-mu`/`data-md` + script; the bracketed address stays readable without it). The Actions
workflow run itself is verified on the first push.

1. **`AGENTS.md` §3 wording.** "No hostnames" contradicts the tracked files that carry the public
   Pages URL (`Strings.swift`, `PrivacyPolicyTests.swift`, `docs/publishing.md`, `docs/STATUS.md`,
   `docs/licenses.md`, `site/`). Change it to "no *private ops* hostnames, IPs, SSH details or
   absolute paths; a public product URL is fine" — or words to that effect.
2. **Contract CI.** Add `.github/workflows/contract.yml`: `ubuntu-latest`, `actions/checkout`,
   `python3 shared/scripts/verify_contract.py`. Runs on push and PR in about 15 seconds and puts
   a green badge on the repo. No Node, no Xcode, no secrets.
3. **Licences.** Add a row to `docs/licenses.md` for GitHub Actions / Pages (infrastructure, used
   by CI and the privacy page) — the repo's own rule requires it.
4. **README.** Add `site/` to the repository-layout tree and, once the workflow is green, the CI
   badge under the status line.
5. **Record the iOS-CI decision.** Add ADR 0024 to the `architecture.md` index: contract CI only
   for M1; iOS UI CI deferred because macOS runners are expensive and the development machine is
   modest. The review's point was not "add iOS CI" but "make the deferral a decision, not
   silence".
6. **Verify.** `python3 shared/scripts/verify_contract.py`, `swift test --package-path
   ios/Packages/MosaicCore`, and the Actions run on the branch. Commit docs and CI separately
   (`docs: …`, `ci: …`).

## 1b. Code findings from the 11 December external review — ~1–2 h — **fixed (`0c5c02a`)**

Three findings, re-verified against the tree: they were confirmed on 13 December, and the logic
they name has not changed since — the icon and rename commits touched only logger subsystem
strings, user-facing copy, the bundle/product name and documentation, not the paths the findings
describe — so all three still stand. Fix them before the archive — each is small, none
touches the data contract, and F-1 directly de-risks the TestFlight cohort's first impression on
a flaky connection.

1. **F-1 (Medium) — no retry/backoff for Open Library 429/5xx.** `OpenLibraryClient.get`
   (`Networking/OpenLibraryClient.swift:131–146`) throws on the first non-2xx, so one transient
   throttle fails a whole search source or one of the two detail fan-out requests (landing the
   item in `.failed` until a manual Retry). Fix: one bounded retry — only for 429…599, only
   once, ~500 ms pause, never on cancellation, limiter acquire kept outside the retry loop; keep
   the log-and-rethrow shape otherwise. (`IGDBClient` already re-auths once on 401; this gives
   OL the equivalent resilience.) Test with the existing `URLProtocolStub`: a 429→200 sequence
   succeeds, a 429→429 sequence still fails cleanly.
2. **F-2 (Low) — detail failure path leaves the VM's item stale against the store.** On fetch
   failure `DetailViewModel` (`:179–181`) copies only `detailState = .failed` onto its local
   `item`, while the store write (`ItemRepository.setDetailState`) also advances `updatedAt` and
   sets `dirty` — the success path mirrors all of it. Nothing reads those fields today, so this
   is a trap, not a visible bug. Fix: mirror `updatedAt` and `dirty` on the failure path
   (`modifiedAt` stays untouched — user-facing) and lock it with one assertion in
   `DetailViewModelTests`.
3. **F-3 (Low) — picker failures reported as "not a valid Recreatium file".**
   `SettingsView.importSelected` (`:158–164`) maps every non-cancellation `.fileImporter`
   failure to the invalid-file notice, blaming the file for what is usually a picker/sandbox
   error (the file was never read). Fix: route non-cancel picker failures to the existing
   read-failed copy (or a new "couldn't open that file" string) and reserve the invalid-file
   notice for `prepareImport` validation outcomes. One user-visible string changes → update
   the strings file and the test that asserts the mapping.

4. **Verify on the Mac.** The review executed nothing (Linux, no toolchain): run
   `swift test --package-path ios/Packages/MosaicCore` and the full `xcodebuild test` app suite
   after the fixes, and record the results — this is also the run the review asked for. §1's
   verification and this one collapse into the same run. — **done: fast lane 119 green, device
   suite 68 + 10 green on 2026-12-16.**

## 1c. Round-4 QA items — decide, then fix (~1–2 h) — **item 1 fixed (`e59834b`); item 2 reverted in round 5 #1**

Both items were accepted and fixed like §1b; they join the same test run and the §2 device pass.
Item 2 was later reverted in round 5 #1 (the detail now stays open; see the round-5 QA file).

1. **Cover IDs over the OLID redirect (item 1, fixed in `e59834b`).** Book covers pay a ~2 s
   `covers.openlibrary.org/b/olid/…` redirect versus ~0.5 s for a cover-ID URL, and the edition
   document already carries `covers: [id]` — it is stored verbatim but `OpenLibraryEdition`
   never decodes it. Fix: add `covers` to `OpenLibraryEdition` and extend the cover precedence
   in `DisplayDerivation.book` to first search edition `cover_i` → any other search edition
   `cover_i` → `book.edition.covers` → OLID. Add fixtures for an OLID-only book and one whose
   cover comes from the edition, and add the new step to `data-contract.md` §1.1 (which
   `parity.md` row 16 points at) in the same change.
2. **A status change selects the new status tab (item 2, fixed in `e59834b`).** The pop lands on the
   old shelf where the item no longer is. Fix: let the detail reach the shell (callback or
   selection binding through `CollectionView`) and after a successful change pop, then select
   `AppTab.bucket(newStatus)`. This deliberately reverses round 3's deferral: update
   `AGENTS.md` §6 and the owning sentences in `ios-plan.md` §9.3 and §9.6, close both round-4
   rows as `fixed (<commit>)` with their final solutions, and extend the UI test
   `testDetailChangesStatusAndDeletesTheItem` to assert the new tab is selected and shows the
   item.

Deciding `wontfix` on either item means skipping its fix but still closing the QA row.

## 2. Owner visual pass on the fixed build — 30–45 min — **pass (2026-12-16)**

Install on a connected iPhone with the paid team — a one-year profile rather than a
short-lived development one — which keeps the slow simulator out of it. Do it **before**
uploading, so the TestFlight build is the one you approved. Round 5 reviewed the build after the
§1b/§1c fixes and the Recreatium rename / app-id change; this pass checks the round-5 build
before uploading.

- Round 5 build: a status change leaves the detail open; going back shows the item gone from the
  old shelf and the user picks the new tab; book covers load from disk after the first view (the
  first load still waits on Open Library's CDN); the shared text reads as blank-line blocks with
  `Title (Author, Year)` for books / `Title (Year)` for games and the "Shared with Recreatium"
  link.
- Bar still minimises on scroll and the shelves stay stable; search still works when Open Library
  throttles once (F-1 is covered by the unit tests).
- Share to Messages, WhatsApp and Notes: text arrives as text, cover as an image (the rounds 1–2
  regression checks held in round 4).
- The hosted privacy link opens from Settings.
- Covers render in airplane mode; both themes look right.
- The app id reads `app.ovilaro.recreatium` on the device (Settings → About / device install screen).
- The failure screen reads "Recreatium couldn't start" — force it by launching with the debug
  argument (`xcrun devicectl device process launch --device <udid> app.ovilaro.recreatium --
  -mosaicDatabasePath /dev/null/mosaic.sqlite`) — and the export dialog's default name reads
  "Recreatium Collection". Both checked on the device on 16 December (round-5 QA §4).
- Result: if something is found, open a dated `docs/qa/` round; if not, say "pass" in `STATUS.md`.
  **Result: pass** on the round-5 build — the owner confirmed the covers from disk, the shared
  text for books and games, and the detail staying open on a status change; the rest of the
  checklist had passed on the same build. The round-5 findings themselves are in
  [`qa/ios-2026-12-16-m1-round-5.md`](qa/ios-2026-12-16-m1-round-5.md).

## 3. Store setup and the build — about 45 minutes — **done (2026-12-16)**

The bundle id is **`app.ovilaro.recreatium`** — formerly `app.ovilaro.mosaic`, then
`app.ovilaro.justlude` (`d4e9414`, `6cb0e4e`), and renamed a third time on 15 December (committed
as `2f784f6` on 16 December) because nothing had shipped, touching `Signing.xcconfig`,
`project.yml`, the logger subsystems and the docs that name the id. The old development id is
unused and needs no cleanup; account state lives in the machine note.

1. **Register `app.ovilaro.recreatium`** under the paid team — a new string no other team holds.
2. **App Store Connect record:** iOS, name `Recreatium`, bundle ID
   `app.ovilaro.recreatium`, SKU `ovilaro-recreatium-ios`, primary language English. Accept
   any agreement prompt in *Agreements, Tax, and Banking* before uploading.
3. **Archive** version `0.1.0`, build `1`, automatic signing. Export compliance is already
   answered — `ITSAppUsesNonExemptEncryption = NO` in `project.yml`.
4. **Upload** from Xcode Organizer and wait for processing.
5. **Test Information:** short beta description, feedback address, privacy URL
   <https://ovilaro.github.io/recreatium/privacy/>.
6. **App Privacy answers:** "no data collected" — matches the manifest, the policy page and the
   in-app statement. Required for the App Store later; cheap to do now.
7. **Internal first:** add the owner's Apple ID as an internal tester and install from
   TestFlight — the real end-to-end proof of distribution signing. **Done 2026-12-16.**
8. **External:** add the external group and submit for **Beta App Review** (usually a day or
   two). **Approved; groups AD and FR; public link live:
   <https://testflight.apple.com/join/fTuqdZyM>.**
9. **Date the cut.** Builds expire after 90 days; note the date in `STATUS.md`. **Cut dated
   2026-12-16 (build 0.1.0 (1), expires around 2027-03-16) — recorded in `STATUS.md`.**

TestFlight external testing does **not** require App Store screenshots; those belong to the App
Store submission.

### If something goes wrong

| Symptom | Likely cause | Fix |
|---|---|---|
| "No signing certificate" / team missing | `Local.xcconfig` (gitignored) still holds the wrong team | update the team ID, `xcodegen generate`, rebuild |
| Wrong team in the signing list | several accounts signed in | pick the team whose `OU` matches Membership details |
| "App identifier … is not available" | the chosen string is already registered somewhere | pick another id (letters, digits and dots only), update `Signing.xcconfig`, `project.yml` and the docs that name it |
| Upload rejected for a missing agreement | ASC agreements not accepted | accept in *Agreements, Tax, and Banking* |
| Beta App Review rejection | metadata or policy mismatch | description, policy page and App Privacy answers already say "no account, no analytics, no tracking" — keep them aligned |

## 4. After the cut — repo polish, 2–3 h

1. **Screenshots — done.** Thirteen device captures are committed under `docs/screenshots/`
   (520 px wide, JPEG, 2.2 MB total) and all of them render in the README, dark theme last; the
   originals stay in the gitignored `.machine/`.
2. **README hero — done.** Status line first (with the public TestFlight link), the "Why this
   exists" paragraph (native rewrite of the Flutter Mosaic; contract-first so both clients cannot
   drift), the gallery in place; the IGDB-secret decision is recorded in `docs/publishing.md`.

## 5. Definition of done for M1

- [x] The paid team is selected in Xcode and `Local.xcconfig` (gitignored) holds its team ID.
- [x] `app.ovilaro.recreatium` is registered under the paid team and the ASC record exists.
- [x] A build installs from TestFlight on a device that is not the owner's — installed on an
      external tester's device through the public link (16 December).
- [x] `STATUS.md` says M1 shipped, with the build number and the expiry date.
- [x] README status line, layout and build steps match the repository; CI badge green.
- [x] Contract verifier and fast lane green; licences current; no team ID or private host in any
      tracked file.
- [x] The three code findings from the 11 December review (§1b) are fixed and their tests are
      green (fast lane 119; device suite 68 unit + 10 UI green on 2026-12-16).

## 6. Deferred decisions from the 12 December review — record, don't schedule

Points from the second review that are real but must not grow M1's scope (the risk table below
calls this out):

- **IGDB client secret in the binary.** The reviewer's ~40-line proxy is the right call for
  public release, not for TestFlight. At the cut, record the decision — accepted for M1, proxy
  planned before the App Store phase — as a paragraph in `docs/publishing.md`, so the
  `LICENSE-EXCEPTION` contradiction is answered in writing rather than left open.
- **README subtitle order** (status line before the vision). One-line edit; fold it into the
  §4.2 README pass after the cut.
- **Masonry performance at 500+ items.** Already scheduled as the IOS9 Instruments pass; noted
  in the review so it is not lost.
- **Two test frameworks in one repo** (Swift Testing in MosaicCore, XCTest in the app target).
  Cosmetic drift; either unify or write the reason down — decide during IOS9, not now.

## Risks and how the plan absorbs them

| Risk | Mitigation |
|---|---|
| Several teams signed in | select by team ID (`OU`), not by name; the certificate check in the machine note catches a mix-up |
| Chosen id collides with another team | App IDs are global; if `app.ovilaro.recreatium` is taken, rename once in `Signing.xcconfig`, `project.yml`, the logger subsystems and the docs |
| A modest machine makes the simulator painful | visual pass and screenshots on a physical device; fast lane stays the routine gate |
| Beta App Review rejects the build | description, privacy page and App Privacy answers already say "no account, no analytics, no tracking" — keep them in step |
| Scope creep before shipping | M1 is IOS0a–IOS8a; Android (AND0), sync (SER1) and IOS8b do not block it |
