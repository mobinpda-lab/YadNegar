# YadNegar — Live AI Handoff

**Source of truth:** GitHub live `main` plus exact-SHA workflow evidence.  
**Repository:** `mobinpda-lab/YadNegar`  
**Product:** YadNegar Full only.  
**Last handoff refresh:** 2026-12-27.
**Latest checkpoint:** 237.
**Exact current main SHA:** `1b048f33d7308dfc389414bc82a86f0ed7f5b3d8`.

## Continue from
1. Read `docs/AI_CONTINUATION_STATE.md`.
2. Read the latest numbered Checkpoint; current documentation continuation is Checkpoint 237.
3. Preserve the approved topic-detail redesign `YN-UI-DETAIL-REDESIGN-1405-10-04` and its conceptual mockup.
4. Read `docs/product/YADNEGAR_FOUR_PATTERN_DETAIL_VIEW_STANDARD_FA.md` for the owner-approved four-pattern supplement.
5. Fresh-audit live main, open PRs, exact heads and checks before acting. Historical statuses are not current proof.

## Four-pattern detail contract
- Single-Column Focus Detail View: preserve the approved single-column page composition.
- Actionable Linear List: use RTL actionable rows with at least 48×48 dp targets.
- Contextual Quick Presets: offer only persisted supported choices; custom date/time routes to the shared Jalali calendar and 24-hour time picker.
- Floating Action Pattern: reuse the shared floating menu/card system; do not create duplicate menu systems or duplicate primary actions.
- Integrate these patterns into the existing approved mockup. Do not redesign the page from zero.

## Product/data invariants
- SQLite is the sole durable operational source of truth; JSON is not a parallel operational store.
- One canonical subject root and child events in one unified Timeline.
- Every follow-up and medication consumption is an independent event with stable identity.
- Medication primary action: `مصرف کردم`; ordinary follow-up is not a medication-consumption event.
- Planned and actual medication times remain independent; first actual consumption anchors the schedule.
- Preserve Jalali date/time, reminder scheduling, existing data, migrations, edit/delete isolation and all current features.
- Full-only; never reintroduce Simple.

## Current known related work
- PR #2108 is MERGED at main SHA `fd6e415673fffac68bbfa8dbfb74b16adbb22b6a`; it integrates the current four-pattern detail actions, shared floating menu/long-press entry points, date presets and date-time selection contract.
- PR #2115 is MERGED at main SHA `c97578536f65b7d80af31c01e8205919cf11bd42`; it fixes the Android smoke test's transient adb-root reconnect and adds regression coverage.
- PR #2045 is CLOSED / NOT MERGED; do not treat its old head or status as active. Its relevant selected changes were integrated through the later canonical detail integration; compare live main before reusing anything.
- PRs #2060 and #2061 are CLOSED / MERGED; their typed date/time selection and Persian minute formatter/calendar improvements are part of the current main history.
- Read `docs/checkpoints/CHECKPOINT_227_2026-12-26.md` for exact SHA test results, artifacts and current blockers.

## Execution rules
- Root cause → minimal source/test change → exact-SHA tests → inspect logs/artifacts → merge only after required gates → post-main proof → Checkpoint.
- Never cancel active tests, weaken assertions or transfer evidence across SHAs.
- Documentation-only commits are not product progress.
- Preserve owner decisions; distinguish APPROVED, IMPLEMENTED and VERIFIED.
- Physical-device installation, real notification lifecycle, real-use backup/restore and owner acceptance remain separate gates.
- Production signing must remain fail-closed; no debug-key public release.

## Latest continuation — Checkpoint 227

- Verified product-code main SHA: `c97578536f65b7d80af31c01e8205919cf11bd42`.
- Checkpoint: `docs/checkpoints/CHECKPOINT_227_2026-12-26.md`.
- PR #2115 root-caused the post-merge Android smoke failure: adb root briefly disconnected adbd and the helper exited under set -e before seeding or launching the app. The fix waits for device reconnection and verifies the actual root UID; the regression test simulates the transient `closed` response.
- PR #2115 exact head `6b161ac78a1077a3b98e13ae1c67b739ff77ec41`: CI 551 Flutter tests, Android build, smoke/recovery, SQLite integrity and release readiness all passed.
- Post-merge main SHA `c97578536f65b7d80af31c01e8205919cf11bd42`: CI 551 tests, UI Evidence, Autonomous Factory, Android Build, Smoke/Recovery, Release Readiness, Release Draft and Release Approval workflows passed.
- Independent emulator SQLite check on exact main SHA: integrity_check=ok; foreign_key_check empty; migration marker complete; seeded record preserved.
- Candidate APK SHA-256 `05043ad32bcd7b6f42b554a7e1bf685c2d973a416b2744f9ec732a640d09b066`, 58,489,831 bytes, release-mode, debuggable=false, but signed with debug key.
- Production Signing workflow is BLOCKED/FAILED because required owner-controlled signing secrets are absent. No key was fabricated, no guard bypassed, and no release/tag/publication mutation occurred.
- SQLite remains the sole operational durable data source. Legacy JSON is not reactivated as a parallel store.
- Pending: physical-device acceptance, real notification lifecycle, complete review of all date/time callsites and four-pattern detail coverage. Never claim these as VERIFIED until tested.
- Never cancel active tests, weaken assertions, or transfer evidence across SHAs. Keep production signing fail-closed.


---

## Latest verified continuation — 2026-12-27 / Checkpoint 237 update

PR #2320, #2317 and #2323 are now merged. Current main is `1b048f33d7308dfc389414bc82a86f0ed7f5b3d8`.

- #2320: global effective-time Home ordering with `createdAt` final fallback; exact PR-head 599 tests and all PR gates passed.
- #2317: category/tag selector loading/error/retry; exact PR-head 601 tests and all PR gates passed.
- #2323: central radius token `featuredControl=18` and shared date/time radius migration; exact PR-head 599 tests, UI and Android passed.
- Current-main CI `52090292183`: SUCCESS, 601 tests. UI Evidence `52090292178`: SUCCESS. Android Build `52090292212`: still running at release-mode candidate build.

Remaining code work:
- Home taxonomy/project load errors and project metadata failures in detail/project management are still silently swallowed.
- Add a real widget-to-SQLite integration test. Existing Add Entry file integration is use-case-level JSON coverage, not runtime UI-to-SQLite proof.
- Finish only the remaining radius consumers; do not redo PR #2323.
- Verify week-start propagation, timezone/clock-change behavior and accessibility.

Timezone decision remains unresolved between fixed `Asia/Tehran` and device-local behavior; do not change scheduling or persisted timestamps until the owner clarifies.

Device acceptance (#560/#1448), seven-day personal-beta observation and owner UX review remain outstanding. Public production signing is a separate owner-controlled gate and must not be bypassed.
