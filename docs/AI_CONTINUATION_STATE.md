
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


## Checkpoint 236 — exact-source continuation, 2026-12-27

- Current main SHA: `847fdea848527ff43f7f9ad488f9f007a0d57523`.
- PR #2224 merged as `29866034756cb74826e1e3a641d170cbd5e2a975`; it adds a backward-compatible injectable clock to `RecordMedicationConsumption`. Omitted `actualTakenAt` now uses `clock()`; explicit actual timestamps remain authoritative. Two regression tests cover both branches.
- PR #2224 exact head `71dd649f54435931f8cf15f2d71066ec0cf5cd56`: CI `52008609515` SUCCESS (576 Flutter tests, Analyze, formatter, Recovery Controller); UI Evidence `52008609595` SUCCESS; Android Build `52008609586` SUCCESS; Smoke/Recovery `160810139520` SUCCESS; Release Readiness, Release Draft and Release Approval SUCCESS.
- PR #2224 release candidate artifact `17936036602`; APK SHA-256 `cadb0c68bfc8e2cc862ebcc9715193e518dcd956526814f03cd1d72a66347a57`; 58,541,055 bytes; `debuggable=false`; debug-key signed, not production-signed. SHA-256 was independently recomputed from the downloaded APK and matched the manifest.
- PR #2224 smoke evidence artifact `17935449757`, result artifact `17935474758`. RESULT.txt confirms install, launch, recovery, startup, storage marker, SQLite integrity, foreign-key check, migration marker, legacy JSON non-reactivation and cleanup all passed. Extracted database independently passed `PRAGMA integrity_check = ok`; `PRAGMA foreign_key_check` returned no rows; tables include `timeline_items` and `medication_daily_times`.
- PR #2220 merged as `847fdea848527ff43f7f9ad488f9f007a0d57523`. It completes the contextual detail date shortcuts by reusing `YadNegarTemporalEngine`: yesterday, today, tomorrow, day-after-tomorrow, configured week-end, next configured week start; it preserves date-only/time semantics and prior time, while keeping the established `هفته بعد` as exactly +7 calendar days. No new picker, date engine, detail page, floating menu, or data model was introduced.
- PR #2220 exact head `5b2da8c0a304aa8fd8f71b37268032a4d96dbb98`: CI `52001307940` SUCCESS (575 Flutter tests, Analyze, formatter, Recovery Controller); UI Evidence `52001307939` SUCCESS; Android Build `52001307963` SUCCESS across build, smoke/recovery, readiness, draft and approval.
- Post-merge main on intermediate SHA `29866034756cb74826e1e3a641d170cbd5e2a975`: CI `52010660508` SUCCESS (576 tests), UI Evidence `52010662420` SUCCESS; Android Build `52010664622` all jobs SUCCESS, including Smoke/Recovery, Release Readiness, Release Draft and Release Approval. This intermediate proof is not a substitute for the combined final SHA below.
- Combined final main SHA `847fdea848527ff43f7f9ad488f9f007a0d57523`: CI `52011491031` SUCCESS (577 Flutter tests, Analyze, formatter, Recovery Controller); UI Evidence `52011491051` SUCCESS; Autonomous Factory Status `52011493652` SUCCESS.
- Combined-SHA Android Build `52011491191` was IN PROGRESS at Checkpoint 236 capture; job `160814698765` had passed Full debug build and was running Android widget date-parser unit tests. Do not claim final combined Android success until this run, its smoke/recovery and subsequent release evidence complete. Do not cancel this run.
- No active or queued workflow was cancelled. Other relevant active run at capture: none confirmed beyond combined-SHA Android Build; recheck live Actions before continuing.
- Reuse-first audit: four-pattern detail foundations (#1972/#2108) and typed date/time foundations (#2117 plus consumer migrations) are already implemented and merged. Active app code uses typed Cancelled/Cleared/DateOnly/DateTimeWithTime outcomes; nullable compatibility adapters remain only at declarations/tests. Do not rebuild these foundations.
- SQLite remains the only operational source of truth. JSON remains limited to legacy import and interchange/export compatibility; no storage/schema/migration change was introduced by #2224 or #2220.
- Production release is NOT claimed: candidate is debug-key signed and not production-signed. No signing identity was fabricated or bypassed; no public tag, GitHub Release or store publication was created. Physical-device owner acceptance, real notification lifecycle and real-use backup/restore remain open.
- Next: monitor combined SHA `847fdea848527ff43f7f9ad488f9f007a0d57523` Android Build `52011491191` through widget tests, release-mode candidate, provenance, Smoke/Recovery, Readiness, Draft and Approval; inspect the combined-SHA SQLite evidence; then update this checkpoint with terminal results. Continue only with source-audited uncovered defects; do not duplicate existing picker/detail foundations.


## Checkpoint 236 addendum — 2026-12-27
- Combined main SHA `847fdea848527ff43f7f9ad488f9f007a0d57523` Android Build `52011491191`, Smoke/Recovery, Readiness, Draft and Approval all SUCCESS. Candidate APK SHA-256 `689f70081dd78c489f5c9699f94b37899909633b8ce4e26784c4dd2ffd79e05e`, 58,541,055 bytes, non-debuggable, debug-key signed and not production-signed. Manifest and independently computed APK hash match.
- Combined smoke evidence artifact `17937541967`, result `17937686169`: install/launch/recovery/startup/storage marker/SQLite integrity/foreign keys/migration marker/legacy JSON non-reactivation/cleanup all PASS. SQLite independently integrity `ok`, foreign-key check empty.
- PR #2226 centralizes shared picker radii through existing `YadNegarRadii` tokens and adds three regression tests. Exact head `86a23d1a9b9bda42eaf23f6c6adecf0df738526f`; CI `52016473065` SUCCESS with 580 Flutter tests; UI Evidence `52016473079` SUCCESS; Android Build `52016473018` still IN PROGRESS at capture. Do not merge until exact-head Android/smoke/release gates pass.
- No active workflow cancelled. Older runs remain active/queued; continue monitoring.
- Direct wall-clock source audit found no remaining direct reads in active date/time arithmetic, pickers or medication consumption. Remaining uses are injected defaults/wiring, ID generation and temporary PDF filename generation. Timezone retry/reconciliation path is already present.
