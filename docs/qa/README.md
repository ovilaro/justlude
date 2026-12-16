# QA rounds

Hands-on testing, one file per round, newest first. A round records what was found, the
diagnosis, the options considered, the decision and — once implemented — what actually
shipped. Proposals are never rewritten after the fact: if a decision is reversed, the entry
says why.

- **Owner-driven.** Every issue was found by the repository owner using the app, not by an
  automated scan. Automated coverage lives in the test suites; these rounds are for what only
  a human notices.
- **Two kinds of pass.** *Feature* rounds exercise an app build and the flows in it; *design QA*
  passes review a look or a piece of artwork (the app icon, a ribbon) that has no feature to
  test. A design pass is its own file and does not consume the open feature round.
- **One open round.** The newest feature round collects findings until the owner's review of the
  previous one is finished; a previous file is not reopened.
- **Not for parity defects.** Any behaviour inherited from the original Flutter app belongs in
  [`parity.md`](../parity.md).
- **One platform per file.** iOS, Android and the sync service each get their own rounds.
- **Public-repo hygiene.** No device model, UDID, hostname or absolute path; "physical
  iPhone" and the OS version are enough.
- **A decision that changes a plan** updates the owning document in the same change: a UI
  decision edits `ios-plan.md`/`android-plan.md`, a data decision edits `data-contract.md`,
  and `STATUS.md`, `README.md` and `AGENTS.md` follow if the current state moved.

## Rounds

| Round | Type | Platform | Date | Milestone | Base commit | Issues | Status |
|---|---|---|---|---|---|---|---|
| [iOS round 5](ios-2026-12-16-m1-round-5.md) | Feature | iOS | 2026-12-16 | M1 (IOS0a–IOS8a) | `2f2ea2a` | 3 | 2 fixed (`6cf0798`), 1 wontfix |
| [Icon and ribbons](ios-2026-12-15-icon-and-ribbons.md) | Design QA | iOS | 2026-12-15 | M1 (IOS0a–IOS8a) | `7be5894` | 4 | 4 fixed |
| [iOS round 4](ios-2026-12-12-m1-round-4.md) | Feature | iOS | 2026-12-12 | M1 (IOS0a–IOS8a) | `a56caa8` | 2 | 1 fixed, 1 wontfix (reverted) |
| [iOS round 3](ios-2026-12-12-m1-round-3.md) | Feature | iOS | 2026-12-12 | M1 (IOS0a–IOS8a) | `fd4fe40` | 2 | 2 fixed |
| [iOS round 2](ios-2026-12-11-m1-round-2.md) | Feature | iOS | 2026-12-11 | M1 (IOS0a–IOS8a) | `19e29e2` | 4 | 4 fixed |
| [iOS round 1](ios-2026-12-11-m1-round-1.md) | Feature | iOS | 2026-12-11 | M1 (IOS0a–IOS7) | `da470c0` | 8 | 8 fixed |

## File naming

Feature rounds: `<platform>-<date>-<milestone>-round-<n>.md`, for example
`ios-2026-12-11-m1-round-1.md` or `android-2027-02-04-m1-round-2.md`. Design QA passes:
`<platform>-<date>-<slug>.md`, for example `ios-2026-12-15-icon-and-ribbons.md`. The date is the
day the pass happened, not the day it was written. The newest pass goes at the top of the table.

## Anatomy of a round

1. A one-line header: platform, milestone, base commit, issue count and status counts.
2. A summary table: number, area, symptom, decision, status.
3. One section per issue: **Symptom**, **Diagnosis** (file and line), **Options** (a table with
   trade-offs), **Proposed solution**, **Final solution**. A design QA pass has no feature behind
   it, so it omits **Proposed solution** and records Symptom, Diagnosis, Options and Final
   solution.
4. Nothing else — no backlog, no wish list, no code.

## How a round is closed

1. The code, its tests and the owning sentence in the plan change in one commit.
2. The entry flips to `fixed (<commit>)` and **Final solution** names what actually shipped,
   including anything that differed from the proposal. Update the header counts and the index
   row in the same edit.
3. If a decision is reversed, the entry records why — the proposal is not rewritten.
4. Test counts move in `README.md`, `AGENTS.md` and `docs/STATUS.md`.
