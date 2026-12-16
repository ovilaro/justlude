# AGENTS.md

Guidance for AI agents and humans working in this repository. Read this first, then the
document that owns the area you are touching.

## 1. What this repository is

One monorepo for the native Recreatium clients and their sync service:

```
ios/      SwiftUI app + MosaicCore Swift package (GRDB, URLSession, sync)
android/  Jetpack Compose app (Hilt, Retrofit, Room)
server/   sync API (TypeScript, Fastify, Zod, Postgres)
shared/   the contract: OpenAPI, SQL schema, payload schema, fixtures
site/     GitHub Pages: landing page and privacy policy
assets/   source art: icon masters, category glyphs and backgrounds
tools/    local helpers: icon-kit (guides, size sheets, AppIcon fallback builder)
docs/     architecture, STATUS, plans, parity, QA, publishing
```

Phase IDs: `IOS*` iOS client, `AND*` Android client, `SER*` sync service, `M*` product milestones.

Current state: **IOS0a–IOS8a are done** — contract artefacts, iOS scaffold, models/payload, the
GRDB store, the network layer, the app shell, the collection feature (masonry shelf, sort, filters,
empty states), search (debounce, cancellation, scopes, paging, add/remove), detail
(pending/failed/retry/complete states, status changes, share, delete) and Settings /
About / export-import (the §6 file through `fileExporter`, strict all-or-nothing replace-on-import,
acknowledgement and privacy screens) — and the **M1 QA rounds 1–3** fixes in [`docs/qa/`](docs/qa/)
are in (round 3 reversed the UIKit shell: the bar is always visible and a status change pops the
detail), along with the 2026-12-15 design QA pass on the app icon and category ribbons (four
fixed items; see [`docs/icon-history.md`](docs/icon-history.md)) and **round 4, whose two items
are fixed** — book covers prefer Open Library cover IDs over the OLID redirect, and a status
change pops the detail and selects the new status tab. The three code findings from the 11
December review are fixed too, and **round 5** is closed as well (a status change does nothing
automatic — the detail stays open and the user picks the new tab — book covers are cached on
disk, and the shared text uses blank-line blocks with the year beside the title). **M1 shipped** on
2026-12-16 as a public TestFlight beta: **0.1.0 (1)**, join at
<https://testflight.apple.com/join/fTuqdZyM>, expires around 2027-03-16; the cut is written up in
[`docs/m1-testflight-cut.md`](docs/m1-testflight-cut.md). The next task is **M2 — live sync**:
**SER1** (sync-service scaffold) through SER3, then **IOS10**; **AND0** (Android) can run in
parallel. The app was renamed **Recreatium** (bundle id `app.ovilaro.recreatium`) on 2026-12-15
(committed 2026-12-16), replacing JustLude; nothing had shipped before the beta.
**IOS8 is split**: IOS8a closed M1 (shipped to TestFlight); IOS8b (danger zone, sync settings
polish, accessibility) comes after IOS10. The Android app and the sync service have not started
(`AND0` can start in parallel with M2).
[`docs/STATUS.md`](docs/STATUS.md) is the authority for the current phase and next action; keep
this summary in step with it. Do not assume a file exists because a plan names it.

iOS work requires macOS; `android/` and `server/` are cross-platform. The repository is
LF-normalised (`.gitattributes`) because it is edited from both macOS and Windows.

**Behavioural reference.** The original Flutter app lives at `../mosaic` (AGPL-3.0, a sibling
checkout). Its behaviour is the source of truth for flows, copy and data semantics, **except** for
the 27 defects listed in `docs/parity.md`, which must not be reproduced. Do not modify that project
from this one.

## 2. Source of truth, in order

1. `docs/data-contract.md` — payload envelope, DDL, deterministic ids, merge rules, export.
   **It wins over all other documents for data questions.**
2. `docs/sync-service.md` — protocol, crypto, accounts, pairing, quotas, deployment.
3. `docs/parity.md` — the 27 Flutter defects that must **not** be reproduced; each row names
   the phase that must test it.
4. `docs/ios-plan.md`, `docs/android-plan.md`, `docs/server-plan.md` — build order, files,
   acceptance gates, tests.
5. `docs/architecture.md` — system shape, ADRs, non-goals.
6. `docs/licenses.md` — every third-party component, its licence and where it is included.
7. `docs/publishing.md` — what may never enter the repository.
8. `docs/qa/` — dated hands-on QA rounds, one file per platform and pass: what was found,
   the options, the decision and what shipped. It is not authority for behaviour; it records
   **why** a UI decision was made, and its `Final solution` entries must match the code.

**Read `docs/STATUS.md` first**: it says where the project is and what the next action is.

If code and docs disagree, stop and fix the wrong one **in the same change**. A silent divergence
is worse than a missing feature.

