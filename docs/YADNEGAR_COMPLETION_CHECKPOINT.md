# YadNegar — Completion Checkpoint
**Date:** 2026-12-04  
**Repository:** mobinpda-lab/YadNegar  
**Default branch:** main  
**Verified main SHA:** `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`  
**Checkpoint status:** ACTIVE — PRODUCT COMPLETION / RELEASE BLOCKED

## 1. Verified repository state
- Main points to `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; latest main commit date: 2026-10-11.
- PR #294 is open, Draft, head `990b6b10a1f7edb845e381581dcfbd4e4dbaa5ee`, based on current main. It is not merged.
- PR #283, #245, #242, #240 and multiple older factory/documentation PRs remain open Drafts or historical work; do not merge without fresh base/head reconciliation.
- Latest scheduled automation runs on Dec 4 completed successfully against main SHA above. These are factory/monitor/orchestrator runs, not proof of product code advancement.
- No GitHub Release was recorded in the latest repository audit.
- Main branch reports protected=true, but required status checks are disabled/off in the branch response. Do not equate this with enforced required checks.

## 2. Product implementation observed on main
The app is not a blank prototype. The current source includes:
- Tracked subject and FollowUp model on a shared Timeline aggregate/repository.
- Persian search, projects/taxonomy, next-action fields and Today-related foundation.
- Persian date/time UI, reminder scheduling, Android notification/widget integration.
- PDF, print/share and JSON snapshot backup/restore.
- Password-protected encrypted backup envelope using AES-GCM and Argon2id.
- Medication consumption reminder creation and action.

This is source-level presence, not blanket proof of end-to-end acceptance.

## 3. Confirmed critical product defect
Files:
- `lib/features/timeline/application/record_medication_consumption.dart`
- `lib/features/timeline/domain/timeline_item.dart`
- `lib/features/timeline/data/json_file_timeline_repository.dart`
- `lib/features/timeline/application/edit_timeline_item.dart`

Observed behavior:
- `RecordMedicationConsumption.call` updates the same reminder ID.
- It stores only the latest `actualTakenAt` and recalculates `reminderAt`.
- The current unit and repository tests explicitly expect one item after repeated consumption and expect the latest time to replace the previous one.
- Thus historical dose events are irrecoverably overwritten in the current data model; current implementation is a rescheduling state, not a complete consumption history.

Required correction:
- Preserve every consumption event in the canonical Timeline storage/repository.
- Keep one active reminder and one reminder scheduler; do not create a parallel medication database or scheduler.
- Preserve scheduledAt and actualTakenAt as separate values for every event.
- Preserve amount/unit/name as recorded for each event.
- Ensure reminder editing does not erase historical events.
- Add a backward-compatible schema migration and prove old schema data survives.
- Prove normal and encrypted Backup/Restore preserve the full history.
- Update product UI to show history, while retaining one active reminder and preventing duplicate scheduling.
- Keep all medical logic out of scope: no dose advice, interval recommendation, catch-up dose or medication decision support.

Issue: #224 remains open.

## 4. Other blockers and known risks
- Issue #278 remains open; encrypted backup foundation exists, but its complete restart/restore and product-data acceptance remains outstanding in its acceptance contract.
- PR #294 documents successful exact-head CI and Android candidate build on its head, but the APK is Debug-key signed, real-device tests remain outstanding, and PR remains Draft.
- Production signing credentials are not evidenced as available.
- Schema source in main declares version 10. Historical docs/Issue text mention v6 and v8; canonical docs need reconciliation to source and migration tests.
- Factory runs are active, but persistent autonomous code-worker and real release evidence must be separately demonstrated.
- Issue #19 platform-level required status-check enforcement is not demonstrated as active.

## 5. Immediate execution order
1. Implement complete medication-consumption event history inside the existing canonical Timeline data core; schema migration must be backward-compatible.
2. Add/adjust domain, repository, migration, edit-preservation, UI, restart and backup/restore tests.
3. Update #224 and canonical medication spec only after code behavior and tests agree.
4. Re-run exact-head CI, UI evidence and Android build; inspect failures and fix root causes.
5. Validate medication reminders and restore on a real Android device when a device test route is available.
6. Reconcile PR #294 against current main; preserve tests; merge only after exact-head gates and fresh mergeability check.
7. Resolve production signing and release requirements; do not label a Debug candidate as production release.

## 6. Anti-rework register
- Do not create a second Timeline repository or medication store.
- Do not create a second reminder scheduler or notification engine.
- Do not treat `actualTakenAt` single field as a history ledger.
- Do not close #224/#278 from source presence or unit tests alone.
- Do not merge old docs/factory PRs based on stale main.
- Do not report automation success as product completion.
- Do not reuse historical green runs for a new SHA.

## 7. Next checkpoint update rule
Update this file after every meaningful implementation/test/PR/merge/release event with exact SHA and evidence. The next valid checkpoint must supersede this one only after verifying the new repository state.


## 8. Actions completed in this checkpoint session
- Added `docs/YADNEGAR_AUTONOMOUS_COMPLETION_DELIVERY_COMMAND_FA.md` defining the owner-authorized, evidence-driven completion and delivery contract.
- Added this checkpoint document from the live main audit.
- Opened Draft documentation PR #301:
  - Branch: `docs/yadnegar-autonomous-completion-2026-12-04`
  - Head SHA: `e8cc06605ffb1541ee2342ed09659799d6b45926`
  - Base main SHA: `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`
  - Scope: two documentation files only; no product code and no main mutation.
- Added a root-cause finding and corrective acceptance contract to Issue #224 (comment ID `7417223202`).

## 9. Next active engineering action
Implement immutable per-dose consumption history within the existing Timeline canonical data core, including schema v11 backward-compatible migration, edit preservation, visible history, and normal/encrypted backup restore coverage. Keep the existing single active reminder and scheduler. Then run exact-head CI/UI/Android gates. Do not close #224 until this acceptance is proven.


## 10. Product engineering wave started — PR #302
- Opened Draft PR #302 from `fix/medication-consumption-history-v11-2026-12-04`.
- Exact PR head: `f5076f18e00cf54044edb1b241db89d4f2153a4b`.
- Base main: `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- Scope: 11 files; canonical Timeline model, medication recorder, edit preservation, JSON repository schema v11, product UI history, migration/domain/persistence/UI tests and medication spec.
- Intended behavior: one active reminder remains; every consumption is appended as an immutable record with scheduled time, actual time, name, amount and unit; duplicate timestamp submission is idempotent.
- Schema v10 data is migrated to v11; if legacy actualTakenAt exists, the last known consumption is preserved as one history event. Unknown scheduledAt, amount or unit values remain null; migration does not fabricate them. Earlier overwritten doses cannot be reconstructed. Malformed v11 history fails closed.
- Exact-head GitHub runs started:
  - CI: `47375274636` — in progress at checkpoint.
  - UI Evidence: `47375274091` — in progress at checkpoint.
  - Android Build: `47375274066` — in progress at checkpoint.
- No merge, no release, and no main mutation have occurred.
- Issue #224 remains open pending exact-head gates and further acceptance.

## 11. Immediate next action
Inspect all three PR #302 workflow results and job logs. Fix any compile, test, migration, formatting or Android regression on the same development branch, then rerun exact-head gates. Only after they are green, review diff and mergeability against a fresh main SHA.


## 12. Latest engineering head and active evidence
- PR #302 was marked Ready for Review so the product validation workflows run.
- Latest exact head after the schema-test correction: `a059dfb6859fa3fd465fbc7738761d2995431679`.
- Current exact-head runs:
  - CI run `47375435831` (#641): in progress.
  - UI Evidence run `47375435599` (#163): in progress.
  - Android Build run `47375435546` (#345): in progress.
- Issue #224 received a follow-up comment linking PR #302 and these exact runs.
- The previous runs against `f5076f18...` are stale for final acceptance; use only runs for `a059dfb...` or a newer final head.
- PR #302 remains unmerged; main remains at `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.


## 13. Migration preservation refinement
- The v10→v11 migration now carries forward the one legacy `actualTakenAt` value when present as a historical event.
- The legacy scheduled time for that last event is explicitly unknown and remains null; no timestamp is fabricated.
- Any earlier doses already overwritten before this migration cannot be reconstructed from the old single-field data.
- Latest PR #302 head: `7f7e7c75c3a984e7e8c9f2e502b4831a87e97fab`.
- Exact-head runs for this SHA:
  - CI #641 / run `47375803822`: in progress.
  - UI Evidence #163 / run `47375803859`: in progress.
  - Android Build #345 / run `47375803983`: in progress.


## 14. Android build root cause and unified repair
- Exact-head Android attempt on `7f7e7c75...` failed at `flutter build apk --debug`; Gradle reported only `What went wrong: 25.0.5.1`.
- PR #294's actual diff was inspected. It supplies JDK 17 setup and verification, plus locked dependency stabilization.
- The exact build fixes from PR #294 were integrated into PR #302's branch:
  - `.github/workflows/android-build.yml`: setup/verify Temurin Java 17.
  - `.github/workflows/flutter-ci.yml`: enforce lockfile and upload lock evidence.
  - `pubspec.yaml` / `pubspec.lock`: pin compatible `image 4.10.2` and lock dependencies compatible with `archive 4.0.9` and PDF 3.12.0.
- PR #302 is now one coherent product+build stabilization change; PR #294 should not be merged separately if PR #302 passes and is merged.

## 15. Latest exact-head validation
Latest PR #302 head after integrating the build fixes:
`7fb703269596b3b4444474d36e3a03e65c37f12f`

- UI Evidence run `47376213694`: SUCCESS.
- CI run `47376213519`: dependency resolution, OSV scan and Flutter Analyze SUCCESS; Flutter Test still in progress at checkpoint.
- Android Build run `47376213723`: rerun attempt 2; Java 17 setup and verification SUCCESS; Flutter setup/build still in progress at checkpoint.
- An earlier Android attempt failed due the unpinned runner Java; it is superseded by the current rerun with JDK 17.
- No merge or release; main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.


## 16. Final scope expansion before acceptance
- Added an encrypted Backup/Restore integration test that proves two consumption events survive the existing encrypted snapshot envelope and restore path.
- Namespaced new event IDs (`dose-...`) separately from migrated legacy IDs (`legacy-...`) to avoid collisions between a legacy last-dose event and a newly recorded dose at the same timestamp.
- Latest PR #302 head: `28851d440d826472dfce7f3c0daff57cf85e19a3`.
- Exact-head runs:
  - CI `47376742345`: pending.
  - UI Evidence `47376742309`: queued.
  - Android Build `47376742358`: pending.
- Earlier UI Evidence succeeded on previous head `7fb703...`; it is not final evidence for `28851d...`.
- Do not merge until the latest head's three runs complete successfully.


## 17. Latest execution checkpoint — 2026-12-04 16:37 UTC
- PR #302 remains open / ready for review / unmerged.
- Main SHA remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- Latest PR #302 head: `9a837b716d8b7167c5dcc25d1d85330738beed5d`.
- Product correction: migration and new dose events no longer invent missing amount/unit values. Unknown legacy values remain null and UI renders them honestly.
- Prior exact head `28851d440d826472dfce7f3c0daff57cf85e19a3`:
  - CI #649 / run `47376742345`: SUCCESS; dependency resolution, OSV scan, analyze and full Flutter tests passed.
  - UI Evidence #168 / run `47376742309`: SUCCESS.
  - Android Build #350 / run `47376742358`: Java 17, Flutter setup, dependencies, debug APK build and artifact verification succeeded; release-mode candidate build was still running when inspected. This head is superseded and is not final acceptance evidence.
- Latest exact-head runs for `9a837b716d8b7167c5dcc25d1d85330738beed5d`:
  - CI `47377861434`: IN PROGRESS.
  - UI Evidence `47377861447`: IN PROGRESS.
  - Android Build `47377861374`: IN PROGRESS.
- A previous Android attempt on `e43147bc...` was cancelled because a newer commit arrived; it is not a failure of the final head.
- PR #302 now documents the exact head, validation runs, and production-signing/device-test limitations.
- No merge, no release, and no mutation to main.
- Immediate next step: inspect all three exact-head runs and their job logs; resolve failures on the same branch; then review all 16 changed files and confirm main has not moved before considering merge.


## 18. Root-cause correction and canonical-spec reconciliation — 2026-12-04 16:41 UTC
- PR #302 exact current head: `209889cf16da10b43b7e517d1c75a255c3652b35`.
- Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 remains open, unmerged, and mergeable.
- On prior exact head `9a837b716d8b7167c5dcc25d1d85330738beed5d`:
  - CI #652 / run `47377861434`: SUCCESS; dependency resolution, OSV, Analyze and Flutter Test all completed successfully.
  - UI Evidence #170 / run `47377861447`: SUCCESS.
  - Android Build #352 / run `47377861374`: cancelled after a newer commit arrived; it is not acceptance evidence for the latest head.
- Canonical medication spec was corrected to describe the actual single Timeline aggregate and `MedicationConsumptionRecord`; obsolete standalone `MedicationSchedule` / `DoseRecord` architecture was removed as a proposed current model. The spec now states schema v11 and legacy migration limits.
- Issue #224 was updated to mark its schema-v8/independent-model audit as historical and record the current v11 architecture and evidence.
- Additional root cause found during code review: editing any field of a migrated medication reminder with unknown legacy amount/unit was blocked by full medication-field validation, despite preserving null values being required for data safety.
- Fixed in `EditTimelineItem`: full medication-field validation now runs only when medication fields themselves are being replaced. Ordinary text edits remain possible and preserve the history and unknown legacy values.
- Added regression test: `allows editing a migrated medication reminder when legacy dose details are unknown`.
- Current exact-head validation for `209889cf...`:
  - CI #655 / run `47378569281`: pending.
  - UI Evidence #172 / run `47378569226`: queued.
  - Android Build #354 / run `47378569230`: pending.
- PR #302 body updated with the above root-cause fix, canonical documentation correction, exact head and test limitations.
- No merge, no release, no main mutation.
- Immediate next action: wait for all three exact-head gates, inspect logs/artifacts; if green, perform full PR diff and main-base review. Then check production signing and real-device acceptance. Do not merge while any required evidence is missing.


## 19. Reminder failure-reporting correction — 2026-12-04 16:42 UTC
- Additional end-to-end review found a misleading UI result: when the existing reminder scheduler threw after the consumption record had been safely persisted, `_syncReminder` showed a synchronization failure but returned normally; the caller then also showed a success message claiming the next reminder had been scheduled.
- Fixed `TrackedSubjectDetail._syncReminder` to return an explicit success result. The consumption flow now displays the success message only when rescheduling succeeds; on scheduler failure it keeps the truthful message that the consumption was saved but reminder synchronization failed.
- Extended the UI test to simulate scheduler failure and assert that the contradictory success message is absent.
- Latest PR #302 head: `5538ceba2d40c0a7113f50836fba33a966c4771e`.
- Exact-head runs:
  - CI #658 / run `47378828390`: in progress.
  - UI Evidence #174 / run `47378828955`: in progress.
  - Android Build #356 / run `47378828555`: pending.
- Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- PR #302 remains open / unmerged; no release has been created.
- Next: inspect the three exact-head results and test logs. If all pass, perform final diff review and evaluate remaining real-device / production-signing acceptance separately.


## 20. CI-discovered return-path correction — 2026-12-04 16:44 UTC
- CI #658 / run `47378828390` on `5538ceba...` failed at Flutter Analyze, not at dependency/security scanning. Exact diagnostic: `tracked_subject_detail.dart:88:21 return_without_value` because the new bool-returning scheduler sync method had a bare return when the widget was unmounted.
- Fixed that exact path to return `false`; latest PR #302 head is now `37020df301dcccc06577a39520c54e5b3868a21a`.
- The CI failure's test step was skipped due to analyzer failure; no test result is claimed for that SHA.
- Exact-head reruns for `37020df...`:
  - CI #660 / run `47379142241`: in progress.
  - UI Evidence #175 / run `47379142417`: in progress.
  - Android Build #357 / run `47379142380`: in progress.
- Earlier UI and Android runs on `5538ceba...` are superseded and are not final acceptance evidence.
- Root cause and correction are included in PR #302; main remains unchanged.
- Release gates still open: production signing #185, release controller #188, monitoring/rollback #191; real-device acceptance also remains outstanding.


## 21. Latest exact-head progress — 2026-12-04 16:45 UTC
- PR #302 head: `37020df301dcccc06577a39520c54e5b3868a21a`.
- UI Evidence #175 / run `47379142417`: SUCCESS; deterministic screenshots rendered and uploaded.
- CI #660 / run `47379142241`: dependency resolution, OSV scan and Flutter Analyze SUCCESS; full Flutter Test still in progress. No final CI success claim yet.
- Android Build #357 / run `47379142380`: Java 17 verification and dependency resolution SUCCESS; Debug APK build still in progress. No APK artifact or final Android result yet.
- Prior CI #658 failure on head `5538ceba...` was the missing bool return on the unmounted-widget path; corrected in `37020df...`. Latest Analyze now passes.
- PR #302 remains open / unmerged. Main unchanged at `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- Release blockers independently confirmed open: production signing #185, release controller #188, post-release monitoring/rollback #191. No production-signed release can be claimed.
- Immediate next action: wait for CI tests and Android build/smoke to finish; inspect artifacts and exact logs. If all exact-head gates pass, review the entire PR diff and recheck main before merge decision.


## 22. Latest continuation — 2026-12-04
- PR #302 latest head: `730109f228469e2ccbacf46848f222da3278703a`.
- Base main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 remains open and unmerged.
- Exact-head CI run `47379142241` on prior head `37020df301dcccc06577a39520c54e5b3868a21a` completed with 218 tests passed and one widget test failed. Dependency resolution, OSV scan and Analyze passed; failure was in `tracked_subject_medication_consumption_test.dart`: the second tap targeted a button at y=621 outside the 600px test viewport, so the simulated scheduler-failure action was never invoked.
- Root cause was test viewport interaction, not a product assertion failure. Updated the test to call `tester.ensureVisible(action)` before the second tap. Commit: `730109f228469e2ccbacf46848f222da3278703a`.
- The old Android Build run `47379142380` was cancelled after the new commit arrived; it is not acceptance evidence.
- UI Evidence run `47379142417` succeeded on the prior SHA only and is stale for the new head.
- No workflow runs are currently registered for the new SHA. The available GitHub connection did not expose a workflow-dispatch action; do not claim new CI or Android validation until GitHub reports exact-head runs.
- Current immediate blocker: trigger/obtain CI, UI Evidence and Android Build on `730109f...`; inspect all logs and artifacts. Do not merge before all required gates pass.
- Product acceptance remains outstanding for real-device notification/Restart/Restore behavior, production signing credentials (Issue #185), actual Release creation (Issue #188) and post-release monitoring/rollback (Issue #191).
- No merge, no release, and no main mutation.


## 22. Latest anti-stale and anti-duplicate hardening — 2026-12-04 16:47 UTC
- PR #302 latest head: `83ac67e42585f706cd182e60deb707a90f435060`.
- `RecordMedicationConsumption` now reads the latest persisted Reminder from the canonical repository before appending a consumption event. A stale UI object can no longer overwrite a newer history during sequential calls.
- Added regression test: two calls using the same stale caller object must preserve both consumption events and calculate the next due time from the second actual consumption.
- The medication action button is now disabled while that reminder's consumption is being saved; repeated rapid taps cannot start a second request from the same UI instance.
- Added UI test using a pending recorder to verify repeated taps invoke the recorder only once.
- Exact-head runs for `83ac67e...`:
  - CI #667 / run `47379746981`: in progress.
  - UI Evidence #180 / run `47379746950`: in progress.
  - Android Build #362 / run `47379746949`: in progress.
- No exact-head result is yet final. Prior run results do not replace these three gates.
- Main unchanged at `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 open and unmerged.
- Next: inspect all three runs, fix any newly exposed regression, then perform final diff review and assess merge eligibility. Production signing and actual device validation remain separate release gates.


## 23. CI failure root cause and fixture correction — 2026-12-04 16:54 UTC
- Exact-head CI #667 / run `47379746981` on `83ac67e42585f706cd182e60deb707a90f435060`: FAILED at Flutter Test; 219 passed, 1 failed. Dependency resolution, OSV scan and Flutter Analyze passed.
- Exact failure: `tracked_subject_medication_consumption_test.dart` expected UI history key `follow-up-medication-history-med-1-dose-1`, but it was absent after the fake recorder returned an updated TimelineItem.
- Root cause confirmed by source inspection: the test fixture constructing that updated item omitted `reminderKind`; TimelineItem defaults it to `standard`, so the widget correctly hid medication-specific history. Production `RecordMedicationConsumption` explicitly writes `TimelineReminderKind.medicationConsumption` and reads the canonical stored reminder before appending, so this specific failure was an incomplete test fixture, not evidence of lost production history.
- Corrected fixture to preserve `medication.reminderKind`. Commit: `796129dc9ab8bfb47ff537c31d0d0cec8eb85e5c`.
- On prior exact head `83ac67e...`: UI Evidence #180 SUCCESS; Android Build #362 SUCCESS, including Android smoke/recovery and release-readiness draft checks. These are stale for the corrected head and do not replace exact-head validation.
- Exact-head workflow runs for `796129dc...` were not yet visible at checkpoint update time. Do not claim test/build success until new runs complete.
- Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 open/unmerged. Production signing remains blocked by #185; release controller #188 remains held. No release exists.
- Next: inspect exact-head CI/UI/Android runs for `796129dc...`; then review PR diff and P0 backup/restore + real-device gates. No merge before all required gates pass.


## 24. Backup/restore negative-path hardening — 2026-12-04 17:40 UTC
- Reviewed PR #302 schema v11 migration, canonical JSON persistence, encrypted backup envelope, and medication history round-trip tests.
- Confirmed the production recorder reads the current canonical reminder, appends history, and writes `reminderKind: medicationConsumption`; the previous UI test failure was caused by the fake updated fixture defaulting to `standard`.
- Added an explicit encrypted-restore regression test for a truncated backup. It asserts restore rejects the file and preserves pre-existing target data unchanged.
- Commit on PR #302 branch: `4a39405a864dc021634578d9fc45ddeece817ced`.
- Exact-head CI/UI/Android runs for `4a39405...` were not yet visible when this checkpoint was written. Do not treat runs on `796129dc...` as evidence for the latest head.
- Existing encrypted backup tests cover wrong password, ciphertext tampering, valid restore, fresh salt/nonce, and medication history restore. Truncated backup now has explicit test coverage.
- Remaining data acceptance: full old-schema migration matrix, corrupted primary + backup recovery, restart on real Android, notification rescheduling, and production-signed install remain to be independently verified.
- No merge or release; main SHA remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- Next: obtain exact-head CI/UI/Android results for `4a39405...`; inspect all logs and artifacts. If green, perform final diff/security/data-safety review and keep release blocked until production signing and real-device gates are met.


## 25. Latest exact-head runs registered — 2026-12-04 17:38 UTC
- Latest PR #302 head remains `4a39405a864dc021634578d9fc45ddeece817ced`.
- Exact-head runs now registered:
  - CI #670 / run `47389100733`: in progress.
  - UI Evidence #181 / run `47389100838`: in progress.
  - Android Build #363 / run `47389100731`: pending.
- These are the required validation runs for the truncated-backup test commit. Previous SHA results remain historical only.
- Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 remains open/unmerged. Release remains blocked pending production signing and real-device acceptance.


## 26. Exact-head test failure and viewport-aware UI assertion — 2026-12-04 17:42 UTC
- PR #302 head 4a39405a864dc021634578d9fc45ddeece817ced validation:
  - CI #672 / run 47389100733: FAILED at Flutter Test; 220 passed, 1 failed. Dependency resolution, OSV scan and Flutter Analyze passed.
  - UI Evidence #182 / run 47389100838: SUCCESS.
  - Android Build #364 / run 47389100731: still IN PROGRESS at inspection; no final result claimed.
- Failure location: tracked_subject_medication_consumption_test.dart:197, history-entry key was not found immediately after the recorder result and reload.
- Reviewed the canonical detail widget and LoadTimelineFollowUps: the UI renders medication history from the same Timeline item and the loader retrieves children by parentId. The test's immediate visibility assumption may be affected by the scrollable viewport; this remains a hypothesis until the revised test passes.
- Updated the widget test to scroll the existing Follow-up list until the history entry is visible before asserting it. No production code was changed in this correction.
- Commit: 2703dd6f22cc9f795514ce0e2a9d99cc63678fd8.
- Exact-head CI #675 / run 47389757815 was registered and pending when inspected. No exact-head UI Evidence or Android Build run was yet visible for this commit.
- Main remains e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a; PR #302 remains open/unmerged. No release.
- Next: inspect CI #675; verify whether the scroll-aware assertion resolves the failure. Obtain exact-head UI and Android validation for 2703dd6; if the test still fails, inspect the rendered widget tree and correct the product/test path rather than weakening the assertion.


## 27. Validation after viewport-aware medication-history test — 2026-12-04 17:48 UTC
- Product branch PR #302 exact head: 2703dd6f22cc9f795514ce0e2a9d99cc63678fd8.
- UI Evidence run 47389758327: SUCCESS on this exact SHA.
- Android Build run 47389758121: IN PROGRESS on this exact SHA. Debug APK build and artifact verification/upload steps completed successfully; release-candidate APK build was still running. This is not a signed production release.
- CI run 47389757815: IN PROGRESS on this exact SHA. Dependency resolution, credential guard, dependency vulnerability scan and Flutter Analyze completed successfully; Flutter Test was still running. No test-pass claim yet.
- The previous CI failure on SHA 4a39405a (220 passed, 1 failed) was followed by the viewport-aware test adjustment at 2703dd6; the new CI result is not yet final.
- Canonical checkpoint is now docs/YADNEGAR_COMPLETION_CHECKPOINT.md on docs/yadnegar-autonomous-completion-2026-12-04. The dated duplicate was removed. Documentation PR #301 remains open/draft.
- Main SHA e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a; PR #302 remains open/unmerged. No release created.
- Next: wait for exact-head CI and Android Build conclusions. If CI passes, inspect artifacts and remaining data-safety gaps; if it fails, root-cause the exact failing test without weakening assertions.


## 28. Root cause and corrected Scrollable finder — 2026-12-04 17:55 UTC
- Exact-head CI #675 / run 47389757815 completed FAILED on 2703dd6f22cc9f795514ce0e2a9d99cc63678fd8. Result: 220 passed, 1 failed. Failure remained in medication-consumption widget test, now at scrollUntilVisible: the test passed the ListView key as the scrollable finder, but Flutter's scrollUntilVisible requires the descendant Scrollable widget. This is a test-harness finder error, not evidence that production history persistence is broken.
- UI Evidence run 47389758327 succeeded on 2703dd6.
- Android Build run 47389758121 was still running when last inspected; debug APK steps succeeded and the release-candidate build had not yet been confirmed.
- Corrected the test to locate the Scrollable descendant inside the existing keyed Follow-up ListView, preserving the history-entry assertion. No production code changed.
- New development commit: cc7b2f3e41cfe84363f90c3cfb55ba3be619796a.
- Exact-head workflows for cc7b2f3 were not yet visible when this checkpoint was written; no result is claimed.
- Main remains e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a. PR #302 open/unmerged. Documentation PR #301 open/draft. No release.
- Next: verify CI/UI/Android workflows on cc7b2f3; inspect the Android smoke/recovery run on the prior SHA; if CI fails again, inspect widget tree and list state rather than weakening the assertion.


## 29. Validation started for corrected test commit — 2026-12-04 17:57 UTC
- Latest product head: cc7b2f3e41cfe84363f90c3cfb55ba3be619796a.
- Exact-head runs registered and IN PROGRESS:
  - CI #676 / run 47391106725.
  - UI Evidence #183 / run 47391106733.
  - Android Build #365 / run 47391106734.
- Previous Android Build on 2703dd6 completed CANCELLED after debug APK build succeeded; Android smoke/recovery and release-readiness jobs were cancelled. No RC/production artifact acceptance.
- Prior CI failure root cause is recorded in section 28; the Scrollable finder correction is now under validation.
- Main e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a; PR #302 open/unmerged. No release.
- Next: collect all three exact-head conclusions and inspect failures/artifacts. Keep merge blocked until required data-safety and device checks are evidenced.


## 30. Current exact-head validation and P0 backup audit — 2026-12-04 18:02 UTC
- Product head remains cc7b2f3e41cfe84363f90c3cfb55ba3be619796a.
- UI Evidence #183 / run 47391106733: SUCCESS on exact head.
- CI #676 / run 47391106725: IN PROGRESS; credential guard, dependency resolution, OSV scan and Flutter Analyze succeeded; Flutter Test still running.
- Android Build #365 / run 47391106734: android-build job SUCCESS; debug APK verified/uploaded and release-candidate APK build step succeeded. The android-smoke-recovery job is IN PROGRESS. RC verification/upload and overall workflow conclusion not yet confirmed.
- P0 source audit reconfirmed canonical JSON repository schemaVersion 11; recognized legacy schema versions 1–11; encrypted backup envelope v1; encrypted restore validates snapshot before handing bytes to the canonical repository. Existing explicit tests cover v10→v11 medication history migration, malformed v11 history rejection, canonical history round-trip, wrong password/tampering, valid restore, fresh salt/nonce, medication history restore, and truncated backup rejection without changing existing target data.
- Important limitation: this focused test set does not yet prove the complete migration matrix, every corruption/recovery permutation, Android process-restart recovery, or real-device restore. Do not mark Backup/Restore ACCEPTED.
- Main remains e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a; PR #302 open/unmerged. No release.
- Next: collect CI and Android smoke/recovery conclusions on exact head; then extend P0 tests only where source audit demonstrates a concrete untested migration/recovery path.


## 31. Second CI failure isolated to ListView/Scrollable ancestry — 2026-12-04 18:07 UTC
- CI #676 / run 47391106725 FAILED on cc7b2f3e41cfe84363f90c3cfb55ba3be619796a: 220 tests passed, 1 failed. Flutter Analyze and security/dependency checks passed.
- The remaining failure is still the medication-history widget test. The previous correction searched for Scrollable as a descendant of the keyed ListView. Flutter's ListView builds its Scrollable as an ancestor, so that finder returned no widget and scrollUntilVisible threw StateError: No element.
- Corrected the finder to locate the Scrollable ancestor of the existing keyed ListView, retaining the actual history visibility assertion. No production code changed.
- New product commit: 1ab9aed9a72089e880e02b6d479efc9e75d5e04d. Exact-head workflow runs had not appeared at checkpoint time.
- UI Evidence #183 succeeded on cc7b2f3, not on this new commit.
- Android Build #365: android-build job succeeded; android-smoke-recovery was still in progress at last poll. No overall success or device acceptance claimed.
- Main e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a; PR #302 open/unmerged. No release.
- Next: verify all gates on 1ab9aed; if the test passes, resume P0 backup/migration recovery work. Do not merge based on prior-SHA results.


## 32. Fresh exact-head gates for corrected ListView ancestry — 2026-12-04 18:09 UTC
- Latest product head: 1ab9aed9a72089e880e02b6d479efc9e75d5e04d.
- New exact-head validation started:
  - CI #677 / run 47392375824 — IN PROGRESS.
  - UI Evidence #184 / run 47392375870 — IN PROGRESS.
  - Android Build #366 / run 47392376050 — IN PROGRESS.
- Prior Android run on cc7b2f3 completed with android-build SUCCESS but android-smoke-recovery CANCELLED; release readiness/draft/approval jobs also CANCELLED. No device-level or release acceptance.
- Prior CI #676 failed 220 passed / 1 failed due to the Scrollable finder targeting a descendant instead of the ancestor. Corrected in 1ab9aed.
- Main e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a; PR #302 open/unmerged. No release.
- Next: inspect exact-head CI result and Android smoke/recovery. Keep merge blocked pending data-safety and release gates.


## 33. P0 recovery defect found and fixed — 2026-12-04 18:16 UTC
- Reconciled PR #302 live head: `30b001cde57147229ad09e85dac6fd50b3db7283`; main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- Root cause found in canonical JSON repository recovery: an empty/whitespace primary file was treated as a valid empty database. If a valid `.bak` existed (e.g. interrupted/zero-length primary write), the normal-read path could delete the backup as staging cleanup and silently return an empty dataset.
- Fixed `_readStorageFrom` to reject empty storage by default; primary storage may be treated as empty only when no backup exists. Existing corrupt-primary recovery then promotes the valid backup. Empty staged first writes are no longer accepted as valid data.
- Added regression test: `recovers valid backup when primary storage is empty`, asserting original record ID/content are restored and backup staging file is cleaned only after recovery.
- Product commits: source fix `11f6adede021cfffdb780e2b0eb706aebbcfe7f9`; regression test `30b001cde57147229ad09e85dac6fd50b3db7283` (current PR head).
- Exact-head gates started on current head: CI #686 / run `47392800053` IN PROGRESS; UI Evidence #186 / run `47392800102` IN PROGRESS; Android Build #368 / run `47392800132` QUEUED.
- Prior exact-head UI Evidence #184 succeeded on older SHA `1ab9aed...`; CI #677 and Android #366 were still in progress at last poll and do not validate the current head.
- PR #302 remains open/unmerged. Main unchanged. No release.
- Next: collect all three exact-head gate results; if CI passes, continue auditing legacy schema migration and repository recovery edge cases without changing production data semantics.
## 34. Current gate poll — 2026-12-04 18:18 UTC
- Current PR #302 head remains `30b001cde57147229ad09e85dac6fd50b3db7283`.
- UI Evidence #186 / run `47392800102`: SUCCESS on exact head.
- CI #686 / run `47392800053`: still IN PROGRESS; credential guard, dependency resolution, OSV scan succeeded; Analyze running; Flutter Test has not started.
- Android Build #368 / run `47392800132`: still IN PROGRESS; Java 17 setup succeeded; Flutter setup running; build steps not started.
- No exact-head test or APK result yet. Main unchanged; PR #302 open/unmerged; no release.


## 35. Root cause of medication UI regression isolated; corrected test approach — 2026-12-04 18:25 UTC
- PR #302 head `30b001cde57147229ad09e85dac6fd50b3db7283` CI #686 failed: 221 tests passed, 1 failed. Analyze, dependency resolution, credential guard and OSV scan succeeded.
- Failure remained in `tracked_subject_medication_consumption_test.dart`, test “consumption action records the result and reschedules the same reminder”, at the explicit `scrollUntilVisible` call. Flutter threw `StateError: Bad state: No element` from `WidgetController.widget`; the supplied Scrollable finder did not resolve exactly one Scrollable.
- Inspected production widget: history entry is rendered inside the same keyed `ListView.separated` card; the test's explicit scrollable lookup was brittle and not needed to validate that the history record is present and can be brought into view.
- Replaced the brittle `scrollUntilVisible` + manually assembled Scrollable finder with an initial `findsOneWidget` assertion and `tester.ensureVisible(historyEntry)`, retaining a post-scroll assertion. No production behavior was changed in this correction.
- New test commit / PR head: `ee2bdb63f9d11fed8e1fef6b38914465ae3729a6`.
- Exact-head gates started on `ee2bdb6...`: CI #687 / run `47394763255` IN PROGRESS; UI Evidence #187 / run `47394763237` IN PROGRESS; Android Build #369 / run `47394763342` IN PROGRESS.
- Previous head `30b001c...`: UI Evidence #186 SUCCESS; Android Build #368 SUCCESS; CI #686 FAILED (221 passed, 1 failed).
- P0 empty-primary recovery code fix remains in the current PR head; its dedicated regression test has not yet passed in a successful CI run.
- Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 open/unmerged. No release.
- Next: verify all gates on `ee2bdb6...`; if CI fails again, inspect exact finder/widget state rather than weakening assertions. Continue P0 migration/recovery audit after CI is green.


## 36. P0 recovery hardening — validate staged and backup snapshots before promotion — 2026-12-04 18:35 UTC
- Reconciled current PR #302 head `ee2bdb63f9d11fed8e1fef6b38914465ae3729a6`; main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- UI Evidence #187 / run `47394763237`: SUCCESS on exact head `ee2bdb6...`. CI #687 / run `47394763255` and Android Build #369 / run `47394763342` were still running at last poll; neither is evidence for later commits.
- New P0 issue found by source audit: when the primary JSON file is missing, `_recoverMissingPrimary()` promoted `.bak` without validating it and discarded the staged `.tmp`. An interrupted write with a corrupt backup and a valid staged snapshot could therefore hide the recoverable newer snapshot.
- Corrected recovery order in existing repository (no parallel storage path): validate and promote a staged snapshot first; if invalid, discard only that invalid stage and validate the backup before promoting it. A corrupt backup is no longer promoted as if it were valid.
- Added regression coverage for (1) valid staged snapshot + corrupt backup + missing primary, ensuring staged data is recovered, and (2) corrupt backup without valid staged data, ensuring a clear format failure rather than promoting corrupt bytes.
- Product commits: repository fix `018badc9e62ca9be8a629a02ea7844774d82c640`; regression tests `0ed6c7b2b57f658ead41188b5953e9b676a932fd` (current PR #302 head at checkpoint).
- The earlier `ee2bdb6...` exact-head CI and Android runs do not validate this latest commit; new exact-head runs must be inspected.
- Current verified code coverage remains limited to automated tests; real-device restart/notification/restore acceptance is still absent. Backup/Restore and reminders remain PARTIAL.
- PR #302 open/unmerged; PR #301 documentation remains draft/open. Main unchanged. No production signing evidence and no release.
- Next: inspect CI/UI/Android runs for exact head `0ed6c7b...`; if CI fails, inspect the precise failing job/log. Then continue the P0 migration matrix and backup recovery tests. Do not merge until all required gates and data-safety evidence pass.


## 37. Exact-head evidence update — 2026-12-04 18:42 UTC
- Current PR #302 head: `0ed6c7b2b57f658ead41188b5953e9b676a932fd`; main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- UI Evidence #188 / run `47395281443`: SUCCESS on exact current head.
- CI #691 / run `47395281345`: IN PROGRESS; credential guard, Flutter setup, dependency resolution, dependency inventory succeeded; vulnerability scan running; Analyze and Test pending. No test pass claim yet.
- Android Build #370 / run `47395281476`: IN PROGRESS; Java 17, Flutter setup and dependency resolution succeeded; debug APK build running; release-candidate build and artifact verification not yet reached.
- The previous exact-head runs on `ee2bdb6...` were cancelled by newer PR commits and do not validate current head.
- PR #302 remains open/unmerged. PR #301 remains open/draft. No merge or release.
- Next: collect CI #691 and Android Build #370 outcomes on `0ed6c7b...`; address any real failure before further product changes. Keep migration/recovery matrix and real-device validation open.


## 38. Live execution update — 2026-12-04 18:27 UTC
- Fresh GitHub reconciliation: main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 remains open against main. Current PR #302 head is `46448985b9041690d53bad4d061256fc9d2fd388`.
- PR #302 exact-head evidence before the latest test-only correction: Android Build SUCCESS; UI Evidence SUCCESS; CI FAILED because 223 tests passed and one widget test could not find a lazy-list medication-history row (`follow-up-medication-history-med-1-dose-1`).
- Root-cause correction committed to the same PR #302 branch: the widget test now scrolls the Timeline list before asserting the nested history row. Commit: `46448985b9041690d53bad4d061256fc9d2fd388`.
- New exact-head validation started on that commit:
  - CI run `47397363507`: IN_PROGRESS.
  - UI Evidence run `47397363344`: IN_PROGRESS.
  - Android Build run `47397363216`: IN_PROGRESS.
- Previous green Android/UI runs and previous failing CI are historical for the older SHA; none is acceptance evidence for the new head.
- PR #301 remains open Draft; PR #302 remains open and unmerged. No GitHub Release exists. Production signing and real-device acceptance remain unverified.
- Product status: subject/Timeline, follow-up, next-action, Persian search/date-time, reminder, PDF/share, and backup/restore have source implementations; end-to-end acceptance is not established by this checkpoint. Medication event history is implemented in PR #302 but pending exact-head validation and product acceptance.
- Next action: inspect all three new runs and failure logs; if green, review the PR diff and fresh main comparison, then evaluate merge gates. Do not merge or release on partial evidence.


### Follow-up poll — 2026-12-04 18:27 UTC
- UI Evidence run `47397363344`: SUCCESS on exact PR #302 head `46448985b9041690d53bad4d061256fc9d2fd388`.
- CI run `47397363507`: still IN_PROGRESS; Flutter Test step is running. No exact-head test pass claim.
- Android Build run `47397363216`: still IN_PROGRESS; debug APK build step is running. No artifact availability or installability claim.
- A log-download request returned NOT_FOUND; no conclusion was inferred from that failure.
- PR #302 file review shows changes are limited to the medication history feature, existing JSON repository/schema handling, tests, and CI/build workflow configuration. No merge performed.
- Next: wait for exact-head CI and Android outcomes; inspect logs/artifact and only then decide whether the medication-history PR meets its acceptance gates.


## Live continuation — 2026-12-04 18:29 UTC
- PR #302 current head after source + regression-test correction: `4bdcf99b2d10996a6fc2d6854fa96b2420981f3c`; main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- Additional P0/P1 data-integrity defect found by source review: `RecordMedicationConsumption` loaded the current reminder from the repository but copied scheduled time, medication name, amount, and unit from the caller-provided reminder object. A stale UI object could therefore write obsolete medication details into the new immutable history event.
- Corrected the event snapshot to use `currentReminder` fields. Source commit: `55af0fdf32dacf3f527ecb2bdc75dc4290ba5b3f`.
- Added regression test proving stale caller metadata does not override the latest stored reminder. Test commit / current PR #302 head: `4bdcf99b2d10996a6fc2d6854fa96b2420981f3c`.
- Exact-head runs for the source-only commit `55af0fd`: CI and Android Build queued; UI Evidence in progress at last poll. These do not validate the subsequent test commit `4bdcf99`.
- Older UI Evidence success on `4644898` remains historical; the final head must receive its own CI/UI/Android results.
- PR #302 remains open and unmerged. PR #301 remains open Draft. No Releases are published. Main was not modified.
- Immediate next action: poll workflows on exact head `4bdcf99`; inspect any failures and Android artifact. Continue P0 backup/restore and migration acceptance after this data-integrity fix.


### Exact-head validation poll — 2026-12-04 18:29 UTC
- PR #302 exact current head `4bdcf99b2d10996a6fc2d6854fa96b2420981f3c`.
- Three fresh checks exist for this exact SHA: CI run `47398029356`, UI Evidence run `47398029163`, Android Build run `47398029161`.
- All three were still IN_PROGRESS at the last poll (Flutter setup stage); no pass/fail/artifact claim is made.
- The previous CI and Android runs on `4644898`/ `55af0fd` are not acceptance evidence for the current head.


## Live reconciliation — 2026-12-04 18:30 UTC
- Re-read this checkpoint and reconciled GitHub. Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`. PR #302 remains open/unmerged, current head `4bdcf99b2d10996a6fc2d6854fa96b2420981f3c`; PR #301 remains open Draft at `9fd1f1498e20f69523728c9963175904c548f42c`. No GitHub Release exists.
- Exact-head PR #302 checks: UI Evidence run `47398029163` SUCCESS; CI `47398029356` and Android Build `47398029161` still IN_PROGRESS at 18:30 UTC. CI Test and Android debug APK build were running. No artifact was listed yet.
- Downloading the active CI/Android job logs returned GitHub BlobNotFound/NOT_FOUND; this is a log retrieval limitation, not a workflow result. No test/build conclusion inferred.
- Backup audit on main confirms the existing AES-256-GCM + Argon2id encrypted envelope and tests for round-trip, unique salt/nonce, wrong password, ciphertext tampering, restore through the existing repository, and minimum password length. This is implementation/test evidence, not full acceptance: app-restart restore, UI end-to-end, reminder reconciliation after restore, legacy compatibility, and real-device validation remain unverified. Issue #278 remains open.
- Medication issue #224 still open; PR #302 updates the same Timeline aggregate and v11 schema, but merge is blocked pending exact-head CI/Android completion and broader restore/restart/scheduler acceptance.
- PR #302 diff spans reminder editing/consumption, Timeline persistence/schema, tests, docs, dependency lock, and workflow config. Fresh review is still required; no merge.
- Additional open issues include repeated orchestrator recovery escalations (#303–#312) and feature issues #224/#278. Do not treat repeated escalation tickets as product fixes; consolidate/close only after checking their unique evidence and actual resolution.
- Next: poll exact-head CI and Android checks and artifacts; then continue data-safety acceptance for migration, encrypted/legacy restore, reminder reconciliation and restart. Main was not modified.


## 39. Live continuation — exact-head checks and first Android artifact — 2026-12-04 (UTC)
- Re-read PR #302 and this checkpoint. Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR #302 remains open/unmerged on `4bdcf99b2d10996a6fc2d6854fa96b2420981f3c`; PR #301 remains open Draft before this checkpoint update.
- Exact-head UI Evidence run `47398029163`: SUCCESS.
- Exact-head CI run `47398029356`: IN PROGRESS at Analyze; dependency resolution, locked dependency inventory, vulnerability scan and credential guard completed successfully; Flutter tests have not started. No CI pass claimed.
- Exact-head Android Build run `47398029161`: debug APK build, verification and upload SUCCESS; release-candidate APK build still IN PROGRESS. Debug artifact `yadnegar-debug-apk`, artifact ID `15874088057`, 78,268,767 bytes, SHA-256 `6857167e832b17611356dc17d98c85132a21bf34937402bfd430265f470a5c75`. It is a Debug artifact, not a production-signed release.
- CI quality evidence artifact exists but is preliminary while Analyze/Tests remain in progress; it is not acceptance evidence.
- PR #302 source review confirms v11 Timeline medication history, migration and tests; recent code also fixes stale caller metadata being copied into a new consumption event. No review submissions or inline review threads are recorded yet.
- P0 recovery corrections already present in this PR include rejecting empty primary storage when a valid backup may exist, and validating staged/backup snapshots before promotion. Their regression tests still require a successful exact-head CI run.
- Issues #224 (medication reminder acceptance) and #278 (encrypted backup/restore acceptance) remain OPEN. #278 acceptance still requires app-restart restore, legacy compatibility, reminder reconciliation after restore, UI/device evidence and failure-mode coverage. No evidence supports closing either issue.
- No merge, production signing evidence, or GitHub Release. Main was not modified.
- Next: collect exact-head CI and Android conclusions; inspect any failing step/log. If CI passes and Android candidate artifact is produced, validate its type/signing/evidence; then continue P0 restore/restart/reconciliation acceptance. Do not merge until exact-head gates, review, and data-safety/device conditions are met.


## 40. Latest exact-head cycle — test failure isolated, APKs verified, rerun active — 2026-12-04 (UTC)
- Main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`. PR #302 remains open/unmerged, now head `683882e7fa078112ad2dd581b2c13c2e1f375234`; PR #301 remains open Draft.
- On prior exact head `4bdcf99b2d10996a6fc2d6854fa96b2420981f3c`, UI Evidence run `47398029163`: SUCCESS; Android Build run `47398029161`: SUCCESS for both Debug APK and release-mode candidate packaging.
- CI run `47398029356`: FAILURE, with 224 tests passed and 1 failed. Root cause is isolated to the UI test harness in `tracked_subject_medication_consumption_test.dart`: a presentation-only ListView key was not found as a drag target after the test action. The failure was not an application assertion about data or reminder behavior. The test was corrected by removing the brittle key-based drag and using the existing ensure-visible assertion path. Fix commit/head: `683882e7fa078112ad2dd581b2c13c2e1f375234`. No test was deleted or weakened.
- Exact-head reruns for `683882e...`: CI `47399572913` IN_PROGRESS; UI Evidence `47399572964` IN_PROGRESS; Android Build `47399572855` IN_PROGRESS. No conclusion claimed until complete.
- Prior Android artifacts were downloaded and verified: Debug ZIP digest `6857167e832b17611356dc17d98c85132a21bf34937402bfd430265f470a5c75`; release-mode candidate ZIP digest `4ad2a2dd910bdb355ed5dba4830e2e60ef4831045b5b67335f25f7a3b3473f90`. Candidate manifest reports APK SHA-256 `d8dd938973d8f3846a0223550edcaf76c9eb544cc22ad1b80e63c9d2a60d607b`, version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`, and explicitly `debug-key-release-mode-not-production-signed`. This is not a production release.
- Android smoke/recovery job on old SHA was cancelled during emulator startup/recovery proof; APK download and preflight verification completed, but no emulator recovery evidence was produced. It must be rerun on a current exact head.
- No production signing, device acceptance, merge, or GitHub Release. Main remains untouched.
- Next: finish exact-head CI/UI/Android reruns; if CI passes, rerun emulator storage-recovery proof on that same head; continue backup/restore and reminder acceptance before considering merge.


## 41. Restore feedback correction and latest live reconciliation — 2026-12-04 (UTC)
- Fresh PR #302 metadata confirms current head 8493f8e82b2e3ec6a810ceae0f403e0904afde28, base main e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a, open / unmerged / mergeable. Main remains unchanged.
- Previous head 457006d7c4d51d5edf61263b423373fce9f68442: UI Evidence run 47401162257 SUCCESS. CI run 47401161617 and Android Build run 47401161672 were still in progress at last inspection (Analyze and debug APK build respectively). These runs do not validate later restore-feedback commits.
- New source review found a P0/P1 restore-feedback defect: plain JSON and encrypted restore both swallowed reminder-scheduler reconciliation failures and still reported full restore success. Data restore may already have succeeded, so reporting total failure would also be misleading.
- Corrected both restore paths: data restore remains successful, but a scheduler failure is now reported distinctly as “data restored; reminder synchronization failed.” Added TimelineSnapshotRestoreResult.restoredWithReminderSyncFailure for the plain snapshot UI; encrypted restore shows the corresponding warning.
- Commits on PR #302 branch: 84a04bda443a7ba454604e15b1767f394a70efb6 (distinct restore result); a984377bd9c31f17745aaf6651db1d5ecd47f699 (plain restore detects scheduler failure); 3258ed1e3e931f7fff708567f58e99439a510eaf (plain restore UI warning); 8493f8e82b2e3ec6a810ceae0f403e0904afde28 (encrypted restore warning).
- Workflow lookup for the latest head returned no associated runs; exact-head validation for these new changes is NOT YET RUN/NOT VERIFIED. Do not reuse prior green UI evidence or in-progress CI/Android runs.
- Remaining P0/P1 risks: startup reconciliation still silently catches scheduler failure; scheduler reconcile() cancels existing notifications before scheduling replacements, so a mid-reconcile failure may leave reminders missing. This requires a carefully tested correction, not an unverified scheduling rewrite.
- PR #302 remains open/unmerged. PR #301 remains open/Draft. No production signing evidence, real-device acceptance, or GitHub Release.
- Next: trigger/obtain CI, UI Evidence and Android Build on exact head 8493f8e...; add tests for both restore warning outcomes; then address startup/reconcile atomicity and real restart/notification evidence. No merge until P0 data safety and all exact-head gates are satisfied.

## 42. Startup reminder reconciliation now reports failures — 2026-12-04 (UTC)
- Reconciled PR #302 live: base main `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; latest code head after this cycle: `5bf1604d82f1cc4fe66eb7bbd7002eec8494d55e`; PR remains open, unmerged, and mergeable.
- Root cause: `main.dart` silently swallowed startup `reminderScheduler.reconcile()` failures, leaving users unaware that persisted reminders might not be scheduled.
- Added one small application helper that reports reconciliation success/failure, with tests for successful scheduling, scheduler exception, and storage-loading exception.
- Startup now uses that helper and displays a Persian warning through the app's ScaffoldMessenger when reminder synchronization fails. Stored Timeline data is not changed by this handling.
- Commits: helper `6247337bc0b0fceb90369cdd7f5e9ff7d78ff72d`; tests `3e3aa55a2f7acc162f527fa85b353855cf7bdce8`; startup UI integration / current head `5bf1604d82f1cc4fe66eb7bbd7002eec8494d55e`.
- Exact-head GitHub Actions were automatically triggered for `5bf1604...`: CI run `47404810018` (#709), UI Evidence `47404810135` (#196), Android Build `47404810089` (#378). All were IN_PROGRESS at checkpoint time; no test/build pass is claimed yet.
- Source audit also reconfirmed scheduler reconciliation currently cancels all existing YadNegar notifications before rescheduling. A failure midway can leave reminders missing. No speculative scheduler rewrite was made; plugin replacement semantics and failure-recovery tests remain required.
- Plain and encrypted restore now distinguish successful data restore from failed reminder synchronization (section 41). Dedicated tests for those user-visible outcomes remain outstanding.
- PR #301 remains open/Draft; checkpoint is updated on its docs branch. Main unchanged. No merge, production signing evidence, real-device acceptance, or GitHub Release.
- Next: collect exact-head run outcomes; fix any real failure; add restore-warning coverage; then make scheduler reconciliation failure-safe with verified notification-ID behavior and test coverage. Continue P0 backup/migration/restart acceptance before any merge.

## 43. Startup warning integration corrected after exact-head Analyze failure — 2026-12-04 (UTC)
- PR #302 latest code head is now `e98c278b4e8f418ab3b7ad14af8184f4f161655d`; base main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR remains open/unmerged.
- On immediately prior head `68f86c4...`, CI run `47404975183` (#711) failed at Analyze before tests. Exact compiler diagnostic: `lib/main.dart:344:11 — named parameter scaffoldMessengerKey isn't defined`. Root cause: the key was mistakenly passed to the custom `YadNegarApp` constructor instead of the inner `MaterialApp`.
- Corrected the wiring: removed the unsupported custom-widget argument and attached the existing GlobalKey directly to `MaterialApp.scaffoldMessengerKey`. Commit/current head: `e98c278b4e8f418ab3b7ad14af8184f4f161655d`.
- Prior head `68f86c4...`: UI Evidence run `47404975143` SUCCESS; CI failed as above; Android Build run `47404975075` was still running at last poll and is not evidence for the corrected head.
- Exact-head checks triggered for `e98c278...`: UI Evidence `47405238426` IN_PROGRESS; CI `47405238335` QUEUED; Android Build `47405238309` PENDING at last poll. No exact-head pass is claimed.
- The startup reconciliation helper and three unit tests remain in the PR; the warning text was generalized to avoid claiming data loaded when the repository read itself fails.
- Next: collect CI/Android/UI outcomes on `e98c278...`; fix any exact compiler/test failures without weakening assertions. Continue P0 restore warning tests and scheduler reconciliation safety. Main remains untouched; no merge or release.

## 44. Medication-history UI test root cause corrected; exact-head reruns active — 2026-12-04 (UTC)
- Current PR #302 head: `cdc818ca83206609b79b9146b6080bbbca981673`; base main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- On prior head `e98c278...`: Analyze SUCCESS; UI Evidence run `47405238426` SUCCESS; CI run `47405238335` FAILED with 227 tests passed and 1 failed. Android Build run `47405238309` remained in progress at last inspection.
- Exact failure: `tracked_subject_medication_consumption_test.dart`, test “consumption action records the result and reschedules the same reminder”, threw `StateError: Bad state: No element` from `scrollUntilVisible`; the test's nested Scrollable finder resolved no Scrollable. The failure was in test navigation, not a failed product assertion.
- Corrected only the test navigation: the medication action and history row are in the same built follow-up card, so the test now asserts the history row exists and uses `ensureVisible(historyEntry)`; the history assertion remains and was not weakened. Commit/current head: `cdc818ca83206609b79b9146b6080bbbca981673`.
- Exact-head reruns started for `cdc818c...`: CI `47405800830`, UI Evidence `47405800858`, Android Build `47405800879`. CI and UI were IN_PROGRESS; Android was QUEUED at last poll. No pass/fail conclusion yet.
- Startup reminder synchronization now has an explicit failure result and a user-visible Persian warning; the helper's three tests cover successful reconciliation, scheduler failure, and storage-loading failure. Exact-head test status remains pending.
- Scheduler reconcile still has the cancel-before-reschedule risk; no unverified rewrite. Backup/restore device/restart acceptance, legacy backup coverage and production signing remain open.
- Next: inspect all three runs on `cdc818c...`; address any real remaining failure. Continue scheduler failure-safe design and restore acceptance. PR #302 stays open/unmerged; PR #301 stays open/Draft; main unchanged; no production release.

## 45. Restore warning regression test added; exact-head validation restarted — 2026-12-04 (UTC)
- PR #302 current code head: `28c08d4dc21a593f4ef3e34cf934916879125b35`; base main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- After fixing the brittle medication-history test scroll finder, added an explicit UI regression test for the new restore outcome: restored data is shown, old data is replaced, and the user receives the distinct reminder-sync warning. The test does not claim the reminders were scheduled.
- Current head includes the startup reconciliation helper and its three unit tests, the visible startup warning, the medication history test navigation correction, and the restore warning UI test.
- Exact-head runs triggered for `28c08d4...`: Android Build `47406057751` PENDING; UI Evidence `47406057520` IN_PROGRESS; CI `47406057622` PENDING at last poll. No result claimed yet.
- Previous head `e98c278...` had Analyze SUCCESS and UI Evidence SUCCESS, but CI FAILED with 227 passed / 1 failed due the nested Scrollable finder; the correction is in the new head and must be retested.
- Scheduler cancel-before-reschedule risk remains intentionally unfixed pending reliable plugin semantics and failure-path tests. Restart/real-device notification acceptance and legacy restore acceptance remain open.
- Next: collect all exact-head results for `28c08d4...`; correct any failures. Then continue P0 restore/migration/restart verification. PR #302 open/unmerged, PR #301 open/Draft, main unchanged, no production signing or release.

## 46. Prevent unsafe deletion of subjects with dependent follow-ups — 2026-12-04 (UTC)
- P0 data-integrity audit found that `JsonFileTimelineRepository.deleteById()` removed a tracked subject without checking whether follow-up TimelineItems still referenced its ID. This could leave orphaned follow-ups; automatic cascade deletion would risk silently destroying user history.
- Corrected in the existing repository (no parallel storage): deletion of a tracked subject now throws `TimelineItemHasFollowUpsException` when dependent follow-ups exist. The original subject and its children remain untouched. Users receive a clear Persian message to move or remove follow-ups first.
- Added repository regression test proving the delete is blocked and both parent/child IDs remain persisted; added UI regression test proving the user receives the specific explanation.
- Commits: domain guard `2d0b731d1c4078da0b4c53dbede76d88be70b7be`; repository enforcement `649ec73d771641a3db97756807df97ed03020e36`; repository test `eb44eb67fe22e67c92a0e892dd189a55e424f75b`; UI handling `33792ea2400acf30a6b304684a7bb8b70da58120`; UI test/import cleanup current code head `c350962a72e5ab7fd55d690365503bdda6eccaee`.
- Exact-head runs for `c350962...`: CI `47406496724`, UI Evidence `47406496623`, Android Build `47406496842`; all were running/queued at last poll. No pass claimed.
- Existing PR #302 work also includes immutable medication consumption history, v11 migration, backup/restore feedback, and startup reminder-sync warning. These are still pending complete exact-head validation and product acceptance.
- Next: collect all checks on `c350962...`; then continue relationship-integrity audit for child deletion, project/category/tag references, and restore validation. No merge until P0 data safety and all exact-head gates pass. Main unchanged; no production signing or release.

## 47. Medication history now updates immediately in the open detail screen — 2026-12-04 (UTC)
- PR #302 head advanced to `5fd7e0be119d65fc3c42b34886ef34b5f126659c`; base main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- On prior head `c350962...`, Analyze SUCCESS and UI Evidence SUCCESS, but CI failed with 230 tests passed / 1 failed. The remaining medication-history UI test showed that the saved history row was not present in the open detail screen after the recorder returned and the screen reloaded.
- Corrected the detail-screen state update: after the recorder returns the persisted updated TimelineItem, the existing follow-up list is replaced with that item immediately. This avoids relying on a second asynchronous reload to reflect the just-saved event. Scheduler failure still leaves the persisted history visible and reports sync failure separately.
- Commit/current head: `5fd7e0be119d65fc3c42b34886ef34b5f126659c`.
- Exact-head runs triggered: CI `47407104247` PENDING; UI Evidence `47407104402` IN_PROGRESS; Android Build `47407104383` PENDING at last poll. No result claimed yet.
- The previous CI failure's exact output was: history row key `follow-up-medication-history-med-1-dose-1` not found; the restore-warning UI test passed. The new state-update behavior must pass the same assertion on this exact head.
- Next: inspect all three runs on `5fd7e0b...`; if history still fails, inspect the saved event object and actual follow-up widget state rather than weakening the assertion. Continue data-safety and restart/notification acceptance. No merge or release.


## 48. Latest live poll — exact-head checks still running — 2026-12-04 (UTC)
- Re-read PR #302 metadata: head `5fd7e0be119d65fc3c42b34886ef34b5f126659c`, base main `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`; PR open, unmerged, mergeable.
- Exact-head UI Evidence run `47407104402`: SUCCESS; screenshot/evidence job completed.
- Exact-head CI run `47407104247`: dependency resolution, credential guard, vulnerability scan and Analyze SUCCESS; Flutter Test remains IN_PROGRESS. No full CI success is claimed.
- Exact-head Android Build run `47407104383`: Java 17, dependency resolution, Debug APK build/verification/upload SUCCESS; release-candidate APK build remains IN_PROGRESS. No final Android success or emulator recovery proof is claimed.
- Current P0/P1 implementation in PR #302 includes: append-only medication consumption history in Timeline schema v11; v10 migration preserving only the last recoverable actualTakenAt (unknown legacy fields remain null); history-preserving edits; parent deletion blocked while follow-ups exist; startup and restore reminder-sync failures surfaced distinctly; updated detail UI after successful save.
- Remaining acceptance gaps: complete CI tests; Android candidate build/evidence and recovery; end-to-end migration/backup/restore/restart validation including legacy and corrupted/wrong-password cases; reminder scheduler failure-safety and notification behavior; real Android device notification/restart acceptance; production signing credentials and signed artifact.
- PR #301 remains open Draft on `docs/yadnegar-autonomous-completion-2026-12-04`; this checkpoint update is documentation-only. Main remains unchanged.
- No merge, production signing, device acceptance, or GitHub Release.
- Next: poll exact-head CI and Android runs; inspect and fix any real failure without weakening tests. Then continue P0 restore/restart/scheduler acceptance. Keep PR #302 open until all required evidence is complete.


## 49. Live test failure diagnosis and Android recovery evidence — 2026-12-04 (UTC)
- PR #302 prior tested head: `5fd7e0be119d65fc3c42b34886ef34b5f126659c`.
- Exact-head CI run `47407104247` FAILED: 230 tests passed, 1 failed. Failing test: `tracked_subject_medication_consumption_test.dart`, assertion at line 201; expected key `follow-up-medication-history-med-1-dose-1` was absent after successful consumption recording and reminder rescheduling. This is a real UI/persistence reflection failure, not a reason to weaken the assertion.
- Android run `47407104383`: Android Build SUCCESS; emulator startup/recovery SUCCESS. Evidence log reports `startup=passed`, `recovery=passed`, `storage_marker=preserved`, `staging_cleanup=passed`. This is emulator evidence only, not physical-device acceptance.
- Release-readiness check SUCCESS on prior head `5fd7e0b...`; candidate manifest version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`, APK SHA-256 `2d3d60dd583184cec08f1f0a9389993e2c6e041b37be5d86367631f5f7014030`. Manifest explicitly says `signing=debug-key-release-mode-not-production-signed`; production signing is BLOCKED. Release draft/approval jobs were CANCELLED. No GitHub Release.
- Root-cause follow-up change committed to PR #302: after the consumption recorder persists the event, detail screen reloads the canonical repository before syncing the reminder, rather than relying solely on transient in-memory replacement. Commit/head: `128aa83bcdbefe9c701dbfeb92d51d129c89d256`. This is a corrective hypothesis and is NOT yet verified by a new CI run.
- Current PR #302 remains OPEN / UNMERGED; base main remains `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`. No workflow run or combined status is currently available for new head `128aa83...`; do not infer pass.
- Main-branch checkpoint path `docs/YADNEGAR_COMPLETION_CHECKPOINT.md` returned 404; authoritative current checkpoint remains on PR #301 documentation branch, not main.
- Next: obtain exact-head CI on `128aa83...`; confirm medication history row appears and full suite passes. If not, debug repository reload/data shape and keep regression assertion. Then complete backup/restore edge cases, real-device notification/restart acceptance, and production signing. No merge/release until all gates pass.


## 50. ادامه اجرای مستقل — بازآزمایی اصلاح تاریخچه مصرف — 2026-12-04 (UTC)
- بازخوانی زنده PRها: PR #302 باز، غیر Draft، ادغام‌نشده و mergeable؛ شاخه `fix/medication-consumption-history-v11-2026-12-04` روی head `128aa83bcdbefe9c701dbfeb92d51d129c89d256` و base main برابر `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a` است.
- PR #301 همچنان باز و Draft است؛ شاخه مستندات `docs/yadnegar-autonomous-completion-2026-12-04` روی head `96f0d12a512cadbc618c95101f83280aa6e3f948`. Checkpoint مرجع در همین شاخه است؛ مسیر آن در main موجود نیست.
- اجرای دقیق head فعلی: UI Evidence #204 / run `47408658443` SUCCESS؛ CI #724 / run `47408658465` در حال اجرای Flutter Test پس از موفقیت dependency resolution، OSV scan و Analyze؛ Android Build #386 / run `47408658375` در حال ساخت Debug APK پس از موفقیت Java 17 و dependency resolution. هنوز نتیجه نهایی CI و Android روی این SHA نداریم.
- Combined commit status خالی است؛ نتیجه مثبت از آن قابل استنتاج نیست. هیچ تست قدیمی به این SHA تعمیم داده نمی‌شود.
- بازبینی کد فعلی: تاریخچه مصرف همچنان در Timeline canonical aggregate و Repository موجود نگهداری می‌شود؛ Schema فعلی 11 است. سرویس Backup رمزنگاری‌شده از Argon2id و AES-256-GCM استفاده می‌کند و پیش از Restore، محتوای رمزگشایی‌شده را با Repository موقت اعتبارسنجی می‌کند. این بازبینی کد به‌تنهایی اثبات کامل سناریوهای Restore/دستکاری فایل/رمز اشتباه یا دستگاه واقعی نیست.
- نقص حذف موضوع دارای پیگیری وابسته با جلوگیری از حذف محافظت شده است؛ حذف دسته‌بندی/برچسب مرتبط نیز در Repository رد می‌شود. پوشش کامل تمام روابط و سناریوهای Restart/اعلان هنوز نیازمند پذیرش بیشتر است.
- مانع جاری: تکمیل CI و Android روی head دقیق `128aa83...`؛ سپس بررسی نتیجه تست تاریخچه دارو. پس از آن باید ایمنی Scheduler در شکست میانی، سناریوهای Backup/Restore و اعلان/Restart روی دستگاه واقعی تعیین تکلیف شوند.
- وضعیت انتشار: PR #302 ادغام نشده؛ PR #301 ادغام نشده؛ Production signing و Release واقعی همچنان اثبات نشده‌اند. هیچ Merge یا Release انجام نشده است.
- اقدام بعدی: دریافت نتیجه نهایی runهای `47408658465` و `47408658375`؛ در صورت شکست، بررسی لاگ و اصلاح علت واقعی بدون حذف/تضعیف تست. سپس ادامه P0 داده و Restore.


## 51. بازآزمایی ناموفق تاریخچه دارو و ساخت اندروید — 2026-12-04 (UTC)
- بازخوانی Checkpoint قبلی و PRها انجام شد. PR #302 باز، غیر Draft و ادغام‌نشده است؛ شاخه توسعه `fix/medication-consumption-history-v11-2026-12-04` روی SHA `128aa83bcdbefe9c701dbfeb92d51d129c89d256`؛ base/main برابر `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- PR #301 باز و Draft است؛ Checkpoint در شاخه `docs/yadnegar-autonomous-completion-2026-12-04` قرار دارد و head آن پیش از این ثبت جدید `e17eeb8ecde0f6968379a186bf924178515d1de3` بود.
- نتیجه قطعی CI روی SHA `128aa83...`: run `47408658465` FAILED؛ Analyze و اسکن وابستگی‌ها موفق، اما تست‌ها 230 موفق و 1 ناموفق. همان تست `tracked_subject_medication_consumption_test.dart` در خط 201 شکست خورد؛ کلید تاریخچه `follow-up-medication-history-med-1-dose-1` در UI پیدا نشد. اصلاح `await _reload()` مشکل را رفع نکرده است؛ نباید به‌عنوان اصلاح موفق معرفی شود و تست نباید تضعیف شود.
- Android Build run `47408658375`: ساخت Debug APK و Release-Candidate APK و بررسی/بارگذاری Artifactها موفق. مرحله Emulator startup/storage recovery هنوز در حال اجرا هنگام این Checkpoint بود؛ بنابراین نتیجه بازیابی شبیه‌ساز هنوز اعلام نمی‌شود. این Artifactها به‌تنهایی Production-signed نیستند.
- UI Evidence run `47408658443`: SUCCESS.
- ریشه دقیق شکست UI هنوز قطعی نشده است. بازبینی کد نشان می‌دهد نمایش ردیف تاریخچه مشروط به غیرخالی بودن `medicationConsumptionHistory` روی follow-up بارگذاری‌شده است؛ تست انتظار دارد رکورد `dose-1` بعد از ذخیره و reload در همان UI دیده شود. اقدام بعدی باید با افزودن/بررسی assertion مستقیم روی داده بارگذاری‌شده و بررسی state/ساختار Widget مشخص کند رکورد در Repository هست ولی UI نمی‌سازد، یا در مسیر ذخیره/خواندن از دست می‌رود. هیچ حدسی به‌عنوان علت قطعی ثبت نشود.
- معماری فعلی همچنان یک Timeline Repository و Schema 11 دارد؛ Backup رمزنگاری‌شده و محافظت از حذف موضوع دارای پیگیری در کد وجود دارند، اما پوشش کامل مهاجرت/Restore و تمام روابط هنوز پذیرفته نشده است.
- وضعیت انتشار: PR #302 ادغام نشده؛ PR #301 ادغام نشده؛ امضای Production و انتشار واقعی اثبات نشده‌اند.
- اقدام بعدی: ریشه‌یابی failure در مسیر داده→reload→widget، اصلاح در همان شاخه PR #302، اجرای تست اختصاصی و کل CI روی SHA جدید؛ سپس تکمیل بررسی Restore و اعلان/Restart.


## 52. تکمیل شواهد Android و تثبیت مانع تاریخچه مصرف — 2026-12-04 (UTC)
- بازخوانی زنده PRها: PR #302 باز، غیر Draft و ادغام‌نشده؛ head کد `128aa83bcdbefe9c701dbfeb92d51d129c89d256`؛ base/main `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`. PR #301 باز و Draft؛ head شاخه مستندات `82f284c752f06d53aa6508b189328112d6da1934`.
- CI run `47408658465` روی head دقیق `128aa83...` تکمیل و FAILED شد: Analyze و بررسی وابستگی‌ها موفق؛ Flutter tests برابر 230 موفق و 1 ناموفق. لاگ دقیق شکست همان تست تاریخچه مصرف دارو در خط 201 و نبود کلید `follow-up-medication-history-med-1-dose-1` در UI است. اصلاح reload در همین SHA نیز مشکل را حل نکرده است.
- Android Build run `47408658375` روی همان head کامل و SUCCESS شد: Debug APK و Release-Candidate APK ساخته و بررسی شدند؛ آزمون Emulator نیز SUCCESS شد. لاگ بازیابی: `startup=passed`، `recovery=passed`، `storage_marker=preserved` و `staging_cleanup=passed`. این مدرک شبیه‌ساز است و جای تست دستگاه واقعی را نمی‌گیرد.
- مرحله Release approval فقط بسته شواهد را ساخت؛ در لاگ صریحاً `production_signing=blocked`، مانع `debug-key-release-mode-not-production-signed` و `mutation_performed=none` ثبت شده است. هیچ Tag یا GitHub Release واقعی ساخته نشد.
- UI Evidence run `47408658443` SUCCESS است.
- برای ریشه‌یابی failure، فایل‌های Detail UI، تست UI، Recorder، Loader، مدل Timeline و Repository بازبینی شدند. Recorder رویداد را در Repository ذخیره می‌کند؛ Loader پیگیری‌ها را با `parentId` فیلتر می‌کند؛ نمایش ردیف تاریخچه نیز به غیرخالی بودن `medicationConsumptionHistory` وابسته است. با این حال علت دقیق اینکه رکورد `dose-1` در Widget ظاهر نمی‌شود هنوز اثبات نشده؛ هیچ تغییر کدی یا ادعای رفع در این چرخه انجام نشد.
- اقدام بعدی: تست تشخیصی را طوری گسترش بده که بلافاصله پس از ثبت، تاریخچه را هم از `findById` و هم از `LoadTimelineFollowUps` بخواند و وضعیت دقیق داده و Widget را جدا کند؛ سپس فقط علت اثبات‌شده را در همان PR #302 اصلاح و تست اختصاصی و CI را روی SHA جدید اجرا کن. تست فعلی حذف یا تضعیف نشود.
- PR #302 و PR #301 ادغام نشده‌اند؛ main تغییر نکرده؛ پذیرش دستگاه واقعی، پوشش کامل Restore/مهاجرت/اعلان‌ها و امضای Production همچنان باز هستند. Merge و Release مجاز نیست.


## 53. تفکیک ذخیره تاریخچه از بارگذاری پیگیری — 2026-12-04 (UTC)
- برای ریشه‌یابی failure، تست موجود بدون حذف یا تضعیف assertion اصلی گسترش یافت: پس از ثبت مصرف، اکنون تاریخچه مستقیماً از داده Repository و جداگانه از `LoadTimelineFollowUps` نیز بررسی می‌شود؛ این کار مشخص می‌کند شکست پیش از Widget در ذخیره/خواندن داده رخ داده یا فقط در نمایش جزئیات.
- Commit جدید تست روی PR #302: `c52cc721f1fdfd7466839bc487e5ea24ecf0e6b6`. PR همچنان OPEN / UNMERGED / non-Draft؛ base/main `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- بلافاصله پس از ثبت commit، GitHub هنوز Workflow run مرتبطی برای SHA جدید برنگرداند؛ بنابراین نتیجه تست/CI روی این SHA فعلاً در دسترس نیست و هیچ موفقیتی ادعا نمی‌شود.
- اقدام بعدی: دریافت runهای exact-head برای `c52cc721...`؛ اگر assertionهای Repository و Loader موفق و assertion Widget ناموفق باشند، تمرکز اصلاح فقط روی چرخه state/render صفحه جزئیات خواهد بود. اگر یکی از assertionهای داده شکست بخورد، همان مسیر persistence/load بررسی می‌شود.
- Checkpoint این چرخه در PR #301 ثبت می‌شود؛ main بدون تغییر است. Merge/Release همچنان ممنوع تا همه Gateها و پذیرش‌های داده و دستگاه تکمیل شوند.


## 54. اجرای تست تفکیکی و شواهد تصویری — 2026-12-04 (UTC)
- PR #302 روی head `c52cc721f1fdfd7466839bc487e5ea24ecf0e6b6` باز، غیر Draft و ادغام‌نشده است؛ base/main همچنان `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`. PR #301 نیز باز و Draft است.
- اجرای دقیق همین SHA: UI Evidence run `47412105656` با نتیجه SUCCESS؛ گام Analyze در CI run `47412105883` SUCCESS؛ گام‌های Dependency و OSV نیز SUCCESS. مرحله Test هنوز IN_PROGRESS است.
- Android Build run `47412106042` هنوز IN_PROGRESS؛ Java 17، راه‌اندازی Flutter و دریافت وابستگی‌ها موفق؛ ساخت Debug APK در حال اجرا و هنوز نتیجه نهایی ندارد.
- تست تشخیصی commit `c52cc721...` اکنون پس از ثبت مصرف، وجود `dose-1` را مستقیماً در Repository و خروجی `LoadTimelineFollowUps` assert می‌کند و سپس assertion اصلی Widget را حفظ می‌کند. هنوز نتیجه این assertionها در CI منتشر نشده؛ هیچ علت قطعی برای نقص UI اعلام نمی‌شود.
- اقدام بعدی: منتظر نتیجه کامل Test و Android Build بمان؛ در صورت شکست تست، لاگ و اولین assertion ناموفق تعیین‌کننده مرز مشکل است. فقط پس از اثبات، اصلاح محدود در همان PR انجام شود. تست رگرسیون حذف یا تضعیف نشود.
- هیچ Merge یا Release انجام نشده؛ تست دستگاه واقعی، پذیرش کامل Restore/مهاجرت/اعلان‌ها و Production signing همچنان باز هستند. main بدون تغییر است.


## 55. اجرای موازی مسیر پشتیبان‌گیری و حفظ داده — 2026-12-04 (UTC)
- طبق درخواست مالک، بدون انتظار برای پایان CI تاریخچه دارو، مسیر مستقل پشتیبان‌گیری بررسی و هم‌زمان پیش برده شد.
- Audit شاخه main نشان داد موتور رمزگذاری موجود است و از snapshot معتبر Repository استفاده می‌کند؛ AES-256-GCM و Argon2id، salt/nonce تصادفی، نسخه‌بندی envelope و اعتبارسنجی پیش از Restore در کد حاضرند. این چرخه موتور موازی ایجاد نکرد.
- شکاف آزمون مستقل: پوشش صریح باقی‌ماندن داده مقصد در صورت رمز اشتباه/دستکاری فایل، و حفظ فیلدهای Reminder دارویی پس از رمزگذاری و بازیابی، در تست‌های موجود کامل نبود.
- سه آزمون افزوده شد: بازیابی Reminder دارویی با حفظ نام/مقدار/واحد/فاصله/زمان برنامه‌ریزی/آخرین مصرف؛ رد Restore با رمز اشتباه بدون جایگزینی داده موجود؛ رد Restore فایل دستکاری‌شده بدون جایگزینی داده موجود.
- تغییر فقط در تست موجود انجام شد، بدون تغییر موتور ذخیره یا ساختار داده. شاخه: `test/encrypted-backup-medication-and-fail-closed-2026-12-04`؛ commit: `00d6fbc002da518a7adb5659fcbe282ed032e746`. PR #278 از Issue موجود تبدیل شد؛ باز، Draft، ادغام‌نشده؛ base/main `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`.
- CI PR #278 run `47412773377` شروع شده و هنوز نتیجه نهایی ندارد. هیچ تستی در این چرخه هنوز PASS اعلام نمی‌شود.
- مسیر Restore رمزگذاری‌شده در `lib/main.dart` بررسی شد: پس از Restore، Reminderها reconcile می‌شوند اما خطای reconcile بی‌صدا نادیده گرفته می‌شود و پیام موفقیت کامل نمایش داده می‌شود. این یک نقص گزارش‌دهی/قابلیت اطمینان مستقل است؛ برای اصلاح امن باید پیام «بازیابی انجام شد، همگام‌سازی یادآورها ناموفق بود» از موفقیت کامل تفکیک و تست شود. فعلاً تغییر کد در این بخش انجام نشده.
- PR #302 نیز مستقل ادامه دارد: CI روی head `c52cc721...` دوباره در حال اجراست؛ Android Build گام ساخت Debug APK را با موفقیت گذرانده اما کل زنجیره هنوز کامل نیست؛ UI Evidence قبلاً SUCCESS شده.
- اقدام موازی بعدی: نتیجه CI دقیق PR #278 و PR #302 را دریافت کن؛ سپس شکاف پیام‌رسانی خطای reconcile را با آزمون رگرسیون محدود اصلاح کن. مسیر Calendar auto-sync Issue #292 مستقل و هنوز بدون implementation قابل‌اثبات در main است؛ پیش از شروع آن باید foundation فعلی Android Calendar و مرزهای permission/destination بررسی شود. Production signing Issue #185 نیازمند Secret/keystore مالک است و بدون آن قابل تکمیل نیست.
- main بدون تغییر؛ هیچ Merge یا Release انجام نشده.


## 56. تکمیل ایمنی Restore و پیام‌رسانی Reminder — 2026-12-04 (UTC)
- مسیر مستقل پشتیبان‌گیری در PR #278 ادامه یافت؛ head فعلی `f74e636ddfc3e617ae15b608de494bbb8c3480bf`، base/main `e32b68c0162b4bab67cbd07b6e9bd5c6a4b1377a`، باز و Draft.
- علاوه بر سه تست جدید بخش 55، یک نقص واقعی در مسیر Restore کشف و اصلاح شد: پیش از این، پس از بازیابی موفق، اگر همگام‌سازی Reminderها شکست می‌خورد، خطا بی‌صدا نادیده گرفته می‌شد و برنامه پیام موفقیت کامل می‌داد.
- اصلاح در همان مسیرهای موجود انجام شد: نتیجه Restore اکنون حالت مستقل `restoredReminderSyncFailed` دارد؛ بازیابی موفق باقی می‌ماند اما UI به‌جای موفقیت کامل، هشدار روشن «اطلاعات بازیابی شد؛ همگام‌سازی یادآورها انجام نشد» نشان می‌دهد. مسیر پشتیبان رمزگذاری‌شده نیز همین هشدار را نمایش می‌دهد.
- تست UI رگرسیون برای نمایش هشدار پس از بازیابی موفق و شکست همگام‌سازی افزوده شد. تغییرات فایل‌ها: `main.dart`، `timeline_snapshot_restore_action.dart`، `timeline_home.dart` و تست `timeline_snapshot_restore_flow_test.dart`.
- CI روی head قبلی PR #278 (`00d6fbc...`) شروع شده بود؛ برای head جدید `f74e636...` هنوز Workflow run در GitHub برنگشته است. تا اجرای exact-head هیچ PASS ادعا نمی‌شود.
- PR #302: head `c52cc721...`؛ UI Evidence SUCCESS؛ CI در حال اجرای مجدد مرحله setup و Test هنوز به پایان نرسیده؛ Android Debug APK ساخته شده، Artifact upload در جریان و بقیه زنجیره هنوز نهایی نشده است.
- اقدام بعدی: exact-head CI/Android برای PR #278 را دریافت کن؛ اگر run برای head جدید ایجاد نشد، با روش مجاز workflow همان PR را اجرا کن. هم‌زمان نتیجه PR #302 را دنبال کن؛ برای مشکل تاریخچه دارو تا اولین assertion شکست‌خورده، هیچ فرضیه‌ای را قطعی نکن.
- هیچ تغییری در main؛ Merge و Release انجام نشده.


## 57. جداسازی قطعی شکست UI دارو از مسیر داده — 2026-12-04 (UTC)
- CI روی head `c52cc721f1fdfd7466839bc487e5ea24ecf0e6b6` تکمیل شد و FAILED بود. Analyze موفق؛ تست‌های جدید Repository و `LoadTimelineFollowUps` در همان تست مصرف دارو موفق شدند؛ شکست فقط در assertion کلید UI `follow-up-medication-history-med-1-dose-1` در خط 210 رخ داد.
- بنابراین در این اجرا داده تاریخچه پس از ثبت در Repository وجود داشت و Loader آن را برمی‌گرداند؛ شکست بعدی در پیدا کردن ردیف در Widget بود. هنوز معلوم نیست علت production UI باشد یا تست به‌علت lazy ListView، آیتم خارج viewport را پیش از ساخت جست‌وجو کند.
- اصلاح تست انجام شد: قبل از جست‌وجوی ردیف تاریخچه، فهرست پیگیری canonical با `scrollUntilVisible` تا کارت دارو پیمایش می‌شود؛ سپس ردیف تاریخچه assert می‌شود. هیچ assertion داده یا UI حذف/تضعیف نشده است.
- Commit جدید PR #302: `772539cdd520a876ccbd70718b3f7d5bbccbbd8a`. در زمان ثبت Checkpoint هنوز Workflow run exact-head برنگشته؛ نتیجه‌ای ادعا نمی‌شود.
- Android Build قبلی PR #302 روی head `c52cc721...` کامل و SUCCESS شد؛ Debug APK، Release-Candidate APK و بررسی Artifact موفق بودند. آزمون Emulator startup/storage recovery هنوز IN_PROGRESS بود و نتیجه‌اش هنوز تأیید نشده.
- PR #278 مستقل: head `f74e636ddfc3e617ae15b608de494bbb8c3480bf`؛ UI Evidence SUCCESS؛ CI و Android Build IN_PROGRESS. تست‌های جدید حفاظت داده و هشدار همگام‌سازی در CI هنوز نتیجه نهایی ندارند.
- گام بعدی: exact-head CI PR #302 را دریافت کن؛ اگر تست موفق شد، داده و Widget روی همان SHA پذیرفته می‌شوند؛ اگر شکست خورد، اولین assertion ناموفق را بخوان و فقط همان مرز را اصلاح کن. هم‌زمان PR #278 را تا پایان CI/Android و recovery دنبال کن.
- هیچ Merge/Release؛ main بدون تغییر.


## 58. رفع مانع وابستگی در اعتبارسنجی موازی — 2026-12-04 (UTC)
- CI نخست PR #278 روی base قبلی `main/e32b68c...` در مرحله Test با خطای بیرونی وابستگی شکست خورد: `image 4.11.0` متد `ZLibDecoder.decodeLazy` را از `archive 4.0.9` می‌خواهد. این همان ناسازگاری ثبت‌شده در PR #294 است و از تغییرات پشتیبان‌گیری ناشی نشده است.
- لاگ همان اجرا نشان داد تمام تست‌های افزوده PR #278 موفق شدند: بازیابی Reminder دارویی، عدم تخریب داده مقصد با رمز اشتباه و فایل دستکاری‌شده، و تست هشدار پس از شکست همگام‌سازی Reminder. اما چون سه تست دیگر به علت compile وابستگی بارگذاری نشدند، کل CI FAILED است و PR هنوز تأیید نمی‌شود.
- برای جلوگیری از تکرار شکست شناخته‌شده و بدون کپی‌کردن اصلاح وابستگی، PR #278 به‌صورت stacked موقت روی شاخه PR #294 (`ci/fix-image-zlibdecoder-compat`) تنظیم شد؛ base SHA فعلی آن `990b6b10a1f7edb845e381581dcfbd4e4dbaa5ee` است. در توضیح PR قید شد پس از ادغام #294 باید به main بازپایه‌گذاری شود و #278 پیش از آن ادغام نشود.
- اعتبارسنجی مجدد #278 در حال اجراست: CI run `47413112574` attempt جدید، مرحله بررسی آسیب‌پذیری وابستگی‌ها در جریان؛ Android Build run `47413112624` attempt جدید، راه‌اندازی Flutter در جریان؛ UI Evidence `47413112916` SUCCESS.
- PR #302 روی head `772539cdd520a876ccbd70718b3f7d5bbccbbd8a`: UI Evidence run `47413327436` SUCCESS؛ CI run `47413327118` در مرحله Test؛ Android run `47413327308` در مرحله ساخت Debug APK. نتیجه نهایی هنوز مشخص نیست.
- PR #302 شکست قبلی را در تست UI ثبت کرده بود، درحالی‌که assertionهای Repository و Loader موفق بودند. اصلاح بعدی فقط تست را به پیمایش صریح ListView تنبل پیش از جست‌وجوی ردیف تاریخچه مجهز کرد؛ منتظر CI exact-head جدید هستیم.
- ممیزی Calendar Issue #292 در main نشان داد هیچ وابستگی یا permission/MethodChannel مربوط به Android Calendar Provider در `pubspec.yaml`، Manifest یا MainActivity فعلی وجود ندارد. این قابلیت هنوز foundation اجرایی ندارد؛ پیاده‌سازی آن نیازمند یک برش مستقل شامل انتخاب تقویم مقصد، مجوزها، mapping پایدار و جلوگیری از duplicate است. هیچ integration ناقص یا موازی ساخته نشد.
- main بدون تغییر؛ هیچ Merge یا Release انجام نشده.


## 59. آخرین ریشه‌یابی دو مسیر هم‌زمان — 2026-12-04 (UTC)
- PR #302: اجرای تست روی head `772539c...` شکست خورد چون finder مربوط به `Scrollable` داخل فهرست پیگیری درختی پیدا نشد؛ شکست مربوط به خود تست پیمایش بود، نه منطق محصول. تست برای پیمایش به روش مستقیم کارت دارو و سپس جست‌وجوی ردیف تاریخچه ساده شد. head جدید: `cb9ef7ead86cc681b96ef0313371e376767e962d`. UI Evidence روی این head SUCCESS است؛ CI run `47413790398` در مرحله Test و Android run `47413790463` در ساخت Debug APK است. نتیجه نهایی هنوز مشخص نیست.
- PR #278: CI run `47413112574` روی head `f74e636...` و base موقت #294، Analyze SUCCESS؛ Test در حال اجرا. تست‌های افزوده در اجرای قبلی همگی PASS شده بودند، اما کل آن اجرا به علت ناسازگاری image/archive شکست داشت؛ اکنون CI مجدد پس از stacking در جریان است.
- Android Build PR #278 روی همان head شکست خورد؛ Gradle فقط خطای `25.0.5.1` را در بخش What went wrong ثبت کرده است. در اجرای موفق PR #294، NDK `27.0.12077973` به‌صورت خودکار نصب شد؛ در اجرای PR #278 هیچ مرحله نصب NDK در لاگ دیده نشد. علت دقیق این تفاوت هنوز مشخص نیست؛ نباید حدس را به‌عنوان ریشه قطعی ثبت کرد. نیازمند لاگ stacktrace/بازاجرای کنترل‌شده است.
- اصلاحات Restore در PR #278 از نظر Analyze موفق شده‌اند؛ تست UI هشدار هم در اجرای قبلی PASS شده است. این PR تا رفع مانع Android Build و سبز شدن CI/Android exact-head، Draft و غیرقابل ادغام باقی می‌ماند.
- اقدام بعدی: دریافت نتیجه CI PR #302 روی head `cb9ef7ea...`؛ اگر تست باز هم شکست خورد، لاگ تازه را مبنا قرار بده. برای #278، CI را تا پایان دنبال کن و خطای NDK را با stacktrace/مقایسه setup موفق PR #294 مشخص کن؛ هیچ تغییر NDK حدسی انجام نده.
- main بدون تغییر؛ Merge/Release انجام نشده.


## 60. ادامه فرمان مالک نسخه ۲.۰ — 2026-12-04 (UTC)

### Checkpoint زنده
- main پس از ادغام PR #294 روی SHA `d7085d76b130ced4d0373f7ba1602db7a1506c8d` است؛ این SHA با Branch API زنده تأیید شده است.
- PR #294 ادغام شد؛ تغییرات آن فقط زیرساخت وابستگی/قفل نسخه و JDK 17 برای Android بود. exact-head CI #636، UI Evidence #161 و Android Build #343 روی head آن موفق بودند؛ compare پیش از ادغام ahead=9 و behind=0 بود.
- Post-main CI #741 روی SHA فعلی main موفق است. Post-main Android Build #391، ساخت و بررسی Debug APK و Release Candidate را موفق گذرانده؛ Emulator startup/storage recovery هنوز در حال اجراست و تا پایان آن موفقیت کامل زنجیره اعلام نمی‌شود.

### مرحله B — تاریخچه مصرف دارو
- PR #302 روی main جدید بازپایه‌گذاری شد؛ dependency/workflow changes تکراری PR #294 از Scope خارج شدند.
- Base: `d7085d76b130ced4d0373f7ba1602db7a1506c8d`; Head فعلی: `fdccbc9658450c8949910a42014e8f496ae9a7dd`؛ compare: ahead=23, behind=0؛ Scope دقیقاً 21 فایل محصول/تست/مستند است.
- شکست CI روی head قبلی `cb9ef7ead86cc681b96ef0313371e376767e962d`: Analyze موفق، UI Evidence موفق، Android Build موفق، اما 230 تست موفق و یک تست UI شکست‌خورده؛ علت `Bad state: No element` در `WidgetController.ensureVisible` هنگام تلاش برای استفاده دوباره از عنصر فهرست پس از reload.
- تست بازآرایی شد: سناریوی شکست Scheduler اکنون روی صفحه جزئیات تازه و Repository مستقل اجرا می‌شود؛ Assertionهای موفقیت تاریخچه و شکست Scheduler حفظ شده‌اند. هیچ تستی حذف یا تضعیف نشده است.
- روی head فعلی: CI #745 / run `47420222494` در حال اجرا؛ UI Evidence #212 / run `47420222513` موفق؛ Android Build #395 / run `47420222434` در حال اجرا. تا پایان CI و Android هیچ Merge مجاز نیست.
- مهاجرت v10 به v11 فقط آخرین actualTakenAt قابل‌بازیابی را به یک رخداد تاریخچه تبدیل می‌کند؛ رخدادهای قدیمی‌تری که پیش‌تر overwrite شده‌اند از داده موجود قابل بازیابی نیستند. مقادیر نامعلوم حدس زده نمی‌شوند.

### مرحله C — پشتیبان رمزگذاری‌شده
- PR #278 روی main جدید بازپایه‌گذاری شد؛ Base `d7085d76b130ced4d0373f7ba1602db7a1506c8d`، Head `666d2c3521225279edad9e79e05cb63676fca006`؛ compare ahead=5, behind=0 و Scope دقیقاً پنج فایل است.
- PR #278 از Draft خارج شد تا پذیرش exact-head ممکن شود؛ هنوز Workflow evidence نهایی روی head آن در دسترس نیست.
- Scope آن شامل AES-256-GCM/Argon2id روی snapshot موجود، fail-closed برای رمز اشتباه و فایل دستکاری‌شده، حفظ وضعیت یادآور دارو، و پیام روشن هنگام شکست Reminder reconciliation بعد از Restore است.
- چند فایل این PR با PR #302 هم‌پوشانی دارند؛ پس از تعیین تکلیف #302 باید PR #278 دوباره compare و به کوچک‌ترین Scope مستقل تبدیل شود تا تغییرات یکسان دوباره Merge نشوند.

### موانع پذیرش و تحویل
- هیچ Merge دیگری در این Checkpoint انجام نشده است.
- آزمون ۱۵ مرحله‌ای روی گوشی واقعی هنوز اجرا نشده؛ شواهد Emulator جایگزین UAT دستگاه واقعی نیست.
- امضای Production در این فرمان شرط تحویل APK محلی نیست؛ Debug/internal APK قابل قبول است. هیچ keystore، رمز یا token نباید وارد مخزن شود.
- فهرست دقیق P1-01 تا P1-18 و تعریف مکتوب ۸ قاعده حفظ داده در اسناد جاری مخزن پیدا نشد؛ این دو مجموعه نباید حدس زده شوند و برای بستن نسخه اول باید از قرارداد دقیق مالک یا سند مرجع بازیابی شوند.
- هنوز Release نهایی، Tag، UAT واقعی یا Checkpoint نهایی ساخته نشده است.

### اقدام بعدی
1. نتیجه exact-head CI #745 را دریافت کن؛ اگر شکست خورد، اولین assertion/لاگ را ریشه‌یابی کن و فقط همان علت را اصلاح کن.
2. Android Build #395 و Post-main Android #391 را تا پایان Emulator recovery دنبال کن.
3. پس از سبزی #302، PR #278 را با main جدید بازپایه‌گذاری و هم‌پوشانی فایل‌ها را حذف کن؛ سپس exact-head CI/UI/Android را اجرا کن.
4. Checkpoint و راهنمای ۱۵ مرحله‌ای UAT را با SHA نهایی به‌روز کن؛ UAT واقعی فقط با اجرای روی دستگاه فیزیکی و ثبت نتیجه قابل اعلام است.


## 61. فرمان اجرایی نسخه اول — 2026-12-05 (Iran local date)

### تطبیق زنده
- main: `e07b74495d1e3002ebffb82d2a3ef0a02f6cdba9`.
- PR #294 ادغام‌شده؛ مرحله A بسته است و تکرار زیرساخت ممنوع.
- PR #302 باز، base دقیقاً main؛ head هنگام ثبت این Checkpoint: `59c851d6dcb043af5028fc29704212733abd326b`; compare: ahead=36, behind=0, 22 فایل.
- PR #278 باز و غیرقابل ادغام تا بازپایه‌گذاری؛ head `cd5dfad4562d5bd731a5b4fa21901fa436202701`; CI #747، UI #213 و Android/Recovery #396 روی همین head SUCCESS؛ اما base آن `d7085d76...` و نسبت به main یک commit عقب است و پنج فایل با #302 هم‌پوشانی دارد.
- Issue #292 همچنان خارج از محدوده نسخه اول و فریز است.

### مرحله B — ریشه‌یابی و اصلاح UI مصرف دارو
- روی head قبلی `de64e8afb8121843a36a0afd0c5ba291cd7c6dc2`، 231 تست موفق و یک تست UI ناموفق بود؛ Repository و Loader تاریخچه را درست بازمی‌گرداندند.
- علت اول قطعی شد: تست در زمان غیرفعال‌بودن دکمه «مصرف کردم» tap دوم می‌زد؛ gesture به ListTile والد می‌رسید و فرم ویرایش را باز می‌کرد. در نتیجه finder صفحه جزئیات را در route خارج از دید جست‌وجو می‌کرد.
- اصلاح محصول در `tracked_subject_detail.dart`: تا پایان ثبت مصرف، tap کارت همان پیگیری نیز غیرفعال است؛ tap دوم نه ثبت تکراری می‌سازد و نه فرم ویرایش را باز می‌کند.
- تست، disabled state دکمه و ListTile، عدم افزایش callCount و بازفعال‌شدن دکمه پس از اتمام را assert می‌کند.
- شکست دوم تست مربوط به خارج بودن دکمه مسیر Scheduler failure از viewport بود؛ `ensureVisible` اضافه شد. تعداد فراخوانی Recorder و Scheduler نیز assert می‌شود.
- instrumentation تشخیصی MEDDBG و debugDumpApp حذف شده است؛ هیچ لاگ موقتی در محصول/تست باقی نمانده.
- head فعلی این Checkpoint: `59c851d6dcb043af5028fc29704212733abd326b`.
- CI #765 / run `47438064036`: Analyze هنوز در حال اجرا بود و Test در حال اجرا؛ نتیجه نهایی ثبت نشده.
- UI Evidence #227 / run `47438064039`: در حال اجرا.
- Android Build #411 / run `47438064117`: در حال ساخت Debug APK.
- هیچ Merge انجام نشده است.

### مرحله C — پشتیبان رمزگذاری‌شده
- PR #278 روی head فعلی خود CI، UI Evidence، Android Build، Emulator startup/storage recovery و release-readiness evidence موفق دارد.
- این سبزی به base فعلی main منتقل نمی‌شود؛ پس از تعیین تکلیف #302 باید PR #278 روی main جدید بازپایه‌گذاری شود، پنج فایل هم‌پوشان بررسی و exact-head gateها دوباره اجرا شوند.

### مرحله D/E — موانع پذیرش و تحویل
- ممیزی فایل‌ها و جست‌وجوی کد/Issueها، فهرست رسمی `P1-01…P1-18` را پیدا نکرد؛ هیچ فهرست جایگزین حدسی ساخته نمی‌شود.
- تعریف شماره‌گذاری‌شده هشت قاعده حفظ داده نیز در اسناد/Issueهای مخزن یافت نشد؛ معیارهای موجود کد و تست‌ها ثبت می‌شوند، اما پذیرش رسمی این هشت قاعده تا بازیابی قرارداد مالک باز می‌ماند.
- Post-main CI #741 و Android Build #391 قبلاً موفق بودند؛ بررسی زنده اجرای main فعلی نیز CI run `47421787836` و Android run `47421792258` را SUCCESS نشان می‌دهد، شامل Emulator startup/storage recovery و Release-readiness evidence.
- Artifactهای APK candidate و Debug از اجرای main فعلی موجودند؛ این‌ها نسخه نهایی پس از PRهای محصول محسوب نمی‌شوند.
- UAT پانزده‌مرحله‌ای روی گوشی فیزیکی هنوز اجرا نشده؛ Emulator evidence جای آن را نمی‌گیرد.
- Release نهایی/Tag ساخته نشده است.

### اقدام بعدی
1. نتیجه exact-head CI #765 و Android #411 را دریافت کن؛ اگر شکست خورد، فقط اولین assertion/خطای واقعی را اصلاح کن.
2. پس از سبزی تمام gateهای #302، main/head/mergeability را تازه بخوان و با expected head `59c851d...` ادغام کن.
3. PR #278 را روی main جدید بازپایه‌گذاری، هم‌پوشانی پنج فایل را حذف و CI/UI/Android/Recovery را روی head جدید اجرا کن.
4. سپس پذیرش ۱۸ قابلیت و هشت قاعده را فقط با قرارداد رسمی مالک ببند؛ UAT واقعی و Release داخلی پس از آن.

## 24. وضعیت زنده پس از ادغام تاریخچه مصرف دارو — ۱۴ آذر ۱۴۰۵
- وضعیت واقعی main هنگام این به‌روزرسانی: 4af0de4cf0d57ae97d94707d934469f0376d77d5.
- PR #302 در GitHub با وضعیت MERGED ثبت شده است؛ زمان ادغام: 2026-12-05T06:48:53Z؛ merge commit همان SHA بالاست.
- کد main اکنون Schema نسخه ۱۱ و MedicationConsumptionRecord را در همان Timeline canonical aggregate دارد؛ ثبت مصرف جدید به تاریخچه append می‌شود و Reminder فعال همان یک مورد باقی می‌ماند.
- CI، UI Evidence و Android Build/Emulator Recovery روی head نهایی PR #302 (9dcfdddfe49fd72eeb1e34c61bf1007530a7324a) همگی SUCCESS هستند. این شواهد متعلق به همان SHA ادغام‌شده‌اند.
- PR #278 هنوز باز و بر پایه قدیمی d7085d76... است؛ نسبت به main فعلی دو commit عقب است. تغییرات UI گزارش شکست همگام‌سازی Restore اکنون با نام enum متفاوت در main وجود دارد؛ بنابراین آن بخش نباید دوباره ادغام شود.
- بررسی تست‌ها نشان داد سه آزمون ارزشمند PR #278 هنوز در main نیستند: حفظ داده مقصد هنگام رمز اشتباه در خود عملیات Restore، حفظ داده مقصد هنگام ciphertext دستکاری‌شده در عملیات Restore، و رد envelope با الگوریتم ناشناخته بدون تغییر داده مقصد.
- برای حذف هم‌پوشانی، شاخه مستقل test/encrypted-restore-fail-closed-acceptance-2026-12-05 از main فعلی ایجاد شد. فقط همین سه آزمون مستقل به فایل تست Backup افزوده شده‌اند؛ تغییر محصولی یا مخزن داده موازی ساخته نشده است.
- این Checkpoint و سه آزمون در PR مستقل جدید پس از اجرای تست‌های دقیق ثبت می‌شوند؛ تا آن زمان PR #278 ادغام نمی‌شود.
- وضعیت انتشار: GitHub Release وجود ندارد. Issue #185 برای Production Signing باز است؛ APK فعلی candidate با امضای آزمایشی، Production-signed نیست.
- آزمون گوشی واقعی، اعلان پس از Restart و بازیابی واقعی روی دستگاه هنوز اثبات نشده‌اند.
- اقدام بعدی: تکمیل Checkpoint در همین شاخه، بازبینی سه آزمون، اجرای CI/UI/Android روی SHA جدید؛ سپس بستن PR #278 به‌عنوان superseded فقط پس از ایجاد PR جایگزین و حفظ شواهد.
## 25. پس از ادغام آزمون‌های حفاظت Restore — ۱۴ آذر ۱۴۰۵
- main: a7ea86677d5eaeba06d68c3e4093c6254cc6e059 (ادغام PR #329 در 2026-12-05T06:53Z).
- PR #329 روی SHA 1e328c056fffecf1cd1207ea5719c52d37950b70: CI run 47491066931 / job quality SUCCESS؛ شامل Analyze و تمام Testها. سه آزمون جدید رمز اشتباه، ciphertext دستکاری‌شده و KDF ناشناخته را بررسی می‌کنند و حفظ داده مقصد را assert می‌کنند.
- Post-main CI run 47491288146 روی main جدید هنگام ثبت در حال اجراست؛ نتیجه نهایی هنوز معلوم نیست.
- PR #278 هنوز باز و روی base قدیمی d7085d76... است. ممیزی diff چهار فایل نشان داد تغییر UI هشدار همگام‌سازی در main با متن دقیق‌تر موجود است؛ تست‌های رمز اشتباه و tamper در PR #329/main پوشش دارند؛ تست restore تاریخچه دارو در main با آزمون قوی‌تر حفظ همه رخدادها پوشش دارد. تنها پوشش اضافه PR #278 برای رد cipher algorithm ناشناخته بود.
- برای حفظ همان edge case بدون ادغام PR قدیمی و متداخل، شاخه test/unsupported-cipher-restore-preserves-data-2026-12-05 از main ساخته شد و یک آزمون مستقل به تست موجود افزوده شد؛ هیچ کد محصول یا معماری موازی اضافه نشده است.
- اقدام بعدی: اجرای CI دقیق روی شاخه آزمون cipher؛ پس از موفقیت، PR کوچک مستقل بساز و PR #278 را به‌عنوان superseded ببند. PR #278 پیش از آن merge نمی‌شود.
- Schema همچنان v11؛ Timeline و JsonFileTimelineRepository منبع واحد داده‌اند. تاریخچه مصرف دارو در همان aggregate است.
- GitHub Release هنوز وجود ندارد؛ Production signing issue #185 باز است؛ UAT روی گوشی واقعی و آزمون اعلان پس از Restart هنوز اثبات نشده‌اند.

## 26. Canonical documentation reconciliation — 2026-12-07

### Verified repository checkpoint
- Repository: `mobinpda-lab/YadNegar`; canonical branch: `canonical-development`; official integration PR: #339 → `main`.
- Main SHA at reconciliation: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Canonical source/test SHA before this documentation-only commit: `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`.
- PR #339 is OPEN / DRAFT / UNMERGED; head matches canonical-development; base is main. PR metadata reports 192 commits ahead / 0 behind at this checkpoint. No merge or release performed.
- Only one official PR is open (#339). Noncanonical branch refs still require a provenance/content audit; do not bulk-delete.

### Exact-SHA validation (source/test SHA above)
- UI Evidence run `47751318054`: SUCCESS.
- Android Build run `47751318040`: SUCCESS. Jobs succeeded for Android build, emulator smoke/recovery, release-readiness evidence, release-draft evidence and release-approval evidence. The APK is a debug-key candidate; this is not production signing or an actual release approval.
- Quality/CI run `47751318066`: IN PROGRESS at checkpoint. Dependency resolution, credential guard, vulnerability scan and Analyze succeeded; full Flutter Test was still running. No full Quality PASS is claimed.
- The test-only correction in `242719a08f9ae5a88f5402b7c9ef272e8376c0cc` replaces the deadlocking `pumpAndSettle()` in the global Timeline navigation test with the existing bounded async-aware visibility wait. No production code, schema, persisted data or repository behavior changed in that correction.
- These workflow results are bound to `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`. The documentation reconciliation creates a new SHA; any subsequent acceptance/merge decision must use exact-head runs for the new SHA, not carry forward stale evidence.

### Canonical product/data facts retained
- Schema version: v11. One canonical `TimelineItem` / `JsonFileTimelineRepository` data core; root subjects and child follow-ups are related through `parentId`.
- Project, Category and Tag remain metadata records in the same repository with optional validated subject references.
- Reminder scheduling remains separate from `nextActionAt`; medication consumption history is stored as `MedicationConsumptionRecord` in the canonical Timeline aggregate. No parallel medication store or scheduler is approved.
- Attachments/photos and typed numeric variables remain NOT IMPLEMENTED / decision-gated. Native Android calendar synchronization remains BLOCKED pending explicit owner decision.

### Acceptance status reconciliation
- UI Evidence is PASS only for the exact source/test SHA above; Android Build is PASS only for that SHA and remains a debug/emulator candidate, not physical-device acceptance.
- Full Quality is RUNNING, not PASS. The complete migration/restore acceptance, full-app TimeJot UI acceptance and physical-device acceptance remain incomplete.
- Release blockers remain: production signing (Issue #185), required-check enforcement (Issue #19), physical-device UAT, safe branch-ref retirement audit, post-main proof and explicit final owner acceptance.
- PR #339 remains Draft/open/unmerged. No GitHub Release exists and no production-signed artifact is claimed.

### Next action
1. Finish and inspect Quality run `47751318066`; if it fails, fix the root cause without weakening tests.
2. Reconcile this documentation commit against the resulting new canonical SHA and rerun required exact-head gates if triggered.
3. Continue the highest-risk remaining acceptance work: migration/Backup/Restore and relationship preservation, then daily-use UI/device acceptance and production release prerequisites.

## 27. Documentation commit identity — 2026-12-07
- The documentation reconciliation commit is `8c90bfa7d2dd78d683a889c2d4767a93c482fcb4`; it changes only `docs/YADNEGAR_COMPLETION_CHECKPOINT.md` and `docs/ACCEPTANCE_MATRIX.md`.
- Product source and tests remain identical to parent source/test SHA `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`. Workflow evidence recorded above belongs to that source/test SHA, not a claim that the documentation commit itself was tested.
- Acceptance Matrix table rows A-05, A-06, A-15, A-17, A-18 and A-25 have been reconciled with the exact available evidence. A-17/A-25 remain RUNNING; historical Home evidence is no longer presented as current-head PASS.
- Current canonical branch HEAD after this docs commit: `8c90bfa7d2dd78d683a889c2d4767a93c482fcb4`. No source code or user data was changed.


## Autonomous completion checkpoint — 2026-12-07 15:40 +03:30

- Canonical branch: `canonical-development`; official PR #339 → `main` remains OPEN / DRAFT / UNMERGED.
- PR head before this checkpoint update: `66f10f477d03daf0216c802046328d40655404b5`; main/base SHA: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. The branch head was a documentation descendant; the validated app/test candidate is `faae6ce6b63490711d734ba42e2182e2ee54db15`.
- Exact candidate checks: Quality `47815125693` SUCCESS; UI Evidence `47815125783` SUCCESS; Android Build `47815125710` SUCCESS. The Android workflow's build, emulator smoke/recovery, readiness, draft and approval jobs all completed successfully.
- Emulator artifact `16058571593`: startup and recovery passed; synthetic storage marker preserved after relaunch. This is emulator workflow evidence only, not physical-device acceptance or full backup/restore acceptance.
- Release candidate artifact `16058082608`, version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`; SHA-256 `0cb792717c2ff98a437bb08a9a9542629b04f55c5ec3abb95a06c019a5d5f464` verified against manifest. Candidate is debug-key signed.
- Release approval artifact `16058246415`: `production_signing=blocked`, `approval_state=blocked-production-signing`, `mutation_performed=none`. No tag or GitHub Release exists from this run.
- Focused UI Evidence artifact `16058175056` includes Home, Jalali calendar, follow-up card and Timeline tab screenshot. It does not satisfy full-app A-26 acceptance. Issue #398 remains open.
- Outstanding: A-16 physical-device acceptance; A-26 full-app UI; Issue #224 medication reminder/restart/restore acceptance; Issue #292 calendar mapping owner decision; Issue #185 production signing; Issue #19 required-check enforcement; safe noncanonical branch audit; explicit owner acceptance.
- Next action: address the highest-risk remaining product acceptance gap (#224: trace medication reminder schedule → notification → consumption event → restart → encrypted backup/restore, add/fix real-path regression tests, then run exact-SHA gates). Do not merge or publish while release blockers remain.
- No direct main write, merge, tag, release, branch deletion or user-data mutation performed.


## 28. Arvin-style Persian calendar and clock — 2026-12-07
- Owner decision D-023: use Arvin's Jalali calendar and universal 24-hour clock interaction model as YadNegar's canonical picker UX.
- Runtime files changed on `canonical-development`: `lib/core/presentation/persian_date_picker.dart` and `lib/core/presentation/persian_time_picker.dart`. Added `test/core/presentation/persian_time_picker_test.dart`; the follow-up commit adds the date picker regression test.
- Date picker: selected-date summary, month navigation, year dropdown, Persian digits, today/selected indicators, first/last date bounds and responsive layout.
- Time picker: 24-hour dial, outer/inner hour ring (00–23 with 24 representing midnight), hour/minute stages, Persian and Arabic digit manual entry, validation and cancel/confirm actions.
- Both use YadNegar's own `PersianDateTimeFormatter` and Theme. Existing DateTime/TimeOfDay contracts and all YadNegar TimelineItem, reminder and persistence semantics are preserved. No Arvin runtime dependency was added.
- Implementation candidate SHA: `9060f6a48d9eefd2e81569e0993936f6d200923f`. Focused widget tests are present; exact-head Quality/UI Evidence/Android Build results must be reconciled before acceptance. No physical-device claim.
- PR #339 remains OPEN / DRAFT / UNMERGED. No merge, release, signing or tag.


## 29. Picker candidate reconciliation — 2026-12-07
- Final source/test candidate for the Arvin-style Persian date and clock UI: `74e4685c59c0920dbc4d39e881cbb26d896de473` on `canonical-development`.
- The candidate includes the Jalali date picker and universal 24-hour clock implementation, the focused time-picker test, the focused date-picker test, and the D-023 / A-28 documentation updates.
- Static source review confirms no `ArvinColors`, `PersianDateFormatter`, or Arvin-specific date conversion dependency remains in YadNegar picker source; the implementation uses `PersianDateTimeFormatter` and YadNegar Theme.
- No new GitHub Actions run was returned for this SHA when checked. Therefore Quality, focused tests, UI Evidence and Android Build are NOT VERIFIED on this candidate. Do not treat source review or tests added as a passing run.
- PR #339 remains the only integration path, OPEN / DRAFT / UNMERGED. No merge or release.


## 30. Arvin-style picker exact-head gate results — 2026-12-07
- Source/test/UI-evidence candidate SHA: `28744f1676c608e76730ea79b62545ddfe8c444b` on `canonical-development`.
- Quality run `47820857869`: SUCCESS. Analyze: `No issues found`; full Flutter test suite: `266 tests passed`. This includes the focused Jalali date picker and 24-hour clock widget tests.
- UI Evidence run `47820857910`: SUCCESS. Artifact `16059673111` contains six screenshots, including `yadnegar_arvin_date_picker.png` and `yadnegar_arvin_time_picker.png`. Both new picker screenshots were visually reviewed: RTL layout, Persian numerals, Jalali year/month/day controls, 24-hour dial and manual-entry affordance are visible without overflow in the 412×915 evidence viewport.
- An earlier candidate (`859a36e...`) failed UI evidence due a `const TextStyle` using a runtime Theme color. Fixed in source before this candidate; current exact-head Analyze/Test and UI Evidence are green.
- Android Build run `47820858053` was still RUNNING at checkpoint; job `146634679302` remained on `Build debug APK`. Do not claim Android build pass until its final status is fetched.
- Current PR #339 head at candidate check: `28744f1676c608e76730ea79b62545ddfe8c444b`; base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; OPEN / DRAFT / UNMERGED.
- No physical-device test, merge, production signing, tag or release occurred.


## 31. Android build and emulator gate — 2026-12-07

- Exact source/test SHA: `e14a81dc41fc620073ae23660afe0df95fc9368a` on `canonical-development`; PR #339 remains OPEN / DRAFT / UNMERGED, base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Quality run `47821508584`: SUCCESS.
- UI Evidence run `47821508558`: SUCCESS (generation pass only; visual issue #398 remains open).
- Android Build run `47821508730`: SUCCESS. Jobs succeeded: Android APK build, emulator startup/storage recovery, release readiness, release draft and release approval evidence generation.
- Exact-run artifacts: Debug APK `16060339090`; release-candidate APK + manifest `16061965015`; emulator smoke/recovery evidence `16060708505`; release readiness `16060618691`; release draft `16060519322`; release approval/rollback evidence `16060673755`.
- Workflow source explicitly marks the release-mode APK as `debug-key-release-mode-not-production-signed`. Readiness is `candidate-ready-production-release-blocked`; approval state is `blocked-production-signing`; `mutation_performed=none`. A successful workflow means the fail-closed approval evidence was generated, not that production release was approved.
- Emulator smoke/recovery passed in CI. This is emulator evidence only; it does not replace physical-device notification, restart, backup/restore or full UI acceptance.
- No tag, GitHub Release, merge, production signing, or physical-device acceptance is claimed.
- The checkpoint documentation update itself will create a new branch HEAD. The exact-SHA gates above belong to the source/test SHA above and must not be silently transferred to the resulting documentation commit.

## 128. Scheduler verification and Material icon defect closure — 2026-12-07

- Exact source/test candidate SHA: `727ded45a7107d620f274d3de85d03904c4bb643` on `canonical-development`; PR #339 remains OPEN / DRAFT / UNMERGED, base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Scheduler test-fixture correction: the unrelated-app notification fixture now uses a non-YadNegar payload; the cancel-call assertion accepts both plugin argument encodings. This fixes the prior false failure in the test setup without weakening the scheduler ownership assertion.
- Quality run `47827218441`: SUCCESS; Analyze reported `No issues found`; full suite `270 tests passed`.
- UI Evidence run `47827218405`: SUCCESS; artifact `16063675191` downloaded and visually inspected. Home and Jalali date-picker evidence show Material icons correctly rendered.
- Android Build run `47827218343`: SUCCESS. Debug APK artifact `16062454021` and release-mode candidate artifact `16064146492` were generated. Debug APK archive was inspected; `assets/flutter_assets/fonts/MaterialIcons-Regular.otf` is packaged (1,645,184 bytes). Production `pubspec.yaml` retains `uses-material-design: true`.
- Android emulator smoke/recovery job `146661336959`: SUCCESS. Artifact `16064581617` downloaded and inspected. Captured emulator screenshot shows correctly rendered search, menu, subject-type, navigation, calendar and add icons. Startup and recovery markers report passed.
- Issue #398 (Material icons rendered as empty squares) was closed as COMPLETED after adding evidence comment `7483811944`. Closure is limited to this verified candidate and the reproduced Home/calendar icon defect; it does not mean every screen has passed full UI acceptance.
- The evidence harness uses canonical `YadNegarTheme.light()` and explicitly registers MaterialIcons for Flutter golden rendering. The app text font remains Vazirmatn; no font-policy change was made.
- Release readiness is still `candidate-ready-production-release-blocked`; signing is `debug-key-release-mode-not-production-signed`; approval evidence states `blocked-production-signing` and `mutation_performed=none`.
- Emulator evidence is not physical-device acceptance. Real-phone notification delivery, restart/restore and full UI acceptance remain open. No merge, production signing, tag or GitHub Release occurred.
- This checkpoint documentation commit creates a new HEAD. The exact-SHA workflow evidence above belongs only to `727ded45...`; rerun and verify all gates on the new documentation HEAD before claiming it is fully green.


## برنامه اجرایی موانع — 2026-12-08

- برنامه مرحله‌ای و معیارهای خروج در `docs/YADNEGAR_EXECUTION_PLAN_2026-12-08.md` ثبت شد.
- SHA مبنای برنامه: `2a9538a782ca9f56fd144235591f036fa34ca3d1`; main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- PR #339: OPEN / DRAFT / UNMERGED؛ تنها مسیر ادغام.
- Exact-head Quality run `47886767091`: SUCCESS.
- Exact-head Android Build run `47886767025`: SUCCESS.
- Exact-head UI Evidence run `47886767105`: FAILURE؛ job `146867422101`، چهار سناریو PASS و سه سناریو FAIL. علت مشاهده‌شده: assertionهای FocusScope در captureهای Home، Subject Detail و Timeline؛ باید harness بدون حذف semantics/focus accessibility اصلاح شود.
- Issue #398 بسته است و blocker باز محسوب نمی‌شود.
- Issue #224 باز است؛ رخدادهای مصرف در Timeline/Schema v11 پیاده‌سازی شده‌اند، اما پذیرش end-to-end و فیزیکی باقی است.
- Issue #19: required-check ruleset نیازمند دسترسی مدیر.
- Issue #185: production signing نیازمند credential امن مالک/مدیر.
- اقدام بعدی: رفع شکست FocusScope در UI Evidence، سپس Quality/UI Evidence/Android Build روی یک SHA دقیق؛ پس از آن اجرای گیت‌های P0 مهاجرت و Backup/Restore و پذیرش دارو.
- این commit فقط مستندات برنامه و checkpoint را تغییر می‌دهد؛ هیچ قابلیت محصولی، تست یا gate را PASS نمی‌کند و هیچ ادعای Merge/Release ندارد.


## UI Evidence focus-scope correction — 2026-12-08
- Live PR #339 head before correction: `324f24a45500eae16a3c90a3d1b2d317c21090ee`; merge candidate `a63a05e28dd551927d086f5a7fef63fb68061e15`.
- Exact-head Quality run `47993073902`: SUCCESS; Analyze and full test job passed.
- Exact-head Android Build run `47993073904`: SUCCESS; APK build, emulator startup/storage recovery, and fail-closed release evidence jobs passed.
- Exact-head UI Evidence run `47993073940`: FAILURE; job `147230627830`; four evidence tests passed and three failed.
- Root cause proven by logs: the harness incorrectly required `FocusManager.instance.primaryFocus` to equal the global root scope. Flutter correctly assigns the route's `_ModalScopeState` FocusScopeNode as primary focus, with no focused descendant control. This is a harness assumption defect, not evidence of a production focus/accessibility defect.
- Corrected only the harness assertions: verify primary focus is a FocusScopeNode and its `focusedChild` is null. No production code, focus behavior, accessibility semantics, screenshots, or test scenarios were weakened or removed.
- Correction commit: `961c5cf9de7df85b658c706575230293b2f5208e`; file blob `fae5722579fd87ab73e48efeb31b481ee98c8277`. Exact-head workflow results for the correction and subsequent checkpoint commit are required before closing this blocker.
- PR #339 remains the only integration path; no merge, tag, or release.


## ممیزی داده و تکمیل گیت‌های CI — 2026-12-08

- SHA دقیق کد/آزمون تأییدشده: `131f3149e194ccb4d368a4dbb24b473044665aae`؛ PR #339 همچنان OPEN / DRAFT / UNMERGED و تنها مسیر ادغام است.
- Quality run `47994660445`: SUCCESS؛ `flutter analyze` بدون خطا؛ کل مجموعه `270 tests passed`. شامل تست‌های Repository، مهاجرت Schema، رخدادهای مصرف، Backup/Restore عادی و رمزگذاری‌شده.
- UI Evidence run `47994660455`: SUCCESS؛ هر ۷ تست شواهد تصویری موفق و artifact `16137887917` تولید شد.
- Android Build run `47994660498`: تمام ۵ job موفق:
  - ساخت و بررسی APK آزمایشی و کاندید Release؛ artifactهای `16137869529` و `16138302469`.
  - Emulator startup/storage recovery: `startup=passed`، `recovery=passed`، `storage_marker=preserved`، `staging_cleanup=passed`؛ artifact `16138931369`.
  - Release-readiness، release draft و release-approval evidence نیز تولید شدند.
- بررسی کد Repository در همین SHA:
  - Schema جاری v11 است و decoder نسخه‌های v1 تا v11 را از مسیرهای نسخه‌ای تعریف‌شده می‌پذیرد؛ نسخه ناشناخته fail-closed می‌شود.
  - شناسه‌های تکراری، ارجاع‌های یتیم FollowUp و ارجاع‌های نامعتبر Project/Category/Tag در خواندن و Restore اعتبارسنجی می‌شوند.
  - نوشتن با فایل موقت، اعتبارسنجی snapshot، جابه‌جایی فایل اصلی به backup و بازیابی staging/backup انجام می‌شود؛ قفل نوشتن بر اساس مسیر فایل بین instanceهای Repository مشترک است.
  - مهاجرت v10 به v11 آخرین `actualTakenAt` قابل بازیابی را نگه می‌دارد؛ زمان برنامه‌ریزی/مقدار/واحد ناموجود را جعل نمی‌کند. دوزهایی که پیش از مهاجرت بازنویسی شده‌اند قابل بازسازی نیستند.
  - رمزگذاری پشتیبان از Argon2id و AES-256-GCM با اعتبارسنجی envelope و احراز اصالت استفاده می‌کند؛ پیش از Restore، snapshot در Repository موقت اعتبارسنجی می‌شود.
- این ممیزی اولیه کد، نقص قطعی تازه‌ای را نشان نداد؛ بااین‌حال PASS بودن CI معادل اثبات همه سناریوهای دستگاه واقعی یا ممیزی مستقل تمام داده‌های کاربر نیست.
- Issue #278 بسته است. Issue #224 باز می‌ماند تا پذیرش کامل جریان اعلان/مصرف/زمان‌بندی/Restore روی گوشی واقعی تکمیل شود. Issue #19 و #185 همچنان باز و نیازمند اختیار/اطلاعات امن مدیر هستند.
- Release approval عمداً `blocked-production-signing` است؛ `production_signing=blocked` و `mutation_performed=none`. APK کاندید با Debug key امضا شده و Production نیست.
- PR #339 در زمان بررسی OPEN / DRAFT / UNMERGED؛ base SHA `bc97f20525d56dfadd5bb17914b728c11d3fdc30`؛ head SHA بالا. هیچ Merge، Tag یا GitHub Release انجام نشد.
- این مدخل فقط گزارش ممیزی و شواهد است؛ تغییر کد محصولی ندارد. چون Checkpoint یک commit مستنداتی جدید می‌سازد، SHA جدید آن جای SHA کد/آزمون بالا را نمی‌گیرد و برای ادعای gate روی HEAD جدید باید وضعیت workflow همان HEAD جداگانه بررسی شود.

### ادامه اجرایی
1. تکمیل ممیزی ریزِ بازیابی پس از crash و ماتریس مهاجرت با شمارش رکورد/روابط.
2. پذیرش کامل UI تمام صفحات در برابر Acceptance Matrix و بازبینی واقعی تصاویر.
3. آزمون روی گوشی Android واقعی برای اعلان، مصرف، restart/reboot و Backup/Restore.
4. رفع موانع #19 و #185 فقط از مسیر مجاز مدیر؛ سپس ممیزی شاخه‌ها و بررسی مجدد PR #339.
5. تا عبور همه gates: بدون Merge، Tag یا انتشار.


## 19. Exact-head Android candidate verification — 2026-12-08
- Canonical integration PR: #339; branch `canonical-development`; current product source SHA validated by this section: `b9c217d7cef53192ae48345171b0794ea80e82fd`.
- PR #339 is OPEN / DRAFT / unmerged; base SHA: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. No merge, tag, or GitHub Release was performed.
- Exact-head CI run `48003103184`: SUCCESS; 271 Flutter tests passed and analyze reported no issues.
- Exact-head UI Evidence run `48003103218`: SUCCESS.
- Exact-head Android Build run `48003103126`: SUCCESS; all five jobs passed, including Android build, emulator startup/storage recovery, release-readiness evidence, release draft, and release-approval evidence.
- Release-readiness artifact `16142656712` binds to source SHA above and records version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`, candidate verified, smoke/recovery verified, and `production_signing=blocked`.
- Candidate APK artifact `16142438436`; extracted APK SHA-256 verified locally as `b93c86e2cf4e7bf2dabb72d398e690d5e17995d9428cda806350227c28892fed`; size 56,715,903 bytes. Manifest explicitly states `debug-key-release-mode-not-production-signed`. This is a test-installable candidate only, not a production-signed release.
- Emulator recovery evidence is not physical-device acceptance. Real Android device verification remains outstanding.
- External gates remain: issue #19 required-check ruleset administration, issue #185 secure production signing setup, and real-device acceptance. Do not request or store signing secrets in chat or repository.
- No Android Calendar integration is in scope for this phase (D-024). No merge or release authorization is implied by successful CI/build workflows.
- Next: use the candidate only for controlled test installation; complete the real-device acceptance matrix; reconcile owner/admin gates; then recheck PR base/head and required checks before any release decision.


## 20. Reminder lifecycle audit — 2026-12-08
- Audited source at integration branch commit `60bdd848257e2486d422ddc986d76ca5c3037f5f`.
- Confirmed the single canonical scheduler remains `AndroidLocalTimelineReminderScheduler`; startup reconciliation is invoked from `main.dart`, and both plain and encrypted snapshot restore paths reconcile reminders after restoring data.
- Confirmed Android boot rescheduling receiver and `RECEIVE_BOOT_COMPLETED` permission are present in `android/app/src/main/AndroidManifest.xml`; the scheduler uses inexact scheduling, so exact-alarm permission is not required by its current implementation.
- Verified scheduler safety behavior: desired reminders are scheduled before stale/duplicate cleanup; timezone validation occurs before destructive reconciliation; failed replacement scheduling leaves the previous pending reminder intact. Existing automated tests cover these cases.
- Verified gap: `main.dart` has no `WidgetsBindingObserver` / `didChangeAppLifecycleState` handling. After a user changes notification permission in Android Settings and returns to an already-running process, there is no explicit foreground-resume reconciliation. This can leave persisted reminders unsynchronized until process restart or another explicit schedule/restore operation.
- Recorded the gap as issue #451: https://github.com/mobinpda-lab/YadNegar/issues/451. It requires a lifecycle observer using the existing scheduler, overlap protection, automated tests, and Android device verification. No duplicate scheduler or storage path is authorized.
- Android workflow run `48005132392` targets documentation checkpoint commit `60bdd848257e2486d422ddc986d76ca5c3037f5f`; at checkpoint update time it was still in progress. Its final result must be checked separately.
- PR #339 remains OPEN / DRAFT / UNMERGED. No merge, tag, or release was performed. Android Calendar integration remains out of scope (D-024).
- This is an evidence/checkpoint update only; it does not claim lifecycle resume behavior is fixed or physical-device acceptance is complete.


## 21. App-resume reminder reconciliation — exact-head gates passed — 2026-12-08

- Implementation and lifecycle tests are on canonical-development; exact validated code/test SHA: 54bcc6b29fac09614a3e0ec472c6fba6b6dbe06b.
- The app now reconciles persisted reminders when lifecycle returns to resumed, using the existing canonical reminder scheduler and repository. Concurrent resume calls are guarded; failures are reported without claiming successful scheduling.
- Added lifecycle tests for resume reconciliation, overlap prevention, and failure feedback. The initial CI failure on ef585d45... was traced to the test harness mounting a bare SizedBox while exercising a Snackbar; test homes now include a Scaffold. Product behavior and assertions were not weakened.
- Exact-head CI run 48008160090: SUCCESS; Flutter Analyze clean; full Flutter suite: **274 tests passed**. Quality artifact: 16144646194.
- Exact-head UI Evidence run 48008160004: SUCCESS; artifact 16144880888.
- Exact-head Android Build run 48008159969: SUCCESS; all five jobs passed:
  - Android debug and release-mode candidate APK build/artifact verification.
  - Emulator startup/storage recovery smoke.
  - Release-readiness evidence.
  - Release-draft evidence.
  - Release-approval/rollback evidence generation.
- Android candidate artifact: 16144792977; emulator smoke/recovery artifact: 16144861133; release-readiness artifact: 16144629054. These are CI artifacts, not proof of production signing or physical-device acceptance.
- PR #339 remains OPEN / DRAFT / UNMERGED; exact head 54bcc6b29fac09614a3e0ec472c6fba6b6dbe06b; base/main remains bc97f20525d56dfadd5bb17914b728c11d3fdc30; GitHub currently reports mergeable=true. No direct main mutation, merge, tag, or release occurred.
- Issue #451 remains OPEN. Automated and emulator evidence does not replace physical Android verification of notification permission changes, app resume, actual notification delivery, restart/reboot, and restore.
- Other external gates remain: #19 (admin required-check ruleset) and #185 (secure production-signing credentials). Do not request or store signing secrets in chat or repository. Debug-key candidate is not a production release.
- The three green runs above apply to source/test SHA 54bcc6b... This checkpoint update creates a new documentation commit; its new HEAD must receive its own exact-head workflow validation before claiming the updated HEAD is green.

### ادامه اجرایی
1. اجرای مجدد Quality، UI Evidence و Android Build پس از ثبت این Checkpoint و بررسی exact-head نتیجه‌ها.
2. تکمیل آزمون گوشی واقعی برای مسیر resume و سناریوهای اعلان/مصرف/restart/restore؛ Issue #451 و #224 تا آن زمان باز بمانند.
3. تکمیل پذیرش تمام خانواده‌های UI مطابق Acceptance Matrix؛ screenshot generation به‌تنهایی کافی نیست.
4. رفع #19 و #185 از مسیر مدیر/مالک، سپس بازبینی نهایی diff و base/head در PR #339.
5. تا عبور همه gates: بدون Merge، Tag یا انتشار.


## 22. Schema migration coverage, shared UI polish, and exact-head Android gates — 2026-12-08

- Exact product/source/test SHA: `ab6272240643df3ab9e1eaea4793bd2e33a726f6`; branch `canonical-development`; PR #339 remains OPEN / DRAFT / UNMERGED.
- Added a repository migration regression test that exercises every supported schema version v1 through v11, verifies the record remains readable, upgrades through a successful write to the current schema, and reopens the upgraded file to verify persistence.
- Added shared `FloatingActionButtonThemeData` elevations (default 2; focus/hover/highlight 4) to reduce the heavy shadow on floating actions consistently, with explicit theme regression assertions. This does not disable focus indicators or keyboard accessibility.
- Exact-head CI run `48016204394`: SUCCESS; `flutter analyze` reported `No issues found`; full Flutter suite: **275 tests passed**.
- Exact-head UI Evidence run `48016204410`: SUCCESS; artifact `16148050478`.
- Exact-head Android Build run `48016204263`: SUCCESS; all five jobs passed:
  - Android build and artifact verification.
  - Emulator startup/storage recovery smoke.
  - Release-readiness evidence.
  - Release-draft evidence.
  - Release-approval evidence generation.
- Android artifacts: debug APK `16148600797`; release-mode candidate `16146868955`; emulator recovery evidence `16148465718`; release-readiness `16147462933`; release-draft `16148900437`; release-approval `16147668425`.
- Release approval remains explicitly blocked: `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`. These artifacts are not a production-signed release.
- Issue #19 was rechecked against active ruleset `main-protection` (ID `20952887`): enforcement is active for `refs/heads/main`, but required status checks are absent. An evidence comment was added to #19; owner/admin must add the exact Quality, UI Evidence, and Android Build contexts and verify read-back.
- Issue #185 received a release-gate evidence comment: production signing must be configured only through GitHub Actions Secrets or an approved secret manager. No secret was requested, read, or exposed.
- Issues #224 and #451 remain OPEN pending physical Android acceptance. CI/emulator evidence does not establish real-device notification delivery, app-resume permission reconciliation, restart/reboot behavior, or backup/restore acceptance.
- PR #339 base remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; no direct main mutation, merge, tag, or release was performed.
- This checkpoint commit changes documentation only. Its resulting HEAD must receive its own exact-head workflow validation; the green runs above apply to source/test SHA `ab627224...`.

### Next executable gates
1. Validate all three workflows on the new checkpoint HEAD.
2. Complete real-device acceptance for reminder permission changes/resume, delivery, restart/reboot, medication consumption, and backup/restore; keep #224 and #451 open until evidence exists.
3. Complete end-to-end UI acceptance across all screens, not only screenshot generation.
4. Have repository owner/admin configure and verify required status checks (#19), and configure production signing securely (#185).
5. Recheck PR #339 diff/base/head and all required gates. No merge, tag, or release before every gate is proven.


## 23. Checkpoint-head workflow results — 2026-12-08

- Documentation checkpoint source SHA: `b3e3169d65b529436c3e6da44d9cb411eaa9de1c`.
- Exact-head Quality/CI run `48019317250`: SUCCESS; Flutter Analyze clean; full Flutter suite: **275 tests passed**; dependency inventory and vulnerability scan completed successfully. Quality artifact: `16148832614`.
- Exact-head UI Evidence run `48019317212`: SUCCESS (recorded in section 22 continuation context).
- Exact-head Android Build run `48019317390`: SUCCESS; all five jobs passed: debug/release-mode candidate build, emulator startup/storage recovery, release-readiness, release-draft, and release-approval evidence generation.
- Emulator evidence reports `startup=passed`, `recovery=passed`, and `staging_cleanup=passed`; artifact `16149676230`.
- Android artifacts from this run: debug APK `16148084822`; release-mode candidate APK `16149053287`; release-readiness `16148639952`; release-draft `16149977096`; release-approval/rollback `16150385023`.
- Release approval remains explicitly blocked: `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`. No production release was created.
- Current PR #339: OPEN / DRAFT / UNMERGED; head `b3e3169d65b529436c3e6da44d9cb411eaa9de1c`; base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; GitHub reports `mergeable=true`. No direct main mutation, merge, tag, or release.
- Physical-device acceptance remains outstanding for reminder permission changes/resume, actual notification delivery, restart/reboot, medication consumption, and backup/restore. Issues #224 and #451 remain open. Admin required-check configuration (#19) and secure production signing (#185) remain external gates.
- These runs validate the code and checkpoint HEAD above. This new documentation commit will have a different HEAD and must receive its own exact-head workflow validation; do not transfer these results to that new SHA.


## 24. Exact-head validation and visual artifact inspection — 2026-12-08

- Exact checkpoint HEAD: `fe80b11b502872a9a01be7a33d66d82537a949b5`.
- Quality/CI run `48021002886`: SUCCESS. Flutter Analyze: `No issues found`; full Flutter suite: **275 tests passed**; dependency resolution, inventory and vulnerability scan completed. Artifact `16150645418`.
- UI Evidence run `48021002891`: SUCCESS; 7 evidence tests passed; artifact `16150490587`. All 8 PNG files were extracted and visually opened, not merely generated.
- Visual review confirms the current RTL home, subject detail, timeline, follow-up editor, Jalali date picker and 24-hour time picker render with their intended Persian content and layout at the evidence viewport. The thick black outline around the Home and Subject Detail floating actions remains visibly present. This is still an unresolved visual defect; the recent elevation adjustment did not establish its root cause or remove it. Do not remove focus/accessibility indication without a reproduced cause and regression proof.
- Android Build run `48021002937`: SUCCESS; all five jobs passed, including debug APK, release-mode candidate APK, emulator startup/storage recovery, release-readiness, release-draft and release-approval evidence.
- Emulator smoke result: `startup=passed`, `recovery=passed`, `staging_cleanup=passed`; artifact `16150336860`. This remains emulator-only evidence, not physical-device acceptance.
- Android artifacts: debug APK `16149896613`; release-mode candidate APK `16150366402`; release approval/rollback evidence `16150970563`.
- Release approval remains blocked: `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`. No production release was created.
- PR #339 remains OPEN / DRAFT / UNMERGED; exact head `fe80b11b502872a9a01be7a33d66d82537a949b5`; base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. No direct main mutation, merge, tag, or release.
- Remaining acceptance: A-26 full-app visual/accessibility/responsive review and FAB outline root cause; A-16 physical-device notification, permission, restart/reboot, medication and restore tests (#224/#451); required-check enforcement (#19); secure production signing (#185); safe review/retirement of 217 noncanonical refs; final owner acceptance.

### Next engineering action
1. Reproduce the FAB outline in a focused widget test and compare the actual Material/FAB shape, theme, state and screenshot renderer. Fix only after the responsible layer is identified; preserve keyboard/accessibility focus behavior and add a regression test.
2. Expand the inspected UI evidence beyond the current 8 captures to the remaining A-26 screen families and states (subject edit, search/filter, taxonomy/projects, medication history, More/settings, backup/restore/export, dialogs, narrow layouts and supported light/dark states).
3. Keep the physical-device and owner/admin gates open. Do not merge or release until every required gate is evidenced.


## 25. Exact-head validation — DEF-025 and current candidate — 2026-12-08

- Exact source/test candidate `dad12d74fbe3734ee253879845c7a90bc7434ed3` passed all three gates:
  - Quality/CI `48023124774`: SUCCESS; Flutter Analyze `No issues found`; **275 tests passed**; dependency inventory and vulnerability scan completed; artifact `16151725808`.
  - UI Evidence `48023124781`: SUCCESS; **7 evidence tests passed**; screenshot artifact `16151321327`.
  - Android Build `48023124755`: SUCCESS; all five jobs passed, including Android APK build, emulator startup/storage recovery, release-readiness, release-draft and release-approval evidence.
- Emulator smoke job `147332862943`: `startup=passed`, `recovery=passed`, `staging_cleanup=passed`; artifact `16150632627`.
- Android artifacts: debug APK `16149918598`; release-mode candidate `16151537754`; release-readiness `16151498286`; release-draft `16149794352`; release-approval `16150987846`.
- Release approval remains blocked by production signing: `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`. No production release/tag was created.
- DEF-025 is OPEN in Issue #453. The observed thick dark FAB outline is not fixed; elevation-only styling did not establish root cause. Preserve accessibility/focus behavior. A-26 remains PARTIAL.
- Physical-device acceptance (#224/#451), main required-check enforcement (#19), production signing (#185), complete UI-family review, branch provenance/retirement audit, and final Owner acceptance remain open. Emulator success is not real-device acceptance.
- PR #339 remains OPEN / DRAFT / UNMERGED; no direct main mutation, merge, tag, or release.
- This section is recorded after exact-head candidate `dad12d74...`. The resulting documentation-only HEAD must be validated independently; these results must not be attributed to its new SHA.


## 26. Exact-head validation and refreshed visual review — 2026-12-08

- Documentation candidate `da76c7f616f4d18edfdb6341423b8b8a25c00e7c` passed all three exact-head workflows:
  - Quality/CI `48025346745`: SUCCESS; Flutter Analyze `No issues found`; **275 tests passed**; artifact `16151739237`.
  - UI Evidence `48025346734`: SUCCESS; artifact `16150359881`; all 8 PNGs downloaded and visually inspected (Home, Subject Detail, Timeline, Follow-up editor, Jalali calendar, date/time pickers and latest-follow-up card).
  - Android Build `48025346743`: SUCCESS; all five jobs passed.
- Android artifacts: debug APK `16152501443`; release-mode candidate APK `16151874628`; emulator smoke/recovery `16152850367`; release readiness `16151638870`; release draft `16152990514`; release approval `16152069049`.
- Emulator smoke job `147340621476`: `startup=passed`, `recovery=passed`, `staging_cleanup=passed`. This is emulator-only evidence, not physical-device acceptance.
- Release approval remains explicitly blocked: `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`. The release-mode APK is a candidate artifact, not a production-signed release. No tag/release/publication occurred.
- Fresh visual review of all 8 screenshots confirms the dark outline persists around Home, Subject Detail and Timeline floating/quick-capture actions. It is not resolved by elevation styling. DEF-025 / Issue #453 remains OPEN; preserve focus/accessibility behavior until the responsible layer is reproduced and identified. A-26 remains PARTIAL / NOT ACCEPTED.
- Outstanding gates: physical Android acceptance (#224/#451), complete screen-family/light-dark/narrow/accessibility UI acceptance, main required-check enforcement (#19), production signing (#185), safe provenance audit/retirement of noncanonical refs, and explicit Owner acceptance.
- PR #339 remains OPEN / DRAFT / UNMERGED. No direct main mutation, merge, tag or release.
- This evidence is bound to `da76c7f...`; any new documentation HEAD requires its own validation. Do not transfer these results to a later SHA.

## 27. Exact-head validation and renewed FAB investigation — 2026-12-08

- Exact documentation HEAD: `be319f60218554a7663e218339cb94d9e174f79b`; all three workflows completed successfully on this exact SHA:
  - Quality/CI run `48034822879`: SUCCESS; Flutter Analyze `No issues found`; full Flutter suite: **275 tests passed**; artifact `16156268000`.
  - UI Evidence run `48034822858`: SUCCESS; all 8 screenshot files generated; artifact `16155158268`.
  - Android Build run `48034822885`: SUCCESS; all five jobs passed: Android build, emulator smoke/recovery, release-readiness, release-draft and release-approval evidence generation.
- The workflow pins Flutter stable `3.35.0`. Emulator smoke/recovery artifact: `16154954098`; debug APK: `16155412809`; release-mode candidate APK: `16156553106`; release-readiness: `16156697849`; release-draft: `16155403561`; release-approval: `16155118814`.
- Fresh UI artifact was downloaded and reviewed. The black/dark edge remains visible on the Home floating action; the screenshot set is still only 8 captures and does not establish full-app UI acceptance. DEF-025 / Issue #453 remains OPEN. Source review confirms the Home, Subject Detail and Timeline actions use standard/extended Flutter FABs; no explicit stroke is configured in their call sites. The shared theme currently sets elevation only. The responsible rendering layer is still NOT IDENTIFIED; no speculative styling or accessibility-focus change was made.
- Release job logs explicitly report `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `release_status=candidate-ready-production-release-blocked`, `approval_state=blocked-production-signing`, and `mutation_performed=none`. The successful job means the gate evidence was generated, not that publication was approved. No tag/release/publication occurred.
- PR #339 remains OPEN / DRAFT / UNMERGED. No direct main mutation, merge, tag or release.
- Remaining gates: reproduce and identify the FAB edge on the pinned Flutter version with a focused regression test; complete full screen-family/accessibility/responsive UI acceptance; physical-device acceptance (#224/#451); owner/admin required-check enforcement (#19); secure production signing (#185); safe noncanonical-branch provenance/retirement audit; explicit Owner acceptance.
- This section records evidence for `be319f6...`. Any new checkpoint commit must receive its own exact-head validation; never transfer these results to a later SHA.


## 28. Exact-head checkpoint — 2026-12-08 (fresh live audit)

- Live PR #339 head: `8a5d35096b087d9509850ec2dece4371b4ecee99`; base/main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- PR #339 is OPEN / DRAFT / UNMERGED; GitHub reports `mergeable=true`. It remains the sole official integration route. No main mutation, merge, tag, release or publication occurred.
- Fresh compare: `canonical-development` is 367 commits ahead and 0 behind `main`. This is a commit-count comparison, not acceptance of the full diff.
- Exact live-head workflows for `8a5d350...`:
  - Quality/CI run `48043586141`: SUCCESS; credential leakage guard, dependency vulnerability scan, Analyze and Test all completed successfully.
  - UI Evidence run `48043586444`: SUCCESS; deterministic screenshot generation and upload completed.
  - Android Build run `48043586197`: SUCCESS; all five jobs passed — debug/release-candidate APK build and verification, emulator startup/storage recovery, release-readiness, release-draft and release-approval evidence generation.
- This is the first fresh validation of the current documentation HEAD after section 27. It supersedes the older instruction that the new documentation HEAD still required validation. The successful approval-evidence job does not mean production release approval.
- DEF-025 / Issue #453 remains OPEN: the dark outline around floating actions is still visually unresolved; do not remove keyboard/focus/accessibility behavior without a reproduced cause and regression proof. A-26 remains PARTIAL / NOT ACCEPTED.
- Physical-device acceptance remains outstanding under Issues #224 and #451. Emulator success is not physical-device proof.
- Issue #19 still needs owner/admin configuration and read-back of required status checks in the main ruleset. Issue #185 still needs secure production-signing configuration by the owner/admin; debug-key candidate APKs are not production releases.
- Full-app screen-family/accessibility/responsive acceptance, safe provenance audit/retirement of noncanonical refs, and explicit Owner acceptance remain open. The historical 217 noncanonical-ref count is not a fresh inventory and does not authorize deletion.
- D-024 remains binding: Android Calendar synchronization is deferred and excluded from this phase.
- No source/test files changed in this checkpoint update. Since this section is documentation-only, fresh exact-head workflows must run again on the resulting new HEAD before reporting that new HEAD as validated.

## 29. Focused FAB source investigation — 2026-12-08

- Investigation base before this documentation checkpoint: `9922d7d56ccd90ab191efe054c0500b6997f5cc7`.
- Fresh exact-head validation on that base: Quality/CI `48058166603` SUCCESS; UI Evidence `48058166342` SUCCESS; Android Build `48058166351` SUCCESS. These results validate that base only.
- Inspected current source files on `canonical-development`: `lib/theme/app_theme.dart`, `timeline_screen.dart`, `tracked_subject_home.dart`, `tracked_subject_detail.dart`, and `test/theme/app_theme_test.dart`.
- Confirmed source facts: shared `floatingActionButtonTheme` sets elevations only; it does not set shape or stroke. Home, Subject Detail and Timeline use standard/extended Flutter FABs. No explicit stroke/side is supplied at those call sites. Home also sets elevation explicitly to 2.
- Inspected the pinned Flutter stable `3.35.0` framework implementation used by UI Evidence. The Material 3 FAB default resolves a shape by FAB type; the framework FAB path passes that shape to `RawMaterialButton`, with no explicit outline/stroke parameter in the FAB configuration reviewed. This narrows the source-level suspects but does NOT identify the rendered edge's cause.
- No production source, tests, or styling were changed in this investigation. No focus, hover, pressed, or accessibility indication was disabled.
- Next experiment remains a minimal widget test plus matching Android capture that records resolved FAB shape, effective Material/Ink decoration, state/focus, and renderer; compare circular and extended FABs. Only after that comparison identifies the drawing layer should a narrow fix and regression tests be added.
- DEF-025 / Issue #453 remains OPEN; A-26 remains PARTIAL. No merge, main mutation, tag, release, or publication.
- This entry is documentation-only. Its new HEAD must receive fresh exact-head Quality, UI Evidence and Android Build workflows before being called validated.


## 30. Continuation checkpoint — 2026-12-13 17:57 UTC

### Canonical source and governance
- Repository: `mobinpda-lab/YadNegar`.
- Canonical development branch: `canonical-development`.
- Live branch HEAD at audit: `f4aa9a38fb6012d738caa3934cc7e5d95a31ebf3`.
- Official PR #339: OPEN / DRAFT / UNMERGED; head matches the branch HEAD; label `orchestrator:hold`. No merge, release, signing or main mutation was performed.
- Current owner-request/acceptance record: Issue #1401 (open). It contains the earlier device-feedback requirements and the four additional 2026-12-13 requirements: canary-yellow early medication status, separate consumption-history cards, move Project Management to More Tools, and scroll-direction-only bottom-navigation auto-hide.
- An unrelated newer commit `a0216630646237452e74168b38e60eecd264c0cc` belongs to the default-branch automation/release-publisher lane; it is not the canonical-development HEAD and must not be mistaken for product validation of PR #339.

### Exact-head workflow evidence
All three authoritative validation runs inspected are bound to `f4aa9a38fb6012d738caa3934cc7e5d95a31ebf3`:
- CI run `49139900931`, attempt 3: IN PROGRESS at this checkpoint. Credential guard, dependency resolution, inventory, vulnerability scan and Flutter Analyze succeeded; full Flutter Test is still running. Do not report CI as passed.
- UI Evidence run `49139900927`: SUCCESS.
- Android Build run `49139900926`: SUCCESS, including debug/release-candidate APK creation and emulator install/recovery smoke evidence. This is emulator evidence, not physical-device acceptance.
- A previous CI attempt exposed two unresolved test failures: the bottom-navigation scroll-direction test and the More Tools project-management entry test (the latter timed out). The current CI attempt is still running; wait for its exact logs before deciding whether those failures persist or were transient.
- Release and production-signing automation runs on the unrelated default-branch automation SHA were skipped; they do not authorize release and do not alter the PR #339 release block.

### Source-level investigation
- `tracked_subject_home.dart` contains a 28px direction threshold and a root-level vertical ScrollNotification handler. Positive scroll delta hides the bar after the threshold; negative delta shows it; reaching the top forces it visible. The test failure must be diagnosed against actual notification delivery/layout and must not be fixed by weakening the owner acceptance rule.
- `timeline_tools_hub.dart` contains the `tools-hub-project-management` entry and opens the existing `ProjectManagementSheet`; the project-management sheet implementation is reused, not duplicated.
- The focused More Tools test exists in `test/features/timeline/presentation/project_management_sheet_test.dart`. Its timeout needs exact job-log diagnosis; do not simply increase the timeout or remove the test.
- The scroll behavior test exists in `test/features/timeline/presentation/tracked_subject_reference_home_test.dart`. It expects a 10px gesture not to hide the bar, a substantial upward-content scroll to hide it, and reverse scroll to show it.
- No source-code change was made during this continuation; no product behavior has been declared fixed by this checkpoint.

### Downloaded build artifact
- A release-mode Full-app APK from the Android workflow was downloaded and checked against its workflow manifest.
- SHA-256: `e07d5b215ba90a5cd66b2939ee7f2989c6309b3ea478505b8e41ebd725412655`.
- It is signed with a test/debug key, not production credentials. It is an install candidate only; physical-device acceptance and production signing remain open.
- Prior exact-head UI/Android success is not transferable to a future source SHA.

### Next execution order
1. Wait for CI run `49139900931` attempt 3 to complete; inspect the full Test output and exact failed test names/logs.
2. If either test still fails, isolate each failure and fix the root cause on `canonical-development`; preserve the owner's scroll-only auto-hide and More Tools navigation behavior.
3. Re-run CI, UI Evidence and Android Build on one new exact SHA. Inspect generated screenshots and compare Timeline/Home behavior against Issue #1401 and the Microsoft To Do-inspired visual acceptance without changing the existing information architecture.
4. Keep physical-device validation, production signing, PR #339 merge and public release blocked until their respective evidence and explicit owner authorization exist.
5. Update this checkpoint again after the next meaningful code/test event, recording the exact new SHA and exact-head workflow IDs.

**Checkpoint rule:** this entry records the state observed at 2026-12-13 17:57 UTC. Refresh GitHub before any subsequent write or status claim. It is not evidence that CI is green.


## 31. Continuation checkpoint — 2026-12-13 18:05 UTC

### Canonical state and governance
- Repository: `mobinpda-lab/YadNegar`; scope remains YadNegar Full only.
- Canonical branch: `canonical-development`.
- Candidate HEAD audited in this continuation: `ef73dfc131210e8960a436371e172dfe3583ab4f`.
- The candidate differs from its parent `f4aa9a38fb6012d738caa3934cc7e5d95a31ebf3` only by a documentation-only checkpoint update already present on the branch at the start of this continuation; the product source/test implementation is unchanged from that parent.
- Official PR #339 → `main`: OPEN / DRAFT / UNMERGED; PR head matches `ef73dfc...`; label `orchestrator:hold` remains. No merge, tag, release, signing operation or main-branch mutation was performed.
- Owner feedback/acceptance record remains Issue #1401 (OPEN). D-047 and D-048 remain binding; no Simple behavior/data changes are authorized by this Full-only task.

### Exact-head validation for ef73dfc
- UI Evidence run `49143626130`: SUCCESS on exact SHA `ef73dfc...`; artifact `16689035965` (`yadnegar-ui-evidence`, 24 PNG captures).
- The UI artifact was downloaded and visually spot-checked. It includes Home in light/dark/narrow layouts, Timeline, medication detail, subject detail, Edit, More sheet, Tools settings, Project Management, taxonomy, pickers and editor states. The More Tools/Project Management destination is represented in the evidence. The medication detail capture shows planned and actual timestamps separately and a distinct consumption-history container. This screenshot set does not by itself prove every acceptance state (especially early-consumption yellow, multiple history events as separate cards, and scroll-direction interactions).
- CI run `49143626139`: IN PROGRESS at last live read. The `simple-quality` job completed SUCCESS; Full `quality` job passed dependency resolution, inventory, vulnerability scan and Analyze; Flutter `Test` was still running. No Full CI pass is claimed.
- Android Build run `49143626133`: IN PROGRESS at last live read. `simple-apk` completed SUCCESS; Full `android-build` was building the Full release candidate. Debug APK artifact `16688494112` was present; release candidate and emulator evidence were not yet verified. No Full Android Build pass or physical-device acceptance is claimed.
- These run IDs and results apply only to `ef73dfc...`. A later documentation commit requires its own exact-head workflow validation.

### Source/test audit during continuation — no product source changes
- `tracked_subject_home.dart`: root-level vertical ScrollNotification handler; 28px accumulated direction threshold; positive content scroll delta hides bottom navigation; negative delta shows it; top-of-list forces it visible. This matches the intended direction contract at source level, but behavioral acceptance still depends on the in-flight CI test and device verification.
- `timeline_tools_hub.dart`: exactly one keyed `tools-hub-project-management` entry exists under More Tools and opens the existing `ProjectManagementSheet`; no duplicate management screen was found in this inspected path.
- The focused More Tools test verifies the entry exists, taps it, then expects the existing empty-project state. It uses `pumpAndSettle`; do not increase timeouts or weaken assertions without exact failing logs.
- The focused bottom-navigation test checks that a 10px gesture does not hide the bar, a substantial upward-content scroll hides it, and reverse scroll restores it. Preserve this acceptance; do not bind hide/show to tab taps.
- No application source or test was modified in this continuation. No claim is made that the previously reported test/timeout concerns are resolved until the exact-head Full CI Test job completes and its logs are inspected.

### Remaining execution order
1. Read the completion state and logs for CI `49143626139` and Android Build `49143626133` on exact SHA `ef73dfc...`; diagnose any failures from their actual logs.
2. If a failure persists, fix its root cause on `canonical-development` without weakening tests or changing the approved behavior; then run CI, UI Evidence and Android Build on one new exact SHA.
3. Inspect targeted evidence for early medication status (canary yellow, never orange), multiple consumption-history records each in its own follow-up-style card, and actual scroll-direction behavior. Verify light/dark and narrow RTL.
4. Continue physical-device acceptance, notification scheduling/cancellation, medication history, backup/restore/data preservation, production signing (#185), main required checks (#19), branch provenance audit, and explicit Owner acceptance.
5. Keep PR #339 OPEN / DRAFT / UNMERGED / hold. No merge, tag, release or public publication without the separate required authorization and completed gates.

**Checkpoint rule:** refresh GitHub before any subsequent write or status claim. This entry is an audit snapshot, not evidence that Full CI or Full Android Build passed.


## 32. Continuation checkpoint — 2026-12-13 18:16 UTC

### Canonical state and governance
- Repository: `mobinpda-lab/YadNegar`; scope is YadNegar Full only.
- Canonical branch: `canonical-development`.
- Exact product/test candidate SHA: `ec66063f161b62ddfbac2fd9a82f529d7df57222`.
- Official PR #339 points to this exact candidate before this documentation-only checkpoint update. PR remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, main mutation, tag, release or production signing occurred.
- Issue #1401 remains OPEN and is the authoritative owner-acceptance record. Simple app product code and data remain isolated and unchanged.

### Changes since checkpoint 31
- Added `lib/features/timeline/presentation/medication_consumption_timing_badge.dart`, a shared UI component for medication adherence status. Existing Detail UI and Home now reuse the same component, preserving the status keys and colors.
- Home medication subject cards now display planned schedule time and actual consumption time separately, plus the same early/on-time/late status badge used by Subject Detail. Elapsed-since-consumption remains its separate green indicator.
- Added Home coverage for a medication consumed early, including planned/actual labels and status badge.
- Expanded the medication-history UI test to contain two independent events and assert that each event has its own separate card.
- Expanded UI Evidence to capture the two-card medication history in both light and dark themes at narrow RTL width. The resulting evidence was inspected: each event is independently framed; late is red and early is canary yellow in both themes.
- A UI Evidence assertion initially expected one actual-consumption label after adding a second history record. Exact log identified the mismatch (two records correctly produce two labels); assertion was corrected to expect two. No product behavior was weakened.

### Exact-candidate workflow evidence — SHA ec66063
- UI Evidence run `49145360852`: SUCCESS; artifact `16689875591`; 25 PNG captures, including `yadnegar_medication_subject_detail.png` and `yadnegar_medication_subject_detail_dark.png`.
- CI run `49145360851`: IN PROGRESS at last live read. Credential guard, dependency resolution, inventory, vulnerability scan, Analyze and Simple Quality completed successfully. Full Flutter Test remained in progress; do not report Full CI as passed.
- Android Build run `49145360880`: IN PROGRESS at last live read. Full-app debug APK build succeeded; Simple-app debug APK build also succeeded in the main Android job. The separate `simple-apk` job failed once due Maven Central HTTP 429 rate limiting while resolving Kotlin artifacts; this is a dependency-host rate-limit failure, not a source compile error. Full release-candidate build was still in progress; do not report the complete Android workflow as passed.
- These workflow results are bound to `ec66063...`. The subsequent checkpoint documentation commit is documentation-only and must not inherit these validation results.

### Navigation and scroll audit
- `timeline_tools_hub.dart` has one working Project Management entry under More Tools and reuses the existing project-management sheet.
- Home bottom navigation uses root-level vertical scroll notifications and a 28px direction threshold: content moving up hides it, reverse scroll shows it, and reaching the top restores visibility. Focused scroll test remains in the Full CI suite; physical-device acceptance is still outstanding.

### Remaining gates and next actions
1. Inspect completion/logs for CI `49145360851` and Android Build `49145360880` on `ec66063...`. If the separate Simple APK job is the only Android failure, rerun that failed job after the workflow finishes; do not modify Simple product code for an external Maven 429.
2. If Full CI reports test failures, inspect exact failing tests and fix root causes without weakening acceptance.
3. Validate Home planned/actual medication presentation at narrow RTL width; retain the shared timing badge and the separate-history-card behavior in light/dark.
4. Continue physical-device acceptance, notification scheduling/cancellation, cascade deletion and data-integrity checks, backup/restore, production signing (#185), main required checks (#19), provenance audit and explicit Owner acceptance.
5. Keep PR #339 OPEN / DRAFT / UNMERGED / hold. Production signing, merge, tag and publication remain blocked pending their separate gates and explicit authorization.

**Checkpoint rule:** refresh GitHub before any next write or status claim. This section records the live state observed for candidate SHA `ec66063...`; the documentation commit that appends this section is a new SHA and its own workflow state must be checked separately.


## 33. Continuation checkpoint — 2026-12-13 18:33 UTC

### Live repository and governance
- Repository: mobinpda-lab/YadNegar; canonical branch: canonical-development.
- Pre-update branch HEAD: 9dd94c886067aafeab50a6f171bec727adfd6bc9; parent: ec66063f161b62ddfbac2fd9a82f529d7df57222.
- The only change from ec66063... to 9dd94c... was the checkpoint file (+37 lines); no product source/test files changed.
- PR #339: OPEN / DRAFT / UNMERGED; head matches canonical-development; base main SHA bc97f20525d56dfadd5bb17914b728c11d3fdc30; label orchestrator:hold remains. No merge, tag, release, signing or publication.
- Issue #1401 remains OPEN and authoritative for owner acceptance. Simple app remains isolated and unchanged.

### Exact-head evidence on 9dd94c... at last live read
- CI run 49146278172: IN PROGRESS. Simple Quality job SUCCESS; Full Quality passed credential guard, dependency resolution, inventory, vulnerability scan and Analyze; Full Flutter Test remained IN PROGRESS. No Full CI pass is claimed.
- UI Evidence run 49146278154: SUCCESS; deterministic screenshot job completed and uploaded its evidence artifact. This run is for exact SHA 9dd94c...
- Android Build run 49146278167: Full and Simple debug/release-candidate builds and artifact verification SUCCESS; emulator side-by-side install/recovery smoke remained IN PROGRESS. No complete Android workflow pass is claimed until smoke finishes.
- Full Test and Android smoke job logs were not yet downloadable while the jobs were in progress. Do not infer success/failure from the long-running state.

### Approved new visual decision — D-030
- Owner approved Arvin REV7.1 and its Colorful & Soft Pastel UI correction as a visual-quality reference for YadNegar Full.
- This is additive to the existing TimeJot-inspired full-app design system, not a replacement.
- Adopt clean light surfaces, restrained semantic pastel tints, purposeful colored icons, subtle rounded cards/borders/shadows, strong Persian RTL typography, sufficient contrast, 48×48dp touch targets and restrained motion.
- Preserve YadNegar identity and information architecture. Keep primary #4169A1, Vazirmatn, existing product semantics and canary-yellow early-medication status. Do not import Arvin's orange P2/Notebook colors or invent navigation color mappings.
- No source-code/UI change was made for D-030 in this checkpoint. The next authorized implementation slice is a read-only inventory of existing shared/local color tokens and touch targets, then additive updates to the existing YadNegar theme only; preserve all items, names, ordering and behavior on «موضوعات» and «خط زمانی».
- Initial theme audit: lib/theme/app_theme.dart already uses #4169A1, Vazirmatn, transparent surface tint and subtle 16dp cards; button minimum sizes include 44dp and need review against the new 48dp target. No dedicated shared semantic pastel palette was observed in that file. medication_consumption_timing_badge.dart already uses canary yellow for early consumption.

### Next execution order
1. Re-fetch exact-head CI and Android workflow jobs; inspect completed logs for Full Flutter Test and emulator smoke. Diagnose any hang/failure from exact logs; do not increase timeouts or weaken tests.
2. Once the current candidate's evidence is settled, audit all color usages and touch targets against D-030, retaining one shared theme and the current semantic colors.
3. Implement only missing semantic tokens/components on canonical-development; add light/dark, contrast, RTL, narrow-width and 48dp touch-target tests.
4. Run CI, UI Evidence and Android Build on one exact candidate SHA; inspect screenshots and APK manifest.
5. Keep physical-device acceptance, production signing (#185), required-check administration (#19), provenance audit, Owner acceptance, merge and release as separate open gates. PR #339 remains OPEN / DRAFT / UNMERGED / hold.

Checkpoint rule: refresh GitHub before any subsequent write. This section records the pre-update live candidate and its in-progress evidence; the documentation-only commit that appends this section will be a new SHA and must receive its own exact-head workflow validation.


## 34. Continuation checkpoint — 2026-12-13 22:08 Asia/Tehran

### Live branch and governance reconciliation
- Repository: `mobinpda-lab/YadNegar`; authorized branch: `canonical-development`; official integration PR: #339 → `main`.
- Checkpoint 33 recorded pre-update branch HEAD `9dd94c886067aafeab50a6f171bec727adfd6bc9`. A fresh compare shows exactly one descendant commit after that checkpoint and no product/source/test file changes in that delta; the branch remains ahead-only from the checkpoint baseline.
- The latest product/source/test candidate identified by the prior checkpoint is `ec66063f161b62ddfbac2fd9a82f529d7df57222`. The branch's more recent delta is documentation-only; do not describe the old candidate SHA as the current branch HEAD.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge, tag, release, signing operation or public publication was performed.
- Issue #1401 remains OPEN and authoritative for physical-device feedback and owner acceptance. Simple app behavior/data remain isolated; this continuation makes no Simple product changes.

### Exact-candidate workflow reconciliation — source/test SHA ec66063
- CI run `49145360851`: CANCELLED. Full Quality Analyze succeeded; Full Flutter Test was cancelled before completion. Simple Quality completed successfully. This is not a Full CI pass.
- UI Evidence run `49145360852`: SUCCESS; artifact `16689875591`, 25 PNG captures. The preceding checkpoint records visual inspection of the medication detail screenshots: separate history cards, early status in canary yellow and late status in red in Light/Dark. This does not prove all scroll, accessibility or device acceptance.
- Android Build run `49145360880`: CANCELLED. Full and Simple debug APK builds and their debug artifact verification/upload succeeded; the Full release-candidate build was cancelled before completion. Emulator smoke/recovery and release-readiness chain did not complete. This is not a complete Android Build pass.
- The three runs above are all associated with source/test SHA `ec66063...`; the UI gate passed, while CI and Android remain incomplete. The earlier failed/cancelled runs on SHA `827a703...` are historical and must not be used as evidence for this newer candidate.
- Next validation must be triggered for the current PR head after this checkpoint update; no old run result transfers to the new documentation commit.

### D-030 read-only theme audit
- `lib/theme/app_theme.dart` is the existing shared theme and retains Primary `#4169A1`, Vazirmatn, transparent surface tint, a subtle 16dp card shape and 1px outline. No parallel theme or new design-system file is warranted.
- Shared Filled, Outlined and Text button theme minimum sizes are currently 44×44dp; D-030's 48×48dp touch-target requirement is not yet met by those shared defaults.
- The inspected shared theme file does not yet define a dedicated semantic pastel token set. Existing component-level semantic colors remain in use; the medication timing badge already uses canary yellow for early consumption, green for on-time and red for late. Do not recolor or replace those status meanings.
- This is a partial, read-only inventory, not a complete app-wide color/touch-target audit. Before implementation, inventory remaining local Color literals, icon-only controls, tap targets and Light/Dark contrast. Then add only missing shared tokens and safe theme defaults; do not alter content, ordering, meaning or behavior on «موضوعات» and «خط زمانی» (D-048).

### Execution disposition and next steps
1. Keep the candidate stable; first inspect the latest PR-head workflow runs after this documentation commit. Full CI Test and Android emulator/release-candidate stages must complete successfully on one exact current candidate SHA.
2. Finish the app-wide read-only color and touch-target inventory for D-030, including Light/Dark contrast and minimum 48×48dp hit areas. Preserve Primary `#4169A1`, Vazirmatn and all established semantic colors.
3. Implement only proven theme gaps in the existing `YadNegarTheme`; add regression tests for shared 48dp controls, semantic colors, contrast, RTL and narrow layouts. Do not create a parallel palette/theme.
4. Continue remaining Issue #1401 acceptance on a physical device: first-dose atomicity, notification delivery/cancel/restart, cascade deletion, planned-vs-actual status, separate history cards and backup/restore/data preservation.
5. Keep Issue #185 production signing, Issue #19 Required Checks, DEF-014 branch provenance audit, Owner UX acceptance and separate merge/release authorization open until evidenced and explicitly approved.

**Status:** PRODUCT PARTIAL / RELEASE NO-GO. PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. No merge, tag, GitHub Release, TEST/BETA publication or public distribution is authorized by this checkpoint.


## 35. ادامه اجرایی و اصلاح D-030 — 2026-12-13

### وضعیت زنده GitHub در شروع این نوبت
- PR #339: OPEN / DRAFT / UNMERGED؛ بدون ادغام. Base: `main`؛ شاخه توسعه: `canonical-development`.
- HEAD پیش از تغییرات این نوبت: `044110469ac5306b4f0894e4bc9b46b035ff6481`.
- Workflowهای exact-head قبلی روی همین SHA:
  - CI run `49148328692`: CANCELLED.
  - Android Build run `49148328691`: CANCELLED.
  - UI Evidence run `49148328704`: SUCCESS.
- علت نتیجه‌گیری: دو گیت CI و Android قبلی نتیجه موفق نداشتند؛ jobهای runهای لغوشده در API فعلی قابل دریافت نبودند. هیچ موفقیتی از SHA قدیمی به HEAD جدید تعمیم داده نمی‌شود.
- PR قابل ادغام از نظر تعارض GitHub گزارش شد، اما این به معنی عبور از گیت‌های کیفیت/پذیرش نیست. اختلاف با main در مقایسه قبلی: شاخه ۱ Commit عقب و ۱۱۹۶ Commit جلو گزارش شده؛ پیش از هر ادغام باید منشأ و دامنه این اختلاف بزرگ و تغییرات PR بازبینی شود.

### D-030 — ممیزی و اصلاح محدود 48dp
- مرجع طراحی تأییدشده می‌خواهد حداقل Touch Target برابر 48×48dp باشد؛ رنگ اصلی `#4169A1` و فونت Vazirmatn و رنگ معنایی زرد قناری مصرف زودهنگام باید حفظ شوند.
- بازبینی `lib/theme/app_theme.dart` نشان داد اندازه پیش‌فرض FilledButton، OutlinedButton و TextButton هر سه 44×44dp بوده است.
- اصلاح محدود در همان تم مشترک انجام شد: هر سه مقدار به 48×48dp افزایش یافتند؛ هیچ Theme، Palette یا سیستم موازی ساخته نشد.
- آزمون رگرسیون در `test/theme/app_theme_test.dart` افزوده شد تا حداقل اندازه هر سه نوع دکمه در تم روشن بررسی شود.
- Commitهای تغییر:
  - Theme: `c0a7ede27da44ac63ee0b1f7d1857b2a0f2fc3ea`
  - Regression test: `8f4fc9ff7406339517044f98a21430219368f7e7`
- این اصلاح صرفاً حداقل اندازه دکمه‌های سراسری را پوشش می‌دهد؛ اثبات همه tap targetهای icon-only و کنترل‌های محلی، ممیزی کامل کنتراست و انطباق همه صفحات نیست. رنگ‌های pastel معنایی جدید تا تکمیل inventory کاربردهای رنگ و نگاشت معنایی اضافه نشدند.

### Workflow پس از اصلاح
- PR HEAD پس از تغییرات: `8f4fc9ff7406339517044f98a21430219368f7e7`.
- Android Build run `49148745435`: PENDING هنگام بررسی؛ jobها هنوز در پاسخ API ظاهر نشده بودند.
- در زمان این Checkpoint، CI و UI Evidence تازه برای این HEAD در فهرست pull_request مشاهده نشدند. هیچ ادعای PASS برای تست یا APK این SHA وجود ندارد.
- لازم است اجرای Android تکمیل و CI + UI Evidence روی همین SHA دقیق ظاهر و بررسی شوند. اگر Workflowها ایجاد نشدند یا متوقف ماندند، از طریق GitHub Actions به‌صورت مجاز اجرا/عیب‌یابی شوند؛ timeout یا تست‌ها برای سبز نشان دادن نتیجه تضعیف نشوند.

### کارهای باز و ترتیب ادامه
1. دریافت نتیجه run `49148745435` و بررسی تمام jobها و لاگ‌ها.
2. اطمینان از اجرای CI کامل و UI Evidence روی SHA `8f4fc9f...`؛ آزمون 48dp باید در تست سبز باشد.
3. تکمیل inventory رنگ‌ها، کنتراست Light/Dark و اندازه تمام کنترل‌های تعاملی، با حفظ رنگ‌های فعلی و معنای زرد/سبز/قرمز دارو.
4. فقط پس از inventory، تعریف توکن‌های pastel معنایی لازم در همان `YadNegarTheme` و اعمال مرحله‌ای با screenshot evidence؛ بدون تغییر اطلاعات، ترتیب و منطق صفحات «موضوعات» و «خط زمانی» (D-048).
5. پذیرش فیزیکی اعلان‌ها، لغو/راه‌اندازی مجدد، جریان دارو و backup/restore همچنان باز است.
6. Issue #185 امضای تولیدی، Issue #19 Required Checks، ممیزی provenance شاخه‌های غیرمرجع، پذیرش UX مالک و مجوز جداگانه ادغام/انتشار همچنان گیت‌های مستقل‌اند.

**وضعیت:** PRODUCT PARTIAL / RELEASE NO-GO. PR #339 همچنان OPEN / DRAFT / UNMERGED با `orchestrator:hold`. این نوبت هیچ ادغام، tag، GitHub Release، TEST/BETA publication یا انتشار عمومی انجام نداد.


## 36. پیگیری اجرای Workflowها پس از اصلاح 48dp — 2026-12-13

### وضعیت زنده PR و SHA
- PR #339 همچنان OPEN / DRAFT / UNMERGED است؛ GitHub در این بررسی `mergeable=true` گزارش کرد. این فقط وضعیت تعارض متنی است و تأیید کیفیت/پذیرش یا اجازه ادغام محسوب نمی‌شود.
- SHA دقیق منبعی که سه Workflow این بخش روی آن اجرا شدند: `6e1e139dac8319f953fa9fe313796720c3e45d0b`.
- شاخه مرجع: `canonical-development`؛ PR همچنان دارای `orchestrator:hold` است.
- Issue #1401 همچنان OPEN است.

### نتایج Workflow روی SHA فوق
- UI Evidence run `49148801429`: SUCCESS؛ job `screenshots` موفق. Artifact `16691250675` با نام `yadnegar-ui-evidence`، حجم 800,901 بایت، digest برابر `sha256:23783d3f2248b4399472174ddbb2b0a860ea56e2c88122b4a87bc881fa3c1398` و انقضای اعلام‌شده 2026-12-27. این نتیجه فقط موفقیت تولید شواهد تصویری است و به‌تنهایی تأیید UX مالک یا قبولی همه صفحات نیست.
- CI run `49148801410`: در آخرین بررسی IN_PROGRESS. job `simple-quality` با SUCCESS تمام شده؛ job `quality` هنوز در مرحله `Test` در حال اجرا بود. بنابراین Full CI هنوز PASS نیست.
- Android Build run `49148801406`: در آخرین بررسی IN_PROGRESS. jobهای `simple-apk` و `android-build` در مرحله ساخت APKهای debug بودند؛ هنوز هیچ artifactی در فهرست این run دیده نمی‌شد. ساخت release candidate، بررسی artifactها و آزمون‌های بعدی هنوز اثبات نشده‌اند.
- هیچ‌یک از وضعیت‌های در حال اجرا به PASS تعبیر نمی‌شود؛ خروجی نهایی باید پس از پایان jobها دوباره خوانده شود.

### تصمیم اجرایی
- در این نوبت کد جدیدی بعد از SHA بالا تغییر نکرد؛ از ایجاد commit غیرضروری در میانه CI/Android build خودداری شد تا candidate در حال اعتبارسنجی ثابت بماند.
- اصلاح 48×48dp در `YadNegarTheme` و آزمون رگرسیون آن همچنان در SHA بالا موجود است؛ نتیجه نهایی آزمون این اصلاح تا پایان Full CI هنوز تأیید نشده است.
- اقدام بعدی: دریافت نتیجه نهایی runهای `49148801410` و `49148801406`، بررسی تمام jobها و artifactها، و اگر fail/cancel شدند، تحلیل علت و اصلاح ریشه‌ای روی candidate بعدی. نتیجه یک SHA به SHA دیگر منتقل نمی‌شود.

### گیت‌های باز
- Full CI و Android Build هنوز نتیجه نهایی ندارند.
- ممیزی کامل رنگ‌های محلی، کنتراست Light/Dark و همه touch targetهای 48dp همچنان لازم است؛ اصلاح سه کنترل سراسری، تکمیل ممیزی کل برنامه نیست.
- آزمون فیزیکی اعلان‌ها، لغو/راه‌اندازی مجدد، جریان دارو، حذف آبشاری و backup/restore و پذیرش UX مالک همچنان باز هستند.
- Issue #185 (امضای تولیدی)، Issue #19 (Required Checks)، ممیزی provenance و تأیید مستقل ادغام/انتشار نیز باز می‌مانند.

**وضعیت:** PRODUCT PARTIAL / RELEASE NO-GO. PR #339 همچنان OPEN / DRAFT / UNMERGED؛ هیچ merge، tag، release یا انتشار عمومی انجام نشد.

## 37. هماهنگ‌سازی معنای رنگ‌های وضعیت یادآور دارو — 2026-12-13

### تصمیم مالک و مرجع طراحی
- تصمیم جدید D-049 ثبت شد: زرد قناری = هشدار مصرف زودتر از موعد؛ قرمز = خطر مصرف دیرتر/انحراف نامطلوب طبق طبقه‌بندی موجود؛ سبز = عملکرد درست و مصرف به‌موقع. وضعیت زمان‌بندی نامشخص خنثی می‌ماند.
- سبز مدت سپری‌شده از پیگیری، مستقل از وضعیت مصرف دارو است و تغییر نکرده است.
- طراحی بر اساس زبان آرام TimeJot و توکن‌های pastel مرجع بصری D-030 انجام شد؛ رنگ اصلی آبی یادنگار #4169A1، فونت Vazirmatn و ساختار اطلاعاتی صفحات حفظ می‌شوند.

### پیاده‌سازی در کد
- در همان YadNegarTheme یک ThemeExtension مشترک با توکن‌های warning / danger / success اضافه شد؛ هیچ Theme یا Palette موازی ساخته نشد.
- هر سه وضعیت دارو اکنون ساختار یکسان دارند: پس‌زمینه pastel، Border ظریف، آیکون و متن هم‌رنگ معنایی. تم روشن و تاریک مقادیر جداگانه و قابل‌خواندن دارند.
- Light: warning bg #FFF8D6 / foreground #665000 / icon #8A6D00؛ danger bg #FDECEC / foreground+icon #B42318؛ success bg #EAF6EE / foreground+icon #237A45.
- Dark: warning bg #3E351B / foreground #FFE38A / icon #F3D45B؛ danger bg #44282A / foreground #FFB4AB / icon #FF7770؛ success bg #1F382A / foreground #A6DDB6 / icon #75D394.
- نسبت کنتراست محاسبه‌شده متن/پس‌زمینه در Light: warning 7.24:1، danger 5.76:1، success 4.80:1؛ در Dark: warning 9.60:1، danger 7.81:1، success 8.23:1. این محاسبه جایگزین آزمون دیداری و بررسی واقعی UI نیست.
- آزمون‌های Theme برای توکن‌های روشن/تاریک و آزمون Widget برای متن، آیکون و پس‌زمینه هر سه وضعیت افزوده شدند؛ سابقه مصرف مستقل هر رخداد حفظ شده است.
- هیچ تغییر دامنه‌ای در قواعد تشخیص زودتر/به‌موقع/دیرتر، آستانه‌ها، scheduledAt، actualTakenAt، reminderAt، زمان‌بندی، ذخیره‌سازی، تاریخچه یا برنامه Simple انجام نشد.

### Workflowهای دقیق candidate کد
- SHA candidate کد/آزمون: `9b0924f21eeafe2a411d3018aa39b15482adb913`.
- CI run `49150344361`: PENDING؛ هنوز jobی در API فهرست نشده بود.
- Android Build run `49150344254`: PENDING؛ هنوز jobی در API فهرست نشده بود.
- UI Evidence run `49150344214`: IN_PROGRESS؛ job screenshots در مرحله Set up Flutter بود.
- هیچ نتیجه PASS برای این candidate ثبت نشده است. پس از پایان باید هر سه Workflow و همه jobها روی SHA دقیق بررسی شوند؛ تا آن زمان اصلاح رنگ‌ها «پیاده‌سازی‌شده، منتظر تأیید CI و شواهد تصویری» محسوب می‌شود.

### گیت‌ها و وضعیت
- ممیزی کل برنامه برای رنگ‌های محلی، کنتراست همه صفحات و همه touch targetها هنوز کامل نیست؛ این کار فقط توکن‌های وضعیت دارو را یکپارچه کرده است.
- بازبینی واقعی screenshotهای جدید، تم تاریک روی دستگاه، پذیرش فیزیکی یادآورها و تمام گیت‌های Issue #1401 همچنان باز هستند.
- PR #339 همچنان باید OPEN / DRAFT / UNMERGED بماند؛ mergeable در GitHub به‌تنهایی مجوز ادغام نیست. هیچ merge، tag، release یا انتشار انجام نشد.

**وضعیت:** PRODUCT PARTIAL / RELEASE NO-GO. منتظر نتیجه Workflowهای candidate `9b0924f...` و بازبینی UI Evidence.
### همگام‌سازی نهایی اسناد و Workflowهای آخرین HEAD
- خلاصه تصمیم رنگی D-049 در docs/MASTER_PRODUCT_DECISIONS_FA.md نیز به‌روزرسانی شد تا دیگر وضعیت به‌موقع را «خنثی/سبز» توصیف نکند و معنای سبز = عملکرد درست روشن باشد.
- آخرین SHA کد و آزمون‌های رنگی: `9b0924f21eeafe2a411d3018aa39b15482adb913`؛ آخرین SHA شاخه پس از همگام‌سازی اسناد: `9a61d27f7cad6a279ea21d4002b8d31a985accac`.
- Workflowهای آخرین HEAD شاخه: CI `49150494458` = PENDING؛ UI Evidence `49150494555` = QUEUED؛ Android Build `49150494410` = PENDING. در زمان snapshot هنوز job نهایی/نتیجه PASS قابل گزارش نبود.
- PR #339 در آخرین بررسی OPEN / DRAFT / UNMERGED و `mergeable=true` بود؛ mergeable فقط وضعیت تعارض است، نه مجوز ادغام یا پذیرش محصول.
- اجرای قبلی روی SHA کد `9b0924f...` نیز CI `49150344361` و Android Build `49150344254` را PENDING و UI Evidence `49150344214` را IN_PROGRESS نشان می‌داد؛ هیچ نتیجه موفق نهایی برای candidate رنگی در دست نیست.
## 38. مهلت مجاز ۱۰ دقیقه‌ای برای رنگ وضعیت مصرف دارو — 2026-12-13

### تصمیم مالک
- تصمیم D-050 ثبت شد: مصرف تا ۱۰ دقیقه زودتر یا دیرتر از موعد برنامه‌ریزی‌شده، با احتساب خودِ دقیقه دهم، قابل قبول است و باید سبز «عملکرد درست / به‌موقع» بماند.
- بیش از ۱۰ دقیقه زودتر = زرد قناری / هشدار؛ بیش از ۱۰ دقیقه دیرتر = قرمز / خطر. نبود scheduledAt = خنثی / نامشخص.
- این قاعده فقط طبقه‌بندی رنگ را تغییر می‌دهد؛ scheduledAt، actualTakenAt، reminderAt، زمان‌بندی، داده‌ها، سوابق، تاریخچه و محصول Simple تغییر نکرده‌اند.

### پیاده‌سازی و آزمون‌های افزوده‌شده
- منطق مرکزی `classifyMedicationConsumptionTiming` اصلاح شد تا قدرمطلق اختلاف تا ۱۰ دقیقه را onTime برگرداند و فقط انحراف بزرگ‌تر از ۱۰ دقیقه را early/late بداند.
- تست‌های مرزی افزوده شدند: دقیقاً ۱۰ دقیقه زودتر = onTime؛ دقیقاً ۱۰ دقیقه دیرتر = onTime؛ ۱۱ دقیقه زودتر = early؛ ۱۱ دقیقه دیرتر = late. تست scheduledAt=null همچنان unknown را الزام می‌کند.
- تصمیم در `docs/DECISION_LOG.md` با D-050، نقشه محصول و سند Design System نیز ثبت/هماهنگ شد.
- Commit کد: `c8c3d318f67856e9cdf2ed0ee59b582505ef8fa7`; commit تست مرزی: `bc1bf9eacc34494312042fd3f5b72c6710981aa7`.

### وضعیت تأیید
- در لحظه ثبت این Checkpoint، آزمون‌ها از طریق GitHub Actions هنوز روی HEAD نهایی اجرا/تأیید نشده‌اند؛ PASS یا موفقیت دستگاه واقعی ادعا نمی‌شود.
- باید CI، Android Build و UI Evidence روی SHA نهایی شاخه بررسی شوند. رنگ سبز در بازه ±۱۰ دقیقه به‌صورت منطق کد پیاده‌سازی شده، اما تأیید workflow و دستگاه همچنان باز است.
- PR #339 باید OPEN / DRAFT / UNMERGED و release-blocked بماند؛ هیچ merge، tag یا انتشار انجام نشود.

## 39. ادامه بررسی دقیق Workflowها و UI Evidence — 2026-12-13

### وضعیت زنده و SHA مبنای بررسی
- PR #339 همچنان OPEN / DRAFT / UNMERGED است؛ شاخه `canonical-development` و main base SHA برابر `bc97f20525d56dfadd5bb17914b728c11d3fdc30` است.
- SHA دقیق candidate منبع/آزمون در این بررسی: `69f07bddb8bfed863dc4ae26f9f13b27135c0309`.
- این SHA با HEAD پیش از ثبت این بخش تطبیق داده شد. هیچ نتیجه‌ای از SHAهای قدیمی به این candidate منتقل نشده است.

### سه Workflow روی SHA دقیق
- CI run `49151377103`: IN_PROGRESS. Job مربوط به Simple با SUCCESS تمام شده است. در Full، guard اعتبارنامه، setup Flutter، dependency resolution، inventory وابستگی‌ها، OSV scan و Flutter Analyze همگی SUCCESS؛ مرحله Flutter Test هنگام آخرین خواندن هنوز IN_PROGRESS بود. بنابراین Full CI هنوز PASS نیست.
- Android Build run `49151377092`: IN_PROGRESS. در هر دو job مربوطه، ساخت Debug APKها موفق شده؛ job اصلی نیز بررسی و آپلود Debug APKها را با SUCCESS گذرانده است. ساخت Full Release Candidate و Simple Release Candidate در حال اجرا/در صف مراحل بعدی بود. Artifact دیباگ `16692510927`، نام `yadnegar-debug-apks`، حجم 150,411,362 بایت و digest `sha256:31968056ffd33a20f7a1b005d82643a53bd0fec429592d25b783cb44c9e6d997` به همین SHA متصل است. این هنوز Android Build نهایی یا Release Candidate تأییدشده نیست.
- UI Evidence run `49151377091`: SUCCESS؛ job screenshots موفق. Artifact `16692146769`، نام `yadnegar-ui-evidence`، حجم 802,320 بایت، digest `sha256:e064e4ea1bf08661ba6b4d8ec8c283fd22db9af3d8c52e358e67abb96c584383` و به SHA فوق متصل است.

### بازبینی دیداری Artifact
- ZIP شواهد دانلود و 25 تصویر داخل آن فهرست و تصاویر کلیدی بازبینی شدند.
- صفحه جزئیات دارو در حالت روشن: اطلاعات دارو، کارت نوبت بعدی، خط زمانی، و کارت‌های جداگانه سوابق مصرف را نشان می‌دهد؛ زمان برنامه‌ریزی‌شده و زمان واقعی از هم تفکیک شده‌اند. وضعیت‌های نمونه زودتر/دیرتر به‌ترتیب زرد و قرمز هستند. تصویر نمونه به‌تنهایی مرز ±۱۰ دقیقه را اثبات نمی‌کند؛ اثبات آن به تست‌های مرزی CI وابسته است.
- صفحه «ابزارها و تنظیمات» گزینه «مدیریت پروژه‌ها» را در همان هاب نشان می‌دهد؛ گزینه تکراری در این تصویر مشاهده نشد.
- تصویر Home باریک، فیلتر سمت راست کادر جستجو و نوار ناوبری پایین را نشان می‌دهد. رفتار hide/show هنگام اسکرول و آستانه ضدپرش از تصویر ثابت قابل اثبات نیست و نیازمند آزمون تعاملی/دستگاهی است.
- تصاویر Light/Dark برای جزئیات دارو، موضوع و ویرایش پیگیری در Artifact موجودند؛ این بازبینی نمونه‌ای است و معادل پذیرش کامل UX، دسترس‌پذیری یا دستگاه واقعی نیست.

### تحلیل خطا و تصمیم اجرایی
- تا آخرین پاسخ GitHub، هیچ شکست قطعی جدیدی در سه Workflow این SHA مشاهده نشد؛ دو Workflow اصلی هنوز در حال اجرا بودند. بنابراین اصلاح کد بدون diagnostic معتبر انجام نشد و تستی حذف یا تضعیف نشد.
- تلاش برای دریافت لاگ Jobهای در حال اجرا با پاسخ 404 مربوط به log blob مواجه شد؛ لاگ قابل دریافت نیست تا GitHub آن را منتشر کند/Job خاتمه یابد. این خطای برنامه نیست و نباید به‌عنوان شکست CI گزارش شود.
- Candidate کد/آزمون ثابت نگه داشته شد تا اجرای جاری روی همان SHA معتبر بماند.

### اقدام بعدی و گیت‌ها
1. پس از پایان، نتیجه نهایی runهای `49151377103` و `49151377092`، همه Jobها، تست‌های Full، Release Candidateها، manifest/checksum و artifactهای نهایی را دوباره از GitHub بخوان.
2. اگر شکست رخ داد، لاگ همان Job را دریافت و علت اصلی را روی شاخه توسعه اصلاح کن؛ سپس هر سه Workflow را روی SHA جدید اجرا و از نو ارزیابی کن.
3. تا وقتی Full CI و Android Build نهایی SUCCESS نشده‌اند، این candidate تأیید نهایی نمی‌شود.
4. پذیرش فیزیکی اعلان‌ها، لغو/راه‌اندازی مجدد، جریان مصرف دارو و backup/restore، UX/accessibility مالک، Issue #185 امضای تولیدی، Issue #19 Required Checks، DEF-014 و مجوز جداگانه ادغام/انتشار همچنان باز هستند.

**وضعیت:** PRODUCT PARTIAL / RELEASE NO-GO. PR #339 باید OPEN / DRAFT / UNMERGED و release-blocked بماند. هیچ merge، tag، GitHub Release، TEST/BETA publication یا انتشار عمومی مجاز/انجام‌شده نیست.


## 40. ادامه بررسی دقیق Workflowها پس از Checkpoint 39 — 2026-12-13

### وضعیت زنده و SHA دقیق
- PR #339 همچنان OPEN / DRAFT / UNMERGED است؛ شاخه مرجع `canonical-development` و مسیر ادغام فقط PR #339 به `main` است.
- SHA دقیق HEAD هنگام بررسی: `fa6c450dc6c383b50d3ab00cf7737fc7d6110951`.
- نتیجه‌های این بخش فقط به همین SHA مربوط‌اند؛ هیچ نتیجه‌ای از SHAهای قبلی به آن منتقل نشده است.

### سه Workflow روی SHA دقیق
- UI Evidence run `49152259863`: SUCCESS؛ job `screenshots` تمام مراحل را موفق گذراند. Artifact `16692327529` با نام `yadnegar-ui-evidence`، حجم 802,702 بایت، digest برابر `sha256:85fa9a93d86f5ce93736ca199ebfe2e3f876bb96b72fbf66acad16a86aa5a370` و متصل به همین SHA است.
- CI run `49152259764`: IN_PROGRESS. در Full، guard اعتبارنامه، setup Flutter و dependency resolution موفق‌اند؛ OSV scan هنگام آخرین خواندن در حال اجرا بود و Analyze و Test هنوز شروع نشده بودند. Job مربوط به Simple نیز در Analyze در حال اجرا بود و Test آن هنوز شروع نشده بود. بنابراین CI نهایی PASS نیست.
- Android Build run `49152259760`: IN_PROGRESS. Java 17 و verification، setup Flutter و dependency resolution موفق‌اند. ساخت Full debug APK و Simple debug APK در حال اجرا بود؛ بررسی APKها، Release Candidateها، manifest/checksum و artifact نهایی هنوز انجام نشده‌اند. بنابراین Android Build نهایی PASS نیست.
- در آخرین فهرست artifactها، Artifact UI موجود بود؛ برای Android هنوز artifact نهایی در این run مشاهده نشد.

### تحلیل خطا و تصمیم اجرایی
- در آخرین خواندن هیچ شکست قطعی در این سه Workflow مشاهده نشد؛ CI و Android Build هنوز در حال اجرا بودند.
- چون diagnostic شکست در دست نیست، هیچ تغییر کد، حذف تست، تضعیف assertion یا retry بی‌دلیل انجام نشد.
- Candidate روی SHA بالا ثابت نگه داشته شد تا اجرای جاری معتبر بماند.
- بررسی دیداری محتوای ZIP تصاویر این run هنوز انجام نشده است؛ SUCCESS در اینجا فقط موفقیت تولید و بارگذاری screenshotها را اثبات می‌کند، نه پذیرش کامل UX یا رفتار تعاملی.

### اقدام بعدی
1. نتیجه نهایی CI و Android Build را دوباره از GitHub بخوان و تمام jobها را بررسی کن.
2. در صورت شکست، لاگ همان Job را استخراج و علت اصلی را اصلاح کن؛ سپس هر سه Workflow را روی SHA جدید اجرا کن.
3. Artifactهای Android، manifest، checksum و Release Candidateها را بررسی کن؛ debug signing را با production signing اشتباه نگیر.
4. ZIP شواهد UI را بازبینی کن و اصلاحات دارویی، کارت‌های تاریخچه، محل مدیریت پروژه و رفتار نوار پایین را در حدی که تصویر/آزمون اجازه می‌دهد بررسی کن.
5. پذیرش فیزیکی اعلان‌ها، لغو/راه‌اندازی مجدد، جریان دارو و backup/restore، UX/accessibility مالک، Issue #185 امضای تولیدی، Issue #19 Required Checks، DEF-014 و مجوز جداگانه ادغام/انتشار همچنان گیت‌های مستقل‌اند.

**وضعیت:** PRODUCT PARTIAL / RELEASE NO-GO. PR #339 باید OPEN / DRAFT / UNMERGED و `orchestrator:hold` باقی بماند. هیچ merge، tag، GitHub Release، TEST/BETA publication یا انتشار عمومی مجاز یا انجام‌شده نیست.

**نکته ثبت:** این Checkpoint مستند می‌کند که اجرای Workflowها روی SHA `fa6c450dc6c383b50d3ab00cf7737fc7d6110951` در زمان بررسی هنوز کامل نبود. ثبت این بخش به‌عنوان مستندات، یک commit جدید روی شاخه می‌سازد؛ در نتیجه برای تأیید نهایی کد باید وضعیت Workflowهای SHA جدید نیز جداگانه بررسی شود.


---

## 41. بررسی شکست CI و وضعیت Android — 2026-12-13

**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**SHA بررسی‌شده:** `7b2326952bc1c35876516ad54bb025d5ef29a719`  
**PR:** #339 → `main` — OPEN / DRAFT / UNMERGED

### Exact-head workflow results

- **CI run `49152415069`: FAILURE.** Simple quality job SUCCESS. Full quality job reached Flutter Test and failed: 400 tests passed, 15 failed. Credential leakage guard, dependency resolution, OSV scan and Flutter Analyze completed successfully.
- **UI Evidence run `49152415093`: SUCCESS.** Artifact `16692183438`, 25 screenshot files, 802,582 bytes, digest `sha256:adfc0c73106f794f3637129d621e52fa78855c53d0494a2f28c7ac70d6f51bb4`.
- **Android Build run `49152415122`: IN_PROGRESS at last live read.** Simple APK job SUCCESS; full Android job built both debug APKs and completed Full release build, then was still building the Simple release candidate. Artifacts available at last read: debug APKs `16692589006` (150,411,361 bytes; digest `sha256:eb2b3c75a572f70afe1bf97d8adae7b1c10c7d837bc3ccf9bca0999b69c94b99`) and Simple candidate `16692567950` (94,983,693 bytes; digest `sha256:2711abd66ac5fb836b08c89d96162618c95befa519d4942bce89551ada0bb85b`). Full release manifest and downstream smoke/recovery/readiness jobs were not yet verified.

### CI failure root-cause evidence

The 15 test failures are not 15 unrelated product defects. The dominant common exception is a null assertion in `MedicationConsumptionTimingBadge.build`, at `lib/features/timeline/presentation/medication_consumption_timing_badge.dart:22`. Exact stack identifies the missing `YadNegarSemanticColors` ThemeExtension in test MaterialApp instances that do not use `YadNegarTheme.light/dark`. This causes follow-on widget assertions to fail, including missing medication reminder keys, follow-up editor keys and timing labels. The badge currently force-unwraps `Theme.of(context).extension<YadNegarSemanticColors>()`.

Other independent failures evidenced in the same run:
- Bottom navigation scroll test fails its drag hit test because the calculated drag point is obscured by a BottomSheet; the assertion sees height 80 rather than the expected hidden state. Inspect why the sheet is present and correct the test/app interaction; do not change the expected navigation behavior without evidence.
- `project_management_sheet_test.dart`: More Tools hub test hit the widget-test 10-minute timeout. Investigate the pump/animation or asynchronous wait responsible; do not merely raise timeout.
- CI summary: 400 passed / 15 failed. No tests were removed or weakened.

### Corrective plan — not yet implemented

1. Make `MedicationConsumptionTimingBadge` safe when the optional semantic ThemeExtension is absent, using the established light/dark semantic palette as a fallback; preserve the existing palette when the extension exists.
2. Add a regression test for the badge with both production YadNegar theme and a plain MaterialApp theme, covering unknown, early, on-time and late states.
3. Investigate the bottom-navigation test's unexpected BottomSheet/hit-test overlay and correct the underlying test setup or actual interaction.
4. Isolate the More Tools project-management timeout and fix the source of the wait.
5. Re-run the affected focused tests, then full CI, UI Evidence and Android Build on one new exact source SHA. No prior green result transfers to that SHA.

### Governance and release

- PR #339 remains OPEN / DRAFT / UNMERGED; preserve `orchestrator:hold`.
- No merge, tag, GitHub Release, beta/public publication or main mutation.
- Production signing, owner UX/device acceptance, Required Checks (#19), signing (#185), and DEF-014 remain independent release gates.
- This checkpoint is documentation-only; it does not claim that any corrective code change has been made.

**Status: CI FAIL / UI EVIDENCE PASS / ANDROID BUILD INCOMPLETE / RELEASE NO-GO.**


## 42. اصلاح ریشه‌ای ThemeExtension و بازبینی سه Workflow — 2026-12-13

### SHAها و وضعیت شاخه
- HEAD پیش از اصلاح: `d640652b4264a4cbf1372da38ef93a6b24cf7e5f`.
- SHA اصلاح کد: `31b0c4dec749179ba07532d170f91e3775a33c11`.
- PR #339 همچنان OPEN / DRAFT / UNMERGED؛ هیچ merge یا انتشار انجام نشد.

### نتایج قطعی روی SHA قبلی
- CI run `49154153053`: FAILURE؛ Simple Quality موفق، Full Quality ناموفق در Flutter Test؛ Analyze و dependency/security مراحل موفق.
- Android Build run `49154153006`: SUCCESS؛ هر دو APK دیباگ و Release Candidate ساخته و بررسی شدند؛ Android smoke/recovery، release-readiness، release-draft و release-approval jobs نیز SUCCESS.
- UI Evidence run `49154153013`: SUCCESS؛ artifact `16691839759`، حجم 802,319 بایت، digest `sha256:65556ec628bbdcd9ecec82e42e89d82f92b85de1ee945b4cba408a3d288692f0`.
- Android artifacts روی همین SHA: Debug APKs `16693775396`; Release Candidates `16693895169`; Simple candidate `16693207480`; smoke evidence `16693418087`; smoke result `16693991045`; release readiness `16693388761`; release draft `16693187575`; release approval `16693821829`.
- اجرای قدیمی روی SHA `7b2326952bc1c35876516ad54bb025d5ef29a719` در زمان بررسی بعدی CANCELLED شد؛ نتیجه‌هایش به SHA جدید منتقل نمی‌شوند.

### تشخیص ریشه‌ای CI
- دریافت لاگ Job کامل، 15 تست ناموفق را نشان داد. 12 تست در مسیر مصرف دارو/خانه به خطای مشترک `MedicationConsumptionTimingBadge` مربوط بودند: خط 22 از ThemeExtension با null assertion استفاده می‌کرد، در حالی که تست‌ها MaterialApp ساده و بدون `YadNegarSemanticColors` داشتند.
- یک تست جزئی ثبت زمان مصرف نیز به‌دلیل همان exception شکست خورده بود؛ خطای نمایش اختلاف مصرف، پیامد همان exception بود.
- اصلاح کد در SHA `31b0c4d...`: در صورت وجود Extension، همان palette حفظ می‌شود؛ در نبود آن، پالت رسمی روشن/تاریک `YadNegarSemanticColors.light/dark` براساس brightness استفاده می‌شود. هیچ رنگ یا قاعده زمانی محصول تغییر نکرده است.
- دو شکست مستقل باقی‌مانده: تست drag نوار پایین از مرکز ListView در نقطه‌ای شروع می‌کند که یک BottomSheet باز آن را می‌پوشاند؛ و تست دسترسی مدیریت پروژه از More Tools Hub به timeout ده‌دقیقه‌ای می‌رسد. این دو علت هنوز اصلاح نشده‌اند؛ timeout افزایش نیافته و assertionها حذف یا تضعیف نشده‌اند.

### Workflowهای اصلاحیه
- برای SHA اصلاح کد `31b0c4dec749179ba07532d170f91e3775a33c11` سه run جدید ثبت شد: CI `49160076403`، Android Build `49160076361` و UI Evidence `49160076301`.
- در آخرین خواندن زنده، هر سه run هنوز IN_PROGRESS بودند؛ بنابراین هیچ PASS/FAIL نهایی برای SHA اصلاحیه ادعا نمی‌شود.
- به‌روزرسانی این Checkpoint یک commit مستنداتی جدید می‌سازد و runهای SHA قبلی را معیار تأیید HEAD جدید نمی‌کند؛ پس سه Workflow باید روی HEAD مستنداتی جدید نیز مجدداً بررسی شوند.

### گیت‌های محصول و حاکمیت
- الزام طراحی سراسری، شامل فرم ثبت دارو و فرم ثبت پیگیری، در Issue #1401 ثبت شده و باید در شواهد UI و بازبینی همه صفحات لحاظ شود.
- PR #339 باید OPEN / DRAFT / UNMERGED بماند. هیچ merge، tag، GitHub Release، TEST/BETA publication، انتشار عمومی یا تغییر مستقیم main انجام نشد.
- Required Checks (#19)، امضای تولیدی (#185)، پذیرش مالک/دستگاه، بررسی کامل UI/Accessibility و DEF-014 همچنان گیت‌های مستقل هستند.

**وضعیت ثبت‌شده:** UI EVIDENCE PASS / ANDROID BUILD PASS روی SHA `d640652...`; CI FAIL روی همان SHA؛ اصلاح ThemeExtension در `31b0c4d...` ثبت شده اما Workflowهای آن هنگام ثبت این Checkpoint هنوز در حال اجرا بودند. RELEASE NO-GO.


---

## 43. ادامه پس از Checkpoint 42 — بررسی exact-head و اصلاح سه علت شکست CI

**زمان بررسی:** 2026-12-14 (زمان محلی کاربر)  
**PR رسمی:** #339 → `main` — OPEN / DRAFT / UNMERGED  
**SHA مبنای تشخیص:** `8bb42fddfa61fd19791fd148bd71e810919ce6d2`  
**SHA نهایی اصلاحات کد/آزمون این نوبت:** `ddac6487195e97d0fb1b92ca18cf56f540edb00f`

### 1) نتایج زنده روی SHA مبنا

- CI run `49160200885`: **FAILURE**؛ job مربوط به Full Quality شکست خورد؛ Simple Quality موفق بود. گزارش تست: 412 موفق و 3 ناموفق.
- UI Evidence run `49160200883`: **SUCCESS**؛ artifact `16695940882`، حجم 802,491 بایت، digest برابر `sha256:7c1c1eb8bc670fb9e8ae70b326f0b9bb65db4529842829b82068d2763b484252`.
- Android Build run `49160200915`: **SUCCESS**؛ هر شش job شامل Simple APK، Android Build، smoke/recovery، release readiness، release draft و release approval موفق شدند.
- Artifactهای Android همان run:
  - Debug APKs: `16696011157`
  - Release candidates: `16696090868`
  - Smoke result: `16696012286`
  - Release readiness: `16695992966`
  - Release approval: `16695943266`
  - Android smoke/recovery evidence: `16695927351`
  - Simple APK candidate: `16696360101`
- این موفقیت‌ها فقط به SHA مبنا مربوط‌اند؛ به SHA اصلاحی منتقل نمی‌شوند. candidateهای debug-key امضاشده، امضای تولیدی نیستند.

### 2) سه علت شکست CI و اصلاحات ثبت‌شده

**الف) Overflow در کارت دارو**
- تست: `tracked_subject_home_swipe_follow_up_test.dart`، تست ثبت مصرف از Home.
- diagnostic دقیق: `A RenderFlex overflowed by 63 pixels on the right`.
- علت: Row شامل برچسب «مصرف واقعی»، تاریخ و کپسول ساعت در عرض واقعی کارت جا نمی‌شد.
- اصلاح در `lib/features/timeline/presentation/tracked_subject_home.dart`: تبدیل ردیف به Wrap؛ گروه تاریخ و کپسول ساعت در یک Row داخلی نگه داشته شد تا تاریخ/ساعت از هم جدا نشوند و برچسب در عرض کم به خط بعد منتقل شود.
- commit: `a893dd902949c069210abc5cb03836833ade8ed2`.

**ب) آزمون مخفی‌شدن نوار پایین**
- تست: `tracked_subject_reference_home_test.dart`.
- diagnostic: نقطه drag محاسبه‌شده از مرکز ListView در hit-test روی همان ListView قرار نمی‌گرفت؛ بنابراین gesture به اسکرول نمی‌رسید و ارتفاع نوار 80 باقی می‌ماند.
- اصلاح آزمون: شروع gesture از کارت موضوع قابل مشاهده با کلید `tracked-subject-scroll-subject-0`؛ انتظار رفتاری 80→0→80 و آستانه ضدپرش تغییر نکرد.
- commit: `b2da4d9f7e76910fc2ad8a05a2f8e7e3a1f94d22`.

**ج) Timeout مسیر مدیریت پروژه از More Tools**
- تست: `project_management_sheet_test.dart`.
- diagnostic: تست در انتظار `pumpAndSettle` پس از بازشدن مسیر modal متوقف ماند و پس از 10 دقیقه Timeout شد؛ تست‌های مستقیم ایجاد/ویرایش/حذف پروژه در همان Job موفق بودند.
- اصلاح آزمون: پس از tap، یک pump و سپس پیشروی محدود 350ms برای transition محدود modal؛ انتظار بی‌پایان برای سکون تمام tickerهای descendant حذف شد. timeout کلی افزایش نیافت و assertion دسترسی به فهرست پروژه حفظ شد.
- commit: `ddac6487195e97d0fb1b92ca18cf56f540edb00f`.

### 3) وضعیت اعتبارسنجی اصلاحات

- HEAD شاخه و PR #339 پس از سه commit بالا: `ddac6487195e97d0fb1b92ca18cf56f540edb00f`.
- در زمان ثبت این بخش، برای این SHA هیچ run قابل بازیابی از endpoint اجراهای exact-commit دیده نشد؛ بنابراین **هیچ PASS یا رفع قطعی شکست CI ادعا نمی‌شود**.
- سه اصلاح کد/آزمون روی شاخه canonical ثبت شده‌اند، اما هنوز باید با اجرای واقعی Flutter Test و هر سه Workflow روی SHA اصلاحی تأیید شوند.
- به‌روزرسانی مستندات Checkpoint پس از این بخش یک SHA مستنداتی جدید ایجاد می‌کند؛ برای تأیید محصول، SHA کد/آزمون بالا را جدا از SHA مستندات ردیابی کن.

### 4) حاکمیت و گیت‌های باز

- PR #339 باید OPEN / DRAFT / UNMERGED و دارای `orchestrator:hold` باقی بماند.
- هیچ merge، tag، GitHub Release، TEST/BETA publication، انتشار عمومی یا تغییر مستقیم main انجام نشده است.
- پذیرش گوشی واقعی، اعلان/لغو/restart، Backup/Restore، بازبینی کامل UX و accessibility، Issue #19 (Required Checks)، Issue #185 (production signing)، DEF-014 و تأیید مستقل مالک همچنان باز هستند.
- نسخه Simple خارج از محدوده تغییر رفتاری این مأموریت Full باقی می‌ماند.

**وضعیت این Checkpoint:** CI روی SHA مبنا FAIL؛ UI Evidence و Android Build روی همان SHA SUCCESS؛ اصلاحات کد/آزمون روی SHA جدید ثبت شده‌اند، اما exact-head validation هنوز در انتظار است. **PRODUCT PARTIAL / RELEASE NO-GO.**

**گام بعدی الزامی:** اجرای CI، UI Evidence و Android Build روی SHA `ddac6487195e97d0fb1b92ca18cf56f540edb00f`؛ بررسی تمام Jobها و artifactها؛ اگر شکست باقی بود، اصلاح علت ریشه‌ای و تکرار اعتبارسنجی روی SHA جدید.

---

## 44. پیگیری اجرای Workflowها روی HEAD مستنداتی 22dc802

**SHA دقیق بررسی‌شده:** `22dc802c1385781dacf50451a626949cf7d05c75`  
**PR:** #339 — OPEN / DRAFT / UNMERGED / orchestrator:hold

### نتایج قطعی و جاری
- CI run `49164600765`: در آخرین بررسی هنوز IN_PROGRESS بود. Job `simple-quality` موفق؛ در Job `quality` مراحل Credential Leakage Guard، dependency vulnerability scan و Analyze موفق؛ مرحله Full Test هنوز IN_PROGRESS. نتیجه نهایی تست‌ها هنوز در دسترس نبود.
- Android Build run `49164636286`: هنوز IN_PROGRESS. Java 17، بررسی toolchain و Resolve Dependencies موفق؛ Jobهای `simple-apk` و `android-build` در حال اجرا؛ هنوز artifact قابل گزارش برای این run ثبت نشده بود.
- UI Evidence run `49164600787`: SUCCESS. Job `screenshots` موفق. Artifact `16697532486` با نام `yadnegar-ui-evidence`، حجم 802,617 بایت و digest `sha256:66be6fc697fa9b4b06adcb7258ddd1b6c7a11eccd85ff1af65fbbd1374905ae4`.

### ارزیابی اصلاحات
- اصلاحات سه‌گانه ثبت‌شده در بخش 43 روی کد و آزمون‌ها حاضرند.
- Analyze موفق روی HEAD فعلی، خطاهای ایستا را برای این commit رد می‌کند؛ اما اجرای کامل Full Test هنوز تمام نشده و رفع قطعی سه تست قبلی اثبات نشده است.
- UI Evidence برای HEAD مستنداتی فعلی موفق است.
- Android Build هنوز نتیجه نهایی و APK artifact قابل بررسی ندارد.
- در این مرحله هیچ تستی حذف یا skip نشده و هیچ نتیجه در حال اجرا به PASS تعبیر نمی‌شود.

### وضعیت تصمیم
**UI EVIDENCE: PASS / CI: IN PROGRESS / ANDROID BUILD: IN PROGRESS / RELEASE: NO-GO.**

گیت‌های انتشار، امضای تولیدی، Required Checks، پذیرش دستگاه واقعی، اعلان‌ها و Backup/Restore همچنان مستقل و باز هستند. PR باید Draft و Unmerged باقی بماند.

**اقدام بعدی:** اجرای همین سه run را تا conclusion نهایی دنبال کن. در صورت شکست CI، لاگ کامل job را بخوان و فقط پس از اثبات علت، اصلاح کن. برای Android، artifactها، manifest، checksum و نوع امضا را بررسی کن.

---

## 45. ادامه زنده از Checkpoint 44 — ممیزی exact-head و شواهد 2026-12-14

**زمان ممیزی:** 2026-12-14 00:55 به وقت ایران (2026-12-13 21:25 UTC)  
**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**SHA واقعی HEAD در شروع ممیزی:** `138f08d26ccf9d6c3d2de2081704019df29298f6`  
**PR رسمی:** #339 → `main` — OPEN / DRAFT / UNMERGED  
**Base SHA در PR:** `bc97f20525d56dfadd5bb17914b728c11d3fdc30`

### 1) تطبیق Checkpoint با GitHub
- SHA قبلی درج‌شده در Checkpoint 41 یعنی `d640652b4264a4cbf1372da38ef93a6b24cf7e5f` دیگر HEAD شاخه نبود.
- GitHub branch ref و PR #339 هر دو HEAD واقعی را `138f08d26ccf9d6c3d2de2081704019df29298f6` نشان دادند.
- Checkpoint قبلی تا بخش 44، اجرای SHA مستنداتی قدیمی `22dc802c1385781dacf50451a626949cf7d05c75` را پوشش می‌داد؛ بنابراین این بخش وضعیت جدید را جداگانه ثبت می‌کند.
- برچسب `orchestrator:hold` روی PR #339 در زمان ممیزی حاضر بود و باید حفظ شود.
- هیچ push یا workflow مربوط به event=push برای SHA فعلی در endpoint exact-commit دیده نشد؛ سه اجرای مربوط به PR event هستند.

### 2) نتایج سه Workflow روی SHA دقیق `138f08d26ccf9d6c3d2de2081704019df29298f6`

**UI Evidence**
- Run `49165170297` — **SUCCESS**.
- Job `screenshots` و تمام مراحل render/upload موفق.
- Artifact: `16697975259`، نام `yadnegar-ui-evidence`، حجم 802,351 بایت، digest:
  `sha256:60ae6ce9b82d19b057e9ac022b28eebf9c1819582f0fbee6d5a9aeca4cf51866`.
- این نتیجه موفقیت تولید و بارگذاری evidence را ثابت می‌کند؛ بازبینی دیداری تک‌تک تصاویر و پذیرش نهایی UX در این ممیزی انجام/ادعا نشده است.

**CI**
- Run `49165170067` — هنگام آخرین خواندن **IN_PROGRESS**.
- Job `simple-quality`: **SUCCESS**.
- در Job `quality`: Credential Leakage Guard، dependency resolution، inventory، OSV vulnerability scan و Flutter Analyze همگی **SUCCESS**.
- مرحله Full Flutter Test هنوز **IN_PROGRESS** بود؛ نتیجه نهایی تست‌ها و تعداد pass/fail هنوز معلوم نبود.
- هیچ شکست تازه‌ای در این run مشاهده/اثبات نشده بود؛ در نتیجه هنوز نمی‌توان CI را PASS اعلام کرد.

**Android Build**
- Run `49165170081` — هنگام آخرین خواندن **IN_PROGRESS**.
- Job `simple-apk`: **SUCCESS**؛ ساخت debug و release candidate نسخه Simple، verification و upload موفق.
- Job `android-build`: Java 17 و verification، Flutter setup، dependency resolution، ساخت هر دو debug APK، verification و upload debug APKها موفق.
- مرحله ساخت Full release candidate هنوز **IN_PROGRESS** بود؛ ساخت Simple release candidate، بررسی manifest/checksum و upload نهایی هنوز شروع/تکمیل نشده بود.
- Artifactهای موجود در همان run:
  - Simple APK candidate: `16697706964`، حجم 94,983,679 بایت، digest `sha256:879393dbcad2f6ebe14342baee7f0fe54302417a6eabbf9ccedbd24591eaf675`.
  - Debug APKs: `16697234325`، حجم 150,411,585 بایت، digest `sha256:4e6550dcf6d481461d08e9bce29269324d5a5d3ecb26721bb2b0de523405cdfc`.
- تا تکمیل release-candidate verification و manifest، Android Build نهایی PASS نیست. وجود candidate یا debug APK به‌تنهایی اثبات امضای تولیدی یا آمادگی انتشار نیست.

### 3) راستی‌آزمایی حضور اصلاحات ریشه‌ای بخش 43 روی HEAD فعلی
سه فایل در ref دقیق `138f08d...` خوانده شدند:
- `lib/features/timeline/presentation/tracked_subject_home.dart`: Wrap با runSpacing برای جلوگیری از overflow کارت دارو حاضر است؛ تاریخ و کپسول ساعت در گروه داخلی حفظ شده‌اند.
- `test/features/timeline/presentation/tracked_subject_reference_home_test.dart`: drag از کارت قابل مشاهده با کلید `tracked-subject-scroll-subject-0` انجام می‌شود و انتظار 80→0→80 حفظ شده است.
- `test/features/timeline/presentation/project_management_sheet_test.dart`: transition محدود modal با pump و 350ms پیش برده می‌شود؛ timeout کلی افزایش نیافته و assertion دسترسی به فهرست پروژه باقی است.
- این بررسی حضور اصلاحات در source/test را ثابت می‌کند، نه پاس‌شدن قطعی تست‌های Full روی HEAD فعلی؛ مرحله Full Test هنوز در حال اجرا بود.
- در نبود failure جدید و diagnostic معتبر، هیچ کد یا assertion تغییر داده نشد، هیچ تستی حذف/skip/تضعیف نشد و retry بی‌دلیل انجام نشد.

### 4) اقدام بعدی و وضعیت انتشار
1. اجرای CI `49165170067` را تا conclusion نهایی دنبال کن؛ در صورت شکست، log همان job و diagnostic کامل را بخوان و علت را قبل از تغییر کد ثابت کن.
2. اجرای Android `49165170081` را تا پایان همه jobها دنبال کن؛ manifest، checksum، application ID، APKها و نوع امضا را بررسی کن.
3. پس از این commit مستنداتی، SHA جدید شاخه را دوباره بخوان و فقط Workflowهای exact-head همان SHA را معیار قرار بده؛ نتایج `138f08d...` به SHA جدید منتقل نمی‌شوند.
4. بررسی دیداری screenshotها، پذیرش کامل UX، نصب/اعلان واقعی/لغو/restart و Backup/Restore روی دستگاه واقعی همچنان مستقل است.
5. Issue #185 (امضای تولیدی)، Issue #19 (Required Checks)، DEF-014، پذیرش مالک و مجوز جداگانه merge/release همچنان باز هستند.

**Governance:** PR #339 باید OPEN / DRAFT / UNMERGED و دارای `orchestrator:hold` باقی بماند. هیچ merge، tag، GitHub Release، TEST/BETA publication، انتشار عمومی یا تغییر مستقیم main انجام نشده یا مجاز نیست. نسخه Simple خارج از دامنه تغییر رفتاری این مأموریت Full باقی می‌ماند.

**وضعیت این بخش هنگام ثبت:** UI EVIDENCE PASS / CI IN PROGRESS / ANDROID BUILD IN PROGRESS / PRODUCT PARTIAL / RELEASE NO-GO.


---

## 46. پیگیری اجرای سه Workflow و ممیزی Artifactها — 2026-12-14

**SHA مورد ارزیابی:** `8024abb3fd8c24288dd15663f6054fe9daacfa20`  
**بازه timestamp قابل مشاهده در GitHub:** 2026-12-13 حدود 21:27 تا 21:35 UTC  
**مخزن/شاخه:** `mobinpda-lab/YadNegar` / `canonical-development`

### 1) UI Evidence — PASS
- Run `49166038287` — conclusion: `success` روی SHA دقیق بالا.
- Job `screenshots` و تمام مراحل setup، checkout، Flutter، dependency resolution، render و upload موفق.
- Artifact: `16698061706` — `yadnegar-ui-evidence`، حجم 802,010 بایت، digest:
  `sha256:01f35fd3c4619635eae82e6330d8b69701713820835e85e413c882925cd86295`.
- ZIP باز و محتویات بررسی شد: 25 تصویر UI شامل Home، حالت تاریک، صفحه جزئیات موضوع، جزئیات دارو، ویرایش دارو، پیگیری، تقویم، مدیریت پروژه/دسته‌بندی و صفحات Simple.
- بازبینی دیداری نمونه روی `yadnegar_home.png` و `yadnegar_medication_subject_detail.png` انجام شد. صفحه Home ساختار RTL، جستجو/فیلتر، کارت موضوعات و نوار پایین را نشان می‌دهد. صفحه دارو زمان برنامه‌ریزی‌شده، مصرف واقعی و نشانگرهای زودتر/دیرتر را نمایش می‌دهد.
- این PASS فقط تولید و بارگذاری evidence را ثابت می‌کند؛ تأیید کامل همه 25 تصویر، رفتار تعاملی دستگاه واقعی یا پذیرش نهایی UX ادعا نمی‌شود.

### 2) CI — PARTIAL / هنوز نهایی نشده
- Run `49166038295` روی SHA دقیق `8024abb3...` در آخرین خواندن همچنان `in_progress` بود.
- Job `simple-quality`: **SUCCESS**؛ مراحل Analyze و Test نسخه Simple موفق.
- Job `quality`: Credential Leakage Guard، dependency resolution، dependency inventory، OSV scan و Flutter Analyze همگی **SUCCESS**.
- مرحله Full Flutter Test همچنان **IN_PROGRESS** بود و نتیجه نهایی نداشت؛ Upload quality evidence نیز pending بود.
- لاگ کامل job در زمان بررسی با پاسخ BlobNotFound قابل دریافت نبود؛ این خطا مربوط به دسترسی به log در حالی است که job هنوز نهایی نشده، و دلیل شکست تست محسوب نمی‌شود.
- بنابراین CI کلی PASS اعلام نمی‌شود؛ هیچ خطای تست قطعی برای رفع ریشه‌ای در شواهد موجود نبود.

### 3) Android Build — PARTIAL / Full release candidate ناتمام
- Run `49166038337` روی SHA دقیق `8024abb3...` در آخرین خواندن `in_progress` بود.
- Job `simple-apk`: **SUCCESS**؛ Debug و Release candidate نسخه Simple ساخته، verify و upload شدند.
- در job `android-build`: setup Java 17، Flutter، dependency resolution، هر دو Debug APK، verification و upload موفق.
- مرحله ساخت Full-app release candidate همچنان **IN_PROGRESS**؛ ساخت Simple candidate در job اصلی، verification نهایی هر دو candidate، manifest مشترک و upload نهایی هنوز pending بودند.
- لاگ job در وضعیت در حال اجرا با BlobNotFound قابل بازیابی نبود؛ شکست build اثبات نشده است.

### 4) ممیزی مستقل Artifact نسخه Simple
- Artifact: `16698287131`، نام `yadnegar-simple-apk-candidate`، حجم 94,983,684 بایت، digest ZIP:
  `sha256:7aa39652195e0b65813c5d452204febe30cc475edfa70ba8b0e6b3cd07133d86`.
- فایل ZIP باز شد و شامل Debug APK، Release APK، `SIMPLE_MANIFEST.txt` و `SHA256SUMS.txt` بود.
- Manifest:
  - format: `yadnegar-simple-apk-candidate-v1`
  - source SHA: `8024abb3fd8c24288dd15663f6054fe9daacfa20`
  - version: `0.1.0+1`
  - application ID: `com.mobinpda.lab.yadnegar.simple`
  - Release APK size: `48,272,159` bytes
  - signing: `debug-key-release-mode-not-production-signed`
- SHA-256 هر دو APK پس از استخراج و تطبیق مسیر واقعی با manifest دوباره محاسبه شد و با مقادیر `SHA256SUMS.txt` برابر بود:
  - Debug: `4b728c97698e1eed33900c50132298f6f15889ab05417dd4e95180932adebfa1`
  - Release: `9ea807d335446fdb344c05b91f62ff1bf17e0d779d11e18ec1747148bef6858d`
- نکته حیاتی: Release candidate نسخه Simple با debug key امضا شده و **امضای تولیدی نیست**. این Artifact صرفاً candidate آزمایشی است و مجوز انتشار نیست.
- Full-app release candidate و manifest نهایی مشترک هنوز تأیید نشده‌اند.

### 5) تحلیل خطا و تصمیم اصلاح
- در سه اجرای موردنظر، UI Evidence موفق و jobهای Simple موفق بودند.
- CI Full Test و Full Android Release در زمان آخرین مشاهده در حال اجرا بودند؛ failure و diagnostic مشخصی برای تغییر کد وجود نداشت.
- به همین دلیل تغییر کد، retry، skip کردن تست یا کاهش assertion انجام نشد. رفع خطای فرضی ریسک ایجاد regression و پنهان‌کردن علت واقعی دارد.
- برای تکمیل بررسی، لازم است وضعیت نهایی runها و jobها پس از پایان واقعی اجرا دوباره خوانده شود. در صورت شکست، فقط بر اساس log همان job و diagnostic قابل بازتولید اصلاح انجام شود.

### 6) وضعیت Governance
- PR #339 در آخرین بررسی: OPEN / DRAFT / UNMERGED؛ HEAD مطابق SHA `8024abb3...`.
- برچسب `orchestrator:hold` حفظ شده بود.
- هیچ merge، tag، release، انتشار عمومی یا تغییر مستقیم main انجام نشد.
- نصب واقعی روی دستگاه، تست اعلان/restart، Backup/Restore، پذیرش مالک و امضای تولیدی هنوز مستقل و باز هستند.

**نتیجه بخش 46:** UI EVIDENCE PASS / SIMPLE CI PASS / SIMPLE APK CANDIDATE PASS (CHECKSUM VERIFIED; DEBUG-KEY SIGNED) / FULL CI PENDING / FULL ANDROID RELEASE PENDING / RELEASE NO-GO.


---

## 47. پیگیری نهایی سه اجرای قبلی و اجرای exact-HEAD پس از Checkpoint 46 — 2026-12-14

**مبنای شروع:** Checkpoint 46 روی شاخه `canonical-development`، commit برابر `45fe190d421d7c0f23925b83a161eb8b6d4e8ddb` پس از ثبت مستندات.  
**PR:** #339 → `main`.

### 1) بازبینی مجدد سه اجرای درخواستی

هر سه run metadata، jobها و artifactهای موجود دوباره از GitHub خوانده شدند. SHA واقعی source/test این سه اجرا `8024abb3fd8c24288dd15663f6054fe9daacfa20` است؛ این SHA با HEAD جدید Checkpoint 46 یکی نیست.

- **UI Evidence — Run 49166038287: SUCCESS**
  - Job `screenshots` و تمام مراحل render/upload موفق.
  - Artifact `16698061706`، نام `yadnegar-ui-evidence`، حجم 802,010 بایت، digest: `sha256:01f35fd3c4619635eae82e6330d8b69701713820835e85e413c882925cd86295`.
  - این موفقیت فقط مربوط به تولید و بارگذاری evidence روی SHA قدیمی است.

- **CI — Run 49166038295: CANCELLED**
  - Job `simple-quality`: **SUCCESS**؛ Analyze و Test نسخه Simple موفق.
  - Job `quality`: guard، dependency resolution، inventory، OSV scan و Analyze موفق؛ مرحله Full `Test` با conclusion برابر `cancelled` خاتمه یافت؛ upload evidence موفق.
  - بنابراین Full CI نه PASS است و نه شکست تست ناشی از خطای کد اثبات شده است. لغو تست را نباید failure تشخیصی تلقی کرد.

- **Android Build — Run 49166038337: CANCELLED**
  - Job `simple-apk`: **SUCCESS**؛ ساخت، verification و upload candidate نسخه Simple موفق.
  - Job `android-build`: هر دو Debug APK و Full-app Release Candidate ساخته شدند؛ اما مرحله ساخت Simple candidate در این job لغو شد و مراحل verification نهایی دو candidate و upload آن‌ها skipped شدند.
  - Jobهای `release-readiness`، `android-smoke-recovery`، `release-approval` و `release-draft` نیز cancelled شدند.
  - Artifactهای قبلاً ثبت‌شده Simple candidate و debug APKها وجود دارند، اما وجود artifact نسخه Simple جایگزین verification کامل Full Release Candidate نیست.
  - نتیجه Android Build کلی: **CANCELLED / NOT PASS**.

### 2) اجرای دقیق روی HEAD جدید Checkpoint 46

HEAD شاخه و PR #339 برابر `45fe190d421d7c0f23925b83a161eb8b6d4e8ddb` تأیید شد. اجرای تازه برای هر سه workflow روی همین SHA پیدا شد:

- **UI Evidence — Run 49167001841: SUCCESS**
  - Job `screenshots` و تمام مراحل setup، checkout، dependency resolution، render و upload موفق.
  - Artifact `16697738493`، نام `yadnegar-ui-evidence`، حجم 802,499 بایت، digest: `sha256:b1497f9d501e6a991cedfaef28cb0ee473db38c7ec6af2b3c512f82bb287806e`.
  - این نتیجه PASS تولید/بارگذاری UI Evidence روی SHA فعلی است؛ پذیرش کامل UX و تست فیزیکی دستگاه از آن نتیجه نمی‌شود.

- **CI — Run 49167001849: IN_PROGRESS در آخرین خواندن**
  - `simple-quality`: **SUCCESS**.
  - در `quality`: Credential Leakage Guard، dependency resolution، inventory، OSV scan و Analyze همگی **SUCCESS**.
  - Full Flutter `Test` هنوز **IN_PROGRESS**؛ در این خواندن هیچ failure یا diagnostic شکست ثبت نشده بود.
  - CI کلی تا پایان تست Full و نتیجه نهایی workflow، PASS نیست.

- **Android Build — Run 49167001813: IN_PROGRESS در آخرین خواندن**
  - Java 17، Flutter setup و dependency resolution موفق.
  - Jobهای `android-build` و `simple-apk` در حال اجرا بودند؛ به‌ترتیب ساخت Full debug APK و Simple debug APK در حال انجام بود.
  - Release candidateها، verification، manifest و upload هنوز نتیجه نهایی نداشتند.
  - Android Build کلی PASS نیست.

### 3) تصمیم مهندسی و شواهد

- سه اجرای قدیمی طبق وضعیت نهایی GitHub بازطبقه‌بندی شدند: UI Evidence موفق، CI لغوشده، Android Build لغوشده.
- روی SHA جدید، UI Evidence موفق است؛ CI و Android هنوز در حال اجرا بودند.
- هیچ failure diagnostic معتبر و قابل اقدام در شواهد فعلی وجود نداشت؛ بنابراین هیچ تغییر کد، retry بی‌دلیل، skip تست یا تضعیف assertion انجام نشد.
- تا پایان اجرای دقیق روی همین SHA، از commit مستنداتی جدید خودداری شود تا اجرای فعلی بی‌جهت supersede نشود. پس از تکمیل، ابتدا لاگ job شکست‌خورده و علت ریشه‌ای بررسی شود.
- Artifactهای نسخه Simple که با debug key امضا شده‌اند، candidate آزمایشی‌اند و امضای تولیدی محسوب نمی‌شوند.

### 4) Governance و وضعیت نهایی این بخش

- PR #339 همچنان **OPEN / DRAFT / UNMERGED** است.
- برچسب `orchestrator:hold` در زمان بررسی حاضر بود.
- هیچ merge، tag، GitHub Release، انتشار عمومی یا تغییر مستقیم main انجام نشد.
- پذیرش فیزیکی دستگاه، اعلان واقعی و لغو/راه‌اندازی مجدد، Backup/Restore، پذیرش UX، Issue #185 (امضای تولیدی)، Issue #19 (Required Checks)، DEF-014 و مجوز صریح مالک همچنان باز هستند.

**نتیجه بخش 47:**  
قدیمی: UI EVIDENCE PASS / CI CANCELLED / ANDROID BUILD CANCELLED.  
HEAD فعلی `45fe190d...`: UI EVIDENCE PASS / SIMPLE CI PASS / FULL CI IN PROGRESS / ANDROID BUILD IN PROGRESS / RELEASE NO-GO.


---

## 48. تکمیل Android/UI و بررسی الگوی صفحه شرح موضوع — 2026-12-14

**مبنای بررسی:** Checkpoint 47 و SHA برابر `9684316da6680f2fe618a8391367156fcbb35d14` روی `canonical-development`.  
**PR:** #339 → `main`.

### 1) نتایج exact-HEAD روی SHA 9684316

- **UI Evidence — Run 49167222917: SUCCESS**
  - Job `screenshots` کامل و موفق.
  - Artifact `16698012527`، `yadnegar-ui-evidence`، حجم 802,423 بایت، digest: `sha256:fa20b0d646a29c365b248a25cc6df6dc32304101b62b16533b5a4ba75adf451a`.
  - Artifact دریافت و تصویر `yadnegar_subject_detail.png` از همان run بررسی شد.

- **Android Build — Run 49167222867: SUCCESS**
  - Jobهای `android-build`، `simple-apk`، `android-smoke-recovery`، `release-readiness`، `release-draft` و `release-approval` همگی SUCCESS.
  - Artifactها:
    - Debug APKها: `16699105411`، digest: `sha256:af95dc29bd71defd79204ce2973e461e5fc70023594e84d61e072400542cc1cb`.
    - Full + Simple release candidates: `16699081293`، digest: `sha256:df1e23e724818bb795eefe2b1b600d992b255505d377f3bf9a34144a4a3e7451`.
    - Release readiness: `16698846701`.
    - Release approval: `16698712846`.
    - Smoke result: `16698563619`.
    - Smoke/recovery evidence: `16698489638`.
    - Simple candidate: `16698418847`.
    - Release draft: `16698393896`.
  - لاگ smoke نشان می‌دهد آزمون روی **Android Emulator خودکار CI** اجرا شده؛ ایجاد/ویرایش/حذف مورد در Simple، راه‌اندازی مجدد process، حفظ داده، startup، recovery، حفظ storage marker، پاک‌سازی staging، نصب/اجرای Simple و جداسازی داده‌ها PASS شده‌اند.
  - این آزمون، تست روی دستگاه فیزیکی کاربر نیست. خطاها و هشدارهای گذرای شروع ADB و گرافیک emulator در لاگ دیده شدند، اما script در پایان همه assertionهای ثبت‌شده را با مقدار passed گزارش کرد و job موفق شد.
  - گزارش readiness صریحاً اعلام می‌کند: `candidate=verified`، `side_by_side_install=verified`، `simple_data_isolation=verified` و `smoke_recovery=verified`.
  - مانع انتشار تولیدی صریح است: `production_signing=blocked` و `blocker=debug-key-release-mode-not-production-signed`.
  - وضعیت release: `candidate-ready-production-release-blocked`.
  - Tag پیشنهادی `v0.1.0` فقط proposal است؛ در لاگ `tag_status=proposal-only-not-created-or-uniqueness-checked` ثبت شده. Approval artifact نیز `approval_state=blocked-production-signing` و `mutation_performed=none` دارد.
  - بنابراین Android Build و candidate verification PASS هستند، اما **مجوز انتشار تولیدی صادر نشده و RELEASE همچنان NO-GO است**.

- **CI — Run 49167222878: IN_PROGRESS در آخرین بررسی**
  - `simple-quality`: SUCCESS.
  - Job اصلی `quality`: مرحله `Test` همچنان IN_PROGRESS؛ لاگ قابل دریافت نبود و GitHub پاسخ BlobNotFound داد. این پاسخ، نه PASS است و نه شکست تست.
  - CI کلی هنوز PASS اعلام نمی‌شود؛ باید نتیجه نهایی تست Full و workflow خوانده شود.

### 2) بررسی واقعی UI صفحه شرح موضوع در برابر تصویر مرجع کاربر

فایل بررسی‌شده در همان SHA:
`lib/features/timeline/presentation/tracked_subject_detail.dart`

تصویر `yadnegar_subject_detail.png` از Artifact شماره `16698012527` بررسی شد. وضعیت فعلی پیاده‌سازی:
- AppBar با عنوان موضوع، ویرایش و حذف.
- کارت اصلی شامل شرح کار، نوع موضوع، اقدام بعدی، یادآور و متادیتای موجود.
- بخش «خط زمانی موضوع» و کارت‌های پیگیری.
- دکمه شناور «افزودن پیگیری» در پایین صفحه.

تفاوت‌های قابل مشاهده با تصویر مرجع:
- کارت برجسته و مستقل «آخرین پیگیری» در بالای تاریخچه در صفحه فعلی دیده نمی‌شود.
- خط اتصال عمودی و نشانگرهای مرحله‌ای کنار کارت‌های تاریخچه در تصویر فعلی دیده نمی‌شود.
- نوار عملیات ثابت پایین با دو عمل کنار هم وجود ندارد؛ در حال حاضر FAB افزودن پیگیری استفاده شده است.
- تراکم، فاصله‌گذاری و سلسله‌مراتب بصری کارت اصلی با مرجع متفاوت است.

### 3) تصمیم طراحی ثبت‌شده برای ادامه

تصویر ارسالی کاربر به‌عنوان **مرجع بصری صفحه شرح موضوع/کار یادنگار کامل** پذیرفته می‌شود؛ نه مرجع منطق محصول یا مجوز تغییر ساختار اطلاعاتی.

موارد قابل بررسی در طراحی بعدی:
- سربرگ ویرایش/عنوان با چیدمان مشابه مرجع.
- کارت اصلی مرتب برای عنوان، نوع، وضعیت، شرح و اطلاعات زمان‌بندی.
- برجسته‌سازی آخرین پیگیری، فقط با استفاده از داده واقعی موجود.
- تاریخچه پیگیری با کارت‌های متصل به خط زمانی عمودی.
- بازنگری محل و ظاهر عملیات پایین صفحه.

قیدهای غیرقابل نقض:
- همه اطلاعات، نام‌ها، ترتیب و منطق فعلی موضوعات و پیگیری‌ها حفظ شود؛ هیچ موردی بدون اجازه صریح حذف، اضافه یا جابه‌جا نشود.
- دکمه «انجام کار» از تصویر مرجع به‌عنوان قابلیت جدید کپی نشود؛ تنها در صورت وجود عمل متناظر فعلی در محصول و بدون تغییر منطق قابل نمایش است.
- قواعد اختصاصی دارو و نمایش زمان برنامه‌ریزی‌شده، زمان مصرف واقعی و وضعیت زودتر/به‌موقع/دیرتر حفظ شود.
- الگوی بصری مصوب یادنگار حفظ شود؛ هویت یا منطق محصول دیگری منتقل نشود.

**در این بخش هیچ کد UI تغییر نکرده است.** این مرحله صرفاً تطبیق تصویر واقعی برنامه با مرجع و ثبت شکاف‌های طراحی است؛ پیاده‌سازی باید در تغییر مستقل همراه با تست‌های widget و evidence جدید انجام شود.

### 4) Governance و وضعیت نهایی بخش 48

- PR #339 همچنان باید OPEN / DRAFT / UNMERGED باقی بماند و `orchestrator:hold` حفظ شود.
- هیچ tag، release عمومی، merge یا تغییر مستقیم main انجام نشود.
- تست فیزیکی دستگاه، پذیرش مالک، Required Checks و امضای تولیدی مستقل از موفقیت Emulator/Build باقی می‌مانند.

**نتیجه بخش 48 روی SHA 9684316:** UI EVIDENCE PASS / ANDROID BUILD + EMULATOR SMOKE + CANDIDATE VERIFICATION PASS / SIMPLE CI PASS / FULL CI IN PROGRESS / PRODUCTION SIGNING BLOCKED / RELEASE NO-GO.


---

## 49. تشخیص ریشه‌ای شکست Workflowها و اصلاح مرجع Flutter Action — 2026-12-14

**SHA مورد بررسی:** `8c14c3245cde339c46632d805a52900d0ccf3718`  
**PR:** #339 → `main`.

### 1) نتیجه سه Workflow روی SHA دقیق

- **UI Evidence — Run 49169403096: FAILURE**
- **Android Build — Run 49169403083: FAILURE**
- **CI — Run 49169403363: FAILURE**

در هر سه workflow، تمام jobهای اصلی در همان مرحله `Set up job` متوقف شدند؛ هیچ مرحله Flutter، تست، build یا render اجرا نشد. در نتیجه این شکست‌ها نتیجه تست محصول یا خطای Dart/Flutter نبودند.

### 2) علت ریشه‌ای اثبات‌شده

لاگ هر پنج job زیر دقیقاً خطای یکسانی را ثبت کرد:

- UI `screenshots`: job `151256573511`
- Android `simple-apk`: job `151256586588`
- Android `android-build`: job `151256586992`
- CI `quality`: job `151256717518`
- CI `simple-quality`: job `151256717743`

خطای runner:
`Unable to resolve action 'subosito/flutter-action@v2', unable to find version 'v2'`

این خطا پیش از checkout/build/test و هنگام resolve کردن Action رخ داده است. بنابراین علت ریشه‌ای مشترک، مرجع Action غیرقابل resolve در workflowهاست؛ نه تست شکست‌خورده برنامه.

### 3) اصلاح اعمال‌شده

چهار workflow دارای مرجع Flutter Action شناسایی شدند و تمام ارجاع‌های `subosito/flutter-action@v2` در آن‌ها به نسخه release مشخص `subosito/flutter-action@v2.23.0` تغییر یافت:

- `.github/workflows/flutter-ci.yml`
- `.github/workflows/android-build.yml`
- `.github/workflows/ui-evidence.yml`
- `.github/workflows/production-signing.yml`

نسخه `v2.23.0` در صفحه Releases مخزن رسمی Action به‌عنوان release مشخص منتشر شده است. این اصلاح فقط pin کردن نسخه Action است؛ هیچ تست، assertion، شرط امنیتی، مجوز یا gate انتشار حذف یا تضعیف نشده است.

تغییرها در یک commit اتمیک روی شاخه `canonical-development` ثبت شدند:
`0030b937aa32a856defeb5387f2eb439e47bb8c5`

تأیید شد که PR #339 به همین SHA به‌روزرسانی شده و چهار فایل workflow دارای blobهای جدید هستند.

### 4) بررسی مجدد پس از اصلاح

روی SHA اصلاح‌شده `0030b937aa32a856defeb5387f2eb439e47bb8c5`:

- Android Build — Run `49170013737`: در حال اجرا؛ jobهای `simple-apk` و `android-build` از مرحله Setup عبور کرده و در Checkout بودند.
- UI Evidence — Run `49170013775`: در حال اجرا؛ job `screenshots` از مرحله Setup عبور کرده و در Checkout بود.
- Check-runs مربوط به CI با نام‌های `quality` و `simple-quality` در حال اجرا بودند.
- در آخرین بررسی، اجرای تازه هنوز به نتیجه نهایی نرسیده بود؛ بنابراین هیچ‌یک از سه Workflow روی SHA اصلاح‌شده PASS اعلام نمی‌شوند.

این عبور اولیه از Setup شواهدی است که خطای resolve قبلی دیگر در شروع این jobها رخ نداده؛ اما PASS نهایی نیازمند تکمیل تمام مراحل است.

### 5) وضعیت Governance و ادامه

- PR #339 باید OPEN / DRAFT / UNMERGED بماند.
- `orchestrator:hold` حفظ شود.
- هیچ merge، tag، release عمومی یا تغییر مستقیم main انجام نشود.
- امضای تولیدی همچنان مانع انتشار است.
- اگر اجرای جدید شکست خورد، log همان job باید پیش از هر تغییر دیگری بررسی شود.

**نتیجه بخش 49:** ROOT CAUSE IDENTIFIED / WORKFLOW ACTION REF PINNED / EXACT-SHA RE-RUNS IN PROGRESS / FINAL CI-ANDROID-UI STATUS NOT YET PASS / RELEASE NO-GO.


---

## 50. وضعیت پس از اصلاح Flutter Action و محدودیت اجرای مجدد — 2026-12-14

### 1) بازبینی نتیجه اصلاح

- خطای اصلی در SHA `8c14c324...` در مرحله setup و برای هر سه Workflow اثبات شد: runner نمی‌توانست `subosito/flutter-action@v2` را resolve کند.
- چهار فایل workflow به نسخه مشخص `subosito/flutter-action@v2.23.0` pin شدند.
- Commit اصلاح: `0030b937aa32a856defeb5387f2eb439e47bb8c5`.
- این commit با موفقیت روی PR #339 قرار گرفت و سه workflow تازه ایجاد شدند:
  - Android Build `49170013737`
  - UI Evidence `49170013775`
  - CI `49170014514`
- jobهای این اجراها از خطای قبلی `Unable to resolve action ... @v2` عبور کردند و به مراحل بعدی رسیدند. اما این اجراها پیش از تکمیل، پس از حرکت HEAD به commit مستنداتی بعدی، با conclusion برابر `cancelled` خاتمه یافتند. هیچ‌کدام PASS نهایی نیستند.

### 2) وضعیت HEAD فعلی

HEAD فعلی شاخه `canonical-development` برابر `db10271081210ec3c2ebad138a297c8dbb19a82a` است. این SHA شامل:
- اصلاح pin نسخه Flutter Action در چهار workflow؛
- مستندات Checkpoint 49؛
- توضیح کامنتی در workflowها درباره علت pin کردن نسخه مشخص.

برای این SHA در آخرین بررسی، GitHub هنوز هیچ workflow run یا check-run ثبت نکرده بود. بنابراین CI، Android Build و UI Evidence روی **HEAD فعلی** هنوز نتیجه ندارند و PASS نیستند.

### 3) تلاش برای ادامه اجرای لغوشده

تلاش شد jobهای لغوشده روی commit اصلاحی `0030b937...` به‌صورت جداگانه rerun شوند. GitHub API پاسخ 403 داد:
`The workflow run containing this job is already running`
با وجود نمایش conclusion لغوشده در job list، GitHub اجازه rerun نداد. بنابراین اجرای مجدد موفق یا نتیجه جدیدی ادعا نمی‌شود.

### 4) کنترل تغییرات و Governance

- مرجع `subosito/flutter-action@v2` در چهار workflow مرتبط به `@v2.23.0` تبدیل شد؛ سایر منطق workflowها، تست‌ها و gateها تغییر نکردند.
- هیچ assertion یا تستی حذف یا skip نشده است.
- PR #339 همچنان OPEN / DRAFT / UNMERGED است و برچسب `orchestrator:hold` حفظ شده است.
- هیچ merge، tag یا انتشار عمومی انجام نشد.
- مانع امضای تولیدی همچنان برقرار است.

**نتیجه بخش 50:** ROOT CAUSE FIX COMMITTED / RUNS ON FIX COMMIT STARTED THEN CANCELLED / RERUN BLOCKED BY GITHUB API / CURRENT HEAD WORKFLOWS NOT YET OBSERVED / NO CI-ANDROID-UI PASS CLAIM / RELEASE NO-GO.


---

## 51. اعتبارسنجی exact-HEAD پس از اصلاح Flutter Action — 2026-12-14

**HEAD بررسی‌شده:** `371309f89bd97c63f4340226982b3c1fa091577b`  
**PR:** #339 → `main`.

### 1) نتایج سه Workflow روی SHA دقیق

- **UI Evidence — Run 49170182893: SUCCESS**
  - head_sha دقیقاً با SHA این Checkpoint برابر است.
  - Job `screenshots`: SUCCESS.
  - Artifact `16698654389`، `yadnegar-ui-evidence`، حجم 802,432 بایت، digest: `sha256:4dd0d091318fa948e6874f7454fc89a3d06220be6ac38ee042250de2179072ec`.
  - نتیجه: تولید و بارگذاری evidence موفق است؛ این نتیجه به‌تنهایی پذیرش کامل UX یا تست دستگاه فیزیکی نیست.

- **Android Build — Run 49170182887: IN_PROGRESS در آخرین بررسی**
  - Job `simple-apk`: SUCCESS؛ شامل ساخت debug و release candidate، verification، manifest و upload.
  - Job `android-build`: SUCCESS؛ شامل Java/Flutter setup، dependency resolution، ساخت Full و Simple Debug APK، verification، ساخت هر دو Release Candidate، verification و upload.
  - Job `android-smoke-recovery`: IN_PROGRESS؛ مرحله `Run side-by-side install and full-app recovery proof` هنوز اجرا می‌شد. بنابراین Workflow Android به‌صورت کلی هنوز PASS نیست.
  - Artifactهای Android:
    - Full + Simple Release Candidates: `16700106789`، digest: `sha256:c9e654e7e7f32ebee8f39a5716500e3d0b19eaac71a5f194c4a6d1925ebafcc3`.
    - Simple candidate: `16699952235`، digest: `sha256:32802097cd013de13d2d013da37633d07ebe196a664722122586944993754449`.
    - Debug APKs: `16699344166`، digest: `sha256:fd16ce330187faadec4cb4748524f8ef0e6ac14fdbb18a39ddaac5b079d26b47`.
  - Artifact release candidates دریافت و بررسی شدند. Manifest:
    - `source_sha=371309f89bd97c63f4340226982b3c1fa091577b`
    - `version=0.1.0+1`
    - Full application ID: `com.mobinpda.lab.yadnegar`
    - Simple application ID: `com.mobinpda.lab.yadnegar.simple`
    - Full APK SHA-256: `b4203e1017eaa97ac116763e8e6391bec79459f4364e3a89f3ee656fc1967f25`
    - Simple APK SHA-256: `f3117e24f43d8c75014f13bd7a2bd2ac563cc667397fd81830d1367fe7f1cb63`
    - هر دو hash با محتوای APK استخراج‌شده مجدداً محاسبه و برابر manifest بودند.
    - Manifest صریحاً اعلام می‌کند: `debug-key-release-mode-not-production-signed`؛ پس این‌ها candidate آزمایشی‌اند، نه APK امضاشده تولیدی.

- **CI — Run 49170183019: IN_PROGRESS در آخرین بررسی**
  - Job `simple-quality`: SUCCESS؛ Analyze و Test نسخه Simple کامل شده‌اند.
  - Job `quality`: guard افشای credential، Flutter setup، dependency resolution، inventory، OSV scan و Analyze همگی SUCCESS.
  - مرحله Full `Test` هنوز IN_PROGRESS است؛ upload evidence هنوز pending است.
  - CI کلی تا پایان تست Full و conclusion نهایی workflow PASS نیست.

### 2) تأیید اصلاح ریشه‌ای Action

- خطای قبلی روی SHA `8c14c324...`، resolve نشدن `subosito/flutter-action@v2` بود.
- مرجع در چهار workflow به نسخه release مشخص `subosito/flutter-action@v2.23.0` pin شد.
- در هر دو Workflow CI و Android و همچنین UI Evidence روی SHA فعلی، مراحل setup و اجرای Flutter عبور موفق داشته‌اند؛ خطای resolve قبلی تکرار نشده است.
- نسخه `v2.23.0` به‌عنوان release رسمی در مخزن action منتشر شده است.
- در شواهد فعلی، خطای جدیدی در کد یا تست‌ها ثبت نشده؛ بنابراین اصلاح کد دیگری بدون diagnostic انجام نشد.

### 3) محدودیت شواهد

- دریافت لاگ Jobهای در حال اجرا با پاسخ BlobNotFound مواجه شد؛ این پاسخ به معنی شکست Job نیست.
- Android smoke/recovery و Full CI test هنوز نتیجه نهایی نداشتند.
- تست فیزیکی دستگاه، امضای تولیدی و مجوز انتشار مستقل باقی می‌مانند.

### 4) Governance

- PR #339 همچنان OPEN / DRAFT / UNMERGED است.
- `orchestrator:hold` حفظ شده است.
- هیچ merge، tag، release عمومی یا تغییر مستقیم main انجام نشد.
- Release همچنان NO-GO است؛ امضای تولیدی مسدود است.

**نتیجه بخش 51 روی SHA 371309f:** UI EVIDENCE PASS / ANDROID BUILD JOBS PASS / ANDROID SMOKE IN PROGRESS / SIMPLE CI PASS / FULL CI TEST IN PROGRESS / APK HASHES VERIFIED / PRODUCTION SIGNING BLOCKED / RELEASE NO-GO.


---

## 52. بررسی تازه سه Workflow روی SHA دقیق و شواهد Android/Release Gate — 2026-12-14

**SHA مبنای این بررسی:** `a42cb1c3f58027940f2506a69fafd5a0e39969cc`  
**PR:** #339 → `main`.

### 1) نتیجه Workflowها روی SHA دقیق

- **UI Evidence — Run 49171257660: SUCCESS**
  - `head_sha` دقیقاً برابر SHA مبنا.
  - Job `screenshots`: SUCCESS.
  - Artifact `16699759482`، `yadnegar-ui-evidence`، حجم 802,369 بایت، digest: `sha256:4b7cfb58a48597f4d5621d9c807a134be41ea4497b14f3e7abb9d6c1a4974556`.

- **Android Build — Run 49171257629: SUCCESS**
  - `head_sha` دقیقاً برابر SHA مبنا.
  - تمام شش Job موفق شدند:
    - `android-build`
    - `simple-apk`
    - `android-smoke-recovery`
    - `release-readiness`
    - `release-draft`
    - `release-approval`
  - Artifactها:
    - Smoke/Recovery evidence `16701015015`, digest `sha256:5857d55abc06a7192b3ee69260fb5fa17951c1249220f5d2fa6bc991af3ca238`.
    - Full + Simple Release Candidates `16700865353`, digest `sha256:64205620035f8201b138684c333ac2f9af77b119e2514f0da1895e5497389e9a`.
    - Debug APKs `16700765691`, digest `sha256:ea11fcb9a8b988e9f53d60a77baabafee7f139e1493f2cbd05e48b11bf3cef24`.
    - Release readiness `16700556489`.
    - Release approval `16700378102`.
    - Simple candidate `16700391418`.
    - Smoke result `16700042867`.
  - Manifest readiness با `source_sha=a42cb1c3f58027940f2506a69fafd5a0e39969cc` تأیید می‌کند: candidate verified، side-by-side install verified، simple data isolation verified و smoke recovery verified.
  - Full APK SHA-256: `16797e07e29192218e5aa2a19e5b0964c9a694ebb3c0f2ec3886082f03db32b5`.
  - Simple APK SHA-256: `d2a57993ce20d7085485cc8b674bf79e83588e029bb671a371833319587a98a5`.
  - مانع انتشار تولیدی صریح است: `debug-key-release-mode-not-production-signed`. Approval artifact می‌گوید `approval_state=blocked-production-signing` و `mutation_performed=none`. هیچ tag یا Release منتشر نشده است.

- **CI — Run 49171257691: IN_PROGRESS هنگام ثبت این بخش**
  - `head_sha` دقیقاً برابر SHA مبنا.
  - `simple-quality`: SUCCESS.
  - `quality`: در مرحله Full `Test` همچنان IN_PROGRESS.
  - سایر check-runs شامل UI، Android و gateهای Release موفق‌اند؛ اما CI کلی هنوز نتیجه نهایی ندارد.
  - دریافت log مرحله در حال اجرا با BlobNotFound مواجه شد؛ این خطا به‌تنهایی نشانه شکست تست نیست.

### 2) شواهد Smoke/Recovery

محتوای Artifact مربوطه بازبینی شد. نتیجه ثبت‌شده:
- startup و recovery: passed
- storage marker preserved
- staging cleanup: passed
- نصب و اجرای Simple: passed
- data isolation: passed
- ایجاد/مشاهده آیتم، relaunch فرایند، ماندگاری داده، rename و delete در Simple UI: passed

این شواهد مربوط به Emulator/CI است و جایگزین آزمون روی گوشی فیزیکی نیست.

### 3) نتیجه اصلاح ریشه‌ای

مرجع Flutter Action قبلاً از `@v2` به `@v2.23.0` pin شده بود. سه Workflow روی این SHA از Setup عبور کرده‌اند و Android و UI Evidence کامل شده‌اند؛ خطای resolve قبلی تکرار نشده است. در این اجراها failure تشخیصی تازه‌ای مشاهده نشد، پس تغییر حدسی دیگری در کد یا تست‌ها اعمال نشد.

### 4) Release و Governance

- Android workflow و gateهای readiness/draft/approval موفق‌اند؛ اما موفقیت gate به معنی مجوز انتشار نیست.
- امضای تولیدی مسدود است؛ release status برابر `candidate-ready-production-release-blocked`.
- PR #339 باید OPEN / DRAFT / UNMERGED بماند و `orchestrator:hold` حفظ شود.
- هیچ merge، tag، Release عمومی یا mutation انتشار انجام نشد.

**نتیجه بخش 52 روی SHA a42cb1c:** UI EVIDENCE PASS / ANDROID BUILD + SMOKE/RECOVERY PASS / SIMPLE CI PASS / FULL CI TEST IN PROGRESS (NOT PASS YET) / RELEASE CANDIDATES VERIFIED / PRODUCTION SIGNING BLOCKED / RELEASE NO-GO.


---

## 53. نتیجه پیگیری اجراهای جدید روی SHA دقیق 15183c097 — 2026-12-14

**SHA مبنای اجراها:** `15183c097f7037e42cad19d9de64cf32ef5cf784`  
**PR:** #339 → `main`.

### 1) UI Evidence — Run 49174066643

- Workflow: **SUCCESS**
- `head_sha` دقیقاً برابر SHA مبنا.
- Job `screenshots`: SUCCESS.
- Artifact `16701038861`، `yadnegar-ui-evidence`، حجم 802,710 بایت، digest: `sha256:cc11425b25b4f968cf32c68be1a05f9d930f1535525b8e5bf59198845d641465`.
- ZIP دریافت شد؛ شامل 25 تصویر UI، از جمله Home، Timeline، Subject Detail، Medication Detail، فرم‌ها، تقویم، حالت تاریک و صفحات Simple.

### 2) Android Build — Run 49174066649

- Workflow: **SUCCESS**
- `head_sha` دقیقاً برابر SHA مبنا.
- هر شش Job موفق شدند:
  - `android-build`
  - `simple-apk`
  - `android-smoke-recovery`
  - `release-readiness`
  - `release-draft`
  - `release-approval`
- Artifactهای اصلی:
  - Full + Simple Release Candidates `16701736294`, digest `sha256:f367c225fd006f1cdc0d7c98e58c824a543fee245e79001e76beda26542a8a81`.
  - Simple APK Candidate `16701522311`, digest `sha256:89dc222db50a86e15739338d0d4fc0a569ca37d248f8f6014d6ac59c84abda1b`.
  - Debug APKs `16701840934`, digest `sha256:2bd9fb6c037aa4884d6cb668e1299a357a794056b9a82bc6c7a19c18deb86653`.
  - Smoke result `16702215677`.
  - Smoke/Recovery evidence `16701449719`.
  - Release readiness `16701183446`.
  - Release draft `16701467688`.
  - Release approval `16701618065`.
- Smoke result artifact بازبینی شد: startup، recovery، storage marker، staging cleanup، simple install/launch و data isolation همگی `passed`.
- Release Readiness با source SHA دقیق، candidate، نصب هم‌زمان، جداسازی داده و smoke/recovery را verified اعلام می‌کند.
- Release manifest:
  - Full APK SHA-256: `1a014edb2d83f2dc67cf853f1b2371670bc1a95ce92af2db2cfa7023ab7a5643`.
  - Simple APK در Full+Simple artifact: `eb11606bbf2edbfb9bac2bdbae8514749764aa623c4bcc14e61d8881140bcba9`.
  - Simple standalone candidate SHA-256: `880c974d6a47709da59042b6b02bf49c4ad9f7859b7f39561f79054afc3eb27a`.
  - هر hash با APK داخل artifact متناظر دوباره محاسبه و با manifest همان artifact تطبیق داده شد. دو خروجی Simple از دو job مستقل‌اند و hash یکسانی ندارند؛ هرکدام فقط با manifest خود تطبیق داده شده است.
- امضای تولیدی همچنان مسدود است: `debug-key-release-mode-not-production-signed`.
- Approval artifact: `approval_state=blocked-production-signing`، `mutation_performed=none`، `rollback_state=pre-release-no-mutation`. هیچ tag یا Release عمومی ایجاد نشد.

### 3) CI — Run 49174066646

- `head_sha` دقیقاً برابر SHA مبنا.
- `simple-quality`: **SUCCESS**.
- `quality`: در مرحله Full `Test` همچنان **IN_PROGRESS** در آخرین بررسی.
- Quality evidence artifact `16701906597` موجود است؛ OSV result آن `results: []` را گزارش می‌کند.
- هنوز conclusion نهایی Workflow CI ثبت نشده است؛ بنابراین CI کلی PASS اعلام نمی‌شود.
- هیچ failure step مشاهده نشده و لاگ مرحله در حال اجرا تشخیصی در دسترس نبود. در نتیجه تغییر حدسی در تست یا کد انجام نشد.

### 4) ریشه‌یابی و اصلاح

- خطای اصلی قبلی `subosito/flutter-action@v2` پیش‌تر به `@v2.23.0` pin شده است.
- در هر سه Workflow روی SHA فعلی، UI Evidence و Android کامل شدند و CI نیز از setup و Analyze عبور کرده است؛ خطای resolve قبلی تکرار نشد.
- در اجراهای فعلی هیچ شکست تشخیصی تازه‌ای مشاهده نشد که اصلاح کد را توجیه کند.
- تست‌ها، assertionها و gateها حذف یا skip نشدند.

### 5) وضعیت کلی و Governance

- UI Evidence: PASS.
- Android Build + Smoke/Recovery + Readiness/Draft/Approval jobs: PASS.
- CI: Full Test هنوز IN_PROGRESS؛ نه PASS و نه FAILURE نهایی.
- Release candidateها hash-verified هستند؛ production signing مسدود است.
- PR #339 باید OPEN / DRAFT / UNMERGED بماند و `orchestrator:hold` حفظ شود.
- هیچ merge، tag، Release عمومی یا mutation انتشار انجام نشد.

**نتیجه بخش 53 روی SHA 15183c097:** UI EVIDENCE PASS / ANDROID BUILD + SMOKE/RECOVERY + RELEASE GATES PASS / SIMPLE CI PASS / FULL CI TEST IN PROGRESS / APK HASHES VERIFIED / PRODUCTION SIGNING BLOCKED / RELEASE NO-GO.


---

## 54. پیگیری مجدد Workflowها روی SHA ثبت‌شده در Checkpoint 53 — 2026-12-14

**SHA دقیق بررسی‌شده:** `b8aaccb855432065fea3ac44cfde469cff64c84d`.

### 1) UI Evidence

- Run `49175629486`: **SUCCESS**.
- `head_sha` دقیقاً برابر SHA بررسی‌شده است.
- Job `screenshots`: SUCCESS.
- نتیجه قبلی UI Evidence روی این SHA تأیید شد.

### 2) Android Build

- Run `49175629467`: **SUCCESS**.
- `head_sha` دقیقاً برابر SHA بررسی‌شده است.
- تمام Jobها موفق:
  - `android-build`
  - `simple-apk`
  - `android-smoke-recovery`
  - `release-readiness`
  - `release-draft`
  - `release-approval`
- Android build، smoke/recovery و gateهای readiness/draft/approval روی همین SHA موفق‌اند.

### 3) CI

- Run `49175629473`: در آخرین بررسی **IN_PROGRESS**؛ conclusion نهایی ندارد.
- `head_sha` دقیقاً برابر SHA بررسی‌شده است.
- Job `simple-quality`: SUCCESS؛ شامل Analyze و Test نسخه Simple.
- Job `quality`: IN_PROGRESS در مرحله Full `Test`.
- Credential leakage guard، Flutter setup، dependency resolution، inventory، OSV scan و Analyze: SUCCESS.
- هیچ step با conclusion برابر failure مشاهده نشد.
- دریافت log مرحله در حال اجرا با BlobNotFound پاسخ داده شد؛ این پاسخ، evidence شکست تست نیست.
- دو artifact با نام `yadnegar-quality-evidence` وجود دارند؛ وجود artifact به‌تنهایی نتیجه نهایی تست Full را ثابت نمی‌کند.

### 4) ریشه‌یابی و تصمیم اصلاح

- خطای قبلی Flutter Action پیش‌تر با pin کردن `subosito/flutter-action@v2.23.0` اصلاح شده است.
- در اجرای فعلی هر سه Workflow روی SHA دقیق از Setup عبور کرده‌اند.
- UI و Android کامل و موفق‌اند؛ در CI فقط Full Test هنوز در حال اجرا گزارش شده است.
- failure تشخیصی تازه‌ای مشاهده نشد؛ بنابراین اصلاح کد یا تست بدون علت مستند انجام نشد و هیچ تستی skip/حذف نشد.

### 5) Governance

- PR #339: OPEN / DRAFT / UNMERGED.
- برچسب `orchestrator:hold` حفظ شده است.
- merge، tag، Release عمومی یا mutation انتشار انجام نشد.
- امضای تولیدی همچنان مانع انتشار است.

**نتیجه بخش 54 روی SHA b8aaccb:** UI EVIDENCE PASS / ANDROID BUILD + SMOKE/RECOVERY + RELEASE GATES PASS / SIMPLE CI PASS / FULL CI TEST IN PROGRESS (NOT PASS) / NO NEW ACTIONABLE FAILURE / RELEASE NO-GO.


---

## 55. ریشه‌یابی شکست CI و اصلاح تست‌ها — 2026-12-14

### 1) مبنای بررسی و نتایج دقیق

**SHA بررسی‌شده:** `b241d122599ce782cd3208a540f7e44e056a9272`

- **UI Evidence — Run 49178934795:** SUCCESS؛ Job `screenshots` موفق؛ Artifact `16702559838` با digest `sha256:02504fed8d35d6be6a4eda479e228d30f0d053f5efade1ef23159954003ee561`.
- **Android Build — Run 49178934833:** SUCCESS؛ هر شش Job شامل `android-build`، `simple-apk`، `android-smoke-recovery`، `release-readiness`، `release-draft` و `release-approval` موفق شدند. Artifactهای Build/Smoke/Readiness/Approval ایجاد شدند.
- **CI — Run 49178934813:** FAILURE در Job `quality`. Job `simple-quality` موفق بود. Setup، Dependency resolution، inventory، OSV scan و Analyze موفق شدند؛ شکست در مرحله Full `Test` رخ داد.
- گزارش تست Full: **413 passed, 2 failed**:
  1. `tracked_subject_reference_home_test.dart`: تست مخفی‌شدن/بازگشت Bottom Navigation نتوانست Finder کارت اول با کلید `tracked-subject-scroll-subject-0` را پیدا کند. خطا در انتظار تست و وابستگی به فرزند Lazy-built بود؛ خطای Compile یا Analyze نبود.
  2. `project_management_sheet_test.dart`: تست دسترسی مدیریت پروژه از More Tools Hub با `TimeoutException` پس از 10 دقیقه متوقف شد. سایر تست‌های CRUD پروژه در همان فایل موفق بودند.
- هیچ‌کدام از این دو مورد با حذف یا Skip کردن تست درمان نشدند.

### 2) اصلاحات تستی اعمال‌شده

دو اصلاح محدود و فقط در تست‌ها روی شاخه canonical-development ثبت شد:

- در تست Bottom Navigation، Gesture مستقیماً روی Scrollable اصلی صفحه با کلید `tracked-subject-home-scroll` اعمال می‌شود؛ دیگر به ساخته‌شدن یک کارت خاص در محدوده viewport وابسته نیست. انتظار حفظ رفتار آستانه حرکت کوچک، مخفی‌شدن در اسکرول رو به پایین و بازگشت در اسکرول رو به بالا باقی مانده است.
- در تست More Tools Hub، انتظار نامحدود `pumpAndSettle` برای نمایش اولیه با pumpهای محدود و زمان‌دار جایگزین شد. بررسی بازشدن پنجره پروژه و نمایش Empty State همچنان برقرار است.

**محدودیت نتیجه‌گیری:** این اصلاح‌ها روی CI هنوز تأیید نشده‌اند؛ به‌ویژه Timeout دوم تا اجرای مجدد روی SHA جدید، «رفع‌شده» محسوب نمی‌شود. تست یا assertion حذف نشده است.

### 3) SHA جدید و اجراهای در حال انجام

**SHA جدید پس از اصلاح تست‌ها:** `ee818cb517bb683f624d6f0124863a1caa3d6e2d`

روی همین SHA دقیق، GitHub اجراهای جدید را ایجاد کرده است:

- CI — Run `49214339933`: در حال اجرا؛ checkهای `quality` و `simple-quality` در آخرین مشاهده IN_PROGRESS.
- Android Build — Run `49214339856`: در صف/شروع اجرا؛ `android-build` و `simple-apk` هنوز نتیجه نهایی ندارند.
- UI Evidence — Run `49214339886`: در حال اجرا؛ `screenshots` هنوز نتیجه نهایی ندارد.

نتایج SHA قبلی به SHA جدید منتقل نمی‌شوند. تا ثبت نتیجه نهایی هر سه Workflow روی یک SHA واحد، هیچ PASS کلی اعلام نمی‌شود.

### 4) وضعیت PR، انتشار و Governance

- PR #339 همچنان OPEN / DRAFT / UNMERGED است؛ head برابر SHA جدید است.
- برچسب `orchestrator:hold` حفظ شده است.
- هیچ Merge، Tag، GitHub Release یا انتشار عمومی انجام نشد.
- موفقیت Jobهای Android روی SHA قبلی، مانع امضای تولیدی را برطرف نمی‌کند؛ Release همچنان NO-GO تا تأیید امضای Production و سایر پذیرش‌های مالک باقی می‌ماند.

**نتیجه بخش 55:** UI Evidence و Android Build روی SHA قبلی `b241d12` موفق؛ CI همان SHA به علت دو شکست تست Full ناموفق. دو اصلاح محدود تستی روی `ee818cb` اعمال شد؛ CI / Android Build / UI Evidence روی SHA جدید هنوز در حال اجرا هستند و تأیید نهایی ندارند.


---

## 56. پیگیری Workflowها پس از اصلاح تست‌ها — 2026-12-14

### مبنای بررسی

**SHA دقیق:** `a12bdd313c373a4335cd1517cc20168d809828e2`

این SHA روی شاخه `canonical-development` و head مربوط به PR #339 تأیید شد.

### وضعیت Workflowها در آخرین مشاهده

- **UI Evidence — Run 49214441168:** SUCCESS؛ Job `screenshots` موفق؛ Artifact `16717518334` با نام `yadnegar-ui-evidence` و digest برابر `sha256:2a360f9b3b30688a84962746578300ab376993ad90ecd41d6df709f2da9d2d21`.
- **CI — Run 49214441158:** هنوز IN_PROGRESS. Job `simple-quality` با موفقیت کامل شد. در Job `quality`، مراحل Credential leakage guard، Flutter setup، dependency resolution، inventory، OSV scan و Analyze موفق‌اند؛ مرحله Full `Test` هنوز در حال اجراست. هنوز نتیجه تست‌های اصلاح‌شده اعلام نشده است.
- **Android Build — Run 49214441105:** هنوز IN_PROGRESS. Flutter setup، Java 17، dependency resolution و ساخت Full-app debug APK موفق‌اند. ساخت Simple-app debug APK در حال اجرا بود. Job `simple-apk` ساخت Debug و Release Candidate و بررسی manifest را با موفقیت گذرانده و مرحله Upload در حال اجرا بود. Artifact نهایی این Run در زمان بررسی هنوز منتشر نشده بود.

### ارزیابی خطا و اقدام

در این SHA تا زمان ثبت این بخش، شکست جدیدی گزارش نشده است. CI هنوز در مرحله Full Test است؛ بنابراین نمی‌توان شکست قبلی را رفع‌شده اعلام کرد. دو اصلاح ثبت‌شده در بخش 55 پابرجا هستند و تست‌ها حذف یا Skip نشده‌اند. برای یافتن علت تازه، باید پس از پایان Full Test لاگ همان اجرا بررسی شود؛ تا این لحظه خطای جدیدی برای اصلاح وجود نداشت.

### Governance و انتشار

- PR #339: OPEN / DRAFT / UNMERGED.
- برچسب `orchestrator:hold` حاضر است.
- هیچ Merge، Tag یا انتشار عمومی انجام نشده است.
- امضای Production هنوز مانع انتشار است؛ Release همچنان NO-GO.

**نتیجه بخش 56:** UI Evidence روی SHA `a12bdd3` موفق است؛ CI و Android Build هنوز در حال اجرا هستند. هیچ نتیجه نهایی برای آن دو اعلام نمی‌شود. این بخش وضعیت مشاهده‌شده را ثبت می‌کند و تأیید رفع ریشه‌ای دو تست شکست‌خورده منوط به پایان Full Test است.


---

## 57. بررسی دقیق Workflowها روی SHA Checkpoint 56 — 2026-12-14

### مبنای بررسی

**SHA دقیق:** `0abf50f2edc1004ccf7816ebbc139af7800281e3`

این SHA به‌عنوان HEAD شاخه `canonical-development` و head مربوط به PR #339 از GitHub خوانده شد.

### 1) UI Evidence

- Run `49215111039`: **SUCCESS** روی همین SHA.
- Job `screenshots`: SUCCESS؛ شامل Render deterministic UI evidence و Upload.
- Artifact `16718337134` با نام `yadnegar-ui-evidence`، حجم 802,134 بایت و digest برابر `sha256:3f432c3a1f5d316d6a63d35e2d51bd18e692790b190fd96419912dea02578f2d`.
- نتیجه UI Evidence قطعی و موفق است.

### 2) CI

- Run `49215110988`: در آخرین مشاهده **IN_PROGRESS**؛ conclusion نهایی ندارد.
- Job `simple-quality`: SUCCESS؛ Analyze و Test نسخه Simple موفق.
- Job `quality`: IN_PROGRESS در مرحله Full `Test`.
- Credential leakage guard، Flutter setup، dependency resolution، dependency inventory، OSV scan و Analyze همگی SUCCESS.
- تا پایان آزمون Full، نتیجه CI کلی نه PASS است و نه FAILURE نهایی؛ اصلاح دو تست ثبت‌شده در بخش 55 هنوز تأیید نهایی نشده است.

### 3) Android Build

- Run `49215110998`: در آخرین مشاهده **IN_PROGRESS**؛ conclusion نهایی ندارد.
- Job `android-build`: در حال ساخت Full-app debug APK؛ مراحل Setup، Java 17، Flutter و dependency resolution موفق‌اند.
- Job `simple-apk`: FAILURE در مرحله `Build Simple-app debug APK`. ساخت Release Candidate و بررسی/Upload به‌دلیل شکست مرحله قبل Skip شده‌اند.
- لاگ دقیق نشان می‌دهد Gradle در `android/settings.gradle.kts:20` هنگام resolve کردن Flutter plugin loader، برای دریافت artifacts مربوط به Kotlin 2.0.21 از Maven Central پاسخ HTTP **429 Too Many Requests** گرفته است. تلاش مجدد داخلی Gradle نیز همان پاسخ 429 را دریافت کرده است.
- این مدرک، شکست ناشی از محدودیت درخواست/دریافت وابستگی خارجی را نشان می‌دهد؛ نه شکست کامپایل کد Dart یا خطای منطقی برنامه. با این حال تا اجرای موفق build، Android Build کلی PASS نیست.
- Artifact نهایی Android Build در زمان بررسی وجود نداشت.

### 4) ریشه‌یابی و تصمیم اصلاح

- علت قابل اثبات شکست Job `simple-apk`، rate-limit سمت Maven Central هنگام دریافت وابستگی‌های Gradle/Kotlin است.
- تغییر نسخه Kotlin، حذف dependency یا تغییر کد برنامه بدون شواهد، اصلاح ریشه‌ای محسوب نمی‌شود و ریسک ناسازگاری دارد؛ بنابراین هیچ تغییر حدسی یا تضعیف gate انجام نشد.
- اقدام لازم برای بستن این مورد: اجرای مجدد Android Build روی یک SHA مشخص و بررسی اینکه دریافت همان artifacts پس از رفع محدودیت شبکه موفق می‌شود یا خیر. اگر 429 تکرار شد، باید راهکار پایدار retry/backoff یا mirror معتبر در سطح Gradle/CI با بررسی سازگاری طراحی و جداگانه آزموده شود.
- نتیجه Full Test نیز باید از همین SHA یا SHA جدید واحد و مشخص بررسی شود؛ نتیجه SHAهای قبلی قابل انتقال نیست.

### 5) وضعیت PR و Governance

- PR #339: OPEN / DRAFT / UNMERGED؛ head برابر `0abf50f2edc1004ccf7816ebbc139af7800281e3`.
- برچسب `orchestrator:hold` حاضر است.
- هیچ Merge، Tag، GitHub Release یا انتشار عمومی انجام نشد.
- Production signing و سایر پذیرش‌های مالک همچنان gateهای باز هستند.

**نتیجه بخش 57:** UI EVIDENCE PASS / SIMPLE CI PASS / FULL CI IN PROGRESS / ANDROID BUILD IN PROGRESS WITH SIMPLE-APK JOB FAILURE DUE TO MAVEN HTTP 429 / NO CODE FIX CLAIMED / RELEASE NO-GO.


---

## 58. اجرای مجدد Workflowها روی SHA جدید Checkpoint 57 — 2026-12-14

### مبنای بررسی

**SHA دقیق بررسی‌شده:** `0066feb33992d174f809aa9d49e6e99802fbb5b6`

این SHA پس از ثبت بخش 57، HEAD شاخه `canonical-development` و head مربوط به PR #339 شد.

### 1) UI Evidence

- Run `49215556400`: **SUCCESS** روی SHA دقیق بالا.
- Job `screenshots`: SUCCESS.
- Artifact `16718457086` با نام `yadnegar-ui-evidence`، حجم 802,836 بایت و digest برابر `sha256:163a5c915415e77a338bd2d4c370c1fadb754be028b98933ac04df6d8e0d8727`.
- نتیجه UI Evidence قطعی و موفق است.

### 2) CI

- Run `49215556405`: در آخرین بررسی **IN_PROGRESS**؛ conclusion نهایی ندارد.
- Jobهای `simple-quality` و `quality` هر دو در حال اجرا بودند.
- در `simple-quality`، Analyze موفق و Test در حال اجرا بود.
- در `quality`، Credential leakage guard، Flutter setup، dependency resolution، inventory و OSV scan موفق؛ Analyze در حال اجرا بود و Full Test هنوز شروع نشده بود.
- دریافت log زنده از GitHub با BlobNotFound ممکن نشد؛ این وضعیت به‌معنی شکست Job نیست.
- نتیجه CI کلی نامشخص است؛ اصلاح دو تست بخش 55 هنوز تأیید نشده است.

### 3) Android Build

- Run `49215556398`: در آخرین بررسی **IN_PROGRESS**؛ conclusion نهایی ندارد.
- Jobهای `android-build` و `simple-apk` هر دو در حال اجرا بودند.
- Setup، Java 17، Flutter و dependency resolution در هر دو Job موفق شدند.
- Full-app debug APK و Simple-app debug APK در حال ساخت بودند؛ هیچ failure step در زمان مشاهده ثبت نشده بود.
- دریافت log زنده از GitHub با BlobNotFound ممکن نشد؛ این پاسخ به‌تنهایی نشانه شکست نیست.
- هنوز Artifact نهایی Android Build در دسترس نبود؛ بنابراین نه موفقیت و نه رفع قطعی خطای HTTP 429 اجرای قبلی قابل اعلام نیست.

### 4) ریشه‌یابی و اقدام

- علت مستند شکست قبلی Simple APK روی SHA قبلی، پاسخ HTTP 429 از Maven Central هنگام دریافت artifacts مربوط به Kotlin/Gradle بود.
- اجرای جدید روی SHA دقیق این بخش، تا آخرین مشاهده از dependency resolution عبور کرده و وارد مرحله Build شده است؛ این نشانه امیدوارکننده است اما تا پایان build و تولید artifact، رفع قطعی محسوب نمی‌شود.
- در اجرای جدید هیچ خطای کد یا تست تازه‌ای ثبت نشده بود که اصلاح مشخصی را توجیه کند. هیچ نسخه dependency تغییر نکرد، هیچ تستی حذف یا Skip نشد و هیچ gate تضعیف نشد.
- پیگیری بعدی باید نتیجه نهایی همین Runها و در صورت شکست، log همان Job را مبنا قرار دهد؛ نتایج SHAهای دیگر قابل انتقال نیستند.

### 5) Governance

- PR #339: OPEN / DRAFT / UNMERGED؛ برچسب `orchestrator:hold` حفظ شده است.
- هیچ Merge، Tag، Release عمومی یا انتشار انجام نشد.
- Production signing همچنان تأیید نشده؛ Release NO-GO.

**نتیجه بخش 58:** UI EVIDENCE PASS / CI IN PROGRESS / ANDROID BUILD IN PROGRESS / PREVIOUS MAVEN 429 NOT YET PROVEN RESOLVED / NO NEW ACTIONABLE CODE FAILURE / RELEASE NO-GO.


---

## 59. بازبینی مجدد Workflowها روی SHA بخش 58 — 2026-12-14

### مبنای بررسی

**SHA دقیق بررسی‌شده:** `0c0d86e0115d728c4686ff2430de50e199d2a6dc`

این SHA در زمان بررسی، HEAD شاخه `canonical-development` و head مربوط به PR #339 بود.

### 1) UI Evidence

- Run `49215782730`: **SUCCESS** روی SHA دقیق بالا.
- Job `screenshots`: SUCCESS.
- Artifact `16717934187` با نام `yadnegar-ui-evidence`، حجم 802,699 بایت و digest برابر `sha256:e8ba707533a1dab8436c05d1353e2daa4022002aab8f85aacde11e6bc5be21fd`.
- نتیجه UI Evidence قطعی و موفق است.

### 2) CI

- Run `49215782669`: در آخرین مشاهده **IN_PROGRESS**؛ conclusion نهایی ندارد.
- Job `simple-quality`: **SUCCESS**.
- Job `quality`: در مرحله Full `Test` و **IN_PROGRESS**.
- هیچ failure step در آخرین وضعیت jobها ثبت نشده بود.
- نتیجه نهایی Full CI و تأیید اصلاح دو تست قبلی هنوز در دسترس نیست.

### 3) Android Build

- Run `49215782702`: در آخرین مشاهده **IN_PROGRESS**؛ conclusion نهایی ندارد.
- Jobهای `android-build` و `simple-apk` هر دو **IN_PROGRESS** بودند.
- هر دو از Setup و dependency resolution عبور کرده و وارد مراحل ساخت APK شده بودند.
- در آخرین وضعیت jobها هیچ failure step ثبت نشده بود.
- Artifactهای Android Build هنوز ارائه نشده بودند؛ بنابراین ساخت APK و رفع قطعی Maven HTTP 429 هنوز PASS محسوب نمی‌شود.

### 4) ریشه‌یابی و اقدام اصلاحی

- خطای قبلی Simple APK در SHA بخش 57، پاسخ HTTP 429 از Maven Central هنگام دریافت artifacts مربوط به Kotlin/Gradle بود.
- در این اجرای جدید، dependency resolution موفق شده و هر دو Job وارد Build شده‌اند؛ این شاهدی بر عبور موفق از مرحله‌ای است که قبلاً با 429 شکست خورده بود، اما به‌تنهایی اثبات پایداری یا موفقیت کامل Build نیست.
- هیچ خطای جدید و قابل اقدام در کد یا تست‌ها مشاهده نشد؛ بنابراین تغییر حدسی در کد، نسخه وابستگی‌ها یا workflow انجام نشد. هیچ تستی حذف یا Skip نشده و هیچ gateای تضعیف نشده است.
- اقدام بعدی: نتیجه نهایی همین دو Run و Artifactهای همان اجرا بررسی شود. اگر Build شکست خورد، لاگ همان Job مبنای اصلاح باشد؛ اگر موفق شد، artifact و manifest همان SHA بررسی شوند.

### 5) Governance

- PR #339: OPEN / DRAFT / UNMERGED؛ برچسب `orchestrator:hold` حفظ شده است.
- هیچ Merge، Tag، Release عمومی یا انتشار انجام نشد.
- Production signing همچنان تأیید نشده؛ Release NO-GO.

**نتیجه بخش 59:** UI EVIDENCE PASS / SIMPLE CI PASS / FULL CI IN PROGRESS / ANDROID BUILD IN PROGRESS / DEPENDENCY RESOLUTION RECOVERED IN THIS RUN BUT FINAL APK BUILD NOT YET VERIFIED / NO NEW ACTIONABLE CODE FAILURE / RELEASE NO-GO.


---

## 60. اصلاح وضعیت اجرای Workflowها و تلاش مجدد — 2026-12-14

### مبنای بررسی

- SHA قبلی بررسی‌شده: `0c0d86e0115d728c4686ff2430de50e199d2a6dc`
- HEAD فعلی هنگام ثبت این بخش: `a04b08aa7e596f4020b66659f7917809cea3fcd0`

### نتیجه قطعی اجرای قبلی

- CI Run `49215782669`: **CANCELLED** در Attempt 1.
  - Job `simple-quality`: **SUCCESS**.
  - Job `quality`: Analyze موفق؛ مرحله Full Test با وضعیت **CANCELLED** متوقف شد.
- Android Build Run `49215782702`: **CANCELLED** در Attempt 1.
  - هر دو Job اصلی و ساده، پس از موفقیت Setup و dependency resolution، در مرحله ساخت APK متوقف شدند.
  - مراحل Verify و Upload به علت توقف Build اجرا نشدند.
- UI Evidence Run `49215782730`: **SUCCESS**؛ Artifact و digest در بخش 59 ثبت شده‌اند.

### تحلیل علت توقف

- Workflowهای CI و Android Build دارای concurrency group با `cancel-in-progress: true` هستند.
- پس از ثبت Checkpoint قبلی، Commit جدید روی همان شاخه و PR ایجاد شد؛ اجرای قبلی در همان گروه هم‌زمانی لغو شد.
- این توقف، شکست تست یا خطای کامپایل نیست؛ اما نتیجه CI کامل و ساخت APK را نامشخص باقی می‌گذارد.

### تلاش مجدد

- تلاش مجدد Job کامل CI با شناسه Job `151405872828` پذیرفته شد.
- تلاش مجدد Job ساخت Android با شناسه Job `151405873315` پذیرفته شد.
- اجرای مجدد Job ساده Android به علت فعال‌شدن Attempt جدید همان Workflow، با پاسخ «run already running» فعلاً انجام نشد.
- در آخرین بررسی، هر دو Run در Attempt 2 با وضعیت **PENDING** بودند و هنوز Job تازه‌ای در پاسخ GitHub ظاهر نشده بود.
- بنابراین هیچ نتیجه PASS/FAIL برای Attempt 2 اعلام نمی‌شود.

### تصمیم اصلاحی

- خطای قابل اصلاح در کد یا تست از شواهد موجود به دست نیامد؛ تغییر حدسی انجام نشد.
- موفقیت dependency resolution در Attempt 1 ثبت شده، اما ساخت APK تکمیل نشده است.
- لازم است Attempt 2 تا دریافت نتیجه نهایی پیگیری شود.
- UI Evidence موفق باقی می‌ماند؛ اما نتیجه آن به‌تنهایی جایگزین CI کامل یا Android Build نیست.

### Governance

- PR #339 همچنان OPEN / DRAFT / UNMERGED و برچسب `orchestrator:hold` حفظ است.
- هیچ Merge، Tag، انتشار عمومی یا تغییر امضای Production انجام نشده است.
- Release همچنان **NO-GO** است.

**نتیجه بخش 60:** UI EVIDENCE PASS / SIMPLE CI PASS ON ATTEMPT 1 / FULL CI CANCELLED ON ATTEMPT 1, RETRY PENDING / ANDROID BUILD CANCELLED ON ATTEMPT 1, RETRY PENDING / NO CODE FAILURE PROVEN / RELEASE NO-GO.


---

## 63. نتیجه اجرای مجدد CI و ریشه‌یابی دو شکست — 2026-12-14

### مبنای بررسی

- شاخه: `canonical-development`
- SHA دقیق بررسی‌شده: `22784ef5a4d97129daa928c4f4ed3edff894ec22`
- PR #339: OPEN / DRAFT / UNMERGED؛ برچسب `orchestrator:hold` حفظ است.
- CI Run #2203، شناسه `49216893368`، Attempt 4.
- Job اصلی `quality`: شناسه `151429544011`.

### نتیجه اجرای مجدد

- Attempt 4 نیز **FAILURE** شد؛ بنابراین شکست Attempt 2 گذرا نبوده است.
- `simple-quality`: **SUCCESS**.
- در Job `quality`: تنظیم Flutter، دریافت وابستگی‌ها، موجودی وابستگی‌ها، اسکن OSV و Analyze همگی موفق شدند.
- مرحله Test: **FAILURE**؛ جمع‌بندی لاگ: 413 آزمون موفق و 2 آزمون ناموفق.
- هیچ تغییری در کد یا تست‌ها برای پنهان‌کردن شکست اعمال نشد.

### شکست اول — پنهان‌شدن نوار ناوبری در اسکرول

- آزمون: `tracked_subject_reference_home_test.dart`، خط 367.
- انتظار: ارتفاع نوار پایین پس از اسکرول رو به بالا صفر شود.
- مقدار واقعی: 80 پیکسل.
- لاگ Flutter نشان می‌دهد مرکز ListView در مختصات `(400,260)` نقطه hit-test معتبر برای خود RenderBox نبوده است؛ مسیر hit-test از لایه `BottomSheet` عبور کرده و pointer listener مربوط به Scrollable در مختصات داخلی دیگری قرار داشته است.
- در نتیجه، Drag مورد استفاده آزمون به‌طور قابل اتکا روی خود Scrollable هدف قرار نگرفته است. این شکست به‌تنهایی اثبات نمی‌کند که منطق جهت اسکرول در محصول خراب است؛ اما آزمون فعلی نیز رفتار واقعی را با اطمینان اثبات نمی‌کند.
- اصلاح لازم: پیدا کردن نقطه قابل لمس روی Scrollable واقعی، بررسی نبودن Sheet/Overlay ناخواسته و حفظ هر دو انتظار مخفی‌شدن و بازگشت نوار. تغییر آستانه یا حذف assertion مجاز نیست.

### شکست دوم — Timeout در ورود به مدیریت پروژه

- آزمون: `project_management_sheet_test.dart`، مورد «project management is available from the More Tools hub».
- نتیجه: Timeout پس از 10 دقیقه؛ دو آزمون دیگر همان فایل برای ساخت/ویرایش/حذف پروژه و جلوگیری از حذف پروژه دارای موضوع موفق شدند.
- در کد آزمون، پیش از mount شدن صفحه و درون `testWidgets`، این عملیات await می‌شود: `ThemeModePreference.load(File(...))`.
- این تابع از `dart:io` برای `File.exists/readAsString` استفاده می‌کند. اجرای I/O واقعی در محدوده fake-async آزمون ویجت، علت محتمل و مشخص این توقف است؛ اما لاگ فعلی محل دقیق await متوقف‌شده را ثبت نکرده و بنابراین هنوز آن را علت قطعی اعلام نمی‌کنیم.
- اصلاح پیشنهادی برای آزمون: اجرای بارگذاری فایل از طریق `tester.runAsync` و سپس ادامه آزمون با همان Preference؛ زمان Timeout افزایش داده نشود و آزمون حذف یا Skip نشود. پس از آن مسیر بازشدن Sheet با پمپ‌های محدود و assertionهای مرحله‌ای دوباره بررسی شود.

### وضعیت اصلاح

- ریشه‌یابی از سطح «دو تست شکست‌خورده» به دو مسئله مشخص‌تر رسیده است.
- هنوز هیچ اصلاح کد/تست انجام یا تأیید نشده است.
- آزمون‌های متمرکز این دو مورد هنوز پس از اصلاح اجرا نشده‌اند.
- بنابراین وضعیت Full CI همچنان **FAIL** است؛ هیچ ادعای رفع مشکل یا PASS وجود ندارد.

### شواهد موفق همان SHA

- Android Build Run `49216893361`: **SUCCESS**؛ هر شش Job موفق.
- UI Evidence Run `49216893494`: **SUCCESS**؛ Artifact شماره `16718967544` با 25 تصویر بررسی شد.
- Simple CI در Run #2203: **SUCCESS**.
- این نتایج فقط به SHA همین بخش مربوط‌اند و جایگزین Full CI موفق نمی‌شوند.

### Governance و اقدام بعدی

- PR #339 باز، Draft و Unmerged باقی می‌ماند؛ `orchestrator:hold` حفظ شود.
- هیچ Merge، Tag، Release یا انتشار عمومی مجاز/انجام نشده است.
- Production signing همچنان مانع Release است؛ وضعیت Release: **NO-GO**.
- اقدام بعدی: اصلاح ایمن دو آزمون با حفظ قدرت assertionها، اجرای همان دو آزمون به‌صورت مستقل، سپس Full CI، UI Evidence و Android Build روی یک SHA واحد جدید.
- پس از هر تغییر SHA، نتایج اجرای قبلی قابل انتقال نیستند.

**نتیجه بخش 63:** ANDROID BUILD PASS / UI EVIDENCE PASS / SIMPLE CI PASS / FULL CI FAILED AGAIN (413 PASSED, 2 FAILED) / ROOT-CAUSE HYPOTHESES NARROWED / NO FIX CLAIMED / RELEASE NO-GO.


## 65. بازبینی باگ مصرف دارو و تصمیم بازطراحی فرم — 2026-12-14

### مبنای زنده
- Repository: `mobinpda-lab/YadNegar`
- Branch: `canonical-development`
- HEAD مستندات هنگام شروع این بازبینی: `e07d28f59b5398562e66f8ad458ffb0b576b90e1`
- Parent / آخرین SHA کد: `8915c8540fec6bff72acb6e3c7cdbc8739202d52`
- PR #339: OPEN / DRAFT / UNMERGED؛ `orchestrator:hold` حفظ شده.
- Issue #1401: OPEN؛ Issue #1448: OPEN / beta NOT EXITED.

### Exact-head workflow evidence
روی SHA مستندات `e07d28f59b5398562e66f8ad458ffb0b576b90e1` سه workflow همگی completed/success هستند:
- CI #49313098720: هر دو job یعنی Full `quality` و `simple-quality` موفق؛ Analyze، dependency scan و Test موفق.
- UI Evidence #49313098836: job `screenshots` موفق.
- Android Build #49313098772: تمام jobها موفق؛ Full و Simple debug APK، release-mode candidates، manifest/checksum verification و emulator smoke/recovery اجرا شدند.
این شواهد فقط به SHA بالا تعلق دارند. APKهای release-mode candidate همچنان debug-key signed و غیر Production هستند. اجرای در حال انجامی روی این HEAD در زمان بازبینی مشاهده نشد.

### ریشه‌یابی شکایت نصب‌شده
1. در `tracked_subject_detail.dart`، لیست اصلی از `_followUps` ساخته می‌شود؛ کارت هر FollowUp شامل همه `medicationConsumptionHistory` همان رکورد است. بنابراین مصرف‌های بعدی از نظر بصری زیر همان کارت/رکورد اولیه انباشته می‌شوند، نه به‌صورت ردیف‌های مستقل خط زمانی.
2. عملیات `_editFollowUp` فقط TimelineItem والد/فعال را به ویرایشگر می‌فرستد. برای هر `MedicationConsumptionRecord` داخل تاریخچه، کنترل ویرایش مستقلی وجود ندارد؛ پس هر مصرف جداگانه قابل اصلاح نیست.
3. در `follow_up_editor_screen.dart`، تاریخ و ساعت رخداد به شکل دو دکمه کنار هم و بخش‌های زمان برنامه‌ریزی‌شده و یادآور با کادرگذاری‌های جدا و نامتوازن ساخته شده‌اند؛ این با نظم موردنظر Microsoft To Do فاصله دارد.
4. در تأیید مصرف، `_selectedDateTime` هنگام بازشدن فرم با `widget.clock()` مقداردهی می‌شود و در صورت عدم تغییر کاربر همان مقدار ذخیره می‌شود؛ زمان کلیک نهایی تأیید دوباره نمونه‌برداری نمی‌شود. این می‌تواند ساعت اولین مصرف را با لحظه واقعی تأیید نهایی متفاوت کند.

### تصمیم مالک — D-052
- هر مصرف یک رخداد مستقل و هم‌سطح در خط زمانی باشد و امکان ویرایش مستقل داشته باشد.
- ویرایش یک رخداد نباید سوابق دیگر، برنامه فعال یا زمان‌بندی یادآور را ناخواسته تغییر دهد.
- منبع حقیقت فعلی TimelineItem / MedicationConsumptionRecord حفظ شود؛ مخزن یا مدل موازی ساخته نشود. تغییر schema فقط در صورت اثبات ضرورت.
- زمان واقعی اولین مصرف در لحظه تأیید نهایی ثبت شود؛ `actualTakenAt` و زمان رخداد از همان timestamp واحد استفاده کنند. `scheduledAt` و `reminderAt` مستقل بمانند.
- بازطراحی فرم‌ها با الهام از Microsoft To Do: RTL، گروه‌بندی روشن، هم‌ترازی، فاصله‌گذاری منظم و ورود استاندارد تاریخ/ساعت/یادآور. رنگ‌ها متنوع اما معنایی و هماهنگ باشند. مستندات آروین صرفاً مرجع بصری سازگارند؛ هویت/منطق آروین به یادنگار منتقل نشود.
- این تصمیم در Decision Log با شناسه D-052 ثبت می‌شود.

### وضعیت اجرا
- Root cause در کد تأیید شد؛ اما در این checkpoint هنوز هیچ تغییر سورس یا تستی برای رفع این باگ ثبت نشده است.
- تست‌های فعلی وجود کارت مستقل درون کارت مصرف فعال را بررسی می‌کنند؛ این assertion باید با قرارداد جدید «هر مصرف در سطح مستقل خط زمانی» جایگزین شود، بدون حذف پوشش داده‌ای و زمان‌بندی.
- کار بعدی: طراحی مدل نمایشی/ویرایش مستقل بر پایه منبع داده موجود؛ تست‌های atomic update برای یک شناسه مصرف؛ تست عدم تغییر رکوردهای دیگر و active reminder؛ سپس بازطراحی فرم مشترک و اجرای CI/UI/Android روی یک SHA.
- نسخه Simple خارج از دامنه و بدون تغییر باقی می‌ماند.

### Governance / عدم توقف آزمایش‌ها
- هیچ workflow فعال روی HEAD فعلی دیده نشد؛ سه workflow exact-head فوق موفق بودند.
- PR #339 همچنان OPEN / DRAFT / UNMERGED / hold است؛ Issue #1448 هنوز معیارهای پذیرش دستگاه واقعی، backup/restore، UX مالک و ۷ روز استفاده را کامل نکرده است.
- هیچ merge، tag، GitHub Release یا انتشار عمومی انجام نشد.
- این checkpoint مستنداتی، رفع باگ محسوب نمی‌شود؛ ادعای IMPLEMENTED یا VERIFIED برای D-052 وجود ندارد.

**نتیجه بخش 65: ROOT CAUSE CONFIRMED / D-052 RECORDED / SOURCE FIX PENDING / EXACT-HEAD CI+UI+ANDROID PASS / PHYSICAL-DEVICE ACCEPTANCE PENDING / PR #339 HOLD / RELEASE NO-GO.**


## 66. اجرای اصلاح مستقل سوابق مصرف دارو — 2026-12-14

- مبنای کد: `de68d9db26b26ba2a8cefa3bdfc6d76e37247b0a`؛ سه workflow این SHA (CI، UI Evidence و Android Build) همگی موفق بودند و اجرای فعالی باقی نمانده بود.
- اصلاحات این موج روی همان `canonical-development` و منبع داده فعلی انجام شد؛ هیچ schema، مخزن موازی یا تغییر Simple ایجاد نشد.
- برای هر سابقه مصرف، عملیات ویرایش با شناسه پایدار همان رکورد اضافه شد. به‌روزرسانی اتمیک فقط `actualTakenAt` همان رکورد را تغییر می‌دهد و زمان برنامه‌ریزی‌شده، خواهر/برادرها، زمان مصرف جاری و یادآور فعال را حفظ می‌کند.
- کارت‌های سوابق مصرف از داخل کارت پیگیری بیرون آورده شدند و اکنون کارت‌های مستقل با تاریخ/ساعت واقعی، برنامه و کنترل ویرایش اختصاصی هستند.
- در پنجره تأیید مصرف، اگر کاربر تاریخ/ساعت را دستی تغییر نداده باشد، timestamp در لحظه فشردن تأیید نهایی نمونه‌برداری می‌شود؛ انتخاب دستی همچنان حفظ می‌شود. همان timestamp به‌عنوان رخداد مصرف و `actualTakenAt` استفاده می‌شود.
- تست رگرسیون application برای ویرایش یک مصرف و حفظ سایر سوابق/برنامه فعال اضافه شد.
- **وضعیت:** تغییرات سورس ثبت شده‌اند؛ اجرای formatter، CI، UI Evidence و Android Build روی SHA جدید در انتظار است. تا تکمیل همه اجراها، این اصلاحات IMPLEMENTED-CANDIDATE هستند، نه VERIFIED.
- PR #339 همچنان OPEN / DRAFT / UNMERGED / `orchestrator:hold`؛ Issue #1448 همچنان NOT EXITED. هیچ merge یا انتشار عمومی انجام نشده است.


## 67. اصلاح خط زمانی مستقل مصرف دارو — 2026-12-14

### مبنای دقیق سورس
- Repository: `mobinpda-lab/YadNegar`
- Branch: `canonical-development`
- Code SHA: `6ca5404cd82c4ef0af3dd5ddbfb34b6d37eb3524`
- PR #339: OPEN / DRAFT / UNMERGED؛ برچسب `orchestrator:hold` حفظ شده است.

### اصلاح انجام‌شده
- Follow-upها و رخدادهای واقعی مصرف دارو از همان `TimelineItem / MedicationConsumptionRecord` موجود به یک فهرست زمانی واحد تبدیل شدند.
- هر مصرف دارو اکنون به‌عنوان کارت هم‌سطح و مستقل در خط زمانی نمایش داده می‌شود؛ دیگر زیر کارت اولین «مصرف کردم» انباشته نمی‌شود.
- رخدادها بر اساس زمان واقعی مصرف یا زمان رخداد پیگیری، از جدید به قدیم مرتب می‌شوند.
- کنترل ویرایش هر مصرف با شناسه پایدار همان رکورد حفظ شده است؛ تغییر یک مصرف نباید سابقه‌های دیگر یا برنامه فعال را تغییر دهد.
- هیچ schema، repository، scheduler یا مدل موازی ساخته نشد؛ نسخه Simple از نظر سورس محصولی تغییر نکرد.
- آزمون قدیمیِ انتظارِ نمایش تو‌در‌توی سوابق با قرارداد جدیدِ کارت مستقل جایگزین شد؛ UI Evidence نیز با برچسب واقعی «برنامه» و ساختار جدید هماهنگ شد. assertionهای داده‌ای و ویرایش حذف نشدند.

### شواهد exact-SHA
- CI #49404665195: SUCCESS؛ Full و Simple quality.
- UI Evidence #49404665445: SUCCESS؛ شواهد رابط و Goldenها.
- Android Build #49404665244، attempt 2: jobهای `android-build`، `simple-apk` و `android-smoke-recovery` همگی SUCCESS؛ ساخت APKهای Full/Simple و آزمون نصب هم‌زمان/بازیابی موفق.
- مرحله `release-readiness` در زمان ثبت این checkpoint هنوز QUEUED است؛ نتیجه نهایی Android workflow هنوز تکمیل نشده و نباید PASS کامل اعلام شود.
- attempt 1 اجرای Android Build با وضعیت CANCELLED از سوی GitHub بسته شد؛ attempt 2 با rerun اجرا شد. این لغو توسط این مأموریت انجام نشد.

### وضعیت باقی‌مانده
- بازطراحی بصری فرم‌های ثبت/ویرایش پیگیری و مصرف با گروه‌بندی منظم تاریخ، ساعت، نوبت برنامه‌ریزی‌شده و یادآور، طبق D-052 هنوز در این SHA پیاده‌سازی نشده است.
- پذیرش روی گوشی واقعی، اعلان واقعی، backup/restore عملی و تأیید مالک همچنان باز است.
- Issue #1448 همچنان OPEN / NOT EXITED.
- PR #339 باید OPEN / DRAFT / UNMERGED و `orchestrator:hold` بماند؛ merge، tag، GitHub Release و انتشار عمومی انجام نشود.

**نتیجه بخش 67: MEDICATION EVENTS FLATTENED / INDEPENDENT EDIT PRESERVED / CI PASS / UI EVIDENCE PASS / ANDROID BUILD+EMULATOR SMOKE PASS / RELEASE-READINESS QUEUED / FORM REDESIGN PENDING / DEVICE ACCEPTANCE PENDING / RELEASE NO-GO.**


## 68. تطبیق زنده Checkpoint و تأیید سه‌گانه آزمایش‌ها — 2026-12-15

### مبنای قطعی
- Repository: `mobinpda-lab/YadNegar`
- Canonical branch: `canonical-development`
- Official integration PR: #339 → `main`
- PR head پیش از ثبت این بخش: `7e749230b067c2d0fd4734f52ca7f74f3ed55c0b`
- آخرین SHA کد/تست: `6ca5404cd82c4ef0af3dd5ddbfb34b6d37eb3524`
- Git compare تأیید کرد تنها Commit بعد از SHA کد، تغییر مستندات بوده و هیچ فایل سورس/تستی بین این دو SHA تغییر نکرده است.
- PR #339 در آخرین خواندن زنده: OPEN / DRAFT / UNMERGED؛ مقصد `main`. هیچ Merge یا انتشار انجام نشده است.

### بررسی مجدد اجراهای exact-PR-head
هر سه Workflow روی PR head بالا با وضعیت completed / success ثبت شدند:
- CI #49409246049: هر دو Job کامل و ساده موفق؛ Analyze، dependency scan و تست‌ها موفق.
- UI Evidence #49409246107: تولید و بارگذاری شواهد رابط موفق.
- Android Build #49409246008: تمام شش Job موفق؛ APKهای Full و Simple، بررسی artifact/manifest، نصب هم‌زمان و بازیابی شبیه‌ساز، release-readiness، release-draft و release-approval evidence تکمیل شدند.
- هر سه اجرا تمام شده‌اند؛ هیچ اجرای فعالی در این مجموعه باقی نمانده است.
- این اجراها روی PR head مستنداتی انجام شده‌اند که تنها تفاوتش با source/test SHA ثبت‌شده، تغییر مستندات است؛ تطبیق از Git compare واقعی تأیید شد.

### وضعیت ریشه‌یابی و اصلاحات محصول
- اصلاح D-052 برای خط زمانی مصرف دارو در کد موجود است: هر مصرف به‌صورت رخداد هم‌سطح و مستقل نمایش داده می‌شود؛ ویرایش با شناسه پایدار همان رکورد انجام می‌شود؛ ترتیب زمانی با پیگیری‌ها حفظ شده است.
- منبع حقیقت همان `TimelineItem / MedicationConsumptionRecord` است؛ schema، repository، scheduler یا مسیر ذخیره‌سازی موازی ایجاد نشده و سورس Simple در این اصلاح تغییر نکرده است.
- زمان مصرف واقعی در تأیید نهایی ثبت می‌شود؛ زمان برنامه‌ریزی‌شده و زمان یادآور مستقل باقی می‌مانند.
- CI/UI/Android سبز است؛ اما این موضوع به‌تنهایی پذیرش واقعی گوشی، اعلان واقعی، backup/restore عملی یا تأیید UX مالک را ثابت نمی‌کند.

### کارهای باز و اولویت ادامه
1. **P0 — تکمیل D-052:** بازطراحی مشترک فرم ثبت/ویرایش پیگیری و مصرف و فرم ویرایش موضوع؛ گروه‌بندی روشن، RTL یک‌ستونی، تاریخ/ساعت منظم، بخش‌های هم‌سبک برای برنامه و یادآور، و رنگ‌های معنایی هماهنگ با هویت یادنگار. کد فعلی هنوز کنترل‌های تاریخ/ساعت را در ردیف‌های جدا و بخش‌های برنامه/یادآور را با ساختار بصری ناهمگون نشان می‌دهد؛ این مورد هنوز FIXED/VERIFIED نیست.
2. تست‌های رگرسیون فرم برای RTL، عرض باریک، Light/Dark، متن بلند، و حفظ تمام فیلدها و رفتارهای موجود اضافه/تکمیل شوند؛ هیچ assertion یا قابلیتی حذف یا ضعیف نشود.
3. **Issue #1401:** بازخوردهای بتای مالک باید موردبه‌مورد با کد و تست تطبیق داده شوند؛ مواردی مانند حذف آبشاری اتمی، انتخاب نوع، اتصال عنوان دارو، رنگ وضعیت مصرف، جابه‌جایی مدیریت پروژه و رفتار نوار پایین فقط با اسناد تست‌شده بسته شوند.
4. **Issue #1448:** آزمون گوشی واقعی Full، اعلان و لغو/راه‌اندازی مجدد، صحت داده و تاریخچه دارو، backup/restore واقعی، UX/دسترس‌پذیری و حداقل ۷ روز استفاده شخصی و تأیید مالک باز هستند.
5. پس از هر تغییر سورس، CI کامل، UI Evidence و Android Build باید روی یک SHA واحد اجرا و تکمیل شوند. پیش از هر commit تازه، وضعیت اجراهای همان لحظه بررسی شود تا هیچ آزمایش فعالی به‌علت commit جدید لغو نشود.

### قواعد ضدتکرار و عدم انحراف
- تنها مسیر توسعه: `canonical-development` و PR #339؛ از ساخت مسیر موازی، مدل/مخزن/فرم تکراری و بازنویسی قابلیت‌های موجود پرهیز شود.
- دامنه این موج Full است؛ Simple فقط برای آزمون عدم تداخل/جداسازی بررسی شود و بدون تصمیم مستقل تغییر محصول نکند.
- هر باگ ابتدا با تست/لاگ بازتولید، سپس علت مشترک اصلاح و با تست رگرسیون تثبیت شود؛ خطاهای متعدد ناشی از یک علت، چند باگ مستقل تلقی نشوند.
- آزمایش فعال لغو نشود؛ اگر اجرای جدید لازم شد، ابتدا وضعیت و concurrency همان Workflow بررسی شود.
- مجوز گسترده مالک برای اقدام، مجوز دورزدن معیارهای پذیرش و سلامت داده نیست. Merge و انتشار عمومی تا تکمیل گیت‌های الزامی و تأییدهای لازم انجام نشود.
- طبق Issue #1448، APK Debug برای استفاده شخصی بتا پذیرفته است؛ Production signing، tag و GitHub Release شرط خروج از بتای شخصی نیستند و نباید به‌عنوان انجام‌شده معرفی شوند.

**نتیجه بخش 68: MEDICATION TIMELINE FIX VERIFIED BY EXACT-HEAD CI/UI/ANDROID / ALL THREE WORKFLOWS SUCCESS / FORM REDESIGN STILL OPEN / PHYSICAL-DEVICE + NOTIFICATION + BACKUP/RESTORE + 7-DAY OWNER ACCEPTANCE OPEN / PR #339 OPEN-DRAFT-UNMERGED / NO MERGE OR PUBLIC RELEASE.**


## 69. رفع ریشه‌ای Duplicate Widget Key و تأیید اجرای سه‌گانه — 2026-12-15

### مبنای دقیق
- Repository: `mobinpda-lab/YadNegar`
- Branch: `canonical-development`
- Code SHA: `8c8ae6dd7955de443c52fabb583ba616158ea680`
- PR #339 → `main`: OPEN / DRAFT / UNMERGED.

### ریشه‌یابی و اصلاح
- در موج یکپارچه‌سازی فرم‌های Full، CI و UI Evidence روی commit قبلی `06886b6145546c1d0f61a6f124a6846a32217d04` شکست‌هایی از نوع duplicate Widget key گزارش کردند.
- علت مشترک در `lib/features/timeline/presentation/timeline_editor_fields.dart` پیدا شد: key متعلق به Widget بیرونی، دوباره به فرزند داخلی منتقل می‌شد؛ در نتیجه دو Widget با یک key در یک محدوده ساخته می‌شدند.
- در commit `8c8ae6dd7955de443c52fabb583ba616158ea680` انتقال key به فرزند داخلی حذف شد و key اصلی روی Widget بیرونی باقی ماند. این اصلاح ساختاری است؛ تست‌ها و assertionها حذف یا ضعیف نشده‌اند.

### شواهد روی SHA واحد
- CI #49483555922: SUCCESS — هر دو مسیر Full و Simple.
- UI Evidence #49483555925: SUCCESS — screenshots.
- Android Build #49483555972: SUCCESS — تمام شش job شامل `android-build`, `simple-apk`, `android-smoke-recovery`, `release-readiness`, `release-draft` و `release-approval`.
- هر سه workflow روی همین SHA تکمیل شده‌اند؛ اجرای فعالی از این مجموعه باقی نمانده است.

### گیت‌های باقی‌مانده
- تأیید روی گوشی واقعی و بررسی UX مالک هنوز انجام‌نشده/ثبت‌نشده است.
- صحت اعلان واقعی، backup/restore عملی و پذیرش نهایی محصول همچنان نیازمند شواهد مستقل‌اند.
- سبز بودن CI/UI/Android معادل پذیرش نهایی یا اجازه انتشار عمومی نیست.
- PR #339 باز، Draft و ادغام‌نشده باقی می‌ماند؛ Release = NO-GO تا بسته‌شدن معیارهای پذیرش.

### قواعد ادامه
- تغییر بعدی فقط با بازتولید خطا و اثبات علت انجام شود؛ از ساخت فرم/مدل/مخزن موازی خودداری شود.
- قبل از هر commit تازه، اجرای فعال بررسی شود؛ هیچ workflow فعالی لغو نشود.
- این بخش فقط Checkpoint را به‌روز می‌کند و ادعای انجام پذیرش فیزیکی ندارد.

**نتیجه بخش 69: DUPLICATE KEY ROOT CAUSE FIXED / CI PASS / UI EVIDENCE PASS / ANDROID BUILD+SMOKE+READINESS PASS / PHYSICAL DEVICE & OWNER ACCEPTANCE PENDING / PR #339 OPEN-DRAFT-UNMERGED / RELEASE NO-GO.**

## Live continuation checkpoint — 2026-12-15 — exact current PR-head validation

- Repository: mobinpda-lab/YadNegar; canonical branch: canonical-development; official integration PR: #339 → main.
- Current branch/PR HEAD at reconciliation: 7d42d7102fd18f404695dc2e7ea57e572f6320ea. This HEAD is documentation-only after validated code SHA 8c8ae6dd7955de443c52fabb583ba616158ea680; no product source/test changes were introduced by this checkpoint sync.
- Exact current PR-head workflow results: CI #49486938378 SUCCESS (Full and Simple quality jobs); UI Evidence #49486938348 SUCCESS; Android Build #49486938361 SUCCESS (Full/Simple APK build, artifact verification, emulator side-by-side install/recovery, readiness, release-draft and approval/rollback evidence). All jobs completed successfully.
- The preceding source SHA 8c8ae6dd7955de443c52fabb583ba616158ea680 contains the shared Full editor/form refactor from 06886b6145546c1d0f61a6f124a6846a32217d04 plus the root fix for duplicate Widget key forwarding. The fix retains the outer widget key and removes only duplicate forwarding to the internal child; assertions were not weakened. Dedicated tests are in test/features/timeline/presentation/timeline_editor_fields_test.dart.
- The form refactor consolidates the Full follow-up and tracked-subject edit screens on shared timeline editor fields and grouped date/time/reminder controls. This work is now validated by exact-head CI/UI/Android; do not recreate parallel forms or duplicate controls.
- Live Actions inventory (latest 100 runs for canonical-development): no queued, in-progress, waiting, requested or pending runs. No active workflow was cancelled by this continuation.
- PR #339 remains OPEN / DRAFT / UNMERGED with label orchestrator:hold; base main. Do not merge, tag, create a GitHub Release or publish publicly while required physical-device and owner acceptance gates remain open.
- Issue #1401 and Issue #1448 remain OPEN. Outstanding evidence includes physical-device Full acceptance (CRUD, cascade deletion/data integrity, medication planned-vs-actual and append-only history), real notification schedule/cancel/restart, safe backup/restore on test data, owner UX/RTL/accessibility review, and at least seven days of personal/pilot use. Production signing is deferred and is not a private-beta exit prerequisite under D-051 / #1448.
- No product source change was needed at this checkpoint because the exact current source candidate passed all three automated workflows. Next work must target only a reproduced physical-device/acceptance defect or a clearly identified remaining gate; preserve Full/Simple isolation and the single Timeline source of truth.

**Result: CURRENT PR HEAD AUTOMATED GATES ALL PASS / NO ACTIVE WORKFLOWS / SHARED FORM REFACTOR AND DUPLICATE-KEY FIX VALIDATED / PHYSICAL-DEVICE + OWNER BETA EXIT GATES OPEN / PR #339 HOLD / NO MERGE OR PUBLIC RELEASE.**

## 70. تصمیم قطعی D-053 — سه روش برنامه‌ریزی مصرف دارو و ممیزی اولیه — 2026-12-15

### مرجع تصمیم و وضعیت مالک
- Issue مرجع: https://github.com/mobinpda-lab/YadNegar/issues/1460
- تصمیم مالک APPROVED است:
  1. ساعت‌های مشخص روزانه: یک یا چند ساعت دقیق قابل‌تنظیم؛ تأخیر/تعجیل یک نوبت، ساعت‌های بعدی را جابه‌جا نمی‌کند. یک‌بار/دوبار/سه‌بار و صبح/ظهر/شب مثال‌اند، نه ساعت‌های اجباری ثابت.
  2. فاصله زمانی ثابت از اولین مصرف واقعی: اولین تأیید «مصرف کردم» anchor ثابت؛ موعدهای بعدی بر اساس همان مبدأ اولیه محاسبه می‌شوند و با مصرف دیر/زود anchor تغییر نمی‌کند.
  3. فاصله زمانی شناور بر اساس آخرین مصرف واقعی: هر تأیید مصرف جدید anchor موعد بعدی را به زمان واقعی جدید منتقل می‌کند.
- زمان ایجاد یادآور هیچ‌گاه زمان اولین مصرف نیست. اولین anchor فقط بعد از تأیید ثبت واقعی ایجاد می‌شود؛ لغو هیچ داده‌ای نمی‌نویسد.
- scheduledAt، actualTakenAt، reminderAt و سوابق planned/actual مستقل‌اند.
- انتخاب روش باید در فرم ایجاد و ویرایش موجود باشد. مسیر افزودن ثابت است: «موضوع جدید ← انتخاب یادآور دارو»؛ دکمه مستقل Home ممنوع.
- D-053 فقط تعداد/معنای روش‌ها و anchor را نسبت به D-035 اصلاح می‌کند؛ قواعد باقی‌مانده D-035 پابرجا هستند.

### ممیزی کد روی HEAD پیشین 67b8e60da93f934587275896a3ace12664e2a7dc
- MedicationScheduleMode فقط fixedInterval و dailyTimes دارد.
- در دامنه، medicationDueAfter(anchor) برای fixedInterval برابر anchor + interval است؛ اما use case ثبت مصرف آن را با زمان واقعی همان مصرف فراخوانی می‌کند. بنابراین رفتار فعلی فاصله‌ای در عمل شناور است و «ثابت از اولین مصرف» هنوز وجود ندارد.
- فرم ایجاد در مسیر فعلی «موضوع جدید» فقط فاصله ساعت را دریافت می‌کند و انتخاب روش ندارد.
- فرم ویرایش فقط دو گزینه فعلی (فاصله زمانی / ساعت‌های مشخص روزانه) را نشان می‌دهد.
- مدل فعلی interval، mode، daily times، actualTakenAt و history را دارد؛ اما ممیزی کامل serialization، migration، backup/restore، reminder scheduler و سازگاری داده قدیمی هنوز انجام نشده است.
- این ممیزی فقط مربوط به SHA بالا است. قبل از هر تغییر سورس باید HEAD/PR/Actions دوباره خوانده و تمام فایل‌ها روی HEAD جاری fetch شوند.

### برنامه اجرای کم‌تکرار و الزامات ریشه‌ای
1. ردیابی end-to-end تمام مسیرهای مدل، JSON/storage، serialization، backup/restore، create/edit، ثبت مصرف، تاریخچه، محاسبه موعد، اعلان، restart و migration.
2. بررسی اینکه آیا anchor اولین مصرف را می‌توان از history موجود با ترتیب و سازگاری legacy قابل‌اعتماد بازیابی کرد؛ از افزودن فیلد/schema جدید بدون اثبات ضرورت پرهیز شود.
3. انتخاب یک مدل canonical واحد؛ عدم ساخت فرم، repository، store، scheduler یا engine موازی؛ حفظ Full/Simple isolation و داده‌های قبلی.
4. افزودن regression tests برای سه روش، اولین مصرف، cancel/no-write، early/late، fixed anchor، floating anchor، daily wall-clock، نیمه‌شب، edit/reopen، legacy data، history، restart، backup/restore و اعلان.
5. اجرای CI، UI Evidence و Android Build روی یک SHA واحد و ثبت نتایج واقعی؛ هیچ تستی حذف یا ضعیف نشود.
6. پیش از هر commit یا جابه‌جایی HEAD، Actions دوباره بررسی شود؛ هیچ workflow فعالی cancel نشود.

### وضعیت
- D-053: OWNER DECISION APPROVED.
- پیاده‌سازی سه‌حالته و آزمون‌های پذیرش: NOT IMPLEMENTED / NOT VERIFIED.
- نتایج CI/UI/Android قبلی روی SHA 67b8e60 موفق‌اند، اما قابلیت D-053 را آزمایش نمی‌کنند.
- PR #339: OPEN / DRAFT / UNMERGED / orchestrator:hold؛ هیچ merge، tag یا release در این checkpoint انجام نشود.


## 71. ادامه زنده D-053 و تکمیل اعتبارسنجی Android — 2026-12-15

### وضعیت دقیق مخزن و آزمایش‌ها
- Repository: `mobinpda-lab/YadNegar`
- Branch: `canonical-development`
- Source/Test SHA: `a78896e1616cfad37330236cc7fcc65e64d96387`
- PR #339 → `main`: OPEN / DRAFT / UNMERGED؛ برچسب `orchestrator:hold` برقرار است.
- CI run `49550059516`: SUCCESS؛ Jobهای Full quality و Simple quality هر دو موفق.
- UI Evidence run `49550059518`: SUCCESS؛ Job تصاویر/شواهد UI موفق.
- Android Build run `49550059510`: SUCCESS؛ هر شش Job موفق:
  - `android-build`
  - `simple-apk`
  - `android-smoke-recovery`
  - `release-readiness`
  - `release-draft`
  - `release-approval`
- تمام مراحل build نسخه‌های Full/Simple، بررسی APKها، ساخت Release Candidate، نصب هم‌زمان و smoke/recovery شبیه‌ساز، readiness و تولید بسته‌های evidence موفق‌اند.
- هشت Artifact برای همین run ثبت شده‌اند؛ از جمله APKهای Debug، candidateهای Android، smoke/recovery evidence، readiness، release draft و approval/rollback evidence. Artifactها منقضی نشده‌اند.
- آخرین inventory شاخه هیچ Workflow فعال یا queued نشان نداد. هیچ Workflow توسط این ادامه لغو نشده است.

### ممیزی دوباره D-053 روی HEAD جاری (نه SHA قدیمی)
1. `MedicationScheduleMode` همچنان فقط `fixedInterval` و `dailyTimes` دارد.
2. `RecordMedicationConsumption.updatedAfterConsumption`، محاسبه موعد را با `takenAt` انجام می‌دهد؛ بنابراین رفتار واقعی `fixedInterval` موجود، فاصله شناور از آخرین مصرف است.
3. فرم «موضوع جدید ← یادآور دارو» همچنان فقط فاصله ساعت را می‌گیرد. Draft ایجاد فقط `medicationIntervalHours` دارد و `QuickCapture.capture` نیز mode و فهرست ساعت‌های روزانه را نمی‌پذیرد. پس ایجاد با ساعت‌های مشخص روزانه و تمایز ثابت/شناور ممکن نیست.
4. فرم ویرایش فقط دو روش قدیمی را نشان می‌دهد. در Detail، هنگام تغییر برنامه، موعد جدید با `widget.clock()` محاسبه می‌شود؛ این زمان، anchor معتبر برای «فاصله ثابت از اولین مصرف واقعی» نیست.
5. JSON repository هنوز schema v14 است و نام enum مستقیماً ذخیره می‌شود. تغییر معنای mode نیازمند migration سازگار است؛ مقدار legacy به نام `fixedInterval` باید رفتار شناور فعلی خود را حفظ کند و هرگز بی‌صدا به معنای ثابت از اولین مصرف تبدیل نشود.
6. رکورد دارویی فعالِ فرزند، تاریخچه مصرف و وضعیت جاری برنامه را نگه می‌دارد؛ موضوع ریشه، الگوی تنظیمات ایجاد/ویرایش و بخشی از تنظیمات یادآور را mirror می‌کند. anchor ثابت باید روی رکورد فعال canonical ذخیره و در تمام بازسازی‌ها، ویرایش‌ها، persistence و restore حفظ شود؛ نباید در هر محاسبه از تاریخچه قابل‌ویرایش دوباره استخراج شود.
7. جدایی Scheduler حفظ شود: scheduler فقط `reminderAt` را زمان‌بندی می‌کند؛ محاسبه موعد دارو در Timeline/domain/application باقی بماند.

### نتیجه و طراحی لازم برای موج پیاده‌سازی
- D-053: تصمیم محصول APPROVED؛ پیاده‌سازی سه‌حالته هنوز NOT IMPLEMENTED / NOT VERIFIED.
- این ممیزی روی SHA جاری انجام شد و در Issue #1460 با comment ID `7737063211` ثبت شد.
- هنوز هیچ تغییر source/test برای D-053 انجام نشده است؛ سبز بودن runهای بالا اثبات‌کننده قابلیت سه‌حالته نیست.
- راهبرد سازگاری برای پیاده‌سازی باید: modeهای صریح daily / fixed-from-first / floating؛ نگاشت داده legacy `fixedInterval` به رفتار floating؛ anchor مستقل و پایدار روی رکورد فعال؛ و migration schema جدید با حفظ JSON/backup/restore باشد. پیش از تغییر، تمام سازنده‌ها و مسیرهای بازسازی TimelineItem باید بررسی شوند تا anchor ناخواسته حذف نشود.
- آزمون‌ها باید legacy migration، اولین مصرف واقعی، عدم anchor هنگام ایجاد/لغو، ثابت‌ماندن anchor در حالت fixed، جابه‌جایی anchor در حالت floating، ساعت‌های روزانه مستقل، تغییر mode، ویرایش history، duplicate tap، restart و backup/restore را پوشش دهند.
- فرم ایجاد باید همان مسیر فعلی «موضوع جدید ← یادآور دارو» را گسترش دهد؛ دکمه مستقل Home ممنوع. هیچ فرم، مدل، repository یا scheduler موازی ساخته نشود.

### ادامه و ایمنی اجرا
- در این جلسه هیچ source/test commit جدیدی انجام نشده؛ علت: هنوز نیاز به طراحی migration/anchor و ردیابی کامل تمام مسیرهای بازسازی مدل وجود دارد. از patch ناقص و ریسک حذف داده جلوگیری شد.
- قبل از هر commit بعدی، HEAD و Actions دوباره خوانده شود. هر Workflow فعال باید تا پایان حفظ شود.
- پس از پیاده‌سازی، CI، UI Evidence و Android Build باید روی یک SHA واحد موفق شوند.
- آزمون گوشی واقعی، اعلان واقعی و restart، Backup/Restore عملی، UX/accessibility و تأیید مالک همچنان گیت‌های جداگانه‌اند.
- PR #339 تا بسته‌شدن گیت‌های پذیرش OPEN / DRAFT / UNMERGED / hold باقی بماند. هیچ merge، tag یا انتشار عمومی انجام نشود.

**نتیجه بخش 71: CI/UI/ANDROID ALL SUCCESS ON a78896e / D-053 ROOT CAUSES RECONFIRMED / THREE-MODE IMPLEMENTATION STILL OPEN / NO WORKFLOW CANCELLED / PR #339 HOLD.**


## 72. ادامه ممیزی D-053 و تأیید Workflowهای Checkpoint — 2026-12-15

### SHAها و اجراهای دقیق
- HEAD شاخه `canonical-development` در زمان ممیزی: `515e7ba796c0cfef08cad3be76557595cddbe927`.
- این SHA، commit مستندات بخش 71 است؛ Source/Test تغییر نکرده است.
- CI run `49554761567`: SUCCESS؛ هر دو job یعنی `quality` و `simple-quality` موفق.
- UI Evidence run `49554761751`: SUCCESS؛ job `screenshots` موفق.
- Android Build run `49554761807`: SUCCESS؛ شش job موفق:
  - `android-build` — job `152578216408`
  - `simple-apk` — job `152578217117`
  - `android-smoke-recovery` — job `152586519161`
  - `release-readiness` — job `152591228433`
  - `release-draft` — job `152591727256`
  - `release-approval` — job `152593127180`
- هشت Artifact برای run اندروید ثبت شده و در زمان بررسی منقضی نشده بودند: debug APKs، smoke result، release approval، smoke/recovery evidence، release readiness، simple APK candidate، Android release candidates و release draft.
- آخرین inventory شاخه هیچ run فعال یا queued نشان نداد. هیچ Workflow لغو نشده است.
- PR #339: OPEN / DRAFT / UNMERGED؛ head = همین SHA؛ label `orchestrator:hold` حفظ شده است.

### ریشه‌یابی تکمیلی D-053 روی همین HEAD
- فرم Home برای ایجاد موضوع دارویی فقط `medicationIntervalHours` می‌گیرد و فاصله را بدون توجه به نوع برنامه اجباری می‌کند.
- `_createSubject` فقط نام، مقدار، واحد و فاصله را به `QuickCapture.capture` می‌فرستد.
- `QuickCapture.capture` پارامترهای `medicationScheduleMode` و `medicationDailyTimesMinutes` ندارد و برای موضوع دارویی interval مثبت را اجباری می‌کند. بنابراین نقص در لایه application هم هست، نه فقط UI.
- `AddTimelineFollowUp` از قبل می‌تواند dailyTimes و mode را روی رکورد فرزند حمل کند؛ این قابلیت، مسیر ایجاد موضوع ریشه را پوشش نمی‌دهد.
- `EditTimelineItem.update`، `RecordMedicationConsumption.updateConsumptionRecord` و `updatedAfterConsumption` هر کدام TimelineItem را دوباره می‌سازند. هر anchor جدید باید صریحاً از این مسیرها عبور کند.
- `TrackedSubjectDetail` هنگام تغییر برنامه، موعد را با `widget.clock()` محاسبه می‌کند؛ این زمان نباید anchor اولین مصرف واقعی تلقی شود.
- JSON هنوز v14 است. پشتیبان‌گیری snapshot و بازیابی از bytes همان repository استفاده می‌کنند؛ migration باید در مدل/JSON canonical باشد و نباید codec موازی ساخت.

### قرارداد پیاده‌سازی ثبت‌شده
- مقدار legacy یعنی `fixedInterval` باید رفتار شناور قبلی را حفظ کند؛ هرگز معنای آن بی‌صدا ثابت از اولین مصرف نشود.
- دو mode جدید و صریح برای fixed-from-first و floating-from-last اضافه شوند و `dailyTimes` حفظ شود.
- anchor nullable و مستقل از history روی رکورد فعال دارو ذخیره شود. اولین مصرف واقعی فقط در fixed-from-first آن را مقداردهی کند. ویرایش history anchor یا برنامه فعال را تغییر ندهد.
- در fixed cadence، موعد بعدی باید اولین slot آینده روی شبکه زمانی anchor باشد؛ مصرف دیرهنگام نباید شبکه را جابه‌جا کند. در floating، موعد بعدی = زمان واقعی آخرین مصرف + فاصله. در dailyTimes، ساعت‌های روزانه مستقل از دیر/زود مصرف باقی بمانند.
- اگر کاربر پس از وجود سوابق به fixed-from-first تغییر داد، anchor یک‌بار از قدیمی‌ترین زمان واقعیِ شناخته‌شده freeze شود؛ پس از آن از history قابل‌ویرایش دوباره استخراج نشود. بدون مصرف واقعی، anchor خالی بماند تا اولین ثبت واقعی.
- فرم ایجاد و ویرایش باید هر سه روش را در همان مسیرهای موجود عرضه کنند. ایجاد همچنان از Home → «موضوع جدید» → «یادآور دارو» باشد؛ دکمه مستقل Home اضافه نشود.
- `reminderAt` اعلان، `scheduledAt` موعد برنامه‌ریزی‌شده و `actualTakenAt` مصرف واقعی مستقل بمانند.

### ثبت در Issue و وضعیت کد
- ممیزی تکمیلی و قرارداد بالا در Issue #1460، comment `7738534794` ثبت شد.
- در این نوبت سورس/تست تغییر نکرده است. D-053 هنوز NOT IMPLEMENTED / NOT VERIFIED است.
- موفقیت runهای این بخش فقط وضعیت build/test موجود روی SHA `515e7ba...` را ثابت می‌کند؛ وجود قابلیت سه‌حالته را ثابت نمی‌کند.
- گیت گوشی واقعی، اعلان واقعی پس از restart، بازیابی عملی و تأیید UX مالک باز هستند.
- PR #339 تا بسته‌شدن گیت‌ها OPEN / DRAFT / UNMERGED / hold باقی بماند.

**نتیجه بخش 72: CHECKPOINT SHA CI/UI/ANDROID ALL SUCCESS / EXACT CREATE-BOUNDARY ROOT CAUSE CONFIRMED / IMPLEMENTATION STILL OPEN / NO WORKFLOW CANCELLED / PR #339 HOLD.**

## 73. تأیید نهایی Workflowهای Checkpoint و آماده‌سازی موج پیاده‌سازی D-053 — 2026-12-15

### وضعیت زنده و SHA دقیق
- شاخه canonical: `canonical-development`
- HEAD فعلی و PR #339: `c20b7f94a9b1c4eb82ee43a0ee4d85902cb330ff`
- commit `c20b7f9` فقط مستندات را تغییر داده است؛ هیچ فایل سورس یا تست در آن تغییر نکرده است.
- اجرای CI با شناسه `49565104896`: COMPLETED / SUCCESS؛ هر دو job یعنی `quality` و `simple-quality` موفق.
- اجرای UI Evidence با شناسه `49565104920`: COMPLETED / SUCCESS؛ job تصاویر/شواهد UI موفق.
- اجرای Android Build با شناسه `49565104847`: COMPLETED / SUCCESS؛ هر شش job موفق:
  - `android-build` — `152615045079`
  - `simple-apk` — `152615045981`
  - `android-smoke-recovery` — `152621646476`
  - `release-readiness` — `152624631966`
  - `release-draft` — `152624849307`
  - `release-approval` — `152625021826`
- هر دو Debug APK و هر دو Release Candidate ساخته، بررسی و بارگذاری شدند. smoke نصب هم‌زمان و بازیابی در emulator موفق است. readiness، release draft و approval/rollback evidence تولید شدند.
- هشت Artifact برای همین run ثبت شده‌اند و هنگام بررسی منقضی نشده بودند؛ از جمله APKها، candidateها، smoke/recovery، readiness، draft و approval evidence.
- اجرای Workflowهای این SHA در inventory بررسی‌شده کامل است؛ هیچ run فعال/queued از این سه Workflow باقی نمانده است. هیچ Workflow توسط این ادامه لغو نشده است.

### وضعیت PR و تصمیم انتشار
- PR #339: OPEN / DRAFT / UNMERGED.
- برچسب `orchestrator:hold` همچنان برقرار است.
- هیچ merge، tag یا انتشار عمومی انجام نشده است.
- موفقیت emulator و build به معنی پذیرش روی گوشی واقعی یا تأیید مالک نیست.

### ممیزی دقیق D-053 روی HEAD جاری
- Issue مرجع #1460 باز است؛ تصمیم سه روش تأیید شده، اما پیاده‌سازی همچنان NOT IMPLEMENTED / NOT VERIFIED است.
- مدل فعلی هنوز enumهای `fixedInterval` و `dailyTimes` را دارد؛ فیلد anchor مستقل وجود ندارد.
- `fixedInterval` در ثبت مصرف فعلی عملاً شناور است، چون موعد بعدی با زمان واقعی همان مصرف محاسبه می‌شود.
- فرم Home برای ایجاد دارو فقط interval می‌گیرد و آن را اجباری می‌کند؛ `QuickCapture.capture` نیز mode و daily-times را نمی‌پذیرد. اصلاح UI به‌تنهایی کافی نیست.
- فرم ویرایش فقط دو روش قدیمی را عرضه می‌کند.
- `EditTimelineItem`، `RecordMedicationConsumption` و JSON repository مدل را بازسازی می‌کنند؛ هر anchor تازه باید در همه این مسیرها حفظ شود.
- JSON repository روی schema v14 است. backup/restore از bytes همان repository استفاده می‌کند؛ migration باید در همان مسیر canonical باشد.
- رکورد فعال داروییِ فرزند، برنامه و تاریخچه را نگه می‌دارد؛ anchor ثابت باید روی همین رکورد ذخیره شود، نه فقط روی root subject.
- Scheduler همچنان فقط `reminderAt` را زمان‌بندی می‌کند و نباید مسئول محاسبه موعد دارو شود.

### تصمیم اجرایی برای موج بعدی
1. تغییر atomic در domain + application + create/edit UI + JSON migration + تمام reconstruction paths.
2. حفظ رفتار legacy `fixedInterval` به‌عنوان floating؛ افزودن دو mode صریح fixed-from-first و floating-from-last.
3. anchor مستقل و nullable روی رکورد فعال؛ اولین مصرف واقعی تنها نقطه ایجاد anchor در حالت fixed-from-first است.
4. ویرایش history نباید anchor یا برنامه فعال را تغییر دهد.
5. migration سازگار با schema v1-v14 و حفظ داده‌های backup/restore.
6. regression tests برای سه روش، اولین مصرف، تغییر mode، دیر/زود مصرف، daily-times، history edit، restart و normal/encrypted backup/restore.
7. حفظ مسیر Home → موضوع جدید → یادآور دارو؛ بدون دکمه، repository، scheduler یا مدل موازی.

### مرز ادعا
این checkpoint فقط سبز بودن CI/UI/Android و تولید evidence روی SHA `c20b7f94a9b1c4eb82ee43a0ee4d85902cb330ff` را ثابت می‌کند. D-053 هنوز پیاده‌سازی نشده و هیچ نتیجه‌ای برای تست‌های اختصاصی D-053 ادعا نمی‌شود. گیت گوشی واقعی، اعلان واقعی پس از restart، Backup/Restore عملی و UX/accessibility/owner acceptance همچنان جداگانه باز هستند.

**نتیجه بخش 73: CI + UI EVIDENCE + ANDROID BUILD SUCCESS ON c20b7f9 / NO ACTIVE RUNS / D-053 IMPLEMENTATION OPEN / PR #339 HOLD / NO MERGE OR PUBLIC RELEASE.**

## 74. تأیید نهایی اجرای Checkpoint مستنداتی 33564f82 — 2026-12-15

- اجرای CI با شناسه `49571942159`: COMPLETED / SUCCESS؛ هر دو job `quality` و `simple-quality` موفق.
- اجرای UI Evidence با شناسه `49571942286`: COMPLETED / SUCCESS.
- اجرای Android Build با شناسه `49571942323`: COMPLETED / SUCCESS؛ هر شش job موفق: `simple-apk`، `android-build`، `android-smoke-recovery`، `release-readiness`، `release-draft` و `release-approval`.
- هشت Artifact این اجرا موجود و در زمان بررسی منقضی‌نشده بودند: smoke result، release draft، release candidates، approval evidence، readiness، smoke/recovery evidence، simple APK candidate و debug APKs.
- همه این اجراها روی SHA دقیق `33564f82dc5d671efdf5781d8d82fd3d2bde74d2` انجام شدند. هیچ اجرای فعالی از این مجموعه باقی نماند و هیچ آزمایشی لغو نشد.
- این نتیجه فقط موفقیت CI/UI/Android و تولید Artifact را تأیید می‌کند؛ آزمون روی گوشی واقعی، اعلان واقعی بعد از restart و پذیرش نهایی مالک همچنان جداگانه لازم‌اند.
- D-053 همچنان NOT IMPLEMENTED / NOT VERIFIED است. بررسی کد تأیید کرد پیاده‌سازی فعلی فقط `fixedInterval` و `dailyTimes` دارد؛ QuickCapture هنوز interval را اجباری می‌کند و anchor مستقل در schema ذخیره نمی‌شود. در این نوبت هیچ تغییر سورس ثبت نشد؛ از ثبت patch ناقص که ممکن بود تاریخچه یا زمان‌بندی را خراب کند خودداری شد.
- PR #339 همچنان OPEN / DRAFT / UNMERGED / HOLD است؛ merge و انتشار عمومی انجام نشده‌اند.

**نتیجه بخش 74: ALL THREE VALIDATION WORKFLOWS SUCCESS ON 33564f82 / D-053 CODE CHANGE NOT YET COMMITTED / PR #339 HOLD.**


## 75. تکمیل اجرای Checkpoint روی SHA `35d94caaabb9503aace2c824be41ec3b277ccfa2` — 2026-12-15

- شاخه `canonical-development` و PR #339 هر دو روی SHA دقیق `35d94caaabb9503aace2c824be41ec3b277ccfa2` هستند.
- CI run `49585405119`: COMPLETED / SUCCESS؛ هر دو job `quality` و `simple-quality` و تمام stepهای گزارش‌شده موفق شدند.
- UI Evidence run `49585405099`: COMPLETED / SUCCESS؛ job `screenshots` و تمام stepهای گزارش‌شده موفق شدند.
- Android Build run `49585405143`: COMPLETED / SUCCESS؛ هر شش job موفق شدند: `simple-apk`، `android-build`، `android-smoke-recovery`، `release-readiness`، `release-draft` و `release-approval`.
- هشت Artifact Android، یک Artifact مربوط به UI و یک Artifact مربوط به CI برای همین SHA ثبت شدند؛ هنگام بررسی منقضی نشده بودند. Artifactهای APK و release candidate ساخته و بررسی شده‌اند؛ smoke/recovery emulator نیز موفق بوده است.
- همه stepهای گزارش‌شده در سه Workflow تکمیل و موفق‌اند. هیچ Workflow از این مجموعه لغو نشده است.
- بررسی مجدد شاخه، HEAD را همچنان `35d94caa...` نشان داد. PR #339 باز، Draft، Unmerged و دارای `orchestrator:hold` است.
- این commit فقط مستندات را تغییر داده است؛ هیچ تغییر سورس یا تست D-053 در آن وجود ندارد. D-053 همچنان NOT IMPLEMENTED / NOT VERIFIED است.
- موفقیت emulator و build جایگزین پذیرش گوشی واقعی، اعلان واقعی پس از restart، Backup/Restore عملی و تأیید UX/accessibility مالک نیست.
- هیچ merge، tag، GitHub Release یا انتشار عمومی انجام نشد.

**نتیجه بخش 75: CI + UI EVIDENCE + ANDROID BUILD SUCCESS ON 35d94caa / 10 ARTIFACTS AVAILABLE / D-053 IMPLEMENTATION OPEN / PR #339 HOLD / NO WORKFLOW CANCELLED.**


## 76. ادامه زنده — ممیزی سورس دقیق روی HEAD `35d94caaabb9503aace2c824be41ec3b277ccfa2` — 2026-12-15

- HEAD شاخه `canonical-development` و PR #339 در آخرین Checkpoint برابر `35d94caaabb9503aace2c824be41ec3b277ccfa2` است.
- اجرای exact-head قبلی روی همین SHA: CI `49585405119` SUCCESS (هر دو job quality و simple-quality)، UI Evidence `49585405099` SUCCESS، Android Build `49585405143` SUCCESS (هر شش job). ده Artifact شامل ۱ CI، ۱ UI و ۸ Android در زمان ممیزی موجود و منقضی‌نشده بودند.
- مقایسه commit `a78896e1616cfad37330236cc7fcc65e64d96387` تا `35d94caaabb9503aace2c824be41ec3b277ccfa2` نشان داد فقط سه سند `docs/AI_HANDOFF_CURRENT_FA.md`، `docs/CURRENT_STATE.md` و `docs/YADNEGAR_COMPLETION_CHECKPOINT.md` تغییر کرده‌اند؛ هیچ فایل سورس یا تستی در این بازه تغییر نکرده است. بنابراین source/test baseline همچنان `a78896e1616cfad37330236cc7fcc65e64d96387` است.
- بازخوانی مستقیم فایل‌های سورس روی ref دقیق `35d94caa` یافته‌های D-053 را دوباره تأیید کرد:
  1. `MedicationScheduleMode` فقط `fixedInterval` و `dailyTimes` دارد.
  2. `TimelineItem.medicationDueAfter(anchor)` در حالت `fixedInterval` برابر `anchor + medicationInterval` است؛ `RecordMedicationConsumption.updatedAfterConsumption` آن را با `takenAt` فراخوانی می‌کند، پس رفتار واقعی legacy شناور است.
  3. `QuickCapture.capture` هنوز `medicationInterval` مثبت را اجباری می‌کند و mode / daily-time list دریافت نمی‌کند.
  4. فرم ایجاد Home فقط interval را به QuickCapture می‌فرستد؛ فرم ویرایش هنوز دو روش قدیمی را دارد.
  5. مسیر ویرایش موضوع در `tracked_subject_detail.dart` هنگام تغییر برنامه، موعد را با `widget.clock()` دوباره محاسبه می‌کند؛ این برای fixed-from-first معتبر نیست.
  6. مدل فاقد anchor مستقل است و تمام مسیرهای بازسازی `TimelineItem`، ویرایش مصرف و persistence باید آن را حفظ کنند. Schema JSON هنوز v14 است.
- نتیجه مهندسی: اصلاح UI به‌تنهایی یا تغییر enum بدون migration و propagation، patch ناقص و پرخطر است. پیاده‌سازی باید در یک تغییر اتمیک روی مدل canonical، ثبت مصرف، QuickCapture، فرم‌های ایجاد/ویرایش، JSON migration، تمام reconstruction/copy paths و regression/backup/restore tests انجام شود. مقدار legacy `fixedInterval` باید شناور باقی بماند. `reminderAt` همچنان فقط زمان اعلان است و نباید جای `scheduledAt` یا `actualTakenAt` را بگیرد.
- در این نوبت هیچ سورس یا تستی تغییر نکرد؛ علت، جلوگیری از commit ناقص و حفظ یکپارچگی تاریخچه و برنامه دارو است. هیچ ادعای رفع D-053 یا PASS تست اختصاصی آن وجود ندارد.
- PR #339 همچنان OPEN / DRAFT / UNMERGED با `orchestrator:hold` است. گیت گوشی واقعی، اعلان واقعی پس از restart، Backup/Restore عملی و تأیید UX/accessibility مالک باز هستند. Merge، tag و انتشار عمومی انجام نشد.

**نتیجه بخش 76: EXACT-HEAD SOURCE AUDIT RECONFIRMED / SOURCE-TEST BASELINE a78896e / D-053 ROOT FIX STILL OPEN / NO WORKFLOW CANCELLED / PR #339 HOLD.**

## 77. اجرای یکپارچه D-053 و وضعیت اعتبارسنجی — HEAD کد `b26ce025bbda43005bb04b239343f132ebebcecd` — 2026-12-15

### پیاده‌سازی انجام‌شده
- D-053 در یک تغییر اتمیک روی مسیر canonical Timeline پیاده شد؛ مقایسه از Checkpoint قبلی `49b53a33d8e8aec199ac4441b8ed28352daeaeeb` تا HEAD کد، ۲۳ فایل را نشان می‌دهد.
- سه روش برنامه‌ریزی دارو اکنون پشتیبانی می‌شوند: فاصله ثابت از اولین مصرف واقعی، فاصله شناور از آخرین مصرف واقعی، و ساعت‌های مشخص روزانه.
- مقدار legacy یعنی `fixedInterval` عمداً با همان معنای قبلی حفظ شده و در عمل شناور از آخرین مصرف واقعی باقی می‌ماند؛ داده‌های قدیمی بی‌صدا به روش دیگری تبدیل نمی‌شوند.
- `medicationScheduleAnchorAt` فقط هنگام ثبت اولین مصرف واقعی یا هنگام انتخاب روش fixed-from-first با وجود تاریخچه واقعی، تثبیت می‌شود. زمان ایجاد موضوع و `reminderAt` هیچ‌وقت anchor محسوب نمی‌شوند.
- `scheduledAt`، `actualTakenAt` و `reminderAt` مستقل باقی مانده‌اند. برای روش‌های صریح جدید، موعد بعدی ذخیره‌شده پس از ویرایش برنامه معتبر است؛ مسیر legacy fixedInterval همچنان از آخرین مصرف واقعی محاسبه می‌شود.
- QuickCapture و فرم‌های ایجاد/ویرایش به سه روش متصل شدند؛ dailyTimes بدون interval پذیرفته می‌شود و زمان‌های تکراری/نامعتبر رد می‌شوند.
- JSON Schema به v15 ارتقا یافت؛ خواندن v14 و حفظ معنای fixedInterval قدیمی پوشش تست دارد. anchor در ذخیره‌سازی، snapshot عادی و Backup رمزگذاری‌شده حفظ می‌شود.
- هیچ مخزن دارویی، scheduler، repository یا entry point موازی ساخته نشد. سه workflow مربوط به CI/UI/Android روی `cancel-in-progress: false` تنظیم شدند تا اجرای فعال به‌علت commit بعدی لغو نشود.

### اعتبارسنجی دقیق
- HEAD کد: `b26ce025bbda43005bb04b239343f132ebebcecd`.
- CI run `49608554668`: COMPLETED / SUCCESS؛ Flutter Analyze بدون ایراد؛ ۴۲۷ تست Full موفق و صفر شکست؛ Simple quality هم موفق.
- UI Evidence run `49608554699`: COMPLETED / SUCCESS روی همان HEAD کد.
- Android Build run `49608554692`: در زمان ثبت این Checkpoint هنوز PENDING است؛ اجرای قبلی Android روی SHA `108bee8e24e78b456b1fe0b1b1f62470815340e6` همه jobها را با SUCCESS گذرانده، شامل ساخت APKهای Debug و Release Candidate، نصب هم‌زمان، بازیابی Full، Release Readiness، Release Draft و Approval evidence. این نتایج به‌عنوان نتیجه HEAD جدیدتر جا زده نمی‌شوند.
- CI قبلی روی SHAهای `f99f9f2c` و `108bee8e` دو شکستِ صرفاً ناسازگاری تست با Schema 15 و متن کارت خلاصه داشت؛ هر دو اصلاح شدند و CI دقیق HEAD `b26ce025` با ۴۲۷ تست موفق تأیید شد.
- یک Android run قدیمی در وضعیت PENDING با اجرای جدیدتر جایگزین شد؛ هیچ اجرای فعال متوقف/لغو نشد. workflowهای فعال تا تکمیل طبیعی ادامه یافتند.

### گیت انتشار و ادامه
- PR #339 همچنان OPEN / DRAFT / UNMERGED با برچسب `orchestrator:hold` است.
- Merge، tag، GitHub Release و انتشار عمومی انجام نشد.
- پذیرش روی گوشی واقعی، اعلان واقعی پس از restart، Backup/Restore عملی روی دستگاه و تأیید نهایی UX/accessibility مالک همچنان باز هستند؛ موفقیت emulator و CI جایگزین این گیت‌ها نیست.
- پس از شروع اجرای Android دقیق HEAD `b26ce025`، نتیجه همان run باید ثبت شود. اگر موفق شد، Checkpoint با run ID و artifactهای همان SHA تکمیل شود؛ در غیر این صورت خطای دقیق آن ریشه‌یابی شود.
- ادامه مسیر: «ادامه یادنگار کامل»

**نتیجه بخش 77: D-053 IMPLEMENTED / CI 427 PASS / UI EVIDENCE PASS ON b26ce025 / ANDROID EXACT-HEAD PENDING / PR #339 HOLD / NO MERGE OR RELEASE.**

## 78. شروع اعتبارسنجی Android روی HEAD دقیق — 2026-12-15

- Android Build run `49608554692` اکنون برای کد SHA `b26ce025bbda43005bb04b239343f132ebebcecd` در وضعیت IN_PROGRESS است.
- Jobهای `android-build` و `simple-apk` شروع شده‌اند؛ در آخرین بررسی هر دو در مرحله ساخت Debug APK بودند. نتیجه نهایی APK، Release Candidate، smoke/recovery و readiness هنوز ثبت نشده است.
- این run فعال است و نباید لغو یا با run دیگری جایگزین شود. workflow با `cancel-in-progress: false` تنظیم شده است.
- CI 427/427 و UI Evidence روی همین code SHA موفق‌اند. PR #339 همچنان OPEN / DRAFT / UNMERGED / HOLD است.
- پس از پایان run `49608554692`، Checkpoint را با نتیجه و Artifactهای دقیق آن تکمیل کن. تا آن زمان هیچ merge، tag یا انتشار انجام نشود.

**وضعیت فعلی: D-053 IMPLEMENTED / CI PASS / UI PASS / ANDROID EXACT-HEAD IN PROGRESS / RELEASE NO-GO.**

## 79. تکمیل اعتبارسنجی یکپارچه روی HEAD فعلی PR — 2026-12-15

### وضعیت دقیق کد و شاخه
- شاخه canonical: `canonical-development`
- HEAD کد D-053: `b26ce025bbda43005bb04b239343f132ebebcecd`
- HEAD فعلی PR پیش از این Checkpoint: `aa306582daccea0e8d90a8e62eb484b89b268d8b`
- مقایسه b26 تا aa306 دقیقاً دو commit مستنداتی و فقط سه فایل زیر را نشان داد؛ هیچ فایل سورس یا تست تغییر نکرد:
  - `docs/AI_HANDOFF_CURRENT_FA.md`
  - `docs/CURRENT_STATE.md`
  - `docs/YADNEGAR_COMPLETION_CHECKPOINT.md`

### سه Workflow روی یک HEAD واحد
همه سه Workflow روی SHA دقیق `aa306582daccea0e8d90a8e62eb484b89b268d8b` تکمیل و موفق شدند:
- CI run `49611544820`: COMPLETED / SUCCESS؛ Flutter Analyze: `No issues found`؛ Full tests: ۴۲۷ موفق؛ Simple quality هم موفق.
- UI Evidence run `49611544846`: COMPLETED / SUCCESS.
- Android Build run `49611544841`: COMPLETED / SUCCESS؛ هر شش Job موفق:
  1. `android-build`
  2. `simple-apk`
  3. `android-smoke-recovery`
  4. `release-readiness`
  5. `release-draft`
  6. `release-approval`
- هشت Artifact برای Android run ثبت شد: debug APKها، Simple candidate، release candidateهای هر دو flavor، smoke result، smoke/recovery evidence، readiness، release draft و approval/rollback evidence. در زمان ممیزی منقضی نشده بودند.
- شواهد smoke دقیقاً این موارد را PASS ثبت کردند: startup، recovery، حفظ storage marker، staging cleanup، نصب Simple، اجرای Simple و data isolation.
- در log شبیه‌ساز پیام‌های SwiftShader و دو خطای ColorBuffer پس از ثبت همه assertionهای موفق و هنگام خاموش‌شدن Emulator دیده شد؛ Job با SUCCESS بسته شد و smoke manifest تمام assertionها را PASS دارد. این پیام‌ها به‌عنوان شکست محصول گزارش نمی‌شوند، اما در شواهد خام باقی می‌مانند.

### تأیید مستقل اجرای کد
- Android run قبلی `49608554692` نیز روی SHA کد `b26ce025` با هر شش Job موفق تکمیل شده بود.
- اجرای دقیق HEAD فعلی `aa306` همان موفقیت را تکرار کرد؛ چون اختلاف b26 تا aa306 صرفاً مستنداتی است، هیچ تغییر سورس/تست میان دو اجرا وارد نشده است.
- اجرای CI/UI/Android روی HEAD فعلی در آخرین inventory بررسی‌شده هیچ run فعال یا queued باقی نگذاشت.

### کنترل عدم توقف آزمایش‌ها
- workflow مربوط به Android دارای concurrency group و `cancel-in-progress: false` است.
- اجرای `49611275949` با وضعیت PENDING/queued پیش از شروع هر Job، با ورود اجرای جدیدتر در همان گروه کنار گذاشته شد؛ فهرست Jobs آن خالی است. اجرای فعال `49608554692` لغو نشد و به SUCCESS رسید. هیچ اجرای در حال اجرا توسط این ادامه لغو نشده است.
- پس از پایان تمام Workflowهای HEAD فعلی، این Checkpoint ثبت می‌شود؛ هر Workflow جدید ناشی از commit مستنداتی نیز باید تا پایان طبیعی اجرا شود.

### وضعیت Issueها، انتشار و گیت‌های باقی‌مانده
- Issue #1460 با comment `7745486840` به‌روزرسانی شد: D-053 IMPLEMENTED و شواهد exact-head ثبت شدند؛ Issue تا پذیرش دستگاه واقعی و مالک OPEN می‌ماند.
- Issue #185 برای امضای تولیدی همچنان OPEN و Human Escalation است. workflow امضای تولیدی چهار Secret لازم را می‌خواند: `YADNEGAR_KEYSTORE_B64`، `YADNEGAR_STORE_PASSWORD`، `YADNEGAR_KEY_ALIAS`، `YADNEGAR_KEY_PASSWORD`. هیچ Secret یا keystore در چت/مخزن درخواست یا ثبت نشده است؛ مالک باید آن‌ها را فقط در GitHub Secrets یا محیط امن تأییدشده provision کند.
- خروجی Readiness و Approval صریحاً `production_signing=blocked`، `approval_state=blocked-production-signing` و `release_status=candidate-ready-production-release-blocked` را گزارش می‌کنند. موفقیت Job مربوط به approval فقط تولید evidence مسدودشده را نشان می‌دهد، نه تأیید انتشار.
- PR #339: OPEN / DRAFT / UNMERGED / `orchestrator:hold`. mergeability در بررسی آخر clean بود، اما این موضوع گیت‌های محصول و امضا را برطرف نمی‌کند.
- هیچ merge، tag، GitHub Release یا انتشار عمومی انجام نشد.
- گیت‌های باز: پذیرش روی گوشی واقعی، اعلان واقعی پس از restart، Backup/Restore عملی روی دستگاه، تأیید نهایی UX/accessibility مالک، و provision امن کلید امضای تولیدی.

**نتیجه بخش 79: D-053 IMPLEMENTED / CI 427 PASS + UI PASS + ANDROID ALL 6 JOBS PASS ON aa306 / 8 ARTIFACTS / NO ACTIVE WORKFLOW CANCELLED / PRODUCTION SIGNING BLOCKED / PR #339 HOLD / NO MERGE OR RELEASE.**


## 80. تکمیل D-053 و اعتبارسنجی دقیق HEAD — 2026-12-15

### وضعیت مخزن و نسخه
- مخزن: `mobinpda-lab/YadNegar`
- شاخه canonical: `canonical-development`
- PR رسمی: #339 → `main`
- HEAD دقیق پیش از ثبت این بخش: `40fef89c8bb34882a70e5ed05ff6948382c8c0cc`
- کد D-053 در `b26ce025bbda43005bb04b239343f132ebebcecd` پیاده‌سازی شده؛ مقایسه b26 تا HEAD فعلی دقیقاً سه Commit و فقط سه فایل مستنداتی را نشان می‌دهد: `docs/AI_HANDOFF_CURRENT_FA.md`، `docs/CURRENT_STATE.md` و همین Checkpoint. هیچ تغییر سورس/تست در این فاصله وارد نشده است.
- Main همچنان روی `bc97f20525d56dfadd5bb17914b728c11d3fdc30` است و تغییر نکرده است.

### اعتبارسنجی سه‌گانه روی یک SHA واحد
هر سه Workflow روی SHA دقیق `40fef89c8bb34882a70e5ed05ff6948382c8c0cc` تکمیل شدند:
- CI run `49616718983`: SUCCESS؛ Flutter Analyze بدون خطا؛ **۴۲۷ تست موفق**؛ Simple quality نیز موفق؛ dependency/security scan موفق و فایل OSV بدون یافته ثبت‌شده.
- UI Evidence run `49616719219`: SUCCESS؛ Job تصاویر تکمیل شد؛ Artifact `16917035683` با حجم 822,315 بایت.
- Android Build run `49616719174`: SUCCESS؛ هر شش Job موفق:
  1. `android-build`
  2. `simple-apk`
  3. `android-smoke-recovery`
  4. `release-readiness`
  5. `release-draft`
  6. `release-approval`

### شواهد نصب و بازیابی Emulator
Artifactهای Android روی همین SHA شامل APKهای Debug، Release Candidateها، Smoke Result، Smoke/Recovery Evidence، Readiness، Release Draft و Approval/Rollback هستند.
- Full و Simple کنار هم نصب و اعتبارسنجی شدند؛ جداسازی داده Simple تأیید شد.
- نتیجه Smoke: `startup=passed`، `recovery=passed`، `storage_marker=preserved`، `staging_cleanup=passed)، `simple_install=passed`، `simple_launch=passed)، `data_isolation=passed`.
- آزمون Simple در Emulator عملیات ایجاد و مشاهده Entry، راه‌اندازی مجدد فرایند، ماندگاری داده، تغییر نام و حذف Event را نیز PASS ثبت کرد.
- پس از موفقیت assertionها، هنگام خاموش‌شدن Emulator پیام‌های SwiftShader و خطاهای ColorBuffer دیده شدند؛ Job و Manifest با SUCCESS بسته شدند. این پیام‌های خام حفظ می‌شوند و به‌عنوان PASS فیزیکی دستگاه تعبیر نمی‌شوند.
- اسکن dependency در Artifact مربوطه فایل OSV با `results: []` ثبت کرده است.

### مشخصات Candidate
- نسخه: `0.1.0+1`
- Full application ID: `com.mobinpda.lab.yadnegar`
- Simple application ID: `com.mobinpda.lab.yadnegar.simple`
- Full APK SHA-256: `bade5bb57d8050f1b5ae5278f018890392243ddc879b9e7790d75a9fc1d7fe72`
- Simple APK SHA-256: `fa97335a13e06ca01ab708ad1c74e239944c641f15342604634a27fecd6091dd`
- هر دو Candidate در حالت Release build شده‌اند، اما با Debug key امضا شده‌اند؛ production-signed نیستند.

### وضعیت تصمیم D-053
Issue #1460 و comment `7745486840` پیاده‌سازی End-to-End سه روش را ثبت می‌کنند:
- ساعت‌های روزانه قابل تنظیم؛
- فاصله ثابت از اولین مصرف واقعی با anchor مستقل و پایدار؛
- فاصله شناور از آخرین مصرف واقعی.
Legacy `fixedInterval` رفتار شناور قبلی خود را حفظ می‌کند. مسیر QuickCapture، فرم ایجاد/ویرایش، مدل canonical، migration به JSON Schema v15، مسیرهای بازسازی داده و Backup/Restore به‌روزرسانی شده‌اند. زمان‌های `scheduledAt`، `actualTakenAt` و `reminderAt` مستقل باقی مانده‌اند.
**D-053: IMPLEMENTED؛ CI/UI/Android روی SHA واحد PASS.** Issue #1460 تا پذیرش گوشی واقعی و تأیید مالک باز می‌ماند.

### اصلاح وضعیت گیت‌های بتا و موارد باز
- تصمیم D-051 و Issue #1448 مشخص می‌کنند امضای تولیدی، انتشار فروشگاهی/عمومی، Tag و GitHub Release فعلاً شرط پایان بتای شخصی نیستند؛ APK Debug-signed برای نصب شخصی پذیرفته است. بنابراین Issue #185 فقط برای انتشار تولیدی آینده Deferred است و نباید به‌عنوان مانع فنی بتای شخصی گزارش شود.
- با این حال، موفقیت Emulator جایگزین پذیرش گوشی واقعی نیست. موارد باز بتا: نصب و استفاده واقعی روی گوشی مالک، دریافت/لغو اعلان واقعی و رفتار پس از Restart، Backup/Restore عملی روی دستگاه، بازبینی UX/RTL/دسترس‌پذیری توسط مالک و حداقل ۷ روز استفاده آزمایشی مطابق Issue #1448.
- D-052 نیز باید جداگانه پیگیری شود: نمایش هر مصرف واقعی به‌عنوان رخداد مستقل و قابل ویرایش در Timeline، بدون آسیب به رخدادهای دیگر یا برنامه فعال. آخرین ثبت Issue #1401 در 2026-12-14 این پیاده‌سازی را هنوز Pending اعلام کرده بود؛ تست سبز D-053 به معنی تکمیل D-052 نیست.
- Issue #1401 همچنان باز است و بازخوردهای فیزیکی/UX آن نباید صرفاً با موفقیت CI بسته‌شده تلقی شوند.
- PR #339 همچنان OPEN / DRAFT / UNMERGED با برچسب `orchestrator:hold` است. هیچ Merge، Tag، GitHub Release یا انتشار انجام نشده است. مجوز کلی مالک برای اقدام، گیت‌های محصول و پذیرش واقعی را حذف نمی‌کند.

### آزمایش‌های در جریان و ادامه کار
- در زمان ممیزی، سه Workflow دقیق HEAD با وضعیت COMPLETED / SUCCESS بودند و اجرای فعال/درصفی برای همین SHA در inventory وجود نداشت.
- هیچ اجرای فعال لغو نشد.
- این Checkpoint باید پس از ثبت روی HEAD جدید دوباره از GitHub بررسی شود؛ اگر commit مستنداتی Workflow تازه‌ای ایجاد کرد، آن اجراها باید تا پایان طبیعی حفظ شوند.
- گام بعدی محصولی: ادامه D-052 و گیت‌های واقعی Issue #1448، بدون ساخت شاخه/PR موازی، بدون تغییر Simple و بدون تکرار آزمون‌های موفق D-053 مگر آنکه تغییر سورس مرتبط، SHA جدید یا ریسک مشخصی آن را لازم کند.

**نتیجه بخش 80: D-053 IMPLEMENTED / CI 427 PASS / UI PASS / ANDROID ALL 6 JOBS PASS ON 40fef89 / PERSONAL BETA STILL REQUIRES REAL-DEVICE + OWNER ACCEPTANCE / PR #339 HOLD / NO MERGE OR RELEASE.**


## Checkpoint 81 — 1405/09/24 — medication edit validation and exact-SHA evidence

### Canonical source/test candidate
- Source/test SHA: `99f68333b29e1e1daeee7f22cea06c619cafba25`.
- PR #339 remains OPEN / DRAFT / UNMERGED, base `main`, label `orchestrator:hold`.
- Checkpoint-only commit follows this SHA; it does not change application code or tests. The evidence below is tied to the exact source/test SHA above.

### Root-cause fix
- Older CI candidates `f69ace24` and `e80290e` failed the same two newly added edit tests: invalid medication amount and blank medication unit were accepted on a child medication reminder. The failing run reported 427 passed / 2 failed.
- Root cause: `EditTimelineItem` validated medication fields only when the item was a medication root (`TrackedSubjectType.medicationReminder`). An explicit medication edit on a child reminder bypassed validation and reached `repository.upsert`.
- Fixed in `99f68333b29e1e1daeee7f22cea06c619cafba25`: shared validation now covers explicit child medication edits as well as medication roots; name/unit must be non-empty, amount finite and positive, configured interval/times valid. Validation happens before persistence. Legacy incomplete details remain editable when medication fields are not being replaced.

### Exact-SHA validation evidence for `99f6833`
- UI Evidence run [49635481640](https://github.com/mobinpda-lab/YadNegar/actions/runs/49635481640): SUCCESS.
- CI run [49635481601](https://github.com/mobinpda-lab/YadNegar/actions/runs/49635481601): SUCCESS. Full app: 429 tests passed; Simple app: 38 tests passed; both analysis jobs report no issues; dependency scan and credential-leakage guard succeeded.
- Android Build run [49635481608](https://github.com/mobinpda-lab/YadNegar/actions/runs/49635481608): APK build and smoke jobs succeeded. Full and Simple debug APKs built; Persian launcher labels verified; both release-mode candidates built; manifest and SHA-256 evidence emitted. Emulator smoke verified startup, recovery, storage marker preservation, staging cleanup, Simple install/launch, data isolation, process relaunch, and Simple event create/list/rename/delete.
- The Android `release-readiness` job (run job `152883531633`) was QUEUED when this checkpoint was written. Do not mark the overall Android workflow or release-readiness as complete until that job and any dependent draft/approval jobs finish.
- Artifacts from run 49635481608: `yadnegar-debug-apks`, `yadnegar-android-release-candidates`, `yadnegar-smoke-result`, and `yadnegar-android-smoke-recovery-evidence`.
- Older pre-fix CI attempt 3 on `e80290e` reproduced the same two failures (427 passed / 2 failed). It is historical evidence only, not a result for the fixed SHA. Android Build on `f69ace2` passed, but that is also a prior SHA and is not substituted for current-SHA evidence.

### Remaining product defect D-052 — not implemented yet
- Consumption history is still embedded in a medication reminder's `medicationConsumptionHistory`; the UI flattens these records into pseudo timeline cards, and editing writes back into the parent record list. They are not independent TimelineItems.
- Next implementation must make each actual dose a first-class Timeline event using the existing Timeline repository (no second store/engine), keep the active medication schedule separate, make record/edit atomic where required, migrate legacy embedded history idempotently without losing or duplicating doses, and cover backup/restore plus sibling/schedule isolation tests.

### Release and continuity guard
- No merge, tag, publication, or release performed. PR #339 remains draft/held.
- Release-mode candidates are explicitly debug-key signed and not production-signed; this is acceptable for the approved personal-beta path and is not itself a personal-beta blocker. Physical-device checks, real notification/restart behavior, backup/restore validation, and owner/personal-use acceptance remain separate gates.
- Do not cancel or replace the queued `release-readiness` job. Resume from its result, then continue D-052 without creating duplicate storage or timeline mechanisms.


## Checkpoint 82 — 1405/09/24 — exact-SHA Android and release-evidence completion

This entry supersedes the queued `release-readiness` note in Checkpoint 81.

### Final evidence for source/test SHA `99f68333b29e1e1daeee7f22cea06c619cafba25`
- UI Evidence run [49635481640](https://github.com/mobinpda-lab/YadNegar/actions/runs/49635481640): SUCCESS.
- CI run [49635481601](https://github.com/mobinpda-lab/YadNegar/actions/runs/49635481601): SUCCESS — Full 429/429 tests, Simple 38/38 tests, analysis clean, dependency scan and credential-leakage guard successful.
- Android Build run [49635481608](https://github.com/mobinpda-lab/YadNegar/actions/runs/49635481608): COMPLETED / SUCCESS — all six jobs passed: `simple-apk`, `android-build`, `android-smoke-recovery`, `release-readiness`, `release-draft`, and `release-approval`.
- Smoke/recovery evidence passed: startup, process relaunch, storage marker preserved, staging cleanup, Simple install and launch, data isolation, Simple UI create/list/rename/delete.
- Release readiness verified the exact source SHA, version, application IDs, APK SHA-256 values, sizes, and smoke markers. Release draft generated deterministic version/notes evidence. Release approval evidence verified proposed tag `v0.1.0` is available.
- Important distinction: the release-approval job completed successfully as an evidence-generation check, but its output says `approval_state=blocked-production-signing`, `production_signing=blocked`, `rollback_state=pre-release-no-mutation`, and `mutation_performed=none`. No tag, GitHub Release, store publication, signing mutation, or ref mutation occurred.
- Artifacts available from run 49635481608: `yadnegar-debug-apks`, `yadnegar-android-release-candidates`, `yadnegar-smoke-result`, `yadnegar-android-smoke-recovery-evidence`, `yadnegar-release-readiness`, `yadnegar-release-draft`, and `yadnegar-release-approval`.

### Release / beta decision
- Production release remains blocked because the release-mode APKs use the debug signing configuration and no verified production rollback target exists. This does not by itself block the previously approved personal-beta path; the personal beta can use the debug-signed APKs.
- Physical-device acceptance, real notification/restart behavior, backup/restore validation, and the owner's personal-use/acceptance period remain separate product gates. Do not equate emulator smoke success with owner acceptance.
- PR #339 remains OPEN / DRAFT / UNMERGED, base `main`, label `orchestrator:hold`. No merge, tag, publication, or release was performed.

### Next product work
- D-052 remains the next architectural priority. Consumption history is still nested in a medication reminder rather than represented as independent TimelineItems. Implement first-class dose events using the existing Timeline repository; migrate legacy records idempotently; keep active schedule state separate; preserve sibling events; test edit isolation, process restart, and backup/restore. Do not create a second timeline or medication-history store.
- Source/test SHA remains `99f6833`; subsequent commits `84d7101` and this checkpoint commit are documentation-only and use `[skip ci]` to preserve the completed exact-SHA evidence without replacing queued/in-progress workflows.


## Checkpoint 84 — 2026-12-15 — exact-SHA validation and D-052 scope reconciliation

**Source/test SHA:** 99f68333b29e1e1daeee7f22cea06c619cafba25  
**PR #339:** OPEN / DRAFT / UNMERGED / orchestrator:hold  
**Canonical branch:** canonical-development

### Exact-SHA evidence
- CI 49635481601: SUCCESS — 429 Full tests and 38 Simple tests passed; analysis clean; dependency scan and credential guard passed.
- UI Evidence 49635481640: SUCCESS.
- Android Build 49635481608: SUCCESS — all six jobs passed, including APK build, Persian label verification, emulator smoke/recovery, release readiness, release draft and release approval evidence.
- Full APK launcher label «یادنگار» and Simple APK label «یادنگار نسخه ساده» were verified for Debug and Release candidates. Application IDs remain distinct.
- Release approval output explicitly blocks production release: production_signing=blocked, approval_state=blocked-production-signing, release_status=candidate-ready-production-release-blocked. No tag or release was created.

### Medication validation root cause
Older candidates f69ace24 and e80290e failed two boundary tests because explicit edits to child medication reminders bypassed validation. The validation guard had only covered medication root subjects. Commit 99f6833 applies the shared validation to explicit child medication edits before persistence. Current exact-SHA CI passes all 429 Full tests.

### D-052 scope — important correction
Owner-approved Issue #1401 requires every actual consumption to appear as its own chronological, editable event at the same level as ordinary follow-ups. Current source does this in the subject timeline: each MedicationConsumptionRecord is a separately keyed card, sorted by its actual occurrence time, and its edit action targets the stable record ID. The underlying data remains the existing nested record within the canonical Timeline store. Do not create a new persisted TimelineItem type, duplicate repository, or second scheduler unless Mobin explicitly approves that separate data-model change. Preserve scheduledAt, actualTakenAt and reminderAt semantics, sibling history and active schedule. Remaining D-052 work: redesign shared subject/follow-up create/edit forms, responsive paired date/time controls, and consistent planned-time/reminder grouping.

### Documentation and governance
- Acceptance Matrix duplicate A-29 corrected: Home bottom navigation inset is A-33; A-29 remains D-053. A-30…A-32 updated and A-34 added for Persian Android launcher labels.
- PR #339 remains OPEN / DRAFT / UNMERGED / orchestrator:hold; no merge, tag, release or publication.
- Physical-device install/use, actual notification delivery/cancel/restart, practical encrypted backup/restore, UX/accessibility and owner acceptance remain open. Issue #19 and DEF-014 remain open. Production signing is required before public release.
- All exact-head workflows completed naturally; no in-progress run was cancelled.


## Checkpoint 85 — 1405/09/25 — exact-head workflow reconciliation and safe continuation

**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**Official integration PR:** #339 → `main`  
**Documentation head audited:** `068c32adf9a70d5bfd4d4dee50d3b5e5e800bf7b`  
**Latest source/test SHA recorded:** `83d612c5b371b53bddf2441a575b20f807ccd7d8`

### Latest GitHub Actions reconciliation
The three latest workflow runs associated with the documentation head completed naturally and successfully:
- CI: [49623645450](https://github.com/mobinpda-lab/YadNegar/actions/runs/49623645450) — both `quality` and `simple-quality` jobs COMPLETED / SUCCESS.
- UI Evidence: [49623645180](https://github.com/mobinpda-lab/YadNegar/actions/runs/49623645180) — `screenshots` COMPLETED / SUCCESS.
- Android Build: [49623645175](https://github.com/mobinpda-lab/YadNegar/actions/runs/49623645175) — all six jobs COMPLETED / SUCCESS: `android-build`, `simple-apk`, `android-smoke-recovery`, `release-readiness`, `release-draft`, `release-approval`.

The exact source/test SHA `83d612c5b371b53bddf2441a575b20f807ccd7d8` was previously validated by CI (427 Full + 38 Simple tests), UI Evidence and all six Android Build jobs (runs 49620494691, 49620494744, 49620494707). The later `068c32a` handoff commit is documentation-only; do not describe it as a new application-code change.

### Preserved product and architecture decisions
- D-053 remains implemented: daily wall-clock times, fixed interval anchored to first actual consumption, and floating interval anchored to latest actual consumption. Legacy `fixedInterval` retains its floating behavior.
- Keep `scheduledAt`, `actualTakenAt` and `reminderAt` independent. Never infer actual consumption from a planned reminder.
- D-052 scope is the reconciled Checkpoint 84 scope: individual consumption records are separately keyed, chronological and editable cards in the subject Timeline, while persisted in the existing canonical Timeline store. Do not introduce a second repository, persisted TimelineItem type, history store or scheduler without a separately approved data-model decision.
- Remaining D-052 work is shared subject/follow-up create/edit form UX, responsive paired date/time controls, and consistent planned-time/reminder grouping.
- Full and Simple remain separate in app identity, data and scope. No Simple source/test changes are authorized by this continuation.

### Remaining beta/release gates
1. Physical-device acceptance of Full, including real notification delivery/cancel and behavior after app/device restart.
2. Practical encrypted backup/restore and verification that failed restore preserves existing data.
3. Owner UX/RTL/accessibility acceptance, including narrow screens and light/dark states.
4. Personal-use beta acceptance period and owner sign-off under Issue #1448.
5. Issue #19 required-check/branch-protection governance and DEF-014 noncanonical branch audit remain open.
6. Production signing is deferred for personal beta; any public/production release remains blocked until its separate signing and release requirements are met.

### Execution safety and governance
- No active run from this latest validation set remained in progress at the audit; no workflow was cancelled.
- Preserve `cancel-in-progress: false`; never cancel or supersede an active Actions run.
- Before any new source commit, inspect current Actions and avoid changing the source SHA while relevant runs are active.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. General owner permission to take necessary actions does not waive unresolved physical-device, data-integrity, beta-acceptance or governance gates. Do not merge or publish while those gates remain unresolved.
- No merge, tag, GitHub Release or public publication was performed in this continuation.

**Current result:** automated exact-head validation is green; D-052 UX work and real-device/owner beta acceptance remain open. Continue only on `canonical-development` through PR #339.


## Checkpoint 86 — 1405/09/25 — responsive editor root-cause closure and exact-SHA validation

**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**Official PR:** #339 → `main`  
**PR state at audit:** OPEN / DRAFT / UNMERGED / `orchestrator:hold`  
**Latest PR documentation HEAD before this checkpoint:** `b47214eabda61e7421dc0f50f20b12f6f28a597f`  
**Latest validated source/test SHA:** `df3808f3e1f715c23b1633aaf2ac97cf2a95baa3`

### 1. Root-cause resolution: responsive date/time editor
- Intermediate source SHA `b1da77e77baf2d7e24b8eabbc9d542867fde611f` failed CI and UI Evidence.
- UI failure root cause: the shared date/time fields used a Row with cross-axis stretch and forced infinite button width in the unbounded-height Add Follow-up bottom-sheet layout.
- Successor fix `df3808f`: side-by-side layout only when constraints have bounded width and width >= 340dp; remove forced infinite width and vertical stretch; use safe intrinsic vertical fallback for narrow/unbounded constraints.
- The shared component is used by both Follow-up Editor and Subject Edit. The wide-layout widget test runs once outside the Light/Dark loop; narrow RTL tests remain.
- The earlier failure remains historical evidence and is not deleted or relabelled.

### 2. Exact source-SHA validation
All three required workflows completed successfully on exact source/test SHA `df3808f3e1f715c23b1633aaf2ac97cf2a95baa3`:
- CI [49644024557](https://github.com/mobinpda-lab/YadNegar/actions/runs/49644024557): SUCCESS; both `quality` and `simple-quality` jobs passed.
- UI Evidence [49644024492](https://github.com/mobinpda-lab/YadNegar/actions/runs/49644024492): SUCCESS; `screenshots` job passed.
- Android Build [49644024510](https://github.com/mobinpda-lab/YadNegar/actions/runs/49644024510): SUCCESS; all six jobs passed: `android-build`, `simple-apk`, `android-smoke-recovery`, `release-readiness`, `release-draft`, `release-approval`.
- Android artifacts were present for Full/Simple APK candidates, smoke/recovery, readiness, release draft and approval evidence.
- This is automated and emulator evidence, not physical-device acceptance. Do not claim real notification/restart or practical backup/restore acceptance from these runs.

### 3. Recovery escalations reconciled
The following historical recovery issues were updated with resolution evidence and closed:
- #1465 — UI Evidence failure on intermediate `b1da77e`; resolved by the constraint-safe successor `df3808f` and exact-SHA UI/CI/Android success.
- #1466 — CI failure on intermediate `b1da77e`; resolved by `df3808f` and exact-SHA CI/Android success.
- #1464 — CI failure on `e80290e`; medication child-edit validation was fixed in `99f6833`; exact-SHA CI passed 429 Full + 38 Simple tests, with UI and Android success.
Historical failures remain preserved in Actions and issue timelines; closure records resolution, not deletion of failures.

### 4. Product scope / anti-duplication
- D-052 independent medication consumption cards, stable-ID edit, sibling/schedule preservation and final-confirmation timestamp capture were already implemented and automated-verified on source SHA `40fef89`; do not recreate their model, repository or editor.
- Responsive paired date/time layout is now automated-verified on `df3808f`.
- Still open under D-052: broader shared subject/follow-up form hierarchy and coherent planned-time/reminder grouping, cross-screen visual consistency, plus physical-device/owner acceptance.
- `scheduledAt`, `actualTakenAt` and `reminderAt` remain distinct. No new store, scheduler or TimelineItem type is authorized.
- A-35 now tracks the responsive shared-editor acceptance; it is PARTIAL because the layout passes but broader form/grouping and device gates remain.
- Issue #1457 approves P1–P4 priorities. A-36 now records the feature as APPROVED / IMPLEMENTATION NOT YET VERIFIED. No implementation is claimed. Next work requires a full audit of the canonical TimelineItem model, JSON persistence, backup/restore, edit forms, filters and theme tokens before any source change. Default P3, legacy fallback and semantic independence must be preserved. Full only; Simple remains isolated.

### 5. Workflow safety and governance
- No active run from the audited source SHA remained in progress; none was cancelled.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge, tag, release or publication.
- Production signing and public release remain blocked/deferred under existing owner decisions. Personal-beta acceptance still requires physical-device scenarios, real notification/cancel/restart, practical encrypted backup/restore, owner UX/accessibility sign-off and the seven-day use criterion in Issue #1448.
- Issue #19 Required Checks and DEF-014 branch provenance audit remain open.
- Documentation updates use `[skip ci]`; do not replace exact-source evidence with documentation-only runs.

**Current result:** responsive editor root cause resolved and exact-SHA automated gates green; D-052 remaining UX work, P1–P4 implementation and real-device/owner acceptance remain open.


## Checkpoint 87 — 2026-12-16 — shared reminder controls and launcher identity exact-head validation

**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**Official integration PR:** #339 → `main`  
**Candidate source/test SHA:** `a233738667f6af62df5a15dd2cef2ddaff6f9b74`  
**PR state at checkpoint:** OPEN / DRAFT / UNMERGED / `orchestrator:hold`

### 1. Recent implementation audit
- Compared the canonical branch from the previously validated responsive-editor source SHA `df3808f3e1f715c23b1633aaf2ac97cf2a95baa3` to the current candidate. Eight commits are ahead; application changes are limited to the shared Full subject/follow-up date-time and reminder editor work, plus documentation/test updates.
- `TimelineReminderFieldGroup` now centralizes the reminder section's display, pick, clear and recurrence controls for both Full editors. It does not merge reminder semantics with next-action or medication planned/actual times.
- The first shared-widget implementation passed its local widget assertions but its section key was forwarded incorrectly: the key belonged to the wrapper rather than the nested `TimelineEditorSection`. Commit `a233738` introduces an explicit `sectionKey`, passes it to the section, updates both editor call sites and adds an assertion for the nested section key. This is a focused root-cause correction, not a duplicated UI implementation.
- The shared reminder widget test covers displayed value, pick/clear actions, recurrence control and section identity. Current exact-head CI is required before this change is accepted.

### 2. Current exact-head Actions — do not infer completion
All IDs below target candidate SHA `a233738667f6af62df5a15dd2cef2ddaff6f9b74` through PR #339:
- UI Evidence #49651107520: COMPLETED / SUCCESS.
- CI #49651107475: IN PROGRESS at last read. `simple-quality` completed SUCCESS; `quality` was in Analyze after dependency scan. Full tests and remaining quality steps were not yet verified.
- Android Build #49651107543: IN PROGRESS at last read. Both APK jobs had resolved dependencies and were building debug APKs; label verification, release candidates and remaining jobs were not yet verified.
- No active run was cancelled, replaced or intentionally superseded. Keep `cancel-in-progress: false`; do not commit application source while these exact-head checks are running. Re-read all three runs and update this checkpoint after natural completion.

### 3. Persian launcher identity — source/config audit
- `android/app/build.gradle.kts` sets Full flavor `applicationId=com.mobinpda.lab.yadnegar` and `appLabel=یادنگار`.
- Simple flavor remains separate: `applicationId=com.mobinpda.lab.yadnegar.simple`, `appLabel=یادنگار نسخه ساده`.
- `AndroidManifest.xml` uses the flavor placeholder `${appLabel}` for the installed application label.
- Android Build workflow explicitly checks the Full APK label `یادنگار` and Simple label `یادنگار نسخه ساده`, alongside both application IDs, for Debug APKs and Release candidates. The current source/config is correct by inspection; current-SHA artifact verification is PENDING until run #49651107543 completes.
- Do not change application IDs, data directories or package identity to rename the launcher shortcut.

### 4. Governance and remaining gates
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge, tag, GitHub Release or publication occurred.
- Permission for broad corrective work does not close outstanding beta/release gates. Physical-device notification/restart, practical encrypted backup/restore, UX/accessibility and owner acceptance, Issue #19 required checks, DEF-014 branch provenance audit and production signing for public release remain open as previously recorded.
- Keep Full and Simple identities/data/scope separate. No parallel reminder store, scheduler, TimelineItem type or data model was introduced by this work.

**Checkpoint status:** source correction committed; exact-head UI passed; exact-head CI and Android still running at checkpoint time. No claim of full validation until both finish successfully on this SHA.


## Checkpoint 88 — 2026-12-16 — continuation audit; preserve active exact-head workflows

**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**Official PR:** #339 → `main`  
**Current branch / PR HEAD:** `e18d1871e294b507385e8817eb27af851401ad1e` (documentation-only checkpoint commit)  
**Application source/test SHA under validation:** `a233738667f6af62df5a15dd2cef2ddaff6f9b74`

### 1. Re-audit findings
- Re-read the shared editor widget, both Full editor call sites and its widget test. The `sectionKey` fix is consistently wired: both callers pass a dedicated key; the reusable widget applies it to the nested `TimelineEditorSection`; the test asserts that section key exists and exercises display, pick, clear and recurrence controls.
- The extra class-closing brace before `TimelineReminderFieldGroup` is the normal closure of the preceding widget class; no structural syntax defect was identified in the inspected range.
- The Full and Simple launcher identity configuration remains separate. Full: `com.mobinpda.lab.yadnegar` / `یادنگار`; Simple: `com.mobinpda.lab.yadnegar.simple` / `یادنگار نسخه ساده`. Workflow source contains explicit label and application-ID assertions for both Debug APKs and Release candidates. Current candidate APK output is still not verified until Android workflow completion.
- No additional application source changes were made in this continuation. No parallel reminder store, scheduler, model or duplicate editor was introduced.

### 2. Exact-head workflow state at latest re-read
The active PR validation runs still report candidate source/test SHA `a233738667f6af62df5a15dd2cef2ddaff6f9b74`:
- UI Evidence #49651107520: COMPLETED / SUCCESS.
- CI #49651107475, attempt 3: IN PROGRESS; `simple-quality` SUCCESS; Full `quality` job remained in post-test evidence upload / cleanup, with no failure conclusion reported.
- Android Build #49651107543, attempt 1: IN PROGRESS; Full and Simple jobs remained at their debug APK build step, with no failure conclusion reported.
- GitHub's run status and job status were re-read. The job-log download endpoint returned BlobNotFound, so no log-based root cause can honestly be asserted. These runs are treated as active, not failed or abandoned.
- No workflow was cancelled, no rerun was initiated, and no source commit was pushed while these runs were active. Preserve `cancel-in-progress: false`; do not supersede these executions. Re-check their natural completion before scheduling any new source validation.

### 3. Governance
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. No merge, tag, release or publication.
- Remaining product and release gates are unchanged: real-device notifications/cancel/restart; practical encrypted backup/restore and data-preservation proof; owner UX/accessibility and personal-beta acceptance; Issue #19 required-check governance; DEF-014 branch provenance audit; production signing for public release.
- Approved P1–P4 priority work in Issue #1457 remains approved but implementation is not yet verified. It must be audited against the canonical model, JSON persistence, backup/restore, filters and existing semantic theme tokens before implementation. Full-only scope and Simple isolation remain mandatory.

**Checkpoint result:** code review found no additional source defect in the inspected shared reminder change. UI Evidence is green; CI and Android remain active without reported failure. The safe next action is to preserve and re-read these exact-head executions, not cancel or duplicate them.


## Checkpoint 88 addendum — 2026-12-16 — CI failure root cause identified

- After the earlier status read, CI #49651107475 completed with FAILURE on source/test SHA `a233738667f6af62df5a15dd2cef2ddaff6f9b74`. Simple quality passed; Full `quality` failed at `flutter analyze`.
- The complete job log identifies exactly one analyzer issue: `lib/features/timeline/presentation/timeline_editor_fields.dart:200:9` — `use_key_in_widget_constructors` (public widget constructor lacks a named `key` parameter). Dependency resolution and OSV scan completed; the analyzer error is not an OSV vulnerability finding.
- Root cause is the `TimelineReminderFieldGroup` constructor change: it requires `sectionKey` but removed the conventional `super.key`. Corrective source change is clear: restore optional `super.key` while retaining required `sectionKey`, then rerun analyzer and relevant tests. Do not remove or weaken the lint.
- Android Build #49651107543 remains IN PROGRESS on the same SHA, with both Full and Simple APK jobs still at debug build. Do not cancel it. Per the checkpoint's concurrency guard, defer the corrective source commit until this run naturally completes; then fix the lint and validate the new exact SHA.
- No source code was changed in this addendum. CI failure is preserved as historical evidence.


## Checkpoint 89 — 2026-12-16 — restore widget key and revalidate

**Canonical branch:** `canonical-development`  
**Application source fix SHA:** `41415627baa50821e578e9a537c9cf87c1e541a5`  
**PR #339:** OPEN / DRAFT / UNMERGED; merge hold preserved.

### Root-cause correction
- CI failure on prior SHA `a233738667f6af62df5a15dd2cef2ddaff6f9b74` was `use_key_in_widget_constructors` at `timeline_editor_fields.dart:200`.
- Restored `super.key` to `TimelineReminderFieldGroup` constructor while retaining required `sectionKey` and all existing required/optional inputs. No lint suppression, test weakening, or duplicate component.
- Re-fetched source after commit and verified both `super.key` and `sectionKey` are present. Existing widget test still includes sectionKey assertion.

### Actions preservation and new exact-head validation
- Prior UI #49651107520: SUCCESS on previous source SHA.
- Prior CI #49651107475: FAILURE on previous source SHA, now addressed by the constructor fix.
- Prior Android #49651107543: still IN PROGRESS on previous source SHA at last re-read. Its Full and Simple jobs remained in build steps. It was not cancelled.
- New source SHA validation started: CI #49652222155 IN PROGRESS; UI Evidence #49652222251 IN PROGRESS; Android Build #49652222170 PENDING due to the Android workflow's concurrency group and the earlier run still active.
- Both Android workflow and CI declare `cancel-in-progress: false`; no workflow was cancelled or rerun manually. Preserve all active and queued checks and allow natural completion/timeout. Re-read all jobs before claiming pass/fail.

### Launcher identity
- Full label remains `یادنگار`, app ID `com.mobinpda.lab.yadnegar`.
- Simple label remains `یادنگار نسخه ساده`, app ID `com.mobinpda.lab.yadnegar.simple`.
- Current source config and workflow assertions remain in place; APK metadata for fixed SHA is pending its Android run.

### Remaining gates
- Real-device notifications/restart; encrypted backup/restore/data preservation; owner UX/accessibility and personal beta; Issue #19 required-check governance; DEF-014 branch provenance; production signing for public release.
- No merge, tag, public release, or publication. No app model/storage/scheduler duplication.

**Checkpoint outcome:** analyzer root cause corrected and committed. Validation on exact fixed SHA is running/queued; product completion is not yet established.


## Checkpoint 90 — 2026-12-16 — CI/UI green; Android smoke gate still running

### Verified results
- Fixed source SHA: `41415627baa50821e578e9a537c9cf87c1e541a5`.
- CI run #49652222155: both `quality` and `simple-quality` jobs COMPLETED / SUCCESS.
- UI Evidence run #49652222251: `screenshots` COMPLETED / SUCCESS.
- Previous Android run #49651107543 (old source SHA `a233738...`): Full and Simple APK build jobs COMPLETED / SUCCESS. The run is not yet complete because `android-smoke-recovery` is IN_PROGRESS at “Run side-by-side install and full-app recovery proof”. This active job was preserved and not cancelled.
- Android validation for fixed SHA #49652222170 remains PENDING behind the older Android workflow's concurrency group. It has not been cancelled or manually restarted.
- Artifacts are available on the prior Android run: `yadnegar-android-release-candidates`, `yadnegar-simple-apk-candidate`, and `yadnegar-debug-apks`. Their existence confirms artifact upload, not yet independent installation/metadata verification of the fixed SHA.

### Interpretation
- The original constructor lint failure is now cleared on the fixed SHA: both CI jobs passed.
- UI screenshot evidence passed on the fixed SHA.
- Android Full/Simple build success is currently proven only on the preceding SHA; the full recovery smoke test remains active. The fixed-SHA Android build remains queued.
- Do not claim APK identity/name or device recovery passed until the relevant smoke/build evidence is complete and inspected.

### Control rules
- No active or queued workflow was cancelled. No new source commit is permitted while Android recovery smoke and fixed-SHA validation remain active/queued, unless a critical safety issue is found.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge/tag/public release.
- Product/release gates remain: real notification and restart tests, encrypted backup/restore/data preservation, UX/accessibility and owner beta acceptance, Issue #19 governance, DEF-014 provenance, production signing.

**Checkpoint outcome:** code lint fix and UI evidence validated on fixed source SHA; previous Android build jobs succeeded but recovery smoke remains in progress; fixed-SHA Android is pending. Product completion/release readiness not established.


## Checkpoint 91 — 2026-12-16 — prior Android recovery green; fixed-SHA Android build active

### Newly verified evidence
- Previous Android run #49651107543 is now COMPLETED / SUCCESS on older source SHA `a233738667f6af62df5a15dd2cef2ddaff6f9b74`.
- All six jobs succeeded: `simple-apk`, `android-build`, `android-smoke-recovery`, `release-readiness`, `release-draft`, `release-approval`.
- Smoke recovery job #152931697971 log confirms: `startup=passed`, `recovery=passed`, `storage_marker=preserved`, `staging_cleanup=passed`, `simple_install=passed`, `simple_launch=passed`, `data_isolation=passed`. The Simple flow additionally confirmed UI creation/entries, process relaunch, data persistence, rename and delete.
- Release-readiness log explicitly reports IDs `com.mobinpda.lab.yadnegar` and `com.mobinpda.lab.yadnegar.simple`, but it is evidence for old SHA only.
- Release-approval log is NOT production approval: `release_status=candidate-ready-production-release-blocked`, `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`.
- Fixed-SHA Android run #49652222170 is now IN_PROGRESS on `41415627baa50821e578e9a537c9cf87c1e541a5`; both `android-build` and `simple-apk` jobs are active at Flutter setup. No active run was cancelled.
- Fixed-SHA CI #49652222155 and UI Evidence #49652222251 remain SUCCESS.

### Interpretation and controls
- Shared reminder constructor lint root cause is fixed and its exact-SHA CI/UI checks passed.
- Android build + emulator recovery success is now proven on prior SHA only. Await fixed-SHA Android build and its recovery evidence before declaring that validation current.
- Do not confuse successful release-readiness/release-approval workflow jobs with production signing approval. Production signing is explicitly blocked.
- Keep PR #339 OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge, tag, or public release.
- No source changes while fixed-SHA Android jobs are active. Do not cancel or restart any running job.

### Remaining gates
- Fixed-SHA APK builds and emulator smoke/recovery proof; inspect generated artifacts and metadata.
- Production signing and owner authorization; real-device notification/restart; encrypted backup/restore/data preservation; UX/accessibility and owner beta acceptance; Issue #19 governance; DEF-014 branch provenance.

**Checkpoint outcome:** prior SHA Android build, smoke/recovery and release-gate workflow jobs all succeeded, but production signing remains explicitly blocked. Fixed-SHA Android build is active. No release authorization established.


## Checkpoint 92 — 2026-12-16 — Android Simple build blocked by Maven Central HTTP 429

### Exact-SHA evidence
- CI #49652222155: SUCCESS on source SHA `41415627baa50821e578e9a537c9cf87c1e541a5`.
- UI Evidence #49652222251: SUCCESS on the same SHA.
- Android run #49652222170 is still IN_PROGRESS on that same SHA; no job was cancelled.
- `simple-apk` job #152934791941 completed FAILURE at `Build Simple-app debug APK`. Flutter dependency resolution completed successfully. Gradle failed while resolving Kotlin artifacts from Maven Central: HTTP 429 Too Many Requests for `kotlin-stdlib:2.0.21`, `kotlin-gradle-plugin:2.0.21`, `kotlin-gradle-plugins-bom:2.0.21`, and `kotlin-gradle-plugin-api:2.0.21`. Flutter retried once, again receiving HTTP 429.
- This is an upstream dependency repository rate-limit/network failure, not evidence of a Dart compile error, Android source defect, Simple flavor configuration defect, or failed app test. Do not modify application code or dependency versions based on this evidence.
- In `android-build` job #152934791383, full-app debug APK build completed SUCCESS; Simple-app debug APK build was still IN_PROGRESS at the latest poll. Downstream verification, uploads, release builds and emulator smoke jobs have not yet been confirmed.

### Root-cause disposition
- Current evidence points to Maven Central rate limiting under concurrent Android Gradle resolution. The workflow launches separate Simple and combined Android jobs concurrently; each resolves the same Gradle/Kotlin artifacts, plausibly increasing request pressure. This is a hypothesis about the trigger, while HTTP 429 is the confirmed immediate cause.
- No source/configuration changes were made. Do not downgrade Kotlin, alter Gradle plugin versions, add arbitrary mirrors, disable lockfile enforcement, or weaken checks to mask a transient 429.
- After run #49652222170 completes, inspect the combined job and artifacts. If it also fails with 429, retry only the failed job(s) after the run is complete; preserve all successful work and never cancel active jobs. If repeated rate limiting is reproducible, design a minimal workflow-level mitigation (shared Gradle dependency cache / controlled retry with backoff or serialized dependency resolution) and validate it in a separate run.

### Release governance
- Prior-SHA Android run #49651107543 completed SUCCESS including emulator smoke/recovery. That evidence belongs to old SHA `a233738...`, not the fixed SHA.
- Prior release approval output explicitly blocks production signing: `debug-key-release-mode-not-production-signed`, `production_signing=blocked`, `mutation_performed=none`.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. No merge, tag, or public release.

### Next actions
1. Continue monitoring run #49652222170 without cancellation.
2. Collect final Android job logs and artifacts; distinguish infrastructure 429 from genuine source failures.
3. Retry only failed Android jobs if the run has fully completed and the failure remains an external transient 429.
4. Only if repeated evidence justifies it, implement a narrowly scoped workflow reliability fix; keep lockfile and app validations intact.
5. Keep outstanding product/release gates: fixed-SHA emulator recovery, real-device notification/restart, encrypted backup/restore/data preservation, UX/accessibility + owner beta, Issue #19 governance, DEF-014 provenance, production signing.

**Checkpoint outcome:** confirmed transient Maven Central HTTP 429 blocks Simple APK build in one job; Full debug build passed; combined workflow remains active. No source fix is justified yet and no running workflow was cancelled.


## Checkpoint 93 — 2026-12-16 — fixed-SHA Android debug APKs verified; release builds active

### Exact-SHA results (source `41415627baa50821e578e9a537c9cf87c1e541a5`)
- CI #49652222155: SUCCESS.
- UI Evidence #49652222251: SUCCESS.
- Android run #49652222170: still IN_PROGRESS at last check; no active job cancelled.
- Combined Android job #152934791383: Full debug build SUCCESS; Simple debug build SUCCESS; both debug APK package IDs and Persian launcher labels verification SUCCESS; debug APK artifact upload SUCCESS.
- Exact-run debug artifact `yadnegar-debug-apks`, artifact ID `16933372660`, non-expired, size 150,424,720 bytes.
- The separate Simple-only job #152934791941 failed because Maven Central returned HTTP 429 for Kotlin 2.0.21 artifacts. The combined job subsequently built both debug flavors successfully without source changes, supporting a transient dependency-repository rate-limit diagnosis. Do not treat this as an app source defect.
- Combined job currently active at `Build full-app release candidate`; Simple release candidate, manifest verification, candidate upload and downstream emulator smoke/recovery are not yet verified.

### Root-cause and workflow decision
- Confirmed immediate cause of the isolated Simple job failure: Maven Central HTTP 429 Too Many Requests during Gradle Kotlin plugin artifact resolution. Flutter package resolution succeeded; no Dart or application compilation error was reported.
- Parallel Gradle resolution by two Android jobs is a plausible contributor, not yet proven. Do not change Kotlin/Gradle versions, lockfile, app code, or weaken checks. Consider workflow-only caching/backoff/serialization only if rate limiting recurs with evidence.
- Debug APKs and labels are verified on the fixed SHA. This does not yet prove release APKs, recovery smoke, real-device behavior, or production readiness.

### Governance
- Prior-SHA Android #49651107543 succeeded including emulator smoke/recovery, but is not fixed-SHA evidence.
- Prior-SHA release gate explicitly blocks production signing (debug-key, not production-signed).
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no merge, tag, or public release.
- No source code changes were made in this checkpoint; documentation commits use `[skip ci]` and did not supersede/cancel the running Android validation.

### Next actions
1. Continue monitoring Android run #49652222170 without cancellation.
2. Verify both release candidate builds, manifest IDs/labels/hashes, and exact-run artifacts.
3. Confirm downstream emulator smoke/recovery on the fixed SHA.
4. If remaining failures are genuine source failures, trace and fix root cause; if HTTP 429 recurs, implement a narrowly scoped workflow reliability fix while retaining lockfile and validations.
5. Keep remaining gates: real-device notification/restart, encrypted backup/restore/data preservation, UX/accessibility + owner beta, Issue #19 governance, DEF-014 provenance, production signing.

**Checkpoint outcome:** fixed-SHA Full and Simple debug APKs built and passed package/label validation; exact-run debug artifacts uploaded. Release candidate and smoke/recovery validation remain active/pending. No release authorization established.


## Checkpoint 94 — Android release candidate audit and duplicate-build correction (2026-12-16)

### Exact-run Android evidence — source SHA 41415627baa50821e578e9a537c9cf87c1e541a5
Android run #49652222170, attempt 2, completed SUCCESS with all 6 jobs successful:
- android-build #152945596930
- simple-apk #152945593339
- android-smoke-recovery #152945680108
- release-readiness #152945597763
- release-draft #152945600041
- release-approval #152945599606

Artifacts (all non-expired at inspection):
- release candidates #16934462894 (49,471,461 bytes)
- standalone Simple candidate #16935885403 (94,983,675 bytes)
- emulator recovery evidence #16935435064
- release readiness #16934078033
- release draft #16934966332
- release approval / rollback #16934888029
- Debug APKs #16933372660

The combined Full/Simple release artifact was downloaded and inspected. Both APK hashes were independently recalculated and matched its SHA256SUMS/RELEASE_MANIFEST:
- Full APK SHA-256: 731d55a7ac144b710199fb8dda5a439eda4bb1ed09376286feeb8f6d9f05b38c
- Simple APK SHA-256 in the combined manifest: 55b6deafb46f1f058e8bceed89b7aa29cfa9a850abb892b2ef13f4dd31d61857

The separate Simple job had independently rebuilt the same variant and emitted a different APK SHA-256 (b052fb14f631eb667cb0914733fe22e23938b14e17b5ec069d3ae3107c0a680e). This proves duplicate build outputs existed for the same source/version; it does not by itself prove why the bytes differed. The earlier Maven Central HTTP 429 was a dependency-resolution rate limit, not a Dart/application compile error. Parallel Gradle work is a plausible contributor, not a proven trigger.

### Exact-run emulator evidence
Smoke/recovery result:
- startup=passed
- recovery=passed
- storage_marker=preserved
- staging_cleanup=passed
- simple_install=passed
- simple_launch=passed
- data_isolation=passed
- Simple CRUD and process relaunch/persistence/rename/delete checks passed.

This is emulator evidence only. Physical-device notification/restart acceptance and hands-on encrypted backup/restore remain open.

### Root-cause workflow correction
Commit `acfdee0153829ea392c5d3b98c0db4be35596bf5` modifies only `.github/workflows/android-build.yml`:
- `simple-apk` now depends on `android-build`.
- It downloads the exact-run canonical Simple release APK instead of starting another Gradle build.
- It verifies package ID and Persian launcher label, compares its SHA-256 against the main release manifest, then packages the same binary as the standalone Simple candidate.
- No app code, Kotlin/Gradle versions, lockfile, or test assertions were changed or weakened.

### Validation of the workflow correction — IN PROGRESS at checkpoint
Fresh runs on commit `acfdee0153829ea392c5d3b98c0db4be35596bf5`:
- Android Build #49659058736: IN_PROGRESS; android-build job #152952357026 was building Full debug APK. The new dependent simple-apk job had not started yet.
- CI #49659058717: IN_PROGRESS; simple-quality SUCCESS, full quality was running Test.
- UI Evidence #49659058729: SUCCESS.

Do not cancel these runs or add another source/workflow commit while they are active. After completion, inspect the new standalone Simple artifact and prove its hash equals the combined release manifest hash. If a failure occurs, diagnose only from exact logs. Then append final outcomes to this checkpoint.

### Release and governance boundary
Release candidate version 0.1.0+1 is verified, but production signing is BLOCKED:
- signing configuration: debug-key release mode, not production-signed
- approval artifact: `approval_state=blocked-production-signing`
- `mutation_performed=none`; no tag, GitHub Release, signing mutation or publication.
PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.

Still open:
- #719 physical Android device acceptance
- #720 hands-on backup/restore and data-preservation acceptance
- #721 UX/accessibility and owner acceptance
- #722 DEF-014 branch provenance audit
- #723 universal outlined-card UI acceptance
- #724 Full app Home/detail UX alignment
- #19 required-check ruleset enforcement (owner/admin action; connected integration has read but no write capability)
- #185 production signing (owner/admin must provision credentials securely)
- #1457 Full-only P1–P4 priority implementation/verification.

**Checkpoint 94 outcome:** prior Android run is fully green for emulator/candidate evidence; a real workflow duplication and artifact-hash divergence were found and corrected by reusing the canonical APK. Validation of that correction is still running. No merge, tag, production signing, or release.



## UI form redesign continuation — 2026-12-16 — Checkpoint 95 (validation pending)

**Owner-approved design authorities re-audited:** D-020 / full-app TimeJot-inspired design system; D-021 Vazirmatn typography; D-028 universal outlined-card contract / Issue #723; D-029 Full Home/detail alignment / Issue #724; D-052 Microsoft To Do-inspired subject and follow-up form redesign. Also reviewed `docs/product/TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md`, `docs/product/TIMEJOT_INSPIRED_HOME_UI.md`, `docs/product/TIMEJOT_SOURCE_REFERENCE_AUDIT.md`, `docs/CANONICAL_GOVERNANCE.md`, `docs/ACCEPTANCE_MATRIX.md`, and the Full-app issues #721/#723/#724.

### Product rules retained
- Microsoft To Do is the form-organization reference for D-052: clear field grouping, aligned single-column RTL form hierarchy, standard date/time/reminder controls and consistent spacing. It does not replace the full-app TimeJot-inspired language or YadNegar identity.
- D-020 remains whole-app visual consistency across all existing screens/states; D-028 governs item cards; D-029 governs Full Home/detail. These are complementary, not competing redesigns.
- D-021 Vazirmatn is mandatory. Existing Persian RTL/Jalali/24-hour pickers, semantic colors, Light/Dark, all product capabilities and canonical data semantics remain binding.
- D-052 medication history already has separately keyed consumption records and stable-ID editing. Do not duplicate those records or create a new TimelineItem/store/repository/scheduler. Remaining D-052 work includes form hierarchy and visual consistency.
- Simple is not in this D-052 implementation scope. No Simple source/test file was edited.

### Source changes landed on canonical-development
- `d1f9765af1f0925c77c5a754bdf3d6e25444d387`: grouped the optional follow-up text field into the shared `TimelineEditorSection`; converted follow-up status from nested padding to the same shared section pattern. Existing field keys and save/status callbacks are preserved.
- `502ca2d2a005ef0c6460227c00b2257db7a1e1ad`: grouped subject title + type into one «مشخصات موضوع» section and the description into «شرح موضوع», using the existing shared section primitive. Existing field keys, type selection and persistence callbacks are preserved.
- Shared `TimelineDateTimeFieldGroup` and `TimelineReminderFieldGroup` remain the canonical controls; no duplicate picker, form engine, model or storage was introduced.

### Exact candidate and validation
- Current source/test candidate SHA: `502ca2d2a005ef0c6460227c00b2257db7a1e1ad`.
- Exact PR workflow runs discovered for this candidate: CI `49676723391`, UI Evidence `49676723411`, Android Build `49676723378`.
- At checkpoint write all three were PENDING/QUEUED with no completed job results. **No format/analyze/test/UI/Android PASS is claimed for this candidate yet.** Do not commit further application source while these runs are pending/active. Re-read all three to natural completion and fix any evidenced failure at its root.

### Remaining redesign scope
- Complete inventory and before/after evidence for every screen family/overlay under D-020.
- Continue D-052 grouping and alignment across subject edit and follow-up/consumption flows, including planned time vs reminder grouping, while keeping actual consumption time independent.
- Complete D-028 shared card migration/1 px adjacent spacing and D-029 Home/detail mapping; inspect real rendered evidence, not theme configuration alone.
- Verify Light/Dark, RTL, narrow widths, long text, text scaling, empty/loading/error/validation states and accessibility; owner UX acceptance remains open.
- Physical-device notifications/restart and practical encrypted backup/restore remain separate acceptance gates. PR #339 remains OPEN / DRAFT / UNMERGED / HOLD. No merge, tag or release.

**Status:** FIRST FORM-HIERARCHY SLICE IMPLEMENTED; EXACT-CANDIDATE VALIDATION PENDING; FULL UI REDESIGN NOT COMPLETE.



## Checkpoint 96 — 2026-12-16 — validation preserved; no failures yet

- Re-read live branch, PR #339 and the latest Actions after Checkpoint 95. Branch and PR head are both `073762ced2482b55974fa3562a395a5379535a88`; PR remains OPEN / DRAFT / UNMERGED.
- The three runs on this exact SHA were not cancelled or superseded during this continuation:
  - CI `49676872164`: queued/running; jobs `quality` and `simple-quality` were in progress at Flutter setup; analysis/tests had not started.
  - Android Build `49676872243`: pending/queued; no jobs reported yet.
  - UI Evidence `49676872296`: completed SUCCESS. Its screenshot rendering and artifact upload steps both succeeded.
- The CI and Android runs have not produced a failure, so there is no evidence-based root cause to fix yet. Do not label pending work as failed or pass. No code change was made during this continuation, specifically to avoid superseding the live runs.
- The earlier exact candidate `502ca2d` had CI and Android runs cancelled after the subsequent documentation commit moved the branch; its UI Evidence was SUCCESS. The active candidate for validation is `073762c`.
- Checkpoint update uses `[skip ci]` so this documentation-only record does not intentionally start another validation cycle or supersede the existing runs.

**Current status:** UI Evidence PASS for `073762c`; CI and Android Build still pending/in progress; no current failing test/log available; root-cause correction awaits actual failure evidence. Preserve the active runs and recheck them before any source commit.


## Checkpoint 97 — 2026-12-16 — exact-run recheck; active validation preserved

- Live canonical branch HEAD and PR #339 head: `5fbad2303972f106241c78daf58ab18373c19061`. This is the documentation-only Checkpoint 96 commit; its parent/source candidate remains `073762ced2482b55974fa3562a395a5379535a88`.
- PR #339 remains OPEN / DRAFT / UNMERGED; mergeability is reported true by GitHub, but this does not satisfy release/acceptance gates or remove HOLD.
- Re-read the exact candidate workflow runs on `073762c`:
  - CI `49676872164`: still IN_PROGRESS. The `simple-quality` job completed SUCCESS, including Simple analyze and tests. The Full `quality` job completed dependency resolution, security scan and Analyze SUCCESS; its Test step is still IN_PROGRESS. No failed test or failure log is available.
  - Android Build `49676872243`: still PENDING with no jobs assigned/reported. This is queue state, not a build failure.
  - UI Evidence `49676872296`: COMPLETED SUCCESS; deterministic screenshot rendering and artifact upload succeeded.
- The current exact candidate has no evidenced failing test yet. No source changes, reruns, cancellations, or workflow-triggering commits were made. Do not interrupt the active CI/Android runs; wait for natural completion and inspect logs only if a real failure appears.
- Older runs for `502ca2d` were cancelled after a branch advance and are not evidence for the current candidate. An older Android run on `d1f9765` is separate historical work and must not be used to claim a pass for `073762c`.
- This checkpoint is documentation-only and uses `[skip ci]` to avoid intentionally creating another validation cycle.

**Checkpoint 97 status:** Simple quality PASS; Full analyze PASS / Full tests RUNNING; UI Evidence PASS; Android Build PENDING; root-cause repair not yet indicated by evidence. Preserve the active runs and recheck before any source commit.


## Checkpoint 98 — 2026-12-16 — full-app redesign audit; active workflows protected

### Exact branch and validation state
- Canonical branch / PR #339 head before this checkpoint: `fa02bbfc5f0bfa0678ff1e3eea1d05a905a7f88c` (Checkpoint 97 documentation-only commit; application source remains based on `073762ced2482b55974fa3562a395a5379535a88`).
- PR #339 remains OPEN / DRAFT / UNMERGED.
- Rechecked exact source SHA `073762c` runs:
  - CI `49676872164`: IN_PROGRESS. Latest job listing shows `simple-quality` SUCCESS; Full `quality` job is still running at Flutter setup in the latest attempt. No failing test evidence is available.
  - Android Build `49676872243`: PENDING, no jobs assigned/reported. Queue state is not a build failure.
  - UI Evidence `49676872296`: SUCCESS; screenshot render and artifact upload completed.
- No application source changes, cancellation, rerun or workflow-triggering commit was made. Continue to preserve the active CI and Android runs until natural completion.

### Owner-approved redesign scope consolidated for execution
- D-020: one coherent TimeJot-inspired visual/interaction language across the whole Full app; preserve YadNegar identity and capabilities.
- D-021: Vazirmatn only; no silent fallback.
- D-028 / Issue #723: universal task/subject/follow-up card, quiet surface, 1 px neutral outline, about 16 px radius, no heavy shadow, all item-owned content/actions inside, exactly 1 px gap between adjacent cards, no floating elapsed/interval labels.
- D-029 / Issue #724: Full Home compact chronological list; title/latest activity/elapsed/optional next action/reminder/date status; undated subjects visible; detail newest-first, no standalone “آخرین ثبت” field, reminder date/time distinct, elapsed label inside the corresponding card.
- D-052: Microsoft To Do-inspired single-column RTL form grouping, complementary to D-020; shared controls and existing pickers reused.
- D-033/D-034 remain binding for seven root subject types, type-specific edit/detail/follow-up behavior and filter placement. No Home type chooser; no destructive changes to legacy data.
- Medication semantics remain separate: planned `scheduledAt`, actual `actualTakenAt`, notification `reminderAt`; preserve stable-ID consumption history and existing single repository/scheduler.

### Read-only source audit findings (current application source)
- Shared `TimelineEditorSection`, `TimelineDateTimeFieldGroup` and `TimelineReminderFieldGroup` already exist and are reused by subject/follow-up forms. Extend these shared primitives; do not introduce a parallel form engine or picker.
- Follow-up editor already presents medication planned time and reminder as distinct sections; detail history renders planned and actual consumption values separately. Further visual hierarchy and confirmation-time review is required, but no semantic conflation is justified by this audit.
- Card implementation is not yet universal: Home/detail include a mix of `Card` and `Container` treatments and differing radii/borders. Detail follow-up list currently inserts an 8 px separator, inconsistent with the exact 1 px external-gap requirement. Medication history card currently uses a 14 px radius. These are presentation findings, not test failures.
- Home/detail still require full field/action mapping and screen-state inventory against #724; current successful UI Evidence alone does not establish redesign acceptance.
- Search, Timeline filters, Topics root-type filter, projects, taxonomy, tools/settings, dialogs/sheets and backup/restore overlays remain in the full-app D-020 coverage inventory; preserve existing product behavior while unifying presentation.

### Execution order after active runs finish
1. Wait for CI and Android Build to complete; inspect exact failing job logs only if a real failure occurs. Fix root causes without skipping/weakening tests.
2. Implement form hierarchy and explicit planned/actual/reminder grouping using existing shared sections and canonical pickers; add regression tests for time semantics and persistence.
3. Implement/reuse one universal outlined-card component/style and migrate Full Home/detail/search/timeline/subject/follow-up/medication-history surfaces; verify exact 1 px adjacent spacing and in-card elapsed labels.
4. Complete D-029 Home/detail mapping and presentation, retaining undated subjects, actions, search/filter integration and every approved Full capability.
5. Audit and unify remaining D-020 surfaces: search, filters, projects, categories/tags, settings/tools, dialogs/sheets, backup/restore and empty/loading/error/validation states.
6. Run full tests and exact-SHA CI/UI Evidence/Android validation; inspect light/dark, RTL, narrow widths, long text, text scaling and accessibility; obtain explicit owner acceptance.
7. Keep PR #339 draft/open/unmerged until device, backup/restore, UX, provenance, required checks and production-signing gates are satisfied. No merge/tag/release by bypass.

**Checkpoint 98 status:** design scope consolidated; source audit completed read-only; active CI/Android validation still pending; no source fix is yet justified by a failing test. Full UI redesign remains NOT COMPLETE.


## Checkpoint 99 — 2026-12-16 — D-054 spacing correction, UI audit and exact-SHA validation

### Owner clarification captured
- The owner withdrew the exact 1 px external-gap requirement. Adjacent cards must instead use a small, balanced, consistent gap; no exact pixel value is required.
- Authoritative clarification comments were added to Issues #723 and #724 so their older 1 px clauses are explicitly superseded.
- Retain the remaining card rules: quiet neutral 1 px outline, ~16 px radius, calm surface, no heavy elevation, no nested cards, all item-owned content/actions and elapsed labels inside the item card, readable padding, RTL and responsive wrapping.
- The user-provided earlier screenshots are diagnostic evidence of current UI inconsistency, not approval of the current rendered appearance. D-020 is a whole-app convergence effort, not a few isolated card fixes.

### Source changes on canonical-development
- abbbe9eaf38a7e81db8348187ccac18ee2a7f6d8 removes the heavy nested blue medication-next-dose panel and renders next-dose information as a compact themed row within the existing medication summary card.
- Existing widget keys and semantic date/relative-deadline content remain. The related test was updated to assert the compact non-nested presentation and retained content.
- Shared YadNegarOutlinedItemCard already exists. Its current default gap is 6 logical pixels, documented as a visual default rather than a fixed product requirement. Home, Timeline and subject-detail history use the shared card in inspected paths.
- Subject detail also contains nested information groups and other local containers; form editors use repeated outlined section containers with differing vertical gaps. These are candidate convergence points, not grounds for blanket card wrapping.
- D-020 and its TimeJot reference specify list-first compact rows and restrained separators where grouping does not need a card. D-028/#723 applies the shared card to task-like item content. Do not put every field, setting, menu row or section in a card.
- A full screen/component inventory is still required for Search/filter, Projects, Categories/Tags, More/Settings, backup/restore, dialogs/sheets, empty/loading/error/validation and both themes. Do not claim whole-app UI acceptance from the current sample.

### Exact-SHA validation
- Branch and PR #339 source head: abbbe9eaf38a7e81db8348187ccac18ee2a7f6d8.
- CI run 49683285738: SUCCESS.
- UI Evidence run 49683285744: SUCCESS; 22 tests executed and 25 screenshot artifacts generated. Reviewed representative Home, subject detail and medication-detail states; evidence is not complete screen-family acceptance.
- Android Build run 49683285764: android-build SUCCESS; simple-apk SUCCESS; android-smoke-recovery SUCCESS; release-readiness QUEUED at checkpoint write. Do not report the entire Android workflow as completed until this job reaches a terminal state and its artifact is inspected.
- Earlier failed CI/UI runs on SHA 1438376 are superseded by successful exact-SHA CI/UI runs above; Android on that prior SHA was successful. Do not mix evidence across SHAs.
- No workflow was cancelled or deliberately rerun. Keep the queued release-readiness job intact.

### Remaining work / next execution
1. Wait for Android run 49683285764 and inspect release-readiness result/artifact; this documentation-only checkpoint uses [skip ci] and does not change application source.
2. Build a route-by-route visual inventory against the supplied diagnostic screenshots and D-020 reference pack. Record each inconsistency before editing.
3. Consolidate existing shared primitives (app bar, row/card, date-group header, detail history row, form section/field, chips, dialogs/sheets, navigation and feedback) rather than create a parallel component library.
4. Rework full-app subject/follow-up forms as one coherent hierarchy. Make planned time (scheduledAt), actual consumption (actualTakenAt) and notification (reminderAt) visibly distinct; reuse existing pickers and persistence.
5. Apply card treatment only to task-like item surfaces; use compact list rows/separators for settings, metadata and non-item content. Keep card gap small and balanced, with no exact-pixel assertion.
6. Continue Home/detail and all other screen families under D-020, preserving D-033/D-034 type behavior, data, search/filter composition and Simple/Full boundaries.
7. Run exact-SHA CI, UI Evidence and Android validation after each integrated source milestone; inspect actual screenshots in light/dark, RTL, narrow/wide, long-text and text-scale states.
8. Keep A-26 and overall UI redesign PARTIAL until every screen family is visually reviewed and owner acceptance is recorded. Keep PR #339 OPEN / DRAFT / UNMERGED / HOLD until all release gates are genuinely satisfied.

**Checkpoint 99 status:** latest source candidate has successful CI and UI Evidence, and Android build + smoke/recovery jobs passed. Android release-readiness is still queued. One compact visual inconsistency was corrected; full-app UI convergence remains IN PROGRESS, not complete.


## Checkpoint 100 — 2026-12-16 — exact-SHA validation completed and UI audit advanced

- مخزن: `mobinpda-lab/YadNegar`؛ شاخه canonical: `canonical-development`؛ PR رسمی #339 → main.
- کد/تست بررسی‌شده: `abbbe9eaf38a7e81db8348187ccac18ee2a7f6d8`.
- HEAD فعلی شاخه پس از ثبت اسناد: مستندات-only؛ commit قبلی کد همان `abbbe9eaf38a7e81db8348187ccac18ee2a7f6d8` است.
- CI #49683285738: SUCCESS؛ UI Evidence #49683285744: SUCCESS (۲۲ تست، ۲۵ تصویر)؛ Android Build #49683285764: SUCCESS (هر شش Job).
- Android دقیق همین SHA: Full/Simple Debug و Release Candidate ساخته و بررسی شدند؛ برچسب فارسی و applicationIdها تأیید شدند؛ نصب هم‌زمان، بازیابی و Smoke در Emulator موفق شد. این نتیجه پذیرش گوشی واقعی یا اعلان واقعی نیست.
- Artifactهای کلیدی: UI Evidence #16946553421؛ Android Release Candidates #16947803093؛ Simple Candidate #16948555265؛ Smoke/Recovery #16947149734؛ Readiness #16948332222؛ Release Draft #16948461062؛ Release Approval Evidence #16948760536.
- هیچ اجرای فعال لغو نشد و هیچ تستی برای سبز نشان دادن مصنوعی تضعیف نشد.
- تغییر محصولی آخر در `abbbe9e`: حذف پنل آبی سنگین و تو‌در‌توی نوبت بعد دارو و نمایش فشرده اطلاعات در همان کارت خلاصه موجود؛ محتوای معنایی و کلیدهای تست حفظ شدند.
- D-054 معتبر است: الزام فاصله دقیق ۱px بین کارت‌ها لغو شده؛ فاصله کوچک، متعادل و یکپارچه کافی است.
- ممیزی فعلی منبع در `docs/product/YADNEGAR_UI_AUDIT_2026-12-16.md` ثبت شد. کارت مشترک `YadNegarOutlinedItemCard` و گروه‌های مشترک فرم وجود دارند؛ بااین‌حال ممیزی تمام صفحه‌ها/حالت‌ها و پذیرش بصری کل اپ هنوز کامل نیست.
- D-020/A-26 و D-052 همچنان PARTIAL هستند. Issue #1457 (اولویت P1–P4) مصوب است اما پیاده‌سازی/تأیید آن جداگانه باقی است.
- باقی‌مانده: ممیزی مسیر‌به‌مسیر همه صفحات و Overlayها؛ تکمیل سلسله‌مراتب فرم‌های مشترک؛ بررسی Light/Dark، RTL، عرض کم/زیاد، متن بلند، دسترس‌پذیری؛ پذیرش گوشی واقعی، اعلان/لغو/راه‌اندازی مجدد و پشتیبان‌گیری/بازیابی عملی؛ Issue #19 و DEF-014.
- PR #339 همچنان OPEN / DRAFT / UNMERGED / HOLD است. هیچ Merge، Tag، Release یا انتشار عمومی انجام نشد. مجوز کلی کار روی کد به معنی عبور از گیت‌های پذیرش و انتشار نیست.

**گام بعدی:** ماتریس کامل مسیر/صفحه/حالت را تکمیل کن؛ سپس اصلاحات UI را به‌صورت عمودی و با تست‌های رگرسیون در همان PR #339 ادامه بده. قبل از هر تغییر کد، وضعیت اجرای جدیدی که ممکن است در جریان باشد دوباره بررسی شود.


## Checkpoint 101 — 2026-12-16 — P1–P4 priority vertical slice (validation pending)

- Owner-approved scope: Issue #1457. Implementation started on `canonical-development`, preserving the sole integration PR #339.
- Code SHA under validation: `5ca452ae8ccefe4a4d9b54e4ea4bfdcc12e33d52`.
- Commits in this slice:
  - `37c3f16d731b2141bcc1dba5383100f75cca8531`: root-only priority domain enum/getter.
  - `520bdda37eca9f21cd74f621343a2392455dc6ac`: JSON schema v16, safe legacy default P3 and root-only persistence/restore.
  - `defc43929cc0204ddd24e760a8f79a94779e79c9`: preserve priority through edit use case.
  - `b2a7b0d6a125ec1222427239175c2b48d7090aed`: priority selector in subject edit form.
  - `8887def700e9279eb9cbbee7b82625d2149fa1dd`: shared Light/Dark semantic priority colors.
  - `699eac753d2e535e305498ff3674b75d0efd8120` + `b3883fe128e6fc8a644d42a2b88bc8247a8e963d`: Full home priority filter and card badge; theme token import.
  - `5ca452ae8ccefe4a4d9b54e4ea4bfdcc12e33d52`: persistence/backup round-trip, legacy migration and root-only ownership tests.
- Current code behavior: P1/P2/P3/P4 are stable root-subject values; absent values from legacy schemas resolve to P3; child follow-ups cannot own priority; JSON v16 stores root priority and backup/restore preserves it; edit form can change priority; Full home can filter and show a text+color badge. Simple source was not changed.
- Current exact-SHA workflow status:
  - SHA `520bdda37eca9f21cd74f621343a2392455dc6ac`: UI Evidence #49692447357 SUCCESS; CI #49692447525 IN_PROGRESS; Android Build #49692447618 IN_PROGRESS.
  - SHA `5ca452ae8ccefe4a4d9b54e4ea4bfdcc12e33d52`: UI Evidence #49692579647 SUCCESS; CI #49692579382 PENDING; Android Build #49692579354 PENDING.
- Existing in-progress runs on SHA `520bdda` were preserved; no active run was manually cancelled. Some superseded runs were still pending when newer commits arrived and GitHub marked those queued attempts cancelled; the in-progress runs listed above remained active.
- Validation is NOT complete until the latest SHA's CI and Android Build reach terminal success. No test result is inferred from pending/in-progress runs.
- Remaining implementation: expose priority in the create-subject dialog/QuickCapture path; display it in subject detail; shared badge extraction; add widget tests for edit/create/filter and theme tokens; inspect CI logs if any test fails; rerun only failed jobs after root cause fix.
- Product acceptance remains separate: full device acceptance, notifications, backup/restore operational scenarios, accessibility and remaining beta exit criteria.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD. No merge, tag or release.
- Next: wait for all current runs to finish; do not push while they are active. Then finish the remaining priority UI paths, run a single consolidated exact-SHA validation, and update this checkpoint with final outcomes.

## Checkpoint 102 — 2026-12-16 — schema compatibility regression isolated and corrected

- Root cause from CI #49692447525 logs: (1) after schemaVersion advanced to 16, `medicationScheduleAnchorSchemaVersion=15` was accidentally omitted from the accepted schema list, so schema v15 snapshots were rejected; (2) `json_file_timeline_reminder_schema_test.dart` hard-coded expected current schema version 15. The repository migration test name also still said canonical v15.
- Fixed atomically in commit `7f1eae45c08e5c8cf4bb9752f42707cc134fb77b`: retained schema v15 in the allow-list, updated the current-schema assertions to v16, and corrected the migration test name. No production data was rewritten and no test was weakened.
- Validation for the fix SHA: CI run #49693204670 PENDING; Android Build run #49693204646 PENDING. UI Evidence run #49692579647 SUCCESS on parent code SHA `5ca452ae8ccefe4a4d9b54e4ea4bfdcc12e33d52`; no UI code changed in the fix commit.
- Older Android build #49692447618 on `520bdda` remains IN_PROGRESS and was not cancelled. Its debug APK builds, Persian metadata verification and debug artifact upload have succeeded; release candidate builds are still in progress.
- Earlier CI #49692447525 on `520bdda` failed with 2 tests / 432 passed? (log exact total: 430 passed, 2 failed); failure details above. Do not treat this as latest-SHA result.
- The superseded pending Android attempt on `5ca452a` was cancelled by GitHub after the newer code commit; no active build was cancelled. The still-running `520bdda` Android build remains intact.
- Next: wait for #49692447618 to finish, then let #49693204670 and #49693204646 validate the fixed SHA. Do not push another code commit while any validation is active. After terminal results, finish create-form/QuickCapture and detail priority UI, add targeted widget tests, and update checkpoint again.


## Checkpoint 103 — 2026-12-16 — exact-SHA validation completed

- Validated application/source/test SHA: `7f1eae45c08e5c8cf4bb9752f42707cc134fb77b`. The current PR head is later because of documentation-only checkpoint commits; no application source changed after this validated SHA.
- Exact-SHA workflows all reached terminal SUCCESS:
  - CI #49693204670 — Full quality and Simple quality both SUCCESS.
  - UI Evidence #49693204616 — SUCCESS.
  - Android Build #49693204646 — SUCCESS across all six jobs: android-build, simple-apk, android-smoke-recovery, release-readiness, release-draft and release-approval.
- Android exact-run evidence: Full and Simple APK builds and metadata checks passed; emulator side-by-side installation passed; startup/recovery passed; storage marker preserved; staging cleanup passed; Simple install/launch and data isolation passed. Smoke evidence and readiness artifacts were uploaded.
- Emulator output contained graphics-driver warnings (ColorBuffer/texture binding) after the functional smoke assertions had passed. They did not fail the job; retain as environment warnings, not as an app defect. A Python Element truth-value deprecation warning also appeared in the job output; no failing assertion resulted.
- Release readiness explicitly reports candidate verified, side-by-side install verified, Simple data isolation verified and smoke/recovery verified. Production signing remains BLOCKED: release-mode APKs are debug-key signed, not production-signed. Approval evidence says `approval_state=blocked-production-signing`, `mutation_performed=none`, and tag proposal only. No tag, GitHub Release or publication was created.
- Earlier Android run #49692447618 on predecessor SHA `520bdda` also completed SUCCESS; it is historical and not used instead of the exact-SHA evidence above. No active run was manually cancelled.
- Schema compatibility root cause remains corrected in `7f1eae4`: schema v15 remains readable after schema v16, and current-version tests assert v16. No tests were removed or weakened.
- Issue #1457 is NOT complete yet. Remaining approved scope: priority selection in the Full create-subject dialog and QuickCapture application path (only for root subjects, not arbitrary child entries), shared reusable priority badge, display in subject detail, and focused create/edit/filter + Light/Dark widget tests. P3 remains the default; child follow-ups must not own priority. Avoid duplicating priority logic or storage.
- Next execution: implement the remaining root-subject priority UI as one coherent Full-only slice, then validate its exact new SHA with CI, UI Evidence and Android Build. Do not modify Simple or change schema again unless a demonstrated migration need exists.
- Separate acceptance gates remain open: physical-device notification/cancel/restart; hands-on encrypted backup/restore and data preservation; owner UX/accessibility acceptance; Issue #19 required-check governance; DEF-014 branch provenance; Issue #185 production signing.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD with `orchestrator:hold`. No merge, tag, release or publication.


## Checkpoint 104 — 2026-12-16 — root subject priority UI slice (validation pending)

- Canonical branch: `canonical-development`; official integration PR #339 → `main`; PR remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Exact application/source/test SHA: `1f6c86fe580a6065ba4580825ca31650200c24c6`.
- Full-only implementation:
  - Added P1–P4 selection to the Full create-subject dialog; P3 is the default.
  - Passed priority through QuickCapture only when an explicit tracked root subject type is supplied. Passing priority without a root subject type is rejected; generic capture paths do not receive a priority value.
  - Added one reusable `TrackedSubjectPriorityBadge`, used by Full Home and Subject Detail.
  - Subject Detail displays priority only for a recognized root subject.
  - No schema change and no duplicate storage/model introduced. Simple source/tests were not edited.
- Regression coverage added/updated:
  - Create dialog selects P1 and verifies persisted root priority.
  - Medication subject creation keeps default P3.
  - QuickCapture tests explicit priority, P3 default and rejection without root subject type.
  - Edit test verifies priority selection persists.
  - Detail test verifies the shared badge.
  - Light/Dark tests verify semantic priority foreground/background/border colors.
- Exact-SHA validation:
  - UI Evidence run #49701639280: SUCCESS; artifact `yadnegar-ui-evidence` ID `16954179716` (868,136 bytes).
  - CI run #49701639228, attempt 2: IN_PROGRESS at last read. Simple quality job SUCCESS; Full Analyze SUCCESS; Full Test IN_PROGRESS. Do not claim full CI pass until terminal.
  - Android Build run #49701639226, attempt 2: IN_PROGRESS at last read. The previous attempt failed while resolving Kotlin 2.0.21 artifacts because Maven Central returned HTTP 429 Too Many Requests. This is an upstream dependency-fetch failure, not evidence of a source compile defect. The current attempt is allowed to continue; do not cancel it.
  - No in-progress workflow was cancelled. No code/workflow commit was pushed after this source SHA.
- Continue by allowing CI and Android attempt 2 to finish. Inspect any failing test/build logs and fix only demonstrated root causes; do not weaken or remove tests. Re-run exact-SHA gates only when required and preserve all active runs.
- Release remains blocked: production signing is not established. No merge, tag, GitHub Release or publication.
- Other open gates remain: physical-device notification/cancel/restart; hands-on encrypted backup/restore and data preservation; owner UX/accessibility acceptance; Issue #19 required-check governance; DEF-014 branch provenance; Issue #185 production signing.
- This checkpoint update is documentation-only and does not alter application source. Validation is PENDING, not complete.


## Checkpoint 105 — 2026-12-16 — priority regression test root causes corrected; exact-SHA validation pending

- Continued from Checkpoint 104 on `canonical-development`; official PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Source/test SHA reviewed: `1f6c86fe580a6065ba4580825ca31650200c24c6`.
- Exact-SHA workflow outcomes after the previous checkpoint:
  - CI #49701639228: FAILURE in Full `quality` test step; 437 tests passed and 2 failed. Simple quality passed; Full Analyze passed.
  - UI Evidence #49701639280: SUCCESS.
  - Android Build #49701639226: SUCCESS across all six jobs, including Full/Simple APK candidates, metadata checks, emulator smoke/recovery, readiness and release evidence.
- Root causes isolated from CI logs in `tracked_subject_priority_test.dart`:
  1. Edit-priority test called `ensureVisible` before the keyed control had been materialized in the scrollable form. Updated the test to use `scrollUntilVisible` against the form's keyed ListView for both priority and save controls; assertions and product behavior remain unchanged.
  2. Light/Dark badge test supplied a dark ThemeData only through `MaterialApp.theme`, without selecting a dark theme mode. Updated the fixture to supply explicit light and dark themes and set `themeMode` for each case. This preserves and correctly tests the intended production theme extension values.
- Test-only correction committed as `d8452c1ea052f670f9c2d6ebc9c14715b7ed9ec3` (`test(priority): exercise lazy edit form and explicit dark theme`). No production source, schema, persistence, Simple app, or product behavior was changed in this fix.
- Live workflow lookup for exact fix SHA `d8452c1` returned no push or pull_request runs and combined status returned no checks. Therefore the fix is committed but NOT yet validated by CI; do not mark #1457 complete or claim a pass. UI/Android evidence from parent SHA `1f6c86f` does not transfer to the new test SHA.
- All workflows inspected for the parent SHA were terminal; no active workflow was cancelled or rerun. Preserve any newly appearing run on `d8452c1`; do not create extra commits while its validation is pending.
- Next: obtain exact-SHA CI, UI Evidence and Android Build for `d8452c1`; inspect any remaining failure and fix the demonstrated cause only. Keep all tests and assertions. If the workflow trigger does not start automatically, use an authorized repository workflow-dispatch path rather than rewriting application files to force runs.
- Release remains blocked by production signing and separate owner/device/governance gates: physical-device notification/cancel/restart; hands-on encrypted backup/restore and data preservation; owner UX/accessibility acceptance; Issue #19 required-check governance; DEF-014 branch provenance; Issue #185 production signing.
- No merge, tag, GitHub Release or publication. Preserve `orchestrator:hold`.


## Checkpoint 106 — 2026-12-16 — priority badge theme-test fix validated on exact SHA

- Canonical branch: `canonical-development`; official integration PR #339 → `main`.
- Exact source/test SHA validated: `665e27b2c6359da1f364305f23b01e556f63339a`.
- Change since Checkpoint 105: test-only addition of `await tester.pumpAndSettle();` after theme setup and before reading the priority badge decoration in `test/features/timeline/presentation/tracked_subject_priority_test.dart`. This allows the selected theme transition to settle before the Light/Dark color assertion. No production source, schema, persistence, Simple app, product behavior, or assertions were changed.
- Exact-SHA workflows, all terminal SUCCESS:
  - CI #2281 / run `49735240952`: Full quality and Simple quality jobs passed, including analysis, dependency/security checks and tests.
  - UI Evidence #1657 / run `49735240946`: screenshot render and evidence upload passed.
  - Android Build #1846 / run `49735240986`: Full and Simple debug APKs, release-mode candidates, artifact/metadata verification, emulator side-by-side install and Full recovery proof, release-readiness evidence, release-draft evidence, and release-approval/rollback evidence all passed.
- All jobs returned by the exact runs were completed with SUCCESS. No active workflow was cancelled or rerun. No source/test commit was pushed after this validated SHA during this checkpoint update.
- This establishes exact-SHA automated validation and candidate/readiness evidence only. It does NOT establish production signing or public-release authorization. Android candidate artifacts are not represented here as production-signed.
- Open owner/repository acceptance gates remain: Issue #185 production signing credentials and signed-artifact verification; Issue #19 required-check ruleset enforcement (issue remains OPEN and connected tooling has no ruleset-write capability); physical-device notification/cancel/restart and hands-on encrypted backup/restore/data-preservation; owner UX/accessibility acceptance; DEF-014 noncanonical branch provenance audit; explicit owner acceptance and separate merge/release authorization.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag, GitHub Release, or public publication was performed.
- This checkpoint entry is documentation-only. Source/test evidence remains tied to SHA `665e27b2c6359da1f364305f23b01e556f63339a`; documentation commits must not be substituted for that validated source/test SHA.


## Checkpoint 107 — 2026-12-16 — priority acceptance ledger reconciled

- Continued from Checkpoint 106 without changing application code. Exact validated source/test SHA remains `665e27b2c6359da1f364305f23b01e556f63339a`; CI #2281 (`49735240952`), UI Evidence #1657 (`49735240946`) and Android Build #1846 (`49735240986`) all passed on that exact SHA.
- Audited the acceptance ledger and found A-36 / Issue #1457 still incorrectly stated “IMPLEMENTATION NOT YET VERIFIED”, despite the implementation and exact-SHA evidence recorded in Checkpoints 101–106.
- Reconciled A-36 in `docs/ACCEPTANCE_MATRIX.md`: status is now “IMPLEMENTED — EXACT-SHA AUTOMATED VALIDATION PASSED; DEVICE/OWNER ACCEPTANCE PARTIAL”. The row records root-only P1–P4, P3 default/legacy fallback, schema v16 persistence/backup path, create/edit/QuickCapture, Home filter/shared badge/detail, Light/Dark semantic colors, Full-only scope and untouched Simple app.
- Acceptance boundary retained: do not close Issue #1457 yet. The complete listed independence, RTL/narrow-width and backup/restore edge cases still require a focused acceptance audit plus device/owner sign-off. Automated green does not imply every manual acceptance item is complete.
- Acceptance matrix documentation commit: `4fcbe754f537aad1993daea03233f7a43d792f7c` (docs-only, `[skip ci]`). No application source, tests, workflow definitions, schema or product behavior changed; no test was weakened.
- No workflow was cancelled or rerun. PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. Production signing (#185), required-check governance (#19), device acceptance, encrypted backup/restore hands-on proof, owner UX/accessibility and DEF-014 provenance remain release gates. No merge, tag or release.


## Checkpoint 108 — 2026-12-16 — stale handoff status removed

- No application source or test changes were made. Validated application SHA remains `665e27b2c6359da1f364305f23b01e556f63339a`; exact-SHA CI #2281, UI Evidence #1657 and Android Build #1846 remain the recorded successful evidence.
- Fresh review found two older paragraphs in `docs/CURRENT_STATE.md` and `docs/AI_HANDOFF_CURRENT_FA.md` still incorrectly described Issue #1457 P1–P4 as unimplemented, contradicting A-36 and Checkpoint 107. Both stale paragraphs were replaced with the current implementation/automated-validation status and remaining manual acceptance boundary.
- Documentation commits: CURRENT_STATE `75ba55a60621913482bc4ba6378271d915684f3d`; AI_HANDOFF `92b48a64614c7c7350ccd7948df7edfb4c2bc512`. This Checkpoint entry is documentation-only; no new code/test evidence is claimed.
- A-36 / Issue #1457 remains PARTIAL pending focused proof of semantic independence, RTL/narrow-width, backup/restore edge cases and device/owner acceptance. Do not reimplement the feature or close the issue prematurely.
- No active workflow was cancelled or rerun. PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. Production signing (#185), required-check governance (#19), physical-device acceptance, hands-on encrypted backup/restore, UX/accessibility and DEF-014 provenance remain open. No merge, tag or release.


## Checkpoint 109 — 2026-12-16 — Issue #1457 status and workflow safety audit

- Canonical branch HEAD before this documentation update: `27485712ebb0e8cfab6fba91ab111b0458733ecf`; PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Rechecked the exact validated application/source/test SHA `665e27b2c6359da1f364305f23b01e556f63339a`: CI #2281 / run `49735240952`, UI Evidence #1657 / run `49735240946`, and Android Build #1846 / run `49735240986` are all terminal SUCCESS. This evidence belongs to that source/test SHA only; the later branch HEAD contains documentation commits and is not being represented as a newly validated app SHA.
- Checked workflow runs for the current branch HEAD: no push-triggered runs were returned. No workflow was cancelled, restarted, or rerun. No source/test commit was created.
- Re-audited Issue #1457 and found its original issue description still carries the obsolete opening status `APPROVED / IMPLEMENTATION NOT YET VERIFIED`, although the current acceptance ledger A-36 and Checkpoints 106–108 correctly say implemented with exact-SHA automated validation passed and device/owner acceptance partial. Added a clarifying issue-thread comment so the live issue status is unambiguous; the original description is historical and must not override the newer evidence.
- Rechecked the active handoff section: current status states P1–P4 is implemented and exact-SHA automated validation passed. Older contradictory statements occur in historical checkpoint/handoff material and are retained as history, not current status. Do not rewrite historical records.
- Remaining acceptance is still real: semantic independence from waiting/follow-up/type/medication/completion; RTL and narrow-width behavior; backup/restore edge cases; physical-device and owner UX/accessibility acceptance. Issue #1457 stays OPEN until these have evidence.
- Release gates remain: Issue #185 production signing and signed-artifact verification; Issue #19 required-check governance; physical-device acceptance; hands-on encrypted backup/restore; owner acceptance; DEF-014 provenance. No merge, tag, GitHub Release, or public publication.
- This checkpoint update is documentation-only. It does not alter app source, tests, schema, or workflow definitions and does not claim new test evidence.


## Checkpoint 110 — 2026-12-16 — priority theme fixture correction; exact-SHA validation pending

- Canonical branch: `canonical-development`; official PR #339 remains OPEN / DRAFT / UNMERGED. Preserve `orchestrator:hold`.
- Test-only correction SHA: `d41e8c83afd27025211103ded23ce662fca95747`.
- Prior exact-SHA CI #2282 parent run `49728466629` had 438 passing tests and one failure in the Light/Dark priority badge test. The test fixture supplied the dark ThemeData only as `MaterialApp.theme` while the app remained in its default system theme mode, so the runner selected Light. Updated the fixture to provide explicit light and dark themes and select the corresponding `themeMode`. Assertions were preserved; no production source or behavior changed.
- Exact-SHA workflows on `d41e8c83afd27025211103ded23ce662fca95747`:
  - UI Evidence #1658 / run `49752771095`: SUCCESS; deterministic screenshots rendered and uploaded.
  - CI #2282 / run `49752771019`: QUEUED at checkpoint update; Simple quality and Full quality jobs have not started. No pass/fail conclusion yet.
  - Android Build #1847 / run `49752771208`: IN_PROGRESS at checkpoint update; Full-app debug APK build step running. No pass/fail conclusion yet.
- No workflow was cancelled, stopped, or rerun. CI and Android remain active/queued against the exact test SHA. The documentation update uses `[skip ci]` and does not change the application/test SHA; allow both existing runs to finish and inspect their logs before further source changes.
- No tests were removed, skipped, or weakened. Do not claim CI or Android success until terminal results are observed. UI Evidence success alone is not full validation.
- PR #339 remains OPEN / DRAFT / UNMERGED; no merge, tag, GitHub Release, or public publication. Preserve the existing release hold and separate production signing, governance, device, backup/restore and owner acceptance gates.


## Checkpoint 111 — 2026-12-16 — exact-SHA validation completed successfully

- Validated application/source/test SHA: `d41e8c83afd27025211103ded23ce662fca95747`. This is the test-only Light/Dark priority badge fixture correction described in Checkpoint 110; production source and assertions were not changed.
- All three existing exact-SHA workflows have now reached terminal SUCCESS:
  - UI Evidence #1658 / run `49752771095`: SUCCESS.
  - CI #2282 / run `49752771019`: SUCCESS; both `simple-quality` and `quality` jobs completed SUCCESS.
  - Android Build #1847 / run `49752771208`: SUCCESS; `android-build`, `simple-apk`, `android-smoke-recovery`, `release-readiness`, `release-draft`, and `release-approval` jobs all completed SUCCESS.
- This supersedes Checkpoint 110's QUEUED / IN_PROGRESS snapshot. The workflows were allowed to finish naturally; none was cancelled, stopped, or rerun. The results are tied to the exact source/test SHA above, not to later documentation-only commits.
- No tests were removed, skipped, or weakened. The fixture now explicitly supplies light and dark themes and selects the matching theme mode; no production behavior was altered in this correction.
- PR #339 remains OPEN / DRAFT / UNMERGED on `canonical-development` to `main`; preserve `orchestrator:hold`. Automated validation is green but does not constitute production release approval.
- Remaining acceptance/release gates remain open: Issue #185 production signing and signed-artifact verification; Issue #19 required-check governance enforcement; physical-device notification/cancel/restart acceptance; hands-on encrypted backup/restore and data-preservation; owner UX/accessibility acceptance; DEF-014 branch provenance audit; and explicit owner release authorization. A-36 / Issue #1457 remains PARTIAL until its outstanding semantic-independence, RTL/narrow-width, backup/restore edge-case, device and owner acceptance evidence is complete.
- No merge, tag, GitHub Release, or public publication. No application source/test changes in this checkpoint. Documentation commits use `[skip ci]` and do not interrupt or duplicate validation.


## Checkpoint 112 — 2026-12-16 — expanded priority-independence acceptance tests; exact-SHA validation in progress

- Test-only acceptance expansion committed as `fe805e1fc53ab77a9c4f5c13073c02e09795ee32` in `test/features/timeline/presentation/tracked_subject_priority_test.dart`.
- Added regression coverage that editing medication schedule fields on a medication-reminder root preserves its independently assigned P2 priority, and that setting a child follow-up to `waitingForResponse` does not give the child an independent priority or alter the root's P1 priority.
- The existing repository suite already covers root priority P3 legacy fallback, root/child JSON persistence, plain snapshot backup/restore round-trip, and rejection of a child carrying its own priority. No production source, schema, storage, or workflow definitions were changed in this test expansion.
- Exact-SHA workflows for `fe805e1fc53ab77a9c4f5c13073c02e09795ee32`:
  - UI Evidence #1659 / run `49786746525`: SUCCESS.
  - CI #2283 / run `49786746142`: IN_PROGRESS; both `quality` and `simple-quality` jobs were still running at checkpoint update.
  - Android Build #1848 / run `49786746073`: IN_PROGRESS; `android-build` job was still running at checkpoint update.
- Do not infer CI or Android outcome until terminal results are read. No active workflow was cancelled, stopped, or rerun. Preserve these exact-SHA runs and inspect their final job results/logs before further test/source changes.
- PR #339 remains OPEN / DRAFT / UNMERGED on `canonical-development`; preserve `orchestrator:hold`. A-36 / Issue #1457 remains OPEN/PARTIAL pending RTL/narrow-width, encrypted backup/restore edge coverage as applicable, physical-device and owner acceptance. Issue #560 physical-device acceptance, Issue #19 required-check enforcement, Issue #185 production signing and DEF-014 provenance remain open. No merge, tag, GitHub Release or public publication.
- This checkpoint update is documentation-only and uses `[skip ci]`; it must not cancel or duplicate the existing validation runs.


## Checkpoint 113 — 2026-12-16 — CI/UI complete; Android recovery smoke still active

- Exact application/source/test SHA: `fe805e1fc53ab77a9c4f5c13073c02e09795ee32`.
- UI Evidence #1659 / run `49786746525`: SUCCESS.
- CI #2283 / run `49786746142`: SUCCESS; both `quality` and `simple-quality` jobs completed SUCCESS.
- Android Build #1848 / run `49786746073`: STILL IN_PROGRESS at this checkpoint. Job `android-build` (ID `153383654176`) SUCCESS; `simple-apk` (ID `153388370198`) SUCCESS; `android-smoke-recovery` (ID `153388370173`) remains IN_PROGRESS. Therefore the Android workflow is not yet a terminal success and exact-SHA validation is PARTIAL/PENDING.
- No active workflow was cancelled, stopped, or rerun. Do not push another application/test change or start duplicate validation while recovery smoke remains active. Continue polling the same run and inspect logs only if it terminates unsuccessfully.
- The test-only additions described in Checkpoint 112 remain the only source/test delta for this wave; no production source, schema, storage or workflow definition changed. No tests were removed, skipped or weakened.
- This checkpoint update is documentation-only and uses `[skip ci]`; it does not change the validated source/test SHA or interrupt the active Android run.
- PR #339 remains OPEN / DRAFT / UNMERGED on `canonical-development`; preserve `orchestrator:hold`. A-36 / Issue #1457 remains PARTIAL; physical-device acceptance #560, production signing #185, required-check governance #19, owner UX/accessibility acceptance and DEF-014 provenance remain open. No merge, tag, GitHub Release or public publication.



## Checkpoint 114 — 2026-12-16 — exact-SHA validation completed; recovery smoke passed

- Canonical branch: `canonical-development`. Documentation-only branch HEAD before this update: `ccdce4705b7377f8b4d56dd4c4aa4a8571d661dec` (Checkpoint 113, `[skip ci]`). The validated application/source/test SHA remains `fe805e1fc53ab77a9c4f5c13073c02e09795ee32`; this checkpoint does not substitute the documentation HEAD for the source/test SHA.
- Re-polled the exact-SHA workflows from Checkpoints 112–113. All have now reached terminal SUCCESS:
  - CI #2283 / run `49786746142`: SUCCESS; `quality` job `153383655571` and `simple-quality` job `153383656127` both SUCCESS.
  - UI Evidence #1659 / run `49786746525`: SUCCESS; `screenshots` job `153383654663` SUCCESS.
  - Android Build #1848 / run `49786746073`: SUCCESS; `android-build` `153383654176`, `android-smoke-recovery` `153388370173`, `simple-apk` `153388370198`, `release-readiness` `153390721025`, `release-draft` `153390957197`, and `release-approval` `153391069633` all SUCCESS.
- This supersedes Checkpoint 113's IN_PROGRESS status for Android recovery smoke. The same existing runs were allowed to finish naturally. No workflow was cancelled, stopped, or rerun; no duplicate validation was started.
- The test-only priority-independence coverage introduced in Checkpoint 112 remains the only source/test delta for this validation wave. No production source, schema, storage, Simple app, workflow definition, or product behavior was changed. No tests were removed, skipped, or weakened.
- Historical failures observed during the audit on older SHA `ff17323a6358d07768e5943aac73ecb5ed0a8ffb` (runs `48845682003`, `48845681963`, `48845682004` and their pull_request counterparts) are not the current validated source/test SHA. Their old compile/analyze failures must not be reported as failures of `fe805e1`; the current exact-SHA CI/UI/Android results above are all SUCCESS.
- Current canonical branch documentation HEAD before this update is `ccdce4705b7377f8b4d56dd4c4aa4a8571d661dec`; compare against `main` shows the branch is still divergent and one commit behind main. Do not infer merge readiness from green checks.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. Preserve the hold. No merge, tag, GitHub Release, or public publication.
- Remaining acceptance/release gates are unchanged: Issue #185 production signing and signed-artifact verification; Issue #19 required-check governance enforcement; physical-device notification/cancel/restart and data-preservation acceptance (Issue #560); hands-on encrypted backup/restore; owner UX/accessibility acceptance; DEF-014 noncanonical branch provenance audit; and explicit owner acceptance with separate merge/release authorization. A-36 / Issue #1457 remains PARTIAL pending its outstanding semantic-independence, RTL/narrow-width, backup/restore edge-case, device and owner acceptance.
- This checkpoint update is documentation-only and uses `[skip ci]`; it must not interrupt or duplicate completed validation runs.



## Checkpoint 115 — 2026-12-16 — fixed-first anchor preservation regression corrected; exact-SHA validation active

- Root cause confirmed in the medication follow-up edit path: `FollowUpEditorScreen` called `EditTimelineItem.update(replaceMedication: true)` without resupplying `medicationScheduleAnchorAt`; the application layer treated the omitted anchor as an explicit null and erased the frozen fixed-from-first cadence anchor during an otherwise ordinary metadata edit.
- Corrected the canonical edit boundary: when the resulting mode is `fixedFromFirstConsumption`, an omitted anchor preserves the existing frozen anchor. When changing to floating or daily-times, the anchor remains cleared. This prevents silent cadence drift without deriving the anchor again from mutable history.
- Corrected the follow-up editor's schedule summary so legacy `fixedInterval` and explicit `floatingFromLastConsumption` display as floating, `fixedFromFirstConsumption` displays as fixed-from-first, and `dailyTimes` displays its configured wall-clock times.
- Aligned child medication edit validation with the canonical application rules: invalid supplied intervals and invalid/duplicate daily minute values are rejected; incomplete legacy child schedules are not made impossible to edit solely because an optional schedule field is absent.
- Added two application regression tests: (1) fixed-first anchor survives medication metadata edit when the caller omits the anchor; (2) switching to floating clears the fixed-first anchor. No tests were removed or weakened.
- Code/test commit: `a2c2520d77e7108c96b72a27974fd4fa6ad0f3f7` (three-file change; canonical-development advanced by fast-forward from the prior docs checkpoint).
- Exact-SHA workflow state at checkpoint time:
  - UI Evidence #49796483871: SUCCESS.
  - CI #49796484012: IN_PROGRESS; Simple quality job `153417180280` SUCCESS; Full Analyze step SUCCESS; Full Test still IN_PROGRESS in quality job `153417179774`.
  - Android Build #49796483878: IN_PROGRESS in `android-build` job `153417179390`, at Full debug APK build.
- Preserve these exact-SHA runs. Do not cancel, rerun, or create another source/test commit while CI Full Test or Android Build remains active. UI Evidence is complete and does not need duplication.
- The same active runs are being monitored; no workflow was stopped or cancelled. This checkpoint is documentation-only and uses `[skip ci]`; it does not change the validated source/test SHA.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag, TEST/BETA publication, production release or public distribution. Production signing, required-check governance, physical-device notification/restart, hands-on backup/restore, owner UX/accessibility acceptance and DEF-014 provenance remain separate gates.



## Checkpoint 116 — 2026-12-16 — medication picker CI regression isolated; portrait test viewport correction under exact-SHA validation

- Completed the exact-SHA run set for source/test commit `a2c2520d77e7108c96b72a27974fd4fa6ad0f3f7`. UI Evidence succeeded; Android Build succeeded, including full APK, simple APK, recovery smoke, release-readiness, release-draft and release-approval evidence jobs. Full CI failed only in the widget test `medication confirmation passes the date and time selected in Persian pickers to the recorder`: 442 tests passed, 1 failed.
- Root cause from the failing test log: this interaction opens the canonical follow-up editor in a modal bottom sheet, but the test inherited Flutter's default 800x600 landscape surface. The date field's computed tap point was outside the bottom sheet's hit-testable child area; `tester.tap` missed the field and the expected Jalali day key was consequently absent. The log explicitly reports the hit-test warning at test line 481 and missing `jalali-day-8` at line 484. This is a test viewport/interaction setup defect, not evidence that the picker returned a wrong date or that the medication recorder persisted incorrect data.
- Corrected only the affected widget test: set a realistic 390x844 portrait phone viewport with devicePixelRatio 1 and register teardown resets. Existing date selection, manual time entry, recorder arguments, planned-dose timestamp and consumption-time assertions remain intact. No production code was changed for this test failure; no assertions were removed or weakened.
- New exact source/test SHA: `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`.
- New exact-SHA workflow runs observed:
  - CI #49812315620 — IN_PROGRESS.
  - UI Evidence #49812315693 — IN_PROGRESS.
  - Android Build #49812315794 — IN_PROGRESS.
- Preserve all three current runs. Do not cancel or duplicate them; do not make another source/test commit until these exact-SHA runs finish and their logs are inspected. No previous result is transferred to this new SHA.
- The preceding candidate's Android build and UI evidence remain successful historical evidence for SHA `a2c2520d77e7108c96b72a27974fd4fa6ad0f3f7`; its Full CI remains FAILED and must not be represented as green.
- This checkpoint is documentation-only and uses `[skip ci]`, so it does not alter source/test SHA `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag, release or public distribution. Device acceptance, backup/restore, owner UX/accessibility acceptance, production signing, required-check governance and DEF-014 provenance audit remain open.



## Checkpoint 117 — 2026-12-16 — portrait picker regression verified; CI/UI green; Android dependency retry pending

- Exact source/test SHA remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`.
- Full CI run #49812315620: SUCCESS. Full quality job completed all 13 steps; Flutter Full Test reports **443 tests passed**. Simple Quality also SUCCESS (9/9 steps).
- UI Evidence run #49812315693: SUCCESS.
- Android Build run #49812315794: latest attempt remains IN_PROGRESS in job `153473164767` at `Build full-app debug APK`. The first attempt in this same workflow (job `153472325860`) failed before compilation because the runner could not retrieve Kotlin 2.0.21 artifacts from Plugin Portal (Kotlin stdlib, Gradle plugin and BOM returned not found). This exact candidate's Gradle settings already declare Google, Maven Central and Gradle Plugin Portal; the same unchanged Android Gradle configuration built successfully on the preceding candidate SHA. Therefore do not change Kotlin/AGP/Gradle versions or repository declarations based only on this transient dependency-resolution failure.
- Preserve the current Android Build attempt; do not cancel it or launch a duplicate while it is active. If it completes with the same dependency-resolution failure, inspect the complete logs and repository response before deciding whether a narrowly scoped repository fallback or a retry of only the failed job is justified.
- Test-only correction remains limited to the failing medication confirmation widget test: realistic portrait viewport (390x844, DPR 1) plus teardown reset. The selected Jalali date, manual 24-hour time, recorder payload, planned timestamp and actual-consumption assertions are unchanged.
- The prior candidate SHA `a2c2520d77e7108c96b72a27974fd4fa6ad0f3f7` remains Full CI FAILED (442 passed / 1 failed); its Android and UI results are historical only. Current candidate CI/UI results supersede it; current Android result is pending.
- This checkpoint is documentation-only and uses `[skip ci]`; it does not change source/test SHA `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag, GitHub Release, or public distribution. Production signing, required-check governance, physical-device notification/restart, hands-on backup/restore, owner UX/accessibility acceptance and DEF-014 provenance remain separate release gates.


## Checkpoint 118 — 2026-12-16 — D-053 anchor/edit correction and picker regression verified; APK + emulator recovery passed; release readiness queued

- Exact source/test candidate SHA: `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`. Canonical branch's latest documentation-only child before this checkpoint was `537c190977b901b9d0bc1bc60198555a528a2c05`; its commit diff contains only `docs/YADNEGAR_COMPLETION_CHECKPOINT.md`. No source/test changes were added after the validated candidate.
- Medication edit root-cause correction retained: ordinary metadata edits preserve the fixed-from-first-consumption anchor; changing to floating or daily schedule clears it. Follow-up editor summary and validation distinguish fixed-first, floating and daily-time modes. Regression tests cover preservation and intentional clearing.
- Picker widget regression correction retained: the test uses a realistic 390x844 portrait viewport and DPR 1 with teardown resets. Existing Jalali date, 24-hour time, recorder payload and planned/actual timestamp assertions remain intact; no assertion was removed or weakened.
- Exact-SHA CI run #49812315620: SUCCESS. Full Flutter suite: **443 tests passed**; Simple Quality: SUCCESS.
- Exact-SHA UI Evidence run #49812315693: SUCCESS.
- Android Build run #49812315794 current job evidence:
  - `android-build` job #153473164767: SUCCESS. Full + Simple debug APKs built; Persian launcher labels verified; both release candidates built; manifest/metadata checks completed; artifacts uploaded.
  - `simple-apk` job #153480805074: SUCCESS. Canonical Simple release candidate packaged and uploaded.
  - `android-smoke-recovery` job #153480805262: SUCCESS. Log assertions passed for Simple create/entries/process relaunch/persistence/rename/delete, Full startup/recovery, preserved storage marker, staging cleanup, Simple install/launch and data isolation.
  - `release-readiness` job #153483846244: QUEUED at checkpoint time. Therefore the overall Android workflow is NOT YET terminal and must not be called fully successful until this job and any dependent jobs finish.
- Exact-run artifacts (all non-expired at inspection):
  - Debug APKs #17008120450, 150,440,982 bytes, SHA-256 `3afd48d2e07bf09e8df77b73b20869789bd78d7c8ea5f2dbad5efa2c7e72c744`.
  - Full/Simple release candidates #17009150547, 49,492,814 bytes, SHA-256 `381d59bf65b5ade3355679d8f874714605a0a4fbbc35e22cbad9a63ee2cd9b1f`.
  - Simple candidate package #17008535669, 22,895,417 bytes, SHA-256 `6544e043f27bfbc28fbba1a3c3394d67e0d11e078d054a13e78ae6fa09655e78`.
  - Smoke result #17009352178, SHA-256 `cc211f79dc282749620ccd1e86e5339ec70b8b90ea2474fae97081b1b500b8ca`.
  - Emulator evidence #17009566896, SHA-256 `9a3801f1d5e55b771085bfc2b051ee5de48e1e4a733fb39da9aebf171d60f6b6`.
- Emulator logs contain ColorBuffer/texture diagnostics during the run/shutdown, but the smoke job completed SUCCESS and all explicit smoke/recovery/data-isolation assertions passed. Treat these as non-blocking emulator graphics diagnostics unless a reproducible visual/app failure is evidenced; do not change product code based on these log lines alone.
- The previous candidate SHA `a2c2520d77e7108c96b72a27974fd4fa6ad0f3f7` remains historically Full CI FAILED (442 passed / 1 failed); it is superseded by the corrected candidate's 443-pass CI and must not be represented as green.
- No workflow was cancelled. No duplicate test/build was started. Do not cancel the queued/running Release Readiness job; continue monitoring the same run. No new source/test commit until all exact-SHA Android jobs are terminal and inspected.
- This checkpoint is documentation-only and uses `[skip ci]`; it does not change the tested source/test SHA.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag, GitHub Release or public distribution. Emulator smoke is not physical-device acceptance. Manual Android notification/restart/permission tests (#560), hands-on encrypted backup/restore, owner UX/accessibility and personal beta acceptance (#1448), production signing (#185), required-check governance (#19), DEF-014 provenance and explicit release gates remain open.
- Next: finish Release Readiness and inspect its signed/unsigned status; then prioritize owner/device acceptance and remaining UX/data-integrity acceptance. Debug-key release candidates are not production-signed and cannot be published as production.


## Checkpoint 120 — 2026-12-16 — exact-SHA audit and acceptance ledger reconciliation

- Re-read live branch, PR, Actions inventory, exact-run jobs/artifacts and release-approval logs. No Actions run was active at this read; no run was cancelled or rerun.
- Tested source/test SHA remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`: CI #49812315620 SUCCESS (443 Full tests + Simple Quality), UI Evidence #49812315693 SUCCESS, Android Build #49812315794 SUCCESS with all six jobs terminal SUCCESS.
- Priority implementation baseline `665e27b2c6359da1f364305f23b01e556f63339a` is an ancestor of the tested SHA (31 commits ahead, zero behind). A-36 / Issue #1457 is therefore implemented and automated-validation verified on the current candidate; remaining acceptance is device/owner, narrow RTL, and practical backup/restore. Issue remains PARTIAL, not closed.
- D-053 / A-29 medication schedule modes are present in the candidate source and covered by the exact-SHA suite: daily clock times, fixed interval anchored to first real consumption, floating interval anchored to latest real consumption, legacy compatibility, and separation of `scheduledAt`, `actualTakenAt`, `reminderAt`. Manual notification/restart and backup/restore acceptance remains open.
- Reconciled A-29 and A-36 in `docs/ACCEPTANCE_MATRIX.md`; updated Issues #1457 and #1460 with verified implementation status while preserving their owner-approved requirements.
- Current main SHA `a0216630646237452e74168b38e60eecd264c0cc` still lacks exact-SHA CI and Android Build proof. Orchestrator #49821144561 correctly paused its queue; no workflow-dispatch operation is available in the connected GitHub toolset. Do not create a fake proof or bypass this gate.
- Release approval log still says `production_signing=blocked`, `approval_state=blocked-production-signing`, and `mutation_performed=none`. Proposed tag is not created. PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`.
- No source/test changes, merge, tag or release. Next: obtain authorized exact-main CI/Android proof; complete device, backup/restore and owner beta acceptance; resolve required-check governance and DEF-014 before reconsidering merge.


## Checkpoint 121 — 2026-12-16 — failure root cause and current exact-SHA status

The historical failure #49796484012 on `a2c2520d77e7108c96b72a27974fd4fa6ad0f3f7` was one widget-test layout failure: `jalali-day-8` was not present in the picker under the test's prior surface size. The test surface was corrected to 390×844 portrait at DPR 1 with teardown reset; no assertions were removed or weakened. The later exact candidate `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` passes all 443 Full tests and Simple Quality; UI Evidence and all six Android jobs are terminal SUCCESS on that same SHA.

Checkpoint 121 also supersedes the older queued Release Readiness wording: Android run #49812315794 is terminal SUCCESS. This does not unblock release: exact-main CI/Android proof is missing for `a0216630646237452e74168b38e60eecd264c0cc`; production signing, physical-device, backup/restore, owner beta, required-check governance and DEF-014 remain open. No Actions run was active at the latest read; none was cancelled or rerun. PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. See [the full Checkpoint 121 record](checkpoints/CHECKPOINT_121_2026-12-16.md).


## Checkpoint 122 — 2026-12-16 — authoritative live-head reconciliation

- Live canonical HEAD: `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79`; validated application/source/test SHA remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`.
- The 20 commits from candidate to current branch are documentation-only. Exact candidate CI #49812315620 (443 Full tests + Simple Quality), UI #49812315693 and Android #49812315794 (all six jobs terminal SUCCESS) remain valid for application code. They are not exact-current-HEAD Actions runs.
- Checkpoint 121 header's `b041929...` branch SHA was stale; Checkpoint 122 corrects it. PR #339 remains OPEN / DRAFT / UNMERGED / hold and is one commit behind main.
- Main exact-SHA CI push run #48962603658 succeeded, but the Production Orchestrator only accepts workflow_dispatch in its main-proof selector; it therefore reports CI missing. Exact-main Android Build is missing. Authorized dispatch is required; connected tools here cannot dispatch.
- No active runs were found in the latest 100 canonical runs. No workflow was cancelled, rerun or dispatched.
- #560 physical-device and #1448 personal beta acceptance remain open. #185 production signing blocks public production release, not the private debug beta allowed by #1448. #19 and DEF-014 remain open.
- No source/test changes, merge, tag, signing mutation or publication. Full record: `docs/checkpoints/CHECKPOINT_122_2026-12-16.md`.


### Checkpoint 122 final audit correction
- The documentation reconciliation advanced canonical HEAD to `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79` before the final Checkpoint 122 record was committed. Comparing candidate `fcbf2d77...` to that audited head shows 20 commits and zero application/workflow/test/dependency file changes; the touched paths are the seven docs listed in Checkpoint 122.
- The final Checkpoint 122 commit is the branch tip; see its file/commit SHA and live PR #339 for the post-write ref.


# Checkpoint 123 — 2026-12-17 — fresh continuation audit; no active exact-head workflows

- Repository: `mobinpda-lab/YadNegar`; canonical branch: `canonical-development`; official PR #339 → `main`.
- Audited branch HEAD before this documentation checkpoint: `522ed5d4da41c7552eb9f59ea507e97cbff3ab4e`.
- PR #339 is OPEN / DRAFT / UNMERGED, `mergeable=true`, and remains under `orchestrator:hold`. No merge, tag, release, signing mutation or publication was performed.
- Compared validated application/test candidate `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` with audited HEAD `522ed5d4da41c7552eb9f59ea507e97cbff3ab4e`: 28 commits ahead, zero behind. The complete compare lists only seven documentation paths (`docs/ACCEPTANCE_MATRIX.md`, `docs/CURRENT_STATE.md`, `docs/RELEASE_PIPELINE.md`, `docs/YADNEGAR_COMPLETION_CHECKPOINT.md`, and checkpoint records 119, 121, 122). No application source, tests, workflow, dependency or schema files changed. Therefore the exact candidate validation remains applicable to the application/test tree.
- Exact candidate evidence on `fcbf2d77...`:
  - CI #49812315620: SUCCESS — 443 Full Flutter tests; Simple Quality SUCCESS.
  - UI Evidence #49812315693: SUCCESS.
  - Android Build #49812315794: SUCCESS — all six jobs terminal SUCCESS, including APK packaging, emulator recovery/data isolation and release-readiness evidence.
- Fresh Actions lookup for current docs-only HEAD `522ed5d4da41c7552eb9f59ea507e97cbff3ab4e` returned no workflow runs. No workflow was cancelled, rerun or dispatched in this continuation. No active run was visible for this exact HEAD; do not infer a new source validation run from the documentation commits.
- Last recorded main SHA in Checkpoint 122 is `a0216630646237452e74168b38e60eecd264c0cc`. Its CI push run #48962603658 was SUCCESS, but the production orchestrator's main-proof selector requires `workflow_dispatch` and still reports that proof missing; exact-main Android Build proof is also missing. The connected GitHub actions exposed in this session do not include an authorized workflow-dispatch operation. Do not fabricate proof or bypass this gate.
- Current owner/manual acceptance blockers remain open:
  - #560: physical Android device, notification permission/delivery/cancellation, force-stop/relaunch/reboot and device evidence.
  - #1448: personal beta exit criteria, including hands-on Full/Simple install/data separation, backup/restore, UX/accessibility review and real-use period.
  - #1457 (P1–P4) and #1460 (D-053 medication scheduling): implementation and automated validation are evidenced on the exact candidate, but device/owner, RTL/narrow-width and practical backup/restore/notification acceptance remain partial.
  - #19: required-check ruleset enforcement is not active; connected tooling lacks ruleset write capability.
  - #185: production signing remains owner-controlled and blocked pending secure signing material; no secrets requested or exposed.
  - DEF-014: noncanonical branch provenance audit remains unresolved.
- Root-cause status: the last observed automated failures were corrected without removing or weakening assertions. The medication anchor/edit behavior and Jalali picker test viewport corrections are included in the validated candidate. Current audit found no new failing exact-head test or reproducible source defect that would justify speculative code changes.
- No tests were removed, skipped or weakened. Full/Simple separation, single canonical PR, shared persistence/repository paths and existing product boundaries remain unchanged.
- Work performed in this checkpoint is documentation-only and uses `[skip ci]`; it must not cancel or duplicate tests. The checkpoint does not convert manual acceptance into a pass.
- Next execution: obtain authorized exact-main CI/Android evidence; complete owner physical-device and backup/restore/beta acceptance; resolve required-check governance and DEF-014; then re-evaluate PR #339 against fresh exact-head evidence. Keep PR #339 OPEN / DRAFT / UNMERGED / HOLD until those gates are met.


# Checkpoint 124 — 2026-12-17 — main/canonical divergence and TEST-BETA release gate audit

- Repository: `mobinpda-lab/YadNegar`; PR #339 remains OPEN / DRAFT / UNMERGED, current canonical head `5a63cfe1becb6fe57ce558f7c3ade1aacdc92175`.
- Fresh PR exact-head lookup: no push or pull_request workflow runs were returned for the current documentation head. No active run was identified, cancelled, or rerun.
- Fresh compare of `main` to `canonical-development`: status `diverged`, canonical branch is 1 commit behind main; current main SHA `a0216630646237452e74168b38e60eecd264c0cc`, merge base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. The one new main commit adds `.github/workflows/test-beta-release.yml`.
- Audited the new TEST-BETA workflow on main. It is manual `workflow_dispatch` and requires: PR #339 open on canonical-development at the supplied exact SHA; successful exact-SHA pull_request runs for YadNegar CI and YadNegar UI Evidence; successful exact-SHA YadNegar Android Build run; exact-run release-candidate and emulator-smoke artifacts; manifest, debug-key signing classification, SHA256 and smoke-result checks. It publishes only a clearly labeled TEST/BETA prerelease, not production.
- The TEST-BETA workflow file is not present on the current canonical-development head. The connected GitHub tool inventory has no workflow-dispatch action; therefore this agent cannot invoke the new workflow from the available interface. Do not claim a beta release or attempt a fake manual substitute.
- Existing validated app/test candidate remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`: CI #49812315620 SUCCESS (443 Full tests + Simple Quality), UI Evidence #49812315693 SUCCESS, Android Build #49812315794 SUCCESS (six jobs terminal). Comparing candidate to prior audited canonical HEAD showed only documentation changes; these exact candidate proofs remain valid for app/test tree but do not satisfy the new workflow's requirement for exact-head PR runs on the current canonical HEAD.
- Last known main CI push #48962603658 SUCCESS, but the new beta workflow independently requires exact-head PR evidence and exact Android artifact run ID. No current evidence was found for those inputs.
- Main's one-commit advance is a workflow-only change; do not casually merge it or alter canonical history without reviewing exact workflow/base impact and preserving the PR's controlled release gates. PR #339 remains HOLD; no merge/tag/release/publication performed.
- Manual gates unchanged: #560 physical Android acceptance and actual notifications; #1448 personal beta owner acceptance and hands-on backup/restore/UX; #1457 priority device/RTL/backup acceptance; #1460 medication reminder delivery/restart/backup acceptance; #19 required-check ruleset enforcement; #185 production signing; DEF-014 provenance audit.
- No new application/test defect was established in this audit. No source/test changes were made, no tests removed/weakened, and no active workflow was interrupted.
- Next: safely reconcile the one-commit main workflow addition with canonical-development only after checking PR/base semantics; obtain authorized exact-head CI/UI/Android runs and use the exact Android run ID to invoke TEST-BETA through GitHub Actions when dispatch capability is available; complete owner/device acceptance before closing beta gates.


# Checkpoint 125 — 2026-12-17 — exact-SHA TEST-BETA workflow integration audit

- Repository: `mobinpda-lab/YadNegar`; PR #339 → `main`; state remains OPEN / DRAFT / UNMERGED, mergeable, no merge/release performed.
- Canonical head before this checkpoint: `79d8e0fa6d0b5842a7c07ecb97c9a0cbac294d3b`. Main: `a0216630646237452e74168b38e60eecd264c0cc`. Compare remains DIVERGED: canonical is 1 commit behind main; the main-only commit adds `.github/workflows/test-beta-release.yml`. PR head ref is `canonical-development`, base ref `main`.
- Current canonical-head lookup for both push and pull_request events returned no workflow runs. No active run was visible; no run was cancelled, rerun or dispatched.
- Last validated application/test candidate remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`: CI #49812315620 SUCCESS (443 Full Flutter tests + Simple Quality), UI Evidence #49812315693 SUCCESS, Android Build #49812315794 SUCCESS. The exact candidate-to-canonical compare showed documentation-only changes; no app/test/workflow/dependency/schema files changed after the validated candidate.
- Root-cause / integration finding: TEST-BETA publisher is present on main only, not canonical-development. Its required Android artifact names do match the Android Build workflow: `yadnegar-android-release-candidates` and `yadnegar-android-smoke-recovery-evidence`. Its expected manifest fields also match the Android Build manifest; current `pubspec.yaml` version is `0.1.0+1`, matching the publisher's present version guard. Smoke evidence contains the exact required lines: `startup=passed`, `recovery=passed`, `storage_marker=preserved`, `staging_cleanup=passed`.
- Critical trigger gap: the TEST-BETA workflow is `workflow_dispatch` only. CI runs on PR without path filters, but Android Build and UI Evidence PR triggers use path filters that do not include `.github/workflows/test-beta-release.yml`. Adding the publisher file alone to canonical will therefore not produce exact-head Android/UI evidence. Both Android Build and UI Evidence workflows already declare `workflow_dispatch`, but the connected GitHub action set exposes no workflow-dispatch/write operation. Do not claim exact-head proof or attempt an unverified API workaround.
- The beta workflow hardcodes `version=0.1.0+1`; this currently matches `pubspec.yaml`. It is a future maintenance coupling, not a present release mismatch. Before future version changes, make the guard derive the version from the exact-run manifest or otherwise keep it synchronized with the app version; add a static workflow contract check.
- No demonstrated application defect or failing test was found in this audit. No source/test changes were made, no assertions removed/weakened, and no active test interrupted.
- Safe next step: reconcile the main-only workflow commit into the canonical PR through the approved branch flow; in the same reviewed change, ensure UI Evidence and Android Build exact-head runs can be generated (prefer authorized workflow_dispatch; otherwise explicitly extend PR path filters on the base branch and canonical branch with a tested trigger plan). Then collect exact-current-head CI/UI/Android runs and use the exact Android run ID for TEST-BETA. Keep PR #339 DRAFT/HOLD until owner/device gates #560 and #1448, #1457/#1460, governance #19, production signing #185, and DEF-014 are resolved. TEST-BETA is private test distribution, not public production.
- This checkpoint is documentation-only; no merge, tag, release or publication.


# Checkpoint 126 — 2026-12-17 — PR ancestry, workflow triggers and merge-safety audit

## Snapshot
- Repository: `mobinpda-lab/YadNegar`
- Branch: `canonical-development`
- PR #339: OPEN / DRAFT / UNMERGED; base `main`; head `dbe57ddeee8e6985308bbe61f37dcf6e0330cf55`.
- GitHub reports `mergeable=false`, `mergeable_state=dirty`.
- PR API reports 1,474 commits, 133 changed files, 33,083 additions and 3,149 deletions. The base SHA recorded by the PR is `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; current main tip is `a0216630646237452e74168b38e60eecd264c0cc`.
- Compare `main...dbe57dde` is DIVERGED (head ahead 1,474; behind 1) and reports broad application, test, workflow and documentation differences. This disproves the earlier Checkpoint 125 assumption that the PR-level difference was documentation-only. The earlier candidate-to-head comparison was not a substitute for a direct main-to-PR comparison.

## Changes made on canonical-development
1. Added `.github/workflows/test-beta-release.yml` from the main publisher.
2. Added that publisher path to the PR and push path filters in `.github/workflows/android-build.yml` and `.github/workflows/ui-evidence.yml`.
3. Removed the publisher's hardcoded `0.1.0+1` version/tag/title. It now derives `expected_version`, tag and title from the exact Android run's `RELEASE_MANIFEST.txt`.
4. The integration commits were followed by a final non-`[skip ci]` commit intended to activate validation. Final SHA is `dbe57ddeee8e6985308bbe61f37dcf6e0330cf55`.

## Validation and run safety
- Static inspection confirms the beta workflow is present at the final canonical SHA, Android and UI path filters both include `.github/workflows/test-beta-release.yml`, and the beta version guard no longer hardcodes `0.1.0+1`.
- Exact SHA lookup for push and pull_request returned no workflow runs. The repository's latest-runs listing showed only scheduled runs on main; no active test run was visible. Combined commit status was empty.
- No workflow was cancelled, rerun or dispatched. The connected GitHub tools expose no workflow-dispatch action.
- Therefore the new workflow edits are NOT yet CI-validated. Do not mark the trigger fix as proven until CI, UI Evidence and Android Build complete successfully on one exact SHA.
- Last known green candidate remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`: CI #49812315620 SUCCESS (443 Full Flutter tests + Simple Quality), UI Evidence #49812315693 SUCCESS, Android Build #49812315794 SUCCESS. Those results do not transfer to the new SHA.

## Root cause and decision
- There are two separate blockers: (a) the beta workflow path was not part of Android/UI path filters; (b) PR #339 has a very large divergent history and GitHub reports merge conflict state `dirty`.
- Do NOT merge PR #339 in its current state. The owner's broad authorization does not make an unsafe merge technically safe.
- Do NOT attempt an automatic merge/rebase through file-content writes. The available GitHub connector does not expose a safe rebase/cherry-pick workflow or a workflow-dispatch action.
- Safe recovery plan: establish the intended canonical source baseline and ownership of the 133-file PR diff; create a clean integration branch from the current main tip; transplant only reviewed, required changes from canonical-development in dependency-aware batches (not the full 1,474-commit ancestry); preserve all existing tests; then open a fresh PR and validate exact-SHA CI/UI/Android. Keep PR #339 open but HOLD until this comparison is complete.
- Once exact-SHA runs are green, invoke the existing TEST-BETA workflow through an authorized GitHub Actions dispatch. It remains a debug-key TEST/BETA prerelease, never a production release.

## Remaining acceptance/governance gates
- Physical device and owner acceptance: #560, #1448.
- Priority and medication schedule device-level verification: #1457, #1460.
- Required checks/ruleset: #19.
- Production signing: #185 (owner-controlled).
- Branch provenance audit: DEF-014.

## No unsupported claims
- No application/test defect was reproduced in this audit.
- No source test was removed, skipped or weakened.
- No test run was interrupted.
- No merge, tag, TEST-BETA release or production release occurred.
- This checkpoint is documentation-only after the workflow integration commits.


## Checkpoint 127 — 2026-12-17

- Live HEAD `be967385278185b046ce91706785163d5a1c113c`; PR #339 OPEN/DRAFT/UNMERGED/HOLD and not mergeable (`dirty`). Main comparison is diverged: +1,478/-1; PR diff 134 files.
- Four commits since Checkpoint 126 are docs-only. No app/test/workflow/dependency/schema files changed in that interval.
- Live Actions in-progress query returned zero; exact current-HEAD push/PR runs absent. No run cancelled/rerun/dispatched.
- Last green app/test SHA remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` (CI 443 + Simple, UI, Android all SUCCESS); this is not proof for the current HEAD or TEST-BETA integration.
- Safe path: clean integration branch from current main, review and transfer only necessary changes in dependency order, preserve tests, validate one exact SHA. No safe rebase/cherry-pick or dispatch action is exposed by connected GitHub tools.
- No source defect was reproduced; no source/test change, merge, tag or release. Device/owner gates #560/#1448/#1457/#1460, governance #19, signing #185 and DEF-014 remain open.
- Detailed checkpoint: `docs/checkpoints/CHECKPOINT_127_2026-12-17.md`.


## Checkpoint 132 — 2026-12-17 — mainline medication timing and D-052 presentation audit

### Repository and integration state
- Latest observed main source commit: `28f20ff18615b44777219b710dc65b3d0409709b` (PR #1482).
- Focused clean-main integrations:
  - PR #1480 merged at 2026-12-17T10:32:44Z. Exact head `0adfd9adde9637293d9b66080c4173d9cf24918d`; CI run `50026265105` (Full + Simple quality), UI Evidence run `50026265112`, and Android Build run `50026265107` all terminal SUCCESS. Android's six jobs, including emulator recovery and release evidence, are SUCCESS.
  - PR #1481 merged at 2026-12-17T11:24:13Z. Removes an undocumented +/-10-minute grace window; only the exact planned instant is on-time, earlier is early, later is late. Regression tests cover exact match, one-second/ten-minute deviations, missing schedule, timezone-equivalent instants and elapsed difference.
  - PR #1482 merged at 2026-12-17T12:43:06Z. Corrects picker precision: compare epoch-minute buckets, so any actual timestamp in the selected minute is on-time; adjacent minutes are early/late. Seconds-level elapsed-difference reporting remains precise. Regression tests cover minute boundaries, exact match, missing schedule and UTC/local equivalence.
- For the latest main SHA `28f20ff...`, commit-filtered workflow queries for push and pull_request returned no run records, and combined status returned an empty list. This is inconclusive, not a pass/fail result and not proof that every repository workflow is idle. No run was cancelled, stopped, rerun or dispatched.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; the canonical branch remains substantially diverged from main and the PR is not a safe merge path. Do not force-merge, rebase or rewrite its history.

### D-052 — source-level presentation audit on current main
- Audited `lib/features/timeline/presentation/tracked_subject_detail.dart`, `lib/features/timeline/presentation/follow_up_editor_screen.dart`, and `lib/features/timeline/application/record_medication_consumption.dart`.
- The approved model remains one canonical medication follow-up with stable-ID `MedicationConsumptionRecord` children embedded in its canonical Timeline record; no parallel Timeline item/store/repository/scheduler is required.
- The detail screen expands each consumption record into its own presentation entry, sorts follow-ups and consumption events together by their own event timestamps (newest first), and renders each consumption in its own outlined card keyed by the stable record ID.
- Each consumption card displays planned time, actual time, amount/unit when present, timing classification, and a record-specific edit action. Editing passes the stable record ID to `updateConsumptionRecord`; the application updates that record while retaining its ID, scheduled time, medication snapshot and sibling records.
- First-dose creation remains atomic through the existing repository capability; the draft is not separately persisted. Reminder schedule fields remain separate from actual consumption time.
- The shared follow-up editor is used in a bounded sheet for Home and Detail; its existing field hierarchy includes occurrence date/time, scheduled date/time, reminder, recurrence and follow-up status. This is a source audit, not proof of full UX acceptance on every viewport/theme/device.
- No reproducible D-052 production defect was established in this read-only pass. Therefore no speculative schema migration or source edit was made. Existing tests were not removed, skipped, weakened or rewritten.

### Exact evidence and next action
- The exact successful CI/UI/Android evidence listed above belongs to PR #1480's exact head, not automatically to the later #1481/#1482 commits or the latest main tip.
- The connected commit-filtered workflow/status queries did not expose exact-head runs for `28f20ff...`; do not claim new current-head validation from empty responses.
- Continue with a focused D-052 acceptance audit of the actual editor/detail hierarchy: RTL, narrow viewport, Light/Dark, independent record edit, sibling/schedule preservation, reminder-vs-scheduled-vs-actual time separation, and accessibility. Add a regression test only for a reproduced failure; preserve every existing assertion.
- Before any source/test push, re-check Actions state and preserve all in-flight runs. The available connected GitHub actions in this session do not expose a safe local Flutter runner or workflow-dispatch operation.
- Remaining non-automated/release gates: physical-device acceptance #560; owner/personal-beta acceptance #1448; priority/medication schedule acceptance #1457/#1460; required-check governance #19; production signing #185; and DEF-014 provenance audit.
- No merge, tag, TEST/BETA publication, production signing mutation or public release was performed in this checkpoint.



## Checkpoint 133 — 2026-12-17 — D-052 unbounded-width layout hardening

### Starting point and repository truth
- Continued from Checkpoint 132 on `canonical-development`.
- PR #339 is still the only open PR: OPEN / DRAFT / UNMERGED / `orchestrator:hold`; head before this slice was `a2ae1cd9544581c89b870226fa21136e90a510e8`.
- Live comparison before this slice: `main` = `28f20ff18615b44777219b710dc65b3d0409709b`; canonical-development was 1515 commits ahead and 5 behind, with 140 changed files and `mergeable=false`. This is not a safe merge/rebase path.
- Do not force-merge, rebase, retarget or rewrite PR #339. Preserve the existing canonical history and all previously merged mainline fixes.

### D-052 root-cause hardening
- The shared `TimelineDateTimeFieldGroup` already chose vertical fields when width was unbounded, but its enclosing `TimelineEditorSection` unconditionally used `CrossAxisAlignment.stretch` and an `Expanded` title in a Row. Those outer constraints were not adapted to an unbounded parent, so the fallback was not end-to-end safe.
- Added an explicit widget regression in `test/features/timeline/presentation/timeline_editor_fields_test.dart`: host the shared date/time group under a horizontal scroll view (unbounded width), assert no layout exception, and assert date/time controls stack vertically.
- Root fix in `lib/features/timeline/presentation/timeline_editor_fields.dart`: the section now detects bounded width. Bounded layouts retain full-width stretch and expanded title; unbounded layouts use start alignment, a shrink-wrapped header row, and no flex child. This keeps the existing >=340dp paired-control rule and narrow vertical fallback unchanged.
- Scope is Full shared editor presentation only. No domain model, storage schema, scheduler, backup codec, Simple code, or user data changed.

### Commits
- Regression test: `a30892a3530e535062d4ac14aa96d2f5116da589`.
- Layout fix: `edc88eacedc66f7483a3fe7d2cd42582b1678aea`.
- The fix commit changes only the shared editor section source; the preceding test commit changes only the D-052 widget test.

### Validation and experiment safety
- Queried exact-head push and pull_request workflow runs for both commits, and combined status for `edc88e...`: no workflow-run records or status checks were returned.
- This is not proof that all repository Actions are idle. The available connected GitHub tools do not expose a global active-run inventory or workflow-dispatch operation. Do not claim CI/UI/Android success for this slice.
- No run was cancelled, stopped, rerun or dispatched. No in-progress experiment was intentionally touched.
- The repository workflows are configured for `main` push and PRs targeting `main`; PR #339 remains Draft/HOLD. The absence of exact-head runs/status is an unresolved validation blocker, not a green result.
- No local Flutter/Dart execution runner is available in this session. The new regression and fix remain **PENDING exact-SHA automated validation**.

### Remaining work / next safe action
1. Obtain a safe way to run the repository's existing Flutter CI, UI Evidence and Android Build against exact source/test SHA `edc88e...`; do not mark PR #339 ready or bypass HOLD merely to force checks.
2. Confirm the new unbounded-width regression passes and existing bounded/narrow Light/Dark cases remain green. If it fails, fix the actual layout exception without weakening assertions.
3. Continue D-052 form hierarchy review: planned dose time, actual consumption time and reminder remain distinct; verify create/edit, RTL, narrow/wide, Light/Dark and accessibility.
4. Keep D-052 core event model unchanged; no first-class duplicate TimelineItem migration without a reproducible requirement.
5. Reconcile the 5-commit mainline drift through reviewed, dependency-aware integration only; preserve the full canonical history.
6. Complete device/owner gates #560 and #1448; real notification/restart and hands-on backup/restore are not proven by emulator evidence.

### Release disposition
- Product remains PARTIAL / NOT ACCEPTED for personal beta.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD.
- No merge, tag, APK publication, TEST/BETA release, production signing mutation or public release was performed.


## Checkpoint 134 — 2026-12-17 — D-052 nested unbounded-width fix
- Root cause: the Checkpoint 133 outer-section fix left unconditional stretch inside the date/time group and reminder group.
- Source fix: `1e2799587dd9e0ebb82c6ed4b258f3c64c09c46d` — constraint-aware inner date/time and reminder columns.
- Regression test: `3d041a824dcaf8afd13833a060e010afb056d4dd` — unbounded-width reminder group in RTL horizontal scroll; existing date/time regression retained.
- No production data model/schema, scheduler, backup, Simple app, or user data changed. No tests/assertions removed or weakened.
- Exact-SHA push/PR workflow queries and combined status returned no records. Validation remains PENDING; no CI/UI/Android pass is claimed. No workflow cancelled/stopped/rerun/dispatched; global active-run inventory unavailable.
- PR #339 remains OPEN/DRAFT/UNMERGED/HOLD; no merge, rebase, tag, APK publication or release.
- Detailed checkpoint: `docs/checkpoints/CHECKPOINT_134_2026-12-17.md`.


## Checkpoint 135 — 2026-12-17 — safe continuation / D-052 validation gate
- Continued from Checkpoint 134. User requested preserving in-progress experiments; no workflow was cancelled, stopped, rerun or dispatched.
- PR #339 remains OPEN/DRAFT/UNMERGED; observed head `2211d939a3515a2aca51e5f3c6d1981587e7c104`; GitHub reports `mergeable=false`.
- D-052 source fix `1e2799587dd9e0ebb82c6ed4b258f3c64c09c46d` and regression-test tip `3d041a824dcaf8afd13833a060e010afb056d4dd` remain the latest inspected source/test changes. Date/time and reminder groups now avoid unconditional stretch under unbounded width; the reminder regression checks that actions and recurrence remain present.
- Exact-SHA workflow queries returned no records for the PR docs head or tested source/test tip; combined status for the recorded main SHA was empty. These filtered empty results do not prove global Actions idleness or test success. D-052 validation remains PENDING / NOT PROVEN.
- No application/test/workflow/dependency/schema files changed. No local test execution, merge, rebase, history rewrite, tag, APK publication, signing mutation or release.
- Physical-device/owner acceptance #560/#1448, required-check governance #19, production signing #185 and DEF-014 provenance remain open. Product PARTIAL; release NO-GO.
- Detailed record: `docs/checkpoints/CHECKPOINT_135_2026-12-17.md`.
