
# YadNegar — Live Continuation State

Last verified: 2026-12-26  
Repository: mobinpda-lab/YadNegar  
Branch: main  
Exact main SHA: 77b2892c03d78a7f0da87715421d4d7f3d1f1f32  
Product scope: Full-only

## Execution contract
GitHub live main and exact-SHA workflow evidence are authoritative. Required chain:
Root cause → minimal code/test correction → exact-SHA tests → inspect logs/artifacts → merge after gates → post-main proof → checkpoint.

- Never cancel an active test run.
- Never remove/weaken valid assertions.
- Do not infer success from a different SHA.
- Documentation-only commits are not product progress.
- Reuse canonical Timeline, repository, reminder/scheduler, search and backup foundations; no parallel stores/engines.
- No active Simple product path; historical Git records are archival only.

## Latest security correction — PR #1811
- Root cause: Android manifest did not explicitly define backup rules; default Auto Backup behavior had no YadNegar-specific E2E requirement for personal/medication data.
- Fix: explicit legacy and Android 12+ rules. Cloud backup requires client-side/E2E encryption; D2D transfer is explicitly allow-listed for app-private files, databases and shared preferences.
- Regression: .github/scripts/test-android-backup-policy.py wired into existing Android Build workflow.
- PR head 140a4fd6eefdaa8285730086e9cf0d98fa1880b7; merged main 75d1669b7c01315a0f9787715dd1c08c61c2cb20.
- Exact PR CI 51424268046: 518 tests, Analyze and Recovery Controller passed; UI Evidence 51424267920 passed; Android full chain 51424267910 passed.
- Post-main current SHA: CI 51427403252 passed (518 tests, Analyze, Recovery Controller); UI Evidence 51427403341 passed; Android full chain 51427403189 passed all five jobs.
- Post-main candidate artifact 17703328406; APK SHA-256 5fd9914d8fb088c16cc720290436bef873313c3aea687f80e626659f020252db; 57,719,175 bytes. Independent checksum matched.
- Smoke/recovery: install, launch, recovery, storage marker preservation and staging cleanup passed.
- Release readiness is candidate-ready / production-release-blocked. No public release or tag created.

## Prior merged fixes and quality controls
- PR #1806: canonical amount parser now accepts Arabic-Indic numerals in medication history edit; regression uses ٢٫٥. See Checkpoint 210.
- PR #1807: changed-Dart-file formatter gate added to existing CI. Baseline formatting drift: 139/165 Dart files (48 lib, 90 test, 1 tool); 26 clean. Pay down incrementally; don't mass-format unrelated files.
- CI: 518 Flutter tests; Analyze; credential leakage guard; OSV dependency scan; changed-Dart formatter gate.
- Existing encrypted backup Argon2id parameters (19 MiB, t=2, p=1) align with OWASP recommended minimum; AES-256-GCM with fresh salt/nonce and authenticated data. This is not a formal certification.

## Product architecture invariants
- One canonical subject root and child events in one shared Timeline.
- Canonical operational persistence: TimelineItem / SqliteTimelineRepository in `yadnegar.sqlite3`; SQLite is the sole durable operational source of truth.
- `JsonFileTimelineRepository` is retained only for legacy JSON import and JSON snapshot/interchange validation/export compatibility; it must not be wired as a parallel operational store.
- Each medication consumption is an independent Timeline event with stable identity; no parallel medication store/repository/scheduler.
- Scheduled/planned time and actual consumption time remain independent.
- Schedule modes: floating-from-last, fixed-from-first, daily-times.
- First actual consumption anchors schedule; setup-only plan must not classify first actual event early/late.
- Editing consumption updates stable event; it must not append duplicate or mutate siblings.
- One active reminder drives notifications; history events never schedule independent notifications.
- Persian/Jalali date handling and 24-hour analog clock: outer 1–12, inner 13–23 and 00.
- Date/time standardization applies only where date/time is displayed or edited.
- Full-only.

## Current acceptance queue
1. #1506 / D-054: full medication event edit/schedule-mode/identity/sibling/atomicity/notification/backup/restart matrix and owner physical-device evidence.
2. #1448 / #560: personal-beta install and core-flow acceptance on a real Android device; record device model, Android version, candidate SHA/artifact/checksum and sanitized evidence.
3. #224: real notification delivery, permissions, cancel/reschedule, restart/reboot and restore reconciliation on physical device.
4. #19: platform Required Checks ruleset administration; don't claim enforcement until live ruleset read-back proves it.
5. #185: production signing provisioning via GitHub Secrets or approved secret manager; never expose keys/passwords or bypass fail-closed behavior.