## 3. Hard rules

- **Never commit secrets.** `.env` is gitignored; only `.env.example` is tracked. Never print a key
  in logs, tests, fixtures or error messages.
- **Write for a public repository.** No *private ops* hostnames or IPs, hardware models, provider
  accounts, SSH details or absolute paths; a public product URL (the Pages site, the source repo,
  the hosted privacy policy) is fine. Ops facts live in a private note — see `docs/publishing.md`.
  The only exception is the gitignored `.machine/<hostname>.md`.
- **Signing is machine-local.** A team ID and provisioning profile belong in the gitignored
  `ios/Local.xcconfig`, never in `project.yml`, a commit or a log.
- **Keep `README.md` and `AGENTS.md` honest.** Whenever a change alters what exists, what is next,
  or how something is built, update the README status line and every affected section **and** this
  file's “Current state” paragraph, ownership table and command examples in the same change. A
  stale status line is a bug, not documentation debt.
- **Keep the repository's public face honest too.** The GitHub description and website field
  describe what exists, not the plan. When a phase starts or ships something the one-liner does
  not mention — Android, the sync service, TestFlight or the App Store, another rename — update
  them in the same change, proposing the wording to the owner (repo settings are owner-only).
  The check any agent can run from any machine:
  `curl -s https://api.github.com/repos/ovilaro/recreatium` and compare `description` and `homepage`
  with the README status lines and this file; if they disagree, the description is stale.
- **Track third-party licences.** Every dependency, bundled asset or infrastructure component
  updates `docs/licenses.md` (component, version, licence, where it is included) in the same
  change. Runtime components ship their licence text; nothing incompatible with AGPL-3.0
  distribution is added.
- **Never edit generated files:** `ios/Mosaic.xcodeproj`, `ios/Mosaic/Info.plist`,
  `ios/Mosaic/Generated/Secrets.swift`, Room schemas under `android/**/schemas`, generated OpenAPI
  (`shared/openapi.yaml` — edit the Zod schemas instead), `Package.resolved` (regenerate, don't
  hand-edit).
- **No git history mutation** (`add`, `commit`, `amend`, `push`, `rebase`) unless the user asks in
  that request.
- **Contract-first.** A change to `shared/` requires: the doc, the fixtures, and passing tests in
  every client affected, in one change.
- **No server-side plaintext.** The service never decrypts, logs or inspects item content. Any
  feature requiring it is a design change, not an implementation detail.
- **No accounts with credentials.** Anonymous accounts only: account UUID + sync key. No email,
  password, OAuth or device list.
- **No force-unwraps / `!!` / `as!` on API data.** Malformed payloads render a fallback, not a crash.
- **No ORM** on the server. SQL stays visible in `server/src/db/`.

## 4. Ownership and parallel work

The repository supports several agents working at once, but only with strict file ownership.

| Area | Owner |
|---|---|
| `shared/**`, `docs/**`, `site/**`, `README.md`, `AGENTS.md`, `.github/**`, root config | orchestrator only |
| `server/**` | server tasks SER1–SER9 |
| `android/**` | Android tasks AND0–AND9 |
| `ios/**` | iOS phases IOS0a–IOS11 |

- **Never two agents in the same file.**
- A subagent touches only its own tree; cross-tree changes go through the orchestrator.
- Migrations, version catalogs and project specs (`ios/project.yml`, `gradle/libs.versions.toml`)
  are owned by the phase that creates them; later phases add, never rewrite.

## 5. Commands

Not all of these exist yet — they are the contract each scaffold phase must satisfy.

```bash
# Contract (stdlib only; no toolchain needed)
python3 shared/scripts/verify_contract.py

# iOS (secrets first: XcodeGen only indexes files that exist)
(cd ios && ./scripts/generate-secrets.sh && xcodegen generate)
swift test --package-path ios/Packages/MosaicCore     # fast lane, macOS, no simulator
xcodebuild -project ios/Mosaic.xcodeproj -scheme Mosaic \
  -destination 'platform=iOS Simulator,name=iPhone 16e' build

# Android
(cd android && ./gradlew :app:assembleDebug && ./gradlew testDebugUnitTest :app:lintDebug)

# Server
(cd server && pnpm install && pnpm typecheck && pnpm lint && pnpm test && pnpm migrate && pnpm dev)
```

**Server work targets the private dev host** over an SSH tunnel (`docs/server-plan.md` §4.1):
Postgres and the API run there, laptops edit and test. Docker on a laptop is optional; Node 22 +
pnpm are not. Never expose the dev database and never put production data on the dev host.

**Machine state is per-machine and gitignored.** Before the first build on a computer, read
`.machine/<hostname>.md`; if it does not exist, create it from
[`docs/machine-setup.example.md`](docs/machine-setup.example.md). It records installed tool
versions, SDK paths and known breakages — absolute paths are acceptable there and **only** there.
Never commit it, never quote it in `docs/`, code, tests or commit messages.

