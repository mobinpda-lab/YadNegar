
# YadNegar — Live Continuation State

## Latest verified main state — 2026-12-30

- Main SHA: `83d9059afca7f29324167e147e1584061b278835` (PR #2833 merge commit).
- PR #2833 is merged. SQLite schema v7 is the sole durable Timeline source and only backup/restore format; JSON repository/import/snapshot/backup/migration path is removed.
- Exact PR-head SHA `47fa0ea60979d978e2c9643937e3d768da266db9`: CI #52744184892 SUCCESS (618 tests; Tehran 7/7; Berlin 7/7); UI Evidence #52744184812 SUCCESS; Android Build #52744184915 SUCCESS including install/launch/restart and SQLite recovery.
- Post-merge main SHA `83d9059afca7f29324167e147e1584061b278835`: CI #52746675359 SUCCESS (618 tests; Tehran 7/7; Berlin 7/7); UI Evidence #52746678444 SUCCESS; Android Build #52746681054 SUCCESS including Debug APK, Android widget date parser tests, Release-mode Candidate and emulator recovery. Release-readiness, release-draft and release-approval workflow jobs all completed successfully as jobs.
- Main candidate version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`, APK SHA-256 `1af4a0d7e5406c543109ea9113358f03df8c5fe83726316346647fb478c11343`; `debuggable=false`, Debug Key signed, not production-signed. Approval artifact says `blocked-production-signing`; no tag or public release was created and no release mutation occurred.
- PR #2833 test corrections: commits `686c828...` and `47fa0ea...`; exact final head CI passed 618 tests, with no valid assertions removed or weakened.
- #2806 Grouped Action List Phase 1 remains merged; #2802 Phase 2 remains open/incomplete. Issue #2802 has been updated with current consumer inventory and assigned to `mobinpda-lab`. #454 remains open after recording the single Add Entry SQLite test; all event-type parity is not proven.
- Main ruleset `main-protection` is active for PR/deletion/non-fast-forward, but contains no required-status-check rule; #19 remains open.
- Remaining product gaps: #2802, #2775, #2727, #2706, #2701, #454. Human/security gates: #560, #1448, #185. Do not bypass production signing or claim public release.


## Owner decision superseding prior JSON compatibility notes — 2026-12-30

- SQLite is the only persistent data source and the only backup/restore format.
- The owner confirmed there is no legacy dataset or JSON migration requirement. Remove the JSON repository, startup import, JSON snapshot codec, plain JSON backup/restore, and JSON-based encrypted envelope.
- Plain backups are native `.sqlite3` database files. Password-protected backups contain the same SQLite database in an authenticated binary container.
- Validate schema version, SQLite integrity and foreign-key integrity before restore; replace data within a SQLite transaction and verify stable IDs/relationships/history after restore.
- Old JSON schema compatibility tests and fixtures are obsolete only after equivalent SQLite persistence, migration, backup and restore coverage exists.
- PR #2833 (`architecture/sqlite-only-storage-backup-2026-12-30`) is merged at main SHA `83d9059afca7f29324167e147e1584061b278835`; exact PR-head and post-main CI/UI/Android evidence passed. Production release remains blocked by the required production signature.


Last verified: 2026-12-30  
Repository: mobinpda-lab/YadNegar  
Branch: main  
Verified product-code merge SHA: 83d9059afca7f29324167e147e1584061b278835  
Checkpoint documentation PR #2943 merge SHA: d0535a5f13784d999d234bef3deb7617226858f9 (documentation-only; product source unchanged)  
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
- `JsonFileTimelineRepository` and all JSON persistence/import/export/backup/restore code are being removed; no JSON compatibility path remains in the approved architecture.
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
- SQLite-only implementation supersedes this earlier JSON-interchange allowance: one `SqliteTimelineRepository` owns persistent data and native SQLite backup/restore.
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


## Latest live continuation — 2026-12-29 (Checkpoint 258)

- Current main HEAD: `e56d263be887b1b453c9b1bde3aaec03e899a8ba`; GitHub reports the commit signature as verified/valid.
- Latest product-source merge remains PR #2710 at `df060a8e208758c16f74cb5f64f5b20051ae775a`. PR #2656 introduced the shared Grouped Action List; PR #2710 completed the follow-up editor migration. Do not repeat this work.
- Exact-main validation for current main SHA: CI run #52371204310 SUCCESS (692 Flutter + 7 Asia/Tehran + 7 Europe/Berlin tests = 706); UI Evidence #52371207106 SUCCESS; Android Build #52371209219 SUCCESS (all five jobs).
- TEST/BETA run #52390887633 SUCCESS and published prerelease [test-v0.1.0-1-e56d263](https://github.com/mobinpda-lab/YadNegar/releases/tag/test-v0.1.0-1-e56d263). It contains a Full Release-mode APK, debuggable=false, signed with the debug key, explicitly NOT production-signed. APK asset size 60,015,839 bytes; GitHub asset digest sha256:f40b92229f5012ec9e7afc910753657a595ed6aacf4abec0d36f237aab79d5d5. Release workflow verified manifest/source SHA, APK checksum, and exact-run smoke markers for release install/launch/recovery, startup, recovery, storage marker preservation and staging cleanup.
- No queued or in-progress Actions runs were present at audit; none were cancelled or stopped.
- PR #339 remains OPEN / DRAFT / UNMERGED and is not the integration route. Its head is `781b2876a717b602ea121ef93f58ed9c778e1783`; compare main...canonical-development is DIVERGED (1,534 ahead / 359 behind). Do not merge, rebase, force-push or rewrite it.
- D-056 ordinary per-task checklist (#2706) and D-055 recurring checklist template/occurrence snapshots (#2701) remain APPROVED / NOT IMPLEMENTED / NOT VERIFIED. Current `TimelineItem` has no checklist fields; SQLite schema has no checklist tables. Implement D-056 and D-055 as separate lifecycles through canonical Timeline/SQLite persistence, without parallel repositories, schedulers or histories.
- Owner's 2026-12-29 D-055 clarification is recorded in Issue #2701 comment 8165419105: accordion multi-select of outstanding items in follow-up form; only successful follow-up save completes selected items; daily occurrence changes at local midnight (IANA zone, not fixed 24h); prior completed/incomplete snapshots and follow-up history remain; launch/resume reconciliation is idempotent and missed occurrences are not silently completed or overwritten.
- Remaining implementation/acceptance gaps: D-056 then D-055; audit remaining medication registration/edit and multi-value fields (daily times/tags) for shared State-Morphing Rows; complete timing acceptance for DST gaps/overlaps, recurrence, clock/timezone changes and notification reconciliation.
- Physical-device acceptance #560 and personal beta owner acceptance/real-use observation #1448 remain OPEN. Emulator evidence does not substitute for a physical device or owner acceptance.
- Production signing #185 remains OPEN and owner-controlled. The TEST/BETA APK is debug-key signed and cannot be distributed as production. Public production release remains blocked until valid production signing and all required acceptance/security gates are met.
- Required-check governance #19 remains OPEN; platform enforcement is not claimed.
- This update is documentation-only; it does not count as product implementation progress.

## Next execution order

1. Obtain a real Flutter source-edit/test environment; the connected GitHub integration can inspect and manage GitHub resources but this execution has no working Flutter checkout/test runner. Do not mutate Dart source without being able to inspect the complete diff and run tests.
2. Implement D-056 first as a narrow main-based PR; preserve SQLite transactions, backup/restore, delete/restore and data isolation.
3. Implement D-055 separately with stable template IDs, immutable per-occurrence snapshots, local-midnight idempotent reconciliation, follow-up-to-item completion links, missed-occurrence handling and backup/restore.
4. For each code PR: root cause/design → source/test change → exact-head CI + UI Evidence + Android Build → inspect logs/artifacts → merge with expected-head SHA → post-main proof → checkpoint.
5. Complete #560 and #1448 physical-device/owner acceptance. Keep #185 production signing fail-closed and #19 ruleset enforcement explicit; no fabricated credentials, bypasses, or public release claims.


## Live continuation — 2026-12-29 (Checkpoint 259, post-#2720)

- PR #2720 merged successfully. Merge commit/main HEAD: `549116458eb5fa5db4aa2d83b37b7af62d03ae85`; GitHub commit signature verification is valid.
- PR #2720 is documentation-only. It does not represent checklist implementation or new product-source progress.
- Exact-main CI #52393718694: SUCCESS on `549116458eb5fa5db4aa2d83b37b7af62d03ae85`; UI Evidence #52393722099: SUCCESS on the same SHA; Android Build #52393724908 remains IN_PROGRESS on the same SHA. Do not claim Android success until its run concludes.
- PR-head CI #52393215671: SUCCESS on docs head `60cca25e98a8e17921f9d182d763918b6b1c8af3`; PR-head Android Build #52393215660 remains IN_PROGRESS. It was not cancelled. Main Android run #52393724908 is also still running. At the audit, queued=0 and in_progress=2.
- Fresh source audit on main confirms D-055/D-056 remain NOT IMPLEMENTED / NOT VERIFIED:
  - `TrackedSubjectType` still has only followUp, medicationReminder, note, reminder, contact, eventMeeting and idea; no recurring-checklist subject type.
  - `TimelineItem` has no generic checklist template/item/occurrence/completion/link fields.
  - `SqliteTimelineRepository.databaseVersion` is 6. Its schema has timeline_items, timeline_item_tags and medication_daily_times; no checklist template/item/occurrence relation tables. Its read/write store currently reconstructs only Timeline items, projects, categories, tags and daily medication times.
  - Follow-up editor has no outstanding-checklist multi-select and AddTimelineFollowUp has no selected checklist item contract.
- D-055 Issue #2701 and D-056 Issue #2706 remain OPEN and approved only. The D-055 owner clarification remains recorded in #2701; do not mark either feature implemented.
- Current environment was checked: neither Flutter nor Dart executable is installed; cloning the public GitHub repository from this runtime failed because github.com DNS/network resolution is unavailable. GitHub API source editing alone cannot safely replace a full Flutter development/test loop for these cross-layer schema/domain/UI changes. No source or test files were changed, and no source PR was fabricated.
- No workflow was cancelled, stopped or rerun. Keep the two existing Android Build runs active.
- PR #339 remains OPEN/DRAFT/UNMERGED and is still not an integration route.
- TEST/BETA prerelease remains the earlier debug-key signed build from `e56d263...`; it is not production-signed. Production signing #185 remains a hard gate. Physical device #560 and owner beta acceptance #1448 remain open; required-check governance #19 remains open.
- This checkpoint is documentation-only and does not count as product implementation progress.

### Next safe execution
1. Continue monitoring Android Build runs #52393724908 (main SHA) and #52393215660 (PR #2720 head); do not cancel them.
2. Provide a Flutter/Dart-capable source workspace or an authorized GitHub Codespace/runner. Then implement D-056 in a narrow main-based PR with SQLite migration, stable checklist IDs/order, atomic CRUD, restore/delete/backup tests and UI evidence.
3. Implement D-055 separately with template snapshots, daily local-IANA-midnight occurrence reconciliation, idempotent resume, missed-occurrence history, atomic follow-up completion links and edit/delete reconciliation.
4. For each source PR, require root-cause evidence, regression tests, CI + UI Evidence + Android Build on the exact same SHA, then merge with expected-head SHA and verify post-merge.
5. Complete physical-device/owner acceptance and genuine production signing before claiming personal-beta exit or public production release.

## Live continuation — 2026-12-29 (Checkpoint 260, post-#2728)

- Current `main` HEAD: `f70a8d3a0f32f876188afcec44b280c1e8d70632`; GitHub reports commit signature verified/valid.
- PR #2728 merged successfully; its final tested PR head was `7d47e7ebfa8948ba0fda3b621879035f445f65c2`. It changed only the Next Action date label and focused regression tests.
- Exact PR-head CI #52404088428: SUCCESS (quality + recovery-controller-tests); UI Evidence #52404088406: SUCCESS; Android Build #52404088381: SUCCESS (all five jobs).
- Exact post-merge main runs were found and verified: CI #52406454489 SUCCESS (quality + recovery-controller-tests); UI Evidence #52406457515 SUCCESS; Android Build #52406460494 SUCCESS (android-build, android-smoke-recovery, release-readiness, release-draft and release-approval). This supersedes Checkpoint 259's earlier statement that post-main Android proof was still pending.
- Main branch protection API currently reports `protected=true` but `protection.enabled=false`, `required_status_checks.enforcement_level=off`, and empty required contexts/checks. Issue #19 remains open; do not claim Required Checks enforcement.
- Only open PR returned by the fresh repository search is legacy PR #339. It remains OPEN / DRAFT / UNMERGED / mergeable=false, with 1,534 commits and 149 changed files; its base/head metadata is stale/diverged. It is not the integration route; do not merge/rebase/force-push it.
- Current source audit reconfirms custom recurrence #2727 is not implemented: enum is `none/daily/weekly`; SQLite schema v7 stores only the legacy enum string; Android scheduler supports native daily/weekly recurrence only; the former JSON compatibility codec is removed; custom recurrence must extend only the SQLite domain/schema and scheduler contracts. A correct fix must extend domain, edit/add use cases, SQLite migration, scheduler and exact regression tests; no JSON import/export/backup path may be reintroduced.
- D-056 #2706 remains APPROVED / NOT IMPLEMENTED / NOT VERIFIED. D-055 #2701 remains APPROVED / NOT IMPLEMENTED / NOT VERIFIED. Neither TimelineItem nor SQLite currently has canonical checklist template/item/occurrence data; the follow-up editor lacks the D-055 outstanding-item multi-select and atomic completion link.
- Central product/design, four-pattern detail supplement, Universal Event Timing core, Persian/Jalali picker, IANA timezone handling, Home ordering, and shared Grouped Action List foundations already exist. Preserve them; do not restart/rebuild. Four-pattern standard is `docs/product/YADNEGAR_FOUR_PATTERN_DETAIL_VIEW_STANDARD_FA.md`; it is approved supplementary documentation, not evidence of new code in this checkpoint.
- Current production-signing workflow `.github/workflows/production-signing.yml` requires GitHub Secrets `YADNEGAR_KEYSTORE_B64`, `YADNEGAR_STORE_PASSWORD`, `YADNEGAR_KEY_ALIAS`, `YADNEGAR_KEY_PASSWORD`. It intentionally fails closed if absent. Issue #185 remains open; never paste credentials into chat or repo, never fall back to debug signing.
- Latest visible releases are TEST prereleases only. Their APKs are debug-key signed and are not production releases. Physical-device acceptance #560, personal-beta owner acceptance #1448, production signing #185 and required-check governance #19 remain open.
- Runtime verification: `git` is installed, but Flutter and Dart executables are absent; `/mnt/data` has no checkout, and network DNS to github.com is unavailable. GitHub connector can inspect/manage repository metadata and files but is not a Flutter test runner. No application source or test was changed in this checkpoint; no code PR or feature completion is claimed.
- This checkpoint supersedes stale HEAD and workflow status statements in Checkpoints 258–259. It is documentation-only, not product implementation progress.

### Next execution order
1. Obtain a Flutter/Dart-capable source workspace or authorized runner/Codespace. Do not write uncompiled cross-layer Dart changes blindly.
2. Implement custom recurrence #2727 end-to-end, including a dedicated custom interval form (unit + positive count), preserving daily/weekly legacy semantics; extend SQLite schema migration, Android scheduling/reconciliation, idempotency, DST/month/year boundaries and tests.
3. Implement D-056 as a separate lifecycle using canonical Timeline/SQLite persistence, then D-055 with stable template IDs, immutable occurrence snapshots, local-IANA-midnight idempotent reconciliation, missed-occurrence history and atomic follow-up completion links.
4. Audit remaining date/time and multi-value consumers for shared State-Morphing Rows only where an actual gap exists.
5. For each source PR: root cause → source/test fix → CI + UI Evidence + Android Build on the exact same SHA → inspect logs/artifacts → expected-head merge → post-main proof → checkpoint.
6. Complete real-device/owner acceptance and genuine production signing before public production release. Never represent a TEST prerelease or debug-key APK as public production.


## Latest live audit and owner-approved checklist policy — 2026-12-29 (Checkpoint 265)

- Live GitHub main at audit: `016238d2d891543a407fde45b1d8e108a6e5bc78`. This is a documentation-only checkpoint commit on top of product merge `22e80831c2815c6048343190c108f6390827a045`.
- Exact-current-main evidence: CI run `52536263363` SUCCESS; UI Evidence run `52536875261` SUCCESS; Android Build run `52536263369` SUCCESS; Autonomous Factory Status run `52536263416` SUCCESS. All three primary test/evidence workflows were run against the exact current main SHA. The latest beta release run `52539010559` succeeded and published a TEST/BETA prerelease only; its artifact is debug-key signed and explicitly not a production release.
- Production signing run `52538983588` FAILED CLOSED because the required signing environment values were empty (`KEYSTORE_B64`, `YADNEGAR_STORE_PASSWORD`, `YADNEGAR_KEY_ALIAS`, `YADNEGAR_KEY_PASSWORD`). No bypass or debug-key fallback is permitted. Public production release remains blocked on owner-provisioned genuine signing credentials and verification.
- PR #339 remains OPEN / DRAFT / UNMERGED / non-mergeable; traceability only. Do not merge, rebase or force-push it.
- Exact-source audit confirms checklist functionality is NOT IMPLEMENTED / NOT VERIFIED on main: `TrackedSubjectType` has no Daily Checklist type; `TimelineItem` has no checklist/template/day-state data; SQLite schema v7 has no checklist relations; follow-up editor and add-follow-up contract have no checklist state/toggle persistence. No checklist implementation is claimed.
- Owner decision is recorded durably in GitHub comments: #2706 comment 8189675127 (generic checklist policy); #2701 comment 8189676097 (Daily Checklist lifecycle). This latest decision supersedes conflicting older D-055 occurrence-per-follow-up assumptions.
- **Universal checklist availability:** enable the checklist for all topic types except (a) the dedicated Daily Checklist topic type and (b) Medication Consumption, which retains independent dose/consumption history.
- **Ordinary topics:** define/edit checklist in subject details; each follow-up displays the same persistent checklist state; ticks survive follow-ups and calendar-day changes; editing a follow-up updates the shared topic checklist. Template changes must not rewrite prior follow-up records or erase prior checked state. Newly added items become available from the time of change onward. No reminder/recurrence/extra event is implied.
- **Daily Checklist topic:** define/edit the template in subject details; one shared checklist state per topic per local calendar day; all follow-ups on that day share and update that state; at local day rollover, create a fresh unchecked state from the latest template. Template edits during a day apply from the next local day. Previous day snapshots and follow-up history remain preserved. Reconciliation must be idempotent and use IANA local calendar dates, not a fixed 24-hour duration.
- **Medication Consumption:** excluded from the generic checklist; preserve the independent medication dose-event model.
- **Architecture:** one canonical checklist model/UI/persistence path in SQLite, with ordinary-persistent and daily-reset lifecycle policies. No parallel checklist store, repository, scheduler or history. Use Grouped Action List with In-Place Value Replacement (State-Morphing Rows) for relevant UI.
- Product decisions are APPROVED; implementation and verification are NOT IMPLEMENTED / NOT VERIFIED until source code, migrations, backup/restore, regression tests and exact-SHA CI/UI/Android evidence prove them.
- Other release gates remain: #560 physical-device acceptance OPEN; #1448 owner beta acceptance OPEN; #19 required-check governance OPEN. No active run was cancelled. No code/test changes were made in this audit; the connected environment has no Flutter/Dart test runner or checkout, so cross-layer implementation must wait for an authorized Flutter-capable workspace/runner rather than be written uncompiled through file APIs.

### Next execution order
1. Obtain a Flutter/Dart-capable source workspace or authorized CI/Codespace execution path.
2. Implement the universal checklist contract with stable IDs, SQLite migration, atomic persistence, follow-up editing, template versioning, daily local-day snapshots, backup/restore and migration regression tests.
3. Preserve medication-consumption independence and the existing Timeline/SQLite single-source-of-truth architecture.
4. Verify all relevant screens use the existing State-Morphing rows; do not redo completed recurrence-row migration.
5. For each code change, prove root cause → code/test fix → same-SHA CI + UI Evidence + Android Build → inspect artifacts/logs → expected-head merge → post-main evidence → checkpoint.
6. Obtain owner-controlled production signing and real-device/owner acceptance before any public production release.


## D-057 — Stable subject identity and independent recurrence executions (2026-12-29; Checkpoint 266)
- Product Owner approved D-057 in Issue #2775. Canonical reference: docs/architecture/YADNEGAR_STABLE_SUBJECT_RECURRENCE_EXECUTION.md.
- Root subject identity already exists in Timeline through stable root id and child parentId; do not clone root subjects for recurrence.
- Current recurrence remains none/daily/weekly; there is no first-class occurrence ID, slot uniqueness, occurrence-owned checklist snapshot or follow-up-to-occurrence relation. SQLite schema is v7 and has no occurrence/checklist relations. These features remain NOT IMPLEMENTED / NOT VERIFIED.
- One materialized recurrence slot = one independent occurrence linked to the stable root. A single occurrence may contain multiple follow-ups; follow-up is not itself an execution.
- Non-recurring ordinary subject retains the approved persistent subject-level checklist (#2706). Recurring subjects receive independent occurrence snapshots. Daily Checklist has one occurrence per local calendar date; same-day follow-ups share that occurrence. Medication consumption keeps independent dose-event identity/history.
- Existing Central Product Design System, four-pattern detail baseline, Universal Event Timing, Jalali/IANA timezone resolver, SQLite repository and State-Morphing Rows are reuse foundations; do not rebuild parallel systems.
- #2727 custom recurrence remains open; current model/scheduler supports only none/daily/weekly. Occurrence generation must be idempotent and preserve missed slots/history.
- Live exact-base runs on 2f87f5a55e329eb8856c98e7f9566a5d0fada19a: CI 52547641498 SUCCESS; Android Build 52547641453 SUCCESS; Autonomous Factory Status 52547641477 SUCCESS. UI Evidence was not run on this docs-only SHA; latest source UI evidence is 52536875261 on source SHA 016238d2d891543a407fde45b1d8e108a6e5bc78.
- D-057 issue comments were added to #2706, #2701 and #2727 to reconcile the checklist and recurrence boundaries. This checkpoint is documentation-only; no product source/tests changed.
- Next: use a Flutter/Dart-capable workspace; implement schema migration, occurrence model/slot uniqueness, atomic follow-up links, template snapshots, SQLite backup/restore compatibility, timezone/DST/idempotency tests and same-SHA CI/UI/Android evidence. Public production release remains blocked by genuine signing and owner/device acceptance.

## Live State — 2026-12-29 — Checkpoint 268 / Home nearest-to-now ordering merged

**Canonical main:** `417061d12ce732f4bacdd3ae15245a0011709c5f`  
**Merged PR:** #2788 — `fix(home): order subjects by nearest valid date-time to now`  
**Tested PR head:** `8c1eb2af21740ebf9a4ef90aeaf6067009c9f9ca`  
**Tree identity:** tested PR head and main merge commit have the same tree `13990a466e70fbae8130235c70e9a6c8d4132d54`.  
**Checkpoint:** `docs/checkpoints/CHECKPOINT_268_2026-12-29.md`.

### Home sorting — APPROVED / IMPLEMENTED / VERIFIED

The previous fixed-priority or chronological ordering contract is superseded. The canonical Home sort key is the minimum absolute distance from device now across every valid product-semantic timestamp belonging to a root subject:

- root Created;
- root Planned;
- Next Action;
- explicit Next Follow-up;
- child timeline Planned, Actual and Recorded;
- Reminder;
- canonical medication actual-consumption and next-dose times;
- other valid date/time fields belonging to the subject.

Root Created and child Recorded remain distinct semantic timestamps. Neither is an alias for Actual or Next Follow-up. Recording a timeline entry never creates a Next Follow-up. Date-only values retain calendar-day precision; planned wall-clock values use the existing event-zone resolver; no parallel scheduler was introduced.

Implementation:
- `lib/features/timeline/domain/timeline_item.dart`: `trackedSubjectHomeSortDistance` and `compareTrackedSubjectsForHome` use the canonical minimum absolute distance and stable-ID tie-break.
- Existing `trackedSubjectHomeDate` remains the card-display projection; the sort key does not silently rewrite the card's displayed date.
- Home and Android widget projection share the same domain comparator.
- Medication scheduling reuses the existing canonical next-dose calculation.

Regression coverage:
- legacy Home ordering assertions updated only where they contradicted the approved rule;
- new `test/features/timeline/domain/tracked_subject_home_nearest_now_test.dart` covers past/future distance, root Created, child Recorded, Planned, Actual, Next Action, Next Follow-up, Reminder, date-only, Europe/Berlin/DST and medication timing;
- Android widget projection test verifies the shared ordering.

### Exact-SHA evidence — SUCCESS

All checks below ran against tested source SHA `8c1eb2af21740ebf9a4ef90aeaf6067009c9f9ca`:

- YadNegar CI run **52563262100 — SUCCESS** (analysis, formatting, full tests, Tehran/Berlin instant contracts and recovery-controller tests).
- YadNegar UI Evidence run **52563262134 — SUCCESS**.
- YadNegar Android Build run **52563262218 — SUCCESS**:
  - Full debug APK build and package identity verification;
  - Android widget date-parser unit tests;
  - Full release-mode candidate build and provenance manifest;
  - emulator Full install, launch and storage-recovery proof;
  - release-readiness, release-draft and release-approval artifacts generated.
- Main merge commit `417061d12ce732f4bacdd3ae15245a0011709c5f` has the exact same Git tree as the tested PR head. No post-merge push workflow was emitted; the merged tree is byte-identical to the tested tree.

### Release state — candidate ready, public production release BLOCKED

The exact-run release artifacts report:
- Version proposal: `0.1.0+1`, proposed tag `v0.1.0` (proposal only; no tag created).
- APK SHA-256: `2b1070eb1acdc63555cb88f627bf2ec91d2eece87b4128f59dc39596fa9b2861`.
- Debug APK artifact: `18161213661`.
- Release-mode candidate artifact: `18163900642`.
- Emulator smoke/recovery evidence: `18163920732`; result `18161024897`.
- Release readiness: `18163627514`.
- Release notes draft: `18163472013`.
- Release approval/rollback plan: `18163371773`.

The release artifacts explicitly say `production_signing=blocked` because the release-mode candidate uses the debug signing configuration. No Git tag, GitHub Release, store publication, signing mutation or production release was performed. This is not a production-signed release.

### Remaining product and release work — NOT IMPLEMENTED / NOT VERIFIED unless separately evidenced

- **D-057 / #2775:** stable recurrence occurrence identity, slot uniqueness, independent occurrence lifecycle, follow-up-to-occurrence relation and template snapshots; SQLite schema is v7 and still has no occurrence relations.
- **#2727:** custom recurrence model/UI/scheduler; current recurrence remains none/daily/weekly.
- **D-056 / #2706:** generic persistent subject checklist.
- **D-055 / #2701:** independent occurrence checklist snapshots and Daily Checklist behavior.
- **#454:** owner-approved Add Event / Add Entry form parity and timezone-label removal.
- Central Design System and four-pattern detail baseline exist; remaining app-wide consumer migration/audit is not claimed complete.
- Universal Event Timing core exists; remaining date/time consumer, DST and device acceptance must be closed with evidence.
- Grouped Action List / State-Morphing Rows foundation exists; remaining relevant consumers need a focused audit and migration without parallel primitives.
- **#560:** real physical Android device acceptance remains OPEN; emulator proof is not a substitute.
- **#1448:** personal-use beta owner acceptance remains OPEN.
- **#185:** production Android signing is OPEN and fail-closed; owner-provisioned production signing material is required through GitHub Secrets/OIDC. Never store signing credentials in the repository or bypass verification.
- **#19:** main required-check ruleset administration remains OPEN; no ruleset bypass was used.

### Next execution order

1. Implement D-057 recurrence occurrence identity and custom recurrence (#2727) together against the existing Timeline/SQLite/temporal foundations; design the migration before code.
2. Add D-056 generic checklist and D-055 occurrence-owned checklist behavior without parallel data stores; preserve all historical occurrence snapshots.
3. Complete Add Event/Add Entry and remaining State-Morphing Rows/date-time consumer gaps.
4. Run exact-SHA CI, UI Evidence and Android Build/smoke for each code slice.
5. Obtain physical-device and beta owner acceptance.
6. Configure owner-provisioned production signing and verify APK/AAB signature, checksum, source SHA and rollback target before any public release.

**Environment note:** This session had no local Flutter/Dart executable, but the connected GitHub Actions runners executed the source analysis, full tests, UI Evidence, Android build, emulator recovery and release-readiness gates. Source was changed through a PR; no direct main push, test cancellation, weakened valid assertion or uncompiled source claim was made.


## Owner-approved unified entry, action lifecycle and nearest-time display rules — 2026-12-30

Canonical product decisions recorded in Issue #2956 and the product/architecture standards:
- One shared «ثبت مورد جدید» form from detail page and both Home card swipe directions; the current root subject is preselected. Home «افزودن موضوع» remains root-subject creation. Swipe must not dismiss/delete a card. Preserve medication's dedicated consumption route.
- Shared form intent: «فعالیت انجام‌شده» or «اقدام بعدی», followed by one common expandable type list (e.g. پیگیری، تماس، جلسه، مراجعه، ارسال/دریافت مدارک، پرداخت، یادداشت، سایر موارد), then intent/type-specific fields and one «ثبت مورد» action.
- Activity Timeline contains only actual completed events. Overdue uncompleted actions remain in Next Actions and never enter Activity Timeline merely because time passed. Cancelled is not completed.
- Completing a planned action updates the same stable record ID, preserves plannedAt, writes actualAt/occurredAt and result, and changes projections without duplicate history. A repeat creates a new child record.
- Detail page has two independent lists: «خط زمانی فعالیت‌ها» and «خط زمانی اقدامات». Both are collapsed by default and independently toggle by tapping their headers.
- Detail summary order: nearest generic reminder group, then nearest next-action group. Each group selects the globally nearest eligible timestamp across all types and displays every exact tie at that timestamp; it does not display one item per type. Generic reminder selector excludes medication reminders and disabled reminders.
- Home card shows only the globally nearest future open action across all types, plus all exact ties at that time. It does not show reminders or later non-tied actions. Overdue actions remain in detail Next Actions but are excluded from compact future summaries.
- Root nextActionAt is retained as a legacy/subject-level display fallback only when no eligible explicit future child action exists. Do not synthesize a child record from it or double-count it.
- These display selectors do not replace the approved global Home subject-ordering comparator. Reminder timestamps remain independent candidates in that comparator; the Home card display still never labels a reminder as the next action.
- Date-only precision, event IANA timezone, and ties use the existing temporal resolver; never fabricate midnight. Home and Android widget share selector logic and injected clock/context.
- SQLite TimelineItem remains the sole data model/store; no parallel action database/repository/scheduler. Medication lifecycle remains specialized.

Required test work tracked in Issue #2777 and #2956:
- nearest action across mixed types; all exact ties; no later actions in compact summary;
- overdue/pending/completed/cancelled inclusion/exclusion by projection;
- nearest enabled generic reminder and all exact ties; disabled/cancelled and medication exclusion;
- completing/cancelling/disabling nearest item reveals next eligible time;
- root nextActionAt fallback without synthetic child creation or duplicate counting;
- date-only/date-time, timezone, tie and clock-boundary coverage;
- Home/widget parity;
- preserve existing global Home nearest-absolute-time sort comparator, including reminders as independent sort candidates;
- shared Home swipe/detail form parity, both directions, no card dismissal, medication exception, and independent collapsible detail lists.

Status: product decisions APPROVED. The documentation changes in the current documentation PR are proposals until merged. No new product behavior is claimed IMPLEMENTED or VERIFIED by this continuation. Code and tests must be implemented and pass on one exact candidate SHA before those statuses change.


## Live continuation — 2026-12-31: approved swipe-to-complete contract

### Canonical owner decision

The product owner explicitly approved the compact confirmation/result sheet after swipe. In detail-page «خط زمانی اقدامات» / «اقدامات بعدی», swiping an open action left or right opens the same sheet. Swipe alone is non-mutating. The sheet defaults actual completion time to device now (editable) and allows a completion description/result. Explicit confirmation updates the same canonical TimelineItem/SQLite row, preserving stable ID and original plannedAt while setting actualAt/occurredAt and result. It moves between projections without inserting a second row; repeated completion is idempotent. Dismiss/cancel leaves the record unchanged. Overdue is not completion; cancellation is not a completed activity. Medication consumption remains on its dedicated lifecycle. In the shared new-entry form, intent (completed activity vs next action) is selected first; «پیگیری» remains the default subtype after that step.

### Durable GitHub tracking

- Main lifecycle contract: Issue #2956, owner decision comment 8250536676.
- Sorting/projection regression matrix: Issue #2777, owner decision comment 8250537514.
- Prior canonical standards PRs #2958 and #2778 are merged, but their merged document text did not yet contain this 2026-12-31 swipe-to-complete addition. This continuation branch adds the explicit addition to the product, detail and architecture standards.
- Global Home subject sorting (minimum absolute distance to now) is separate from Home card next-action display projection. Completion recomputes the latter from remaining eligible future open actions and exact ties; it must not alter the former.

### Execution state at this checkpoint

| Work | Status |
|---|---|
| Owner approval | **APPROVED** |
| Issue #2956 lifecycle comment | **Recorded** |
| Issue #2777 sorting/projection test comment | **Recorded** |
| Product/detail/architecture standard additions | **Prepared on docs/swipe-completion-standard-2026-12-31; pending PR review/merge** |
| Source implementation | **NOT IMPLEMENTED / not demonstrated** |
| New executable regression tests for swipe completion | **NOT VERIFIED / not demonstrated** |
| Exact-SHA CI, UI Evidence, Android Build for this addition | **NOT RUN** |

### Exact current-source boundary

The live source audit still shows the nearest-now subject-ordering suite tracked_subject_home_nearest_now_test.dart and legacy ordering suite, but a repository code search for the swipe completion sheet, same-record completion use case and action-row confirmDismiss integration returned no matching implementation. Do not infer that the swipe-completion behavior exists because the issue or standard describes it. The earlier main audit baseline for shared entry/detail projections is recorded in Issue #2956 comment 8230496709; re-audit source on the candidate branch before implementation.

### Required next execution

1. Open and merge the documentation-only PR after inspecting its complete diff. Do not mark source behavior implemented.
2. Obtain a Flutter/Dart-capable checkout or authorized runner/Codespace. This connected GitHub file integration is not a substitute for compiling and testing cross-layer Flutter changes.
3. Inspect existing TimelineItem status/update use cases, SQLite update transaction, detail action list, Home/widget action projection and medication route. Reuse canonical paths; do not create a parallel repository or event store.
4. Add focused domain/repository/UI regression tests: both swipe directions; no mutation before confirmation; cancel no-op; same ID/plannedAt; actualAt/result persistence; exactly-one projection; idempotency; overdue/cancelled exclusions; medication isolation; SQLite reopen/backup/restore; next eligible action and all exact ties; Home/widget parity; unchanged global subject comparator.
5. Run focused tests, full Flutter CI, UI Evidence and Android Build on the exact same candidate SHA; inspect logs/artifacts. Merge source only with exact-head evidence and then verify post-merge main.

**Governance:** APPROVED is not IMPLEMENTED; IMPLEMENTED is not VERIFIED. Documentation-only merges do not close the product behavior.


## Owner-approved generic action timing classification — 2026-12-31

For every ordinary (non-medication) action with a valid planned time, compare the preserved plannedAt with the confirmed actualAt and classify the completed action as early / on-time / late. Use the existing EventTimingPolicy and existing temporal resolver; do not create a parallel policy. The completion sheet defaults actualAt to injected device-now and allows editing. Editing actualAt recalculates the classification but never rewrites plannedAt. An open action whose plannedAt has passed and actualAt is null remains overdue, not late/completed. Missing plannedAt must not produce a fabricated early/on-time/late label. Medication remains on its dedicated timing policy and lifecycle.

This timing classification is independent from the global Home subject comparator. The comparator continues to sort by minimum absolute distance across valid timestamp candidates; an early/on-time/late label must not introduce a new sort priority. The completed activity's actualAt remains a valid independent time candidate. Home/detail summaries must be recomputed from remaining eligible open actions after completion, while preserving all exact ties and reminder independence.

Required durable test coverage:
- EventTimingPolicy: early/on-time/late, pending/overdue, unscheduled/unknown, Date-only and Tehran event-zone behavior.
- Home nearest-now sorting: a completed child action's actualAt participates as a candidate; plannedAt remains intact; global minimum-absolute-distance ordering is unchanged by timing classification.
- Detail/Home projection: completion recomputes nearest future open action and all exact ties; overdue open actions remain only in full Next Actions.
- Reminder independence and medication-specific timing isolation.

Status: product decision APPROVED. Existing EventTimingPolicy already contains the classification enum and domain logic, and its focused tests already cover the main classifications. This does NOT prove that the new swipe completion flow, result-sheet persistence, all action consumers, or the new sorting regression are implemented/verified. New executable sorting regression and end-to-end completion tests remain pending until added and run on one exact candidate SHA.


## Owner-approved YadNegar Signature UI — 2026-12-31

- Official style name: **YadNegar Signature UI**; descriptor: **Modern Material Design — Logic Preserving**.
- Owner explicitly approved the uploaded mockup's color palette and UI style and wants the product to resemble it as closely as practical.
- Governing invariant: **Visual & UX Unification Without Product Logic Regression**. The mockup is the visual/interaction reference only; the current owner-approved product standards govern exact section order, information architecture, lifecycle, semantic projections, sorting, persistence and all previously approved behavior.
- Never reorder, merge, omit, duplicate or reinterpret detail sections/records solely to match the mockup. Preserve Reminder summary before Next-action summary; preserve separate independently collapsible «خط زمانی فعالیت‌ها» (real completed activity only) and «خط زمانی اقدامات» (pending/scheduled/overdue open actions). Overdue is not completed; cancelled is not completed.
- Preserve global Home nearest-absolute-time subject sorting and its stable tie-break. Home/detail display selectors remain independent from the global comparator. Visual order/grouping must never affect sort keys.
- Canonical standard: docs/product/YADNEGAR_SIGNATURE_UI_STANDARD_FA.md. Updated central Design System, four-pattern detail standard and Home sorting standard.
- PR #3453: https://github.com/mobinpda-lab/YadNegar/pull/3453. Added two tests to tracked_subject_home_nearest_now_test.dart for child input-order invariance and overdue-open Planned candidate semantics. **PR open; test source and docs are not VERIFIED until exact-head CI, UI Evidence and Android Build complete.**