## Standards status
- Android backup: explicit legacy client-side encryption and Android 12+ cloud E2E policy; D2D continuity retained; automated regression check passed on PR and post-main.
- OWASP Argon2id baseline aligned in encrypted backup implementation.
- ISO/IEC 25010, OWASP MASVS and WCAG conformance are not certified or claimed; continue measurable, risk-based coverage.
- Android candidate is Release-mode, debuggable=false, but debug-key signed and not production-signed.

## Next steps
1. Continue the physical-device acceptance queue; emulator proof is not device-owner proof.
2. Find the next reproducible product defect; fix root cause with focused tests on same SHA.
3. Reduce legacy formatter drift incrementally.
4. Preserve Full-only and reuse-first architecture.

## Latest verified integration — 2026-12-26
- PR #1972: shared floating interaction system and detail redesign merged.
- PR #2043: Checkpoint 224 merged; current main SHA `60dccdb00963bb94a765f630576081526bd5ece6`.
- App-source main SHA `8ff1dba0cca00df36280b854aafd7c2498d7a7cf`: CI 51853199283 passed (540 Flutter tests); UI Evidence 51853201222 passed; Android Build 51853202918 passed all jobs, including emulator install/launch and SQLite migration/recovery.
- Checkpoint PR head `83a3951b2fd909b826f1ecc6a65d0d0bde4169f6`: CI 51856240167 passed (540 Flutter tests and Recovery Controller); Android Build 51856240172 passed all five jobs, including Full release-mode candidate, emulator smoke/recovery, readiness and release-draft.
- Candidate archive artifact 17876309024; archive SHA-256 `9b735733299c66d05aaca5484b336b4eec5e369aea8bbd85d08f722c9acfee83`; debug-key signed, not production-signed.
- Release approval correctly remains `blocked-production-signing`; no tag, public release or store publication was performed.
- SQLite source audit confirmed production wiring uses one `SqliteTimelineRepository`; JSON is limited to interchange/export and legacy import/validation.
- Open acceptance: physical-device install, actual notification lifecycle, real-use backup/restore, product-owner UX acceptance and seven-day observation under #560/#1448.

Current status: product-source CI/UI/Android proof is green; Checkpoint 224 and its final evidence are integrated; SQLite remains the only operational persistence layer; physical-device and owner acceptance remain open; public production release remains blocked by production signing.