## 6. Conventions

**Swift / iOS**

- Swift 6 language mode, strict concurrency, warnings as errors.
- `MosaicCore` must not import SwiftUI or UIKit — it builds and tests on macOS.
- Screens are SwiftUI. The root shell is a `TabView` with one `NavigationStack` per status tab
  and an always-visible tab bar (round 3, option c); the detail is a push inside the tab's stack
  (not a modal). A status change does nothing automatic (round 5 #1, ADR 0025): the detail stays
  open and the user goes back to find the item gone from the old shelf and picks the new tab.
- Value types for domain models; one actor owns the database; view models are `@MainActor
  @Observable`.
- System controls, Liquid Glass on chrome only. No Material look-alikes (ADR 0002, 0019).
- Enums use the Flutter raw values (`notStarted`, `game`, …).

**Kotlin / Android**

- Compose only; Material 3 **Expressive**; brand palette with an opt-in Material You toggle.
- `:core:model` has no Android imports; `:app` has no SQL and no HTTP.
- Hilt for DI, Retrofit + OkHttp for HTTP, Room for storage, Coil for images.
- No `TypeConverter` for core columns; user-visible strings in `strings.xml`.
- Metadata order is `List<Pair<String, String>>`, never `Map`.

**TypeScript / server**

- `strict`, no `any` outside fixtures, Zod for every boundary.
- Plain SQL in `src/db/*`; transactions for multi-row writes; `SELECT … FOR UPDATE` for `rev`.
- `pino` only; never `console.log`; never log keys, `pairId` or ciphertext.

**Cross-cutting**

- Conflict resolution uses **server `rev`**, never device clocks: a dirty local row meeting a
  newer remote row queues for a user decision (`docs/data-contract.md` §5.1); nothing is
  auto-resolved.
- `updated_at` is sync metadata; `modified_at` is user-facing.
- Every write that changes content also updates `updated_at` and recomputes the `display` snapshot.
- Deterministic ids: `UUIDv5(namespace, "<category>:<apiId>")` (`data-contract.md` §3).
- App IDs: `app.ovilaro.recreatium` on both stores; the same string is valid as an iOS bundle id and
  an Android application id, and the test bundles add `.tests`/`.uitests`.

## 7. Testing bar

- Every logic-bearing change ships with tests; “trivial” is not an exemption for merge, crypto,
  quota, parsing or id code.
- The shared fixtures are the contract: `shared/fixtures/{identity,api,merge}` must be executed by
  both clients, not copied. `MosaicCore` tests read them directly through a `#filePath` walk-up.
- In your summary, name the commands you ran and their result. Never claim a test passed without
  running it.

## 8. Known traps

- A conflict is a queue, not a merge: a dirty row meeting a newer remote row goes to the user
  (`docs/data-contract.md` §5.1). Auto-merging it is a bug.
- The 27 Flutter defects that must not be reintroduced: `docs/parity.md` (canonical for both
  clients; each row names the phase that must test it).
- JSON shapes that break naive parsers (object-or-string, mixed arrays, absent arrays):
  `docs/android-plan.md` §6.2 and `docs/ios-plan.md` §10.
- Room cannot express a partial index; the full unique index on `(category, api_id)` is correct
  because ids are deterministic (`docs/android-plan.md` §5.1).
- Rotation must re-encrypt the item set atomically; a hash swap alone bricks the data
  (`docs/sync-service.md` §3.2).

## 9. Definition of done for any change

- [ ] The owning document is updated if behaviour, schema, protocol or a decision changed.
- [ ] Fixtures and tests updated together; all affected suites green.
- [ ] No secret, hostname or absolute path added.
- [ ] No generated file edited by hand.
- [ ] `README.md` and `AGENTS.md` match the repository — status/current state, layout, commands and
      claims — not the plan; both updated if the change altered what exists, what is next, or how
      it is built.
- [ ] The GitHub description and website field still describe what exists (§3 has the rule and
      the one-command check).
- [ ] `docs/licenses.md` updated for every new dependency or bundled asset, with a compatible
      licence and where it is included.
- [ ] A hands-on device pass records its findings as a dated round in `docs/qa/` — symptom,
      diagnosis, options, decision — and flips the row to `fixed (<commit>)` with the final
      solution when the code lands. Defects inherited from Flutter go in `parity.md` instead.
- [ ] The phase ends with a learning note in `docs/learning/<PHASE>.md` (for example `IOS1.md`,
      `AND0.md`, `SER1.md`): the concepts covered plus one exercise. The exercise tables are
      `docs/ios-plan.md` §11.0, `docs/android-plan.md` §13 and `docs/server-plan.md` §13.