## Owner-approved four-pattern detail standard — 2026-12-26
- Owner-approved supplement: `docs/product/YADNEGAR_FOUR_PATTERN_DETAIL_VIEW_STANDARD_FA.md`.
- Canonical detail baseline remains `YN-UI-DETAIL-REDESIGN-1405-10-04` and its previously approved conceptual mockup. The four patterns must be integrated into that existing design; do not restart or replace it.
- Patterns: Single-Column Focus Detail View; Actionable Linear List; Contextual Quick Presets; Floating Action Pattern.
- This is a documentation/decision update, not a new product-code implementation. Checkpoint 224 already records the four-pattern foundations as implemented and exact-SHA verified through merged PR #1972.
- Checkpoint 225 records this decision, current baseline and open work.
- PR #2045 remains OPEN / DRAFT / UNMERGED. Its current exact head and checks must be freshly inspected before any integration decision. Do not infer branch SHA or test status from its description.
- Preserve the medication primary-action rule `مصرف کردم`; ordinary follow-up is not a medication-consumption event. Preserve explicit clear/date-only/date+time semantics and route custom next-action/reminder choices through the shared Jalali calendar and 24-hour time picker.
- Do not silently reinterpret `createdAt` as an editable start date; creation timestamp and user-editable date are different domain concepts.
- Do not duplicate merged PR #1972 work. Identify actual remaining source gaps first.
- Documentation branch: `docs/four-pattern-detail-standard-2026-12-26`, based on main `323ea84bd85895930f19d7d95b349e2e946935b7`.
- No application source, tests, workflows, dependencies, schema or persisted data changed in this documentation continuation.
- Live GitHub commit audit on 2026-12-26 confirms current main is `323ea84bd85895930f19d7d95b349e2e946935b7` (Checkpoint 224 finalization, PR #2044); this supersedes the older `60dcc...` pointer recorded in the previous state section.
- PR #2045 exact prior head `a47dd31b1b9d3471a30d0c05fbfee221cb758574` CI run `51869865488` failed 4 widget tests (538 passed) from long quick-date labels overflowing a Row at `tracked_subject_detail.dart:1356`. UI Evidence `51869865412` and Android Build `51869865425` succeeded.
- Root-cause UI fix plus a 320 dp regression test are now implemented on PR #2045 head `5e4933fe1c452ab8524c7f1814084029e02ba81e`; fresh exact-head CI/UI Evidence/Android runs `51872781156`, `51872781169`, `51872781127` are QUEUED. No verification claim for the new head.
- PR #2045's preset semantics remain open for product review: fixed 17:00/09:00 times, forcing `hasTime=true`, and changing “هفته بعد” from +7 days to next configured week-start may conflict with prior date-only/time-preservation expectations. Do not silently approve these changes.

## Live continuation after Checkpoint 226 — 2026-12-26

- Current main: `8367aa1b79626956c3c02229759ad406064f949e`.
- Checkpoint 226: `docs/checkpoints/CHECKPOINT_226_2026-12-26.md`; it supersedes older live-head references in prior historical sections.
- PR #2059 is MERGED, but documentation-only; do not count it as product-code progress.
- PR #2045 is OPEN / DRAFT / UNMERGED at `8833a4a940917d3fcafb1e689d6b4632e36cde8e`. Latest CI `51875945971`, Android Build `51875945978`, UI Evidence `51875945986` are queued.
- PR #2060 is OPEN / DRAFT / UNMERGED at `e37185cec196a7c61c1884ae279b72154f4cb129`. Latest CI `51875295877` and UI Evidence `51875295879` are queued; Android Build `51875295857` is in progress.
- PR #2061 is OPEN / DRAFT / UNMERGED at `75dcd99ac92f4f1de2a729c3ee1ed25c01fcbfa0`. Latest UI Evidence `51875867500`, CI `51875867530` and Android Build `51875867488` are queued.
- Older failures are recorded in Checkpoint 226 with their exact SHAs and root causes. Their results must not be attributed to the latest heads.
- No active or queued test has been manually cancelled. Do not cancel them.
- Typed selection outcomes distinguish Cancelled, Cleared, DateOnly and DateTimeWithTime. Keep the compatibility adapter until all consumers are migrated.
- Date-only remains explicit through `hasTime=false`; do not infer a time from midnight. Preserve prior selected time and +7-day meaning for detail date presets.
- Daily medication clock values remain integer minutes 0..1439 and now use the canonical Persian formatter at display boundaries.
- PDF date filters reuse the shared Jalali range picker and preserve inclusive full-day boundaries.
- SQLite remains the sole operational source of truth; no storage/schema/migration change was made by these PRs.
- No code PR is verified on its latest exact head; no code PR is merged; no release is authorized by incomplete evidence.
- Next: let all exact-head workflows settle, inspect logs/artifacts, fix real failures, then integrate the overlapping picker/detail changes without duplication. Post-main proof and physical-device acceptance remain required before release.


## Latest verified integration — Checkpoint 228 — 2026-12-26
- Current main: `c352bf696697e4ba0c61d47fc52f4700266f9b3f` (PR #2127, Home single-column navigation).
- PR #2127 is MERGED. Exact tested head: `7c1c1c57f79fddd1c3f4e4360e805b53513ebe7a`; main merge tree is identical: `d21f0730dcee5596f57ff2551c440a1a8db96803`.
- Exact-tree CI `51910202215`: SUCCESS, 552 Flutter tests passed, Analyze, OSV/dependency scan, formatter and Recovery Controller passed.
- Exact-tree UI Evidence `51910202231`: SUCCESS.
- Exact-tree Android Build `51910202205`: SUCCESS; Full debug identity, Android widget date parser tests, Full release candidate/provenance, emulator install/launch/storage recovery, Release Readiness, release draft and release approval gates all passed.
- Root-cause corrections: the type-filter regression now scrolls its drawer option into view before tapping; the scroll regression now pumps animation frames before awaiting animateTo completion. No valid assertions were removed/weakened.
- The PR removed Home bottom navigation and scroll-hide behavior, moved Timeline and More tools into the hamburger menu, retained the standalone add FAB and 48×48dp primary action. SQLite/schema/backup wiring unchanged.
- Checkpoint 228 records the exact SHA, root causes, exact-tree evidence and open scope. It is a handoff, not additional product progress.
- Prior PRs #2117 (typed date/time contract) and #2108 (four-pattern detail integration) remain merged; do not duplicate them.
- Next code audit: inspect remaining compatibility-picker consumers in `lib/main.dart` and `lib/features/timeline/presentation/timeline_home.dart`; establish which paths are active, then migrate only demonstrated gaps to the typed Cancelled/Cleared/DateOnly/DateTimeWithTime contract with focused regression tests.
- Continue auditing date/time display/create/edit/delete and four-pattern detail coverage across relevant screens. Keep SQLite as sole operational truth.
- Physical-device owner acceptance, real notification lifecycle, real-use backup/restore and production signing remain PENDING. No public release/store publication is claimed.
- All older workflows were left running; the previously pending run `51910029652` later completed all jobs successfully. No workflow was manually cancelled.


## Latest live continuation — Checkpoint 233 / PR #2169 — 2026-12-26

- Current main: `77b2892c03d78a7f0da87715421d4d7f3d1f1f32`; PR #2169 MERGED.
- Root-cause fix: fixed 17:00 “today later” date-time preset is now omitted once 17:00 is no longer in the future. Deterministic before/at/after-17:00 tests and a UI regression were added; no valid test was removed or weakened.
- Exact PR head `f1264687e43b70dbf4e0ca75f3aba41cb8c23372`: CI `51972893228` SUCCESS, 564 Flutter tests; UI Evidence `51972893220` SUCCESS; Android Build `51972893230` SUCCESS including widget parser and smoke/recovery.
- Post-merge main `77b2892c03d78a7f0da87715421d4d7f3d1f1f32`: CI `51974526454` SUCCESS, 564 Flutter tests; UI Evidence `51974526477` SUCCESS; Android Build `51974526354` SUCCESS; smoke/recovery `160701023775` SUCCESS; release readiness `160703285451` SUCCESS; release draft `160703563890` SUCCESS. Release approval `160704011284` was still QUEUED when checkpoint was authored; do not cancel it.
- Main candidate artifact `17922562367`: APK SHA-256 `120165646a5b348ffef546a7e0fed83ba73a60cb9c8cdf1f6048ab6c2d1bd92f`, 58,457,023 bytes, `debuggable=false`, debug-key signed and not production-signed.
- Post-main smoke result `17922703256` and evidence `17923166594`: install, launch, recovery, storage marker, SQLite integrity, foreign keys, migration marker, legacy JSON non-reactivation and cleanup all PASS. SQLite independently checked read-only: integrity `ok`, foreign-key check empty, migration marker complete.
- Readiness `17922884127`: candidate verified, production signing blocked. Release draft `17922879237`: proposed tag only; no tag, GitHub Release, store publication or production signing mutation.
- Next verified product gap: six quick date shortcuts are incomplete (yesterday, today, tomorrow, day after tomorrow, weekend, next week). Implement once through shared date logic; preserve date-only/time semantics and keep detail “week after” (+7 days) distinct from configured next-week-start. Do not rebuild existing shared picker, 24-hour clock, typed result contract or four-pattern detail foundations.
- See `docs/checkpoints/CHECKPOINT_233_2026-12-26.md` for full evidence and exact IDs.

## Latest continuation — Checkpoint 235 / PR #2213 — 2026-12-26

- PR #2213 merged as `5ffc180c483b4daa1d2fef15fb6eb7d4da571810`; exact PR head `1245b776526adca523c657abd4e86eedbfb16490`.
- Root causes fixed: elapsed metadata used success green; missed-dose used literal red; Vazirmatn 300 lacked the bundled Light font face. Central semantic tokens and official Vazirmatn UI-FD Light v33.003 are now in main.
- Exact PR-head CI `51996887141`: SUCCESS, 574 Flutter tests; Analyze, formatter and Recovery Controller passed. UI Evidence `51996887128`: SUCCESS. Android Build `51996887175`: SUCCESS across all jobs including Full APK, Android widget tests, emulator install/launch/SQLite recovery, release readiness, release draft and approval evidence.
- PR candidate APK artifact `17931173080`: SHA-256 `c8c0c341825dc2c8877b589a5dcbd68f4c0059453b8e35d2674e69cb01f59934`, 58,541,055 bytes, release-mode, `debuggable=false`, debug-key signed and not production-signed. Downloaded APK checksum independently matched its manifest.
- Post-merge main SHA `5ffc180c483b4daa1d2fef15fb6eb7d4da571810`: CI `51998386542` SUCCESS (574 tests); UI Evidence `51998386579` SUCCESS; Autonomous Factory Status `51998386614` SUCCESS.
- Post-merge Android Build `51998386678` was still running at Checkpoint 235 capture; Full Debug APK had built and uploaded, Android widget date-parser tests were active. Do not cancel and do not claim post-merge Android/recovery success until its exact-SHA run finishes.
- No duplicate foundations: four-pattern detail foundations (#1972/#2108) and typed date/time foundations (#2117 plus consumer migrations) remain merged. Current app call sites use typed selection outcomes; legacy nullable adapters are found only at declarations and tests.
- SQLite remains the sole operational persistence source. No PR #2213 schema, migration, backup or medication scheduling changes.
- Production release remains blocked pending authorized production signing. Physical-device owner acceptance, real notifications, real-use backup/restore and observation remain open.
- Checkpoint 235: `docs/checkpoints/CHECKPOINT_235_2026-12-26.md`. Its branch is `checkpoint/235-semantic-colors-vazirmatn-2026-12-26`; post-merge Android status must be appended only after inspection.



## Follow-up exact-source audit — PR #2221
- A source audit confirmed the central date picker already accepts an injectable `DateTime Function() clock`, and other timeline screens/editors follow the same injectable-clock contract. The shared Persian date-range picker was the concrete exception: its state called `DateTime.now()` directly.
- Root cause: the range picker bypassed the existing injectable clock contract, so its default visible Jalali month was tied to wall-clock time and its regression test was nondeterministic.
- Corrective code: PR #2221, branch `fix/date-range-picker-injectable-clock-2026-12-26`, head `1466bb5cf626ec4e13160b4f9395d178a0c23fd6`. Added optional backward-compatible `clock` parameter, passed it to dialog state and replaced direct wall-clock read. Updated required-end test to use fixed `2026-08-29 14:35` clock. No assertions removed, no date conversion or week-start behavior changed, no persistence/schema change.
- Exact-head CI run `52000324229`, UI Evidence `52000324249` and Android Build `52000324244` were queued/in progress at capture. Do not merge before all exact-head gates pass. No workflows were cancelled.

## Current validation snapshot — PR #2221
- Current exact head: `6c977ad915b61cf67ce1a2de0ac17a351e009aaf`.
- Current-head Recovery Controller: SUCCESS; current-head UI Evidence: SUCCESS.
- Current-head CI quality: queued; current-head Android Build: queued.
- Earlier code-only head `1466bb5cf626ec4e13160b4f9395d178a0c23fd6` CI: SUCCESS, 574 tests passed, Analyze/format/recovery passed; UI Evidence: SUCCESS. Its Android Build run remains active and must not be cancelled.
- The checkpoint branch now records exact SHA/run identifiers. Do not merge PR #2221 until all current-head required checks and Android proof complete successfully.

## PR #2221 exact-head outcome
- SHA `6c977ad915b61cf67ce1a2de0ac17a351e009aaf`: CI SUCCESS (`52000874162`): 574 Flutter tests, Analyze, formatting and Recovery Controller all passed; UI Evidence SUCCESS (`52000874297`); Android Build SUCCESS (`52000874203`, job `160780590764`, all 17 steps).
- Android Full Debug artifact `17933280435`; release-mode candidate bundle `17933029087`. These are build artifacts, not proof of production signing.
- Android Smoke/Recovery job `160786512317` is QUEUED on this exact SHA and must not be cancelled. Do not merge PR #2221 until smoke/recovery completes and SQLite recovery evidence is inspected.
- Additional source-audited gap to address after #2221 merges: `RecordMedicationConsumption.call` uses direct `DateTime.now()` when `actualTakenAt` is omitted. Add backward-compatible injectable clock + deterministic fallback-time regression test in a separate PR; do not mutate the validated #2221 head.

## 2026-12-27 continuation — exact verified state
- PR #2221 merged to main at `9cd0c85718b26aea8b2cd8035df0e2d4843da1a7`.
- Its exact PR head passed 574 Flutter tests, Analyze, formatting, Recovery Controller, UI Evidence, Android Build (17/17 steps), and Android Smoke/Recovery. Smoke evidence artifact `17933941303` was downloaded and inspected; `RESULT.txt` confirms install/launch/recovery, SQLite integrity, foreign-key check, migration marker and legacy JSON non-reactivation. Extracted SQLite file independently reports `PRAGMA integrity_check = ok`.
- Post-merge main CI `52004749538` and UI Evidence `52004751445` are SUCCESS. Post-merge Android Build `52004753334` was still in progress at capture; do not cancel it or claim success until complete.
- New source-audited gap fixed in PR #2224: `RecordMedicationConsumption.call` had direct wall-clock fallback when actualTakenAt omitted. Added optional injectable clock, preserving default compatibility and explicit timestamp precedence; added two regression tests. Current exact head `fee6193d5bb6c2a7686a7dcbae7f33e2b497b2e9`.
- PR #2224 checks at capture: CI `52005287148`, UI Evidence `52005287127`, Android Build `52005287149` all queued. No active workflow was cancelled. Merge only after exact-head quality, UI, Android and required smoke/recovery gates pass.

