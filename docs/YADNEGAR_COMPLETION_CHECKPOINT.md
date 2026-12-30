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

## 46. Prevent unsafe deletion of subjects with dependent follow-ups — 2026-12-04 (UTC; historical behavior superseded)
- Historical record only: the initial P0 audit temporarily blocked deletion of subjects with dependent follow-ups to prevent orphaned records. That guard was later superseded by the owner's explicit D-040 decision requiring complete cascade deletion after clear confirmation.
- Current implementation is in `JsonFileTimelineRepository.deleteById()`: it computes the full descendant tree and removes it in one existing storage transaction. Medication consumption history is embedded in medication entries and is removed with those descendants; unrelated subjects remain.
- Current repository regression coverage verifies removal of the subject, linked follow-up, medication entry/history, preservation of unrelated records, and completed storage write. Detail UI warns with dependent follow-up and medication-history counts, requires explicit confirmation, cancels linked reminders, and attempts reminder restoration if storage deletion fails.
- The earlier `TimelineItemHasFollowUpsException` / block-delete behavior must not be treated as current product behavior. See the 2026-12-17 reconciliation in Checkpoint 142 and Issue #1401 D-040.
- Physical-device acceptance of deletion and notification cancellation remains open; automated tests do not substitute for owner/device acceptance.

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

## 26. تطبیق زنده تصمیم حذف موضوع و بازخوردهای مالک — 2026-12-17
- تصمیم D-040 مالک محصول، حذف کامل موضوع به‌همراه تمام پیگیری‌ها و سوابق مصرف داروی وابسته را پس از تأیید صریح الزامی می‌کند.
- ممیزی main در SHA `ef019ab8027353cba2e6d4cab379b0ae596d1ab4` تأیید کرد که `JsonFileTimelineRepository.deleteById()` در یک تراکنش درخت کامل فرزندان را حذف می‌کند؛ تست Repository حذف والد/پیگیری/رکورد دارو و حفظ موضوع نامرتبط را بررسی می‌کند.
- صفحه جزئیات تعداد پیگیری‌ها و سوابق مصرف را در هشدار حذف نشان می‌دهد، تأیید «حذف کامل» می‌گیرد، اعلان‌های مرتبط را لغو می‌کند و در صورت شکست حذف ذخیره‌سازی برای بازگرداندن اعلان‌های لغوشده تلاش می‌کند. تست UI مسیر تأیید/انصراف موجود است.
- ممیزی همچنین وجود انتخاب نوع موضوع در فرم ایجاد و ویرایش، همگام‌سازی عنوان دارو، رنگ سبز مدت سپری‌شده، کارت مستقل هر سابقه مصرف، انتقال مدیریت پروژه به ابزارهای بیشتر و پنهان/نمایش Bottom Navigation با جهت اسکرول را در سورس/تست‌های main یافت. از پیاده‌سازی مجدد این موارد خودداری شود.
- Issue #1401 همچنان باز می‌ماند تا آزمون واقعی دستگاه، اعلان‌ها، و پذیرش نهایی مالک انجام شود. سبزی CI/UI/Android به‌تنهایی این پذیرش را نمی‌بندد.
- مرجع مسیر ادغام: نظر جدید مالک در Issue #1448 مسیر clean PR #1480 و اصلاحات بعدی مبتنی بر main را مجاز کرده و شرط قدیمی PR #339-only را supersede کرده است؛ PR #339 همچنان dirty/divergent و غیرقابل ادغام یک‌جا است.


## 27. اصلاح زمان‌بندی اولیه مصرف دارو — 2026-12-20 (Checkpoint 163)
- علت ریشه‌ای در `FollowUpEditorScreen.initState`: زمان ساختگی now+8h برای اولین مصرف بدون لنگر واقعی و جایگزینی null ذخیره‌شده هنگام ویرایش.
- اصلاح ادغام‌شده در PR #1588؛ SHA سر PR `d69a90e0eb336999b20c67cdde41e3f212e52d52`، SHA main پس از ادغام `f07389b184f5f85479030fb780c82c211f5c56c0`.
- دو آزمون بازگشتی اضافه شد: نبود زمان برنامه‌ریزی برای روش ثابت از اولین مصرف تا ثبت مصرف واقعی، و انتخاب نوبت معتبر بعدی برای ساعت‌های روزانه.
- CI #50646547324، UI Evidence #50646547425 و Android Build #50646547337 همگی روی همان SHA سر PR SUCCESS شدند. Android شامل ساخت Full/Simple APK، نصب کنارهم و بازیابی اطلاعات روی Emulator، release-readiness، release-draft و release-approval است.
- شواهد: smoke recovery artifact `17374897737`؛ smoke result `17374693127`؛ readiness `17375295922`؛ release draft `17375305836`؛ release approval `17374677507`؛ release candidates `17374651943` و Simple candidate `17374572185`.
- وضعیت: IMPLEMENTED + VERIFIED + MERGED. پذیرش گوشی فیزیکی/مالک و دوره استفاده واقعی هنوز باز است. Candidateها Release-mode با Debug signing هستند؛ انتشار عمومی یا امضای Production انجام نشده است.
- جزئیات کامل و مرزبندی پذیرش در [CHECKPOINT_163_2026-12-20.md](checkpoints/CHECKPOINT_163_2026-12-20.md) ثبت شده است.


## 28. ویجت مرجع و اصلاحات رابط راست‌به‌چپ — 2026-12-21 (Checkpoint 164)
- تغییرات محصول در PR #1591 ادغام شد؛ SHA کد PR: `98a1d80a3a5a4ec5ff2df6c24c38de2c057a22f1`؛ SHA ادغام main: `9bc40731cfe14ce922e952e47de4f986e6714938`.
- ویجت بومی با زمینه هلویی، گوشه‌های گرد، سربرگ گرم‌تر و ردیف‌های فشرده راست‌چین بازطراحی شد. فیلتر پیش‌فرض بازه شناور هفت روز آینده از لحظه فعلی دستگاه است؛ فیلترهای امروز و همه حفظ شده‌اند.
- آخرین پیگیری هر موضوع از همان رویدادهای Timeline اصلی استخراج و در ویجت نمایش داده می‌شود؛ تاریخچه یا مخزن موازی ایجاد نشده است.
- دکمه مصرف/پیگیری در سمت راست فیزیکی RTL قرار گرفت، آیکون نوع موضوع از کارت خانه حذف شد و عنوان بسم‌الله خط زمانی سفید شد. آزمون‌های بازگشتی مربوط افزوده شدند.
- CI #50654725404 (quality، simple-quality و recovery-controller-tests)، UI Evidence #50654725438 و Android Build #50654725413 همگی روی SHA دقیق PR SUCCESS شدند. Android شامل ساخت، smoke/recovery، APK ساده و ارزیابی آمادگی انتشار است.
- Artifactها: release candidates `17379081015`؛ debug APKs `17378217673`؛ smoke evidence `17377749748`؛ smoke result `17378472527`؛ readiness `17378937494`؛ release draft `17379041949`؛ release approval `17378598197`؛ Simple APK `17377814309`.
- یک خطای واقعی lint در نسخه اولیه مربوط به ترتیب آرگومان‌های TextButton بود؛ اصلاح شد و نسخه جایگزین با همه gateها موفق شد. هیچ آزمون معتبر حذف یا تضعیف نشد و اجرای قبلی Android لغو نشد.
- وضعیت: IMPLEMENTED + VERIFIED + MERGED. بررسی ظاهری ویجت روی گوشی مالک، پذیرش فیزیکی، و دوره هفت‌روزه استفاده واقعی هنوز باز است. APKها کاندید آزمایشی‌اند؛ امضای تولیدی/انتشار عمومی/Tag انجام نشده است.
- جزئیات کامل شواهد و محدودیت پذیرش در [CHECKPOINT_164_2026-12-21.md](checkpoints/CHECKPOINT_164_2026-12-21.md) ثبت شده است.


## 29. ثبت و بستن بازیابی lint — Checkpoint 165 — 2026-12-21
- خطای واقعی `sort_child_properties_last` در TextButton در فایل `tracked_subject_home.dart` روی SHA اولیه شناسایی و با جابه‌جایی ترتیب `style` و `child` اصلاح شد.
- اصلاح محصول در PR #1591 ادغام شد؛ SHA کد تأییدشده `98a1d80a3a5a4ec5ff2df6c24c38de2c057a22f1` و SHA ادغام محصول `9bc40731cfe14ce922e952e47de4f986e6714938`.
- CI #50654725404، UI Evidence #50654725438 و Android Build #50654725413 روی همان SHA موفق شدند.
- Checkpoint 165 در PR #1594 ادغام شد؛ SHA ادغام مستندات `1d098556c48db102cba0b99837d68f989d78ebea`.
- این مورد صرفاً ثبت شواهد و بستن escalation است، نه پیشرفت جدید کد محصول.
- جزئیات: [CHECKPOINT_165_2026-12-21.md](checkpoints/CHECKPOINT_165_2026-12-21.md).

## 30. اصلاح ریشه‌ای مسیر Android Recovery و آزمون‌های Widget JVM — Checkpoint 167 — 2026-12-21
- ممیزی سه شکست Android Release smoke علت‌های مستقل را مشخص کرد: استخراج UID ناسازگار با Android 15، fixture قدیمی Schema 2 در برابر Schema 18، و smoke روی APK اشتباه به‌جای Release candidate واقعی.
- PR #1579 این مسیر را اصلاح کرد: UID از Package Manager، fixture کامل Schema 18، نصب و اجرای Full/Simple Release APK با بررسی checksum و اثبات بازیابی و جداسازی داده‌ها.
- روی SHA ادغام #1579 یعنی `7cb4b6a6da958ceceacaab585b2426b4491c9f77`: CI #50624577433، UI Evidence #50624577504 و Android Build #50624577431 همگی SUCCESS شدند؛ تمام شش job اندروید از جمله smoke/recovery و release-readiness موفق شدند.
- سه شکست آزمون Kotlin در run #50516250396 ناشی از استفاده مستقیم تست JVM از Android `org.json` بود. PR #1560 منطق pure Kotlin را جدا کرد و همان سه assertion را حفظ کرد.
- روی candidate اصلاح‌شده #1560، CI #50519417085 و Android Build #50519417093 موفق شدند؛ روی main merge SHA `9090860fa96996a6169ba6408c8bd84706fb9cc32` نیز Android Build #50522233883 موفق شد.
- escalationهای #1561، #1562، #1580، #1581 و #1582 پس از ثبت علت و شواهد جایگزین دقیق بسته شدند. شکست‌های تاریخی به‌عنوان شکست تاریخی باقی می‌مانند و pass شمرده نشده‌اند.
- D-054 دوباره ساخته نشد؛ پیاده‌سازی و آزمون‌های persistence در PR #1575 و آزمون‌های دقیق SHA آن حفظ شده‌اند.
- پذیرش گوشی واقعی/مالک، دوره هفت‌روزه بتا و امضای تولیدی همچنان باز هستند؛ هیچ انتشار عمومی یا امضای production ادعا نمی‌شود.
- جزئیات: [CHECKPOINT_167_2026-12-21.md](checkpoints/CHECKPOINT_167_2026-12-21.md).

## 31. اصلاح آینه وضعیت دارو در صفحه جزئیات — Checkpoint 168 — 2026-12-21
- علت ریشه‌ای: تراکنش Timeline پس از ثبت/ویرایش/حذف مصرف، داده ذخیره‌شده را درست به‌روزرسانی می‌کرد؛ اما snapshot درون‌حافظه‌ای صفحه جزئیات قدیمی می‌ماند و ممکن بود نوبت بعدی حذف‌شده همچنان نمایش داده شود.
- PR #1590 مسیر واحدی برای تازه‌سازی آینه یادآور فعال و موضوع اضافه کرد و آن را پس از ثبت، ویرایش و حذف مصرف به‌کار برد. آزمون رگرسیون حذف تنها رویداد مصرف و ناپدیدشدن کارت نوبت بعدی را پوشش می‌دهد.
- PR #1590 ادغام شد: candidate SHA `d9a210cc8bf6bf31152bfb8c6a343cc4e9fd27b5`؛ merge SHA `d60a5b855c108b2a479891a3e3efb770a9ede110`.
- شواهد exact candidate: CI #50651392715، UI Evidence #50651392642 و Android Build #50651392833 همگی SUCCESS؛ تمام شش job اندروید موفق شدند.
- نسخه محصولی بعدی `98a1d80a3a5a4ec5ff2df6c24c38de2c057a22f1` نیز CI #50654725404، UI #50654725438 و Android #50654725413 را با موفقیت گذراند.
- CI روی main SHA `b33f7bae669703e4a7d26ce46d60882a793b5989` نیز در run #50686920776 موفق شد: 480 آزمون Full و 38 آزمون Simple؛ هر سه job کیفیت، Simple و recovery موفق شدند. چون این SHA برای checkpoint مستنداتی است، UI/Android جدیدی به آن نسبت داده نمی‌شود.
- وضعیت: اصلاح کد IMPLEMENTED + VERIFIED + MERGED؛ پذیرش گوشی واقعی در #1401 و #1506 و دوره استفاده شخصی در #1448 همچنان باز است. امضای تولیدی/انتشار عمومی انجام نشده است.
- جزئیات: [CHECKPOINT_168_2026-12-21.md](checkpoints/CHECKPOINT_168_2026-12-21.md).


## 32. شکست نوشتن ناقص snapshot و اتمیک‌بودن حذف زنجیره‌ای — Checkpoint 169 — 2026-12-21
- علت ریشه‌ای: `JsonFileTimelineRepository._writeStorage` فایل staging با پسوند `.tmp` را می‌نوشت و اعتبارسنجی می‌کرد، اما اگر writer پس از نوشتن بخشی از فایل خطا می‌داد یا اعتبارسنجی snapshot شکست می‌خورد، فایل موقت ناقص باقی می‌ماند. فایل اصلی هنوز rotate نشده بود و داده اصلی دست‌نخورده می‌ماند، ولی artifact موقت نامعتبر باقی می‌ماند.
- اصلاح کد در PR #1597: کل مرحله نوشتن و اعتبارسنجی staging داخل try/catch قرار گرفت؛ در هر شکست، فایل موقت با `_tryDelete` پاک می‌شود و خطای اصلی با `rethrow` حفظ می‌شود. جابه‌جایی فایل اصلی/پشتیبان فقط پس از اعتبارسنجی موفق انجام می‌شود.
- آزمون رگرسیون جدید، نوشتن ناقص JSON و سپس پرتاب خطا را تزریق می‌کند و ثابت می‌کند موضوع اصلی، پیگیری وابسته، یادآور دارو، رویداد مصرف و موضوع نامرتبط همگی پس از بازگشایی repository باقی می‌مانند و فایل‌های `.tmp` و `.bak` وجود ندارند. آزمون‌های معتبر قبلی حذف یا تضعیف نشدند.
- PR #1597 با دو فایل تغییرکرده (repository و آزمون repository) و دو commit جلوتر از main بررسی شد؛ هیچ عقب‌ماندگی نسبت به main در زمان مقایسه وجود نداشت.
- exact PR head: `7b26a86315b9ef73ecd5d7301961f8b3a7ec89e8`.
- exact-head CI run `50723116215`: SUCCESS؛ jobهای quality، simple-quality و recovery-controller-tests همگی SUCCESS.
- exact-head UI Evidence run `50723116184`: SUCCESS.
- exact-head Android Build run `50723116160`: SUCCESS؛ همه شش job شامل android-build، simple-apk، android-smoke-recovery، release-readiness، release-draft و release-approval موفق شدند.
- PR #1597 ادغام شد؛ merge SHA و SHA فعلی main در زمان بررسی: `c2c65aaac19ed7ec64a0447849ea6cf2ae8969ff`.
- محدودیت شواهد: سه workflow موفق روی SHA دقیق PR head اجرا شده‌اند. پس از ادغام، در query مربوط به push برای merge SHA اجرای تازه‌ای برنگشت؛ بنابراین این Checkpoint ادعای اجرای مجدد CI/UI/Android روی SHA ادغام را ندارد. merge commit شامل همان تغییرات کد و آزمون تأییدشده است.
- وضعیت: IMPLEMENTED + VERIFIED روی exact PR head + MERGED. این مورد یک اصلاح واقعی کد و آزمون است، نه صرفاً تغییر مستندات.
- پذیرش گوشی فیزیکی/مالک و دوره استفاده شخصی در Issueهای #1401، #1506 و #1448 همچنان باز است. APKهای workflow کاندید آزمایشی‌اند؛ امضای تولیدی و انتشار عمومی انجام نشده است. PR #339 همچنان HOLD است و مسیر ادغام یک‌جای آن دنبال نمی‌شود.


## 33. پس از ادغام اصلاح snapshot: راستی‌آزمایی main و APK آزمایشی — Checkpoint 170 — 2026-12-21
- ممیزی ادامه‌دار پس از Checkpoint 169 روی مسیرهای مصرف دارو و حذف/ویرایش رویداد انجام شد. منطق ثبت، ویرایش و حذف مستقل مصرف در کد main از repository اتمیک استفاده می‌کند؛ رویداد مصرف، شناسه پایدار، زمان برنامه، زمان واقعی، مقدار/واحد و mirrorهای اولین/آخرین مصرف و نوبت بعدی را در تراکنش هماهنگ نگه می‌دارد. پیاده‌سازی مستقل حذف مصرف در PR #1564 و اصلاح staging failure در PR #1597 موجود است؛ این ممیزی مورد جدیدی برای تغییر کد اثبات نکرد، بنابراین تغییر تکراری یا مستنداتی به‌جای اصلاح محصول ساخته نشد.
- SHA کد محصول پس از ادغام PR #1597: `c2c65aaac19ed7ec64a0447849ea6cf2ae8969ff`. SHA فعلی main در زمان ثبت این checkpoint، پس از ادغام checkpoint مستنداتی 169: `694ec019f09e2fc78a931e14742f0061ded9bfe3`؛ تغییر بین این دو فقط مستندات Checkpoint 169 است و کد محصول عوض نشده است.
- Exact-main CI run #50725454597: SUCCESS؛ quality، simple-quality و recovery-controller-tests همگی SUCCESS.
- Exact-main UI Evidence run #50725454411: SUCCESS؛ job screenshots موفق.
- Exact-main Android Build run #50725454419: هنگام ثبت این checkpoint هنوز IN_PROGRESS؛ job android-build. تا تکمیل workflow، هیچ موفقیت نهایی Android یا release-candidate برای این SHA ادعا نمی‌شود و اجرای فعال متوقف/لغو/جایگزین نشده است.
- APK آزمایشی Full و Simple از همان SHA کد ادغام‌شده `c2c65aaac19ed7ec64a0447849ea6cf2ae8969ff` در run #50725454419 ساخته و artifact دیباگ آن آپلود شد: artifact `yadnegar-debug-apks`، ID `17406621510`، SHA256 `ab83d9bf576f293945876b8f4bd3363be693b3537c74654de2a05a1ffae40cc7`. دریافت از [GitHub Actions run #50725454419](https://github.com/mobinpda-lab/YadNegar/actions/runs/50725454419). Artifact تا 2026-12-28 اعتبار دارد. این APK امضای Debug و مناسب نصب/بتای خصوصی است، نه Production-signed.
- نسخه قبلی همان کد محصول روی exact PR head `7b26a86315b9ef73ecd5d7301961f8b3a7ec89e8` نیز CI #50723116215، UI #50723116184 و Android #50723116160 را با SUCCESS گذرانده بود؛ تمام شش job اندروید موفق بودند. اما این شواهد جایگزین نتیجه Android Build جاری روی merge SHA نیستند.
- وضعیت پذیرش: دستگاه فیزیکی/مالک و معیارهای خروج از بتای شخصی در #1401، #1448 و #560 باز هستند. PR #339 همچنان HOLD و traceability-only است. Production signing و انتشار عمومی انجام نشده و نباید از APK دیباگ چنین برداشتی شود.
- طبقه‌بندی: اصلاح محصول PR #1597 = IMPLEMENTED + VERIFIED روی exact PR head + MERGED؛ main CI/UI = VERIFIED؛ main Android Build = IN PROGRESS هنگام ثبت؛ APK Debug از main merge SHA = BUILT + UPLOADED؛ انتشار عمومی = NOT RELEASED.


## 34. تکمیل راستی‌آزمایی Android و تعیین وضعیت کاندید انتشار — Checkpoint 171 — 2026-12-21
- این به‌روزرسانی نتیجه نهایی اجرای فعال Checkpoint 170 را ثبت می‌کند؛ در طول بررسی هیچ workflow فعالی لغو یا جایگزین نشد.
- SHA کد محصول آزموده‌شده: `c2c65aaac19ed7ec64a0447849ea6cf2ae8969ff`. SHA فعلی main در زمان ثبت: `41c21d85eafd5a83644be280bd3b9e1396e6fb42`؛ commitهای پس از کد محصول صرفاً مستنداتی‌اند.
- CI run #50725454597: SUCCESS؛ quality شامل 481 آزمون Full موفق، simple-quality شامل 38 آزمون Simple موفق، و recovery-controller-tests نیز SUCCESS.
- UI Evidence run #50725454411: SUCCESS؛ job screenshots موفق.
- Android Build run #50725454419، attempt 2: SUCCESS؛ هر شش job (android-smoke-recovery، android-build، simple-apk، release-readiness، release-draft، release-approval) در وضعیت نهایی SUCCESS. تمام گام‌های build، بررسی artifact و upload موفق شدند.
- شواهد smoke روی emulator: نصب و اجرای Full Release candidate، startup/recovery، حفظ storage marker، پاک‌سازی staging، نصب و اجرای Simple Release candidate و جداسازی داده Full/Simple همگی PASS. این شواهد جایگزین پذیرش روی گوشی واقعی مالک نیست.
- Artifact کاندیدهای Release: `yadnegar-android-release-candidates`، ID `17406484261`، قابل دریافت تا 2027-01-04. مسیر دقیق APK کامل در ZIP: `app/outputs/flutter-apk/app-full-release.apk`؛ نام APK ساده: `app/outputs/flutter-apk/app-simple-release.apk`.
- Manifest نسخه `0.1.0+1`، application ID برابر `com.mobinpda.lab.yadnegar`، source_sha و validation_sha هر دو برابر SHA بالا را ثبت می‌کند. اندازه Full برابر 57,439,543 بایت و SHA256 آن `66652e3fb4e249ec2ae8b0283a6fe0f05191c1463da320a81f688b59eebaa433` است. اندازه Simple برابر 48,289,251 بایت و SHA256 آن `8da75be48db978c00a24c1b78f0b6964434525733fba093bc62b6145dc69bfee` است؛ checksum هر دو APK پس از استخراج مستقل با manifest تطبیق داده شد.
- تفکیک وضعیت انتشار مهم است: این فایل‌ها Release-mode candidate هستند و `debug-key-release-mode-not-production-signed`؛ بنابراین debuggable=false است، اما امضای تولیدی ندارند. Artifact تأیید انتشار #17406784716 صریحاً `candidate-ready-production-release-blocked` و `production_signing=blocked` را ثبت می‌کند. هیچ tag، GitHub Release، انتشار فروشگاهی یا تغییر signing انجام نشده است.
- ممیزی این مرحله خطای تازه و قابل‌تکرار در کد محصول اثبات نکرد؛ بنابراین اصلاح کد جدید یا آزمون تکراری ساخته نشد. اصلاح واقعی PR #1597 همچنان IMPLEMENTED + VERIFIED روی exact PR head + MERGED است؛ شواهد جدید main، CI/UI/Android را روی همان SHA کد ادغام‌شده تکمیل می‌کند.
- موارد پذیرش باز: #1401 (پذیرش محصول/گوشی واقعی)، #1506 (تکمیل و پذیرش همه سناریوهای ویرایش مستقل رویداد مصرف دارو)، #1448 (خروج از بتای شخصی و دوره استفاده) و #560 (پذیرش دستگاه فیزیکی). PR #339 همچنان HOLD / traceability-only است.
- وضعیت نهایی این checkpoint: کد محصول قبلی و اصلاح‌شده = IMPLEMENTED؛ exact-SHA automated CI/UI/Android = VERIFIED؛ دو APK Release-mode candidate = BUILT + checksum-verified + emulator-smoke-verified؛ production signing/public release = BLOCKED / NOT RELEASED؛ owner physical-device acceptance = OPEN.
- جزئیات: [CHECKPOINT_171_2026-12-21.md](checkpoints/CHECKPOINT_171_2026-12-21.md).


## 35. Medication first-dose anchor correction — Checkpoint 172 — 2026-12-21
- علت ریشه‌ای: مسیر ایجاد اولین رویداد مصرف، زمان برنامه‌ریزی‌شده هنگام تعریف دارو (`subject.scheduledAt`) را روی رویداد دوز اول کپی می‌کرد؛ بنابراین ثبت اولین «مصرف کردم» پس از زمان برنامه‌ریزی‌شده می‌توانست اشتباهاً «زودتر از موعد» تشخیص داده شود.
- اصلاح در PR #1601: زمان برنامه‌ریزی‌شده اولیه دیگر روی رویداد اول قرار نمی‌گیرد (`scheduledAt = null`). زمان واقعی اولین مصرف (`actualTakenAt`) مبنای شروع محاسبات و برنامه نوبت‌های بعدی می‌شود.
- آزمون رگرسیون دامنه: تعریف دارو در 10:00 و اولین مصرف واقعی در 10:05؛ رویداد اول فاقد scheduledAt، زمان واقعی 10:05 و نوبت بعدی با فاصله 8 ساعت برابر 18:05 را اثبات می‌کند.
- آزمون رابط کاربری قدیمی که رفتار متناقض را مطالبه می‌کرد اصلاح شد، نه حذف؛ انتظار جدید حفظ‌نشدن زمان برنامه‌ریزی‌شده برای رویداد اول را بررسی می‌کند و assertions مربوط به زمان واقعی، نوبت بعدی، یادآور و ذخیره‌سازی باقی مانده‌اند.
- PR #1601 با head نهایی `0ef860a0853810ac07b37b340eb20905361cba80` پس از موفقیت CI #50749219982 (482 آزمون Full)، UI Evidence #50749219914 و Android Build #50749219903 ادغام شد.
- Merge SHA و main در زمان checkpoint: `61b85a8de7dd89330527538dfe3a45595e3a1043`.
- اعتبارسنجی پس از ادغام روی همان merge SHA: UI Evidence #50755432921 SUCCESS؛ recovery-controller-tests و simple-quality در CI #50755432894 SUCCESS و گزارش آزمون Full شامل 482 تست موفق است، اما گردش‌کار CI هنوز در حال نهایی‌شدن بود؛ Android Build #50755432864 نیز هنگام ثبت این checkpoint در مرحله ساخت APK Full در حال اجرا بود. هیچ workflow فعالی لغو نشد.
- artifactهای PR head را به‌عنوان artifactهای main معرفی نکن؛ تا زمان ثبت این checkpoint، APK پس از ادغام main و checksum آن تأیید نشده‌اند.
- امضای تولیدی/انتشار عمومی انجام نشده است. پذیرش فیزیکی دستگاه و مالک و معیارهای محصول در #1401، #1506، #1448 و #560 باز هستند. PR #339 همچنان HOLD / traceability-only است.
- جزئیات و اقدام بعدی: [CHECKPOINT_172_2026-12-21.md](checkpoints/CHECKPOINT_172_2026-12-21.md).








## Checkpoint 215 — 2026-12-24

- Repository: `mobinpda-lab/YadNegar`
- Base/main SHA at checkpoint creation: `254fb2b53e8f80e5de91aab013461f711bd7565e`
- PR: #1896 — medication early-consumption canary-yellow light-theme regression coverage.
- Exact PR head under validation: `78cf6314d4da7073979ce67f967b8ca04209dbe0`
- PR remains OPEN and NOT MERGED. Do not treat PR-head artifacts as main artifacts.

## Root cause and implementation
- The added light-theme regression test was valid, but its long test name triggered a formatter rewrite under the repository's pinned Flutter/Dart 3.35.0 toolchain.
- Earlier manual formatting attempts did not match the formatter's emitted output; CI therefore failed at the formatting gate and correctly skipped the test step.
- The diagnostic formatter preview exposed the exact emitted formatting. The test name was shortened to a formatter-stable declaration.
- The temporary diagnostic workflow edit was reverted to the main workflow version; no diagnostic behavior remains in the PR diff.
- Existing dark-theme assertions were retained and normalized; the new light-theme test checks canary-yellow surface, border, label, icon, and absence of the generic warning color.
- No application runtime source was changed in this continuation. This is test coverage implementation, not a claim that a product runtime defect was fixed.

## Exact-SHA validation on 78cf6314d4da7073979ce67f967b8ca04209dbe0
- CI run #51600088287: SUCCESS.
  - quality job #159486417969: SUCCESS.
  - Credential leakage guard, locked dependency resolution, OSV scan, Analyze, Dart formatter: SUCCESS.
  - Flutter Test: **526 tests passed**.
  - recovery-controller-tests job #159486418431: SUCCESS.
- UI Evidence run #51600088196: SUCCESS.
  - screenshots job #159486418122: SUCCESS.
  - artifact `yadnegar-ui-evidence`, ID `17774381586`.
- Android Build run #51600088116: IN_PROGRESS at checkpoint creation.
  - android-build job #159486417424 passed privacy-policy verification, Java/Flutter setup and locked dependency resolution.
  - Full debug APK build: SUCCESS; debug identity verification: SUCCESS.
  - Debug APK artifact: `yadnegar-full-debug-apk`, ID `17772839101` (same exact SHA).
  - Android widget date-parser unit tests: IN_PROGRESS.
  - Full release-mode candidate build, provenance manifest and release-candidate artifact upload: PENDING.
  - Android workflow remains IN_PROGRESS; no release-candidate or final Android success is claimed.

## Other in-flight runs — preserved, not cancelled
The following earlier runs were left untouched:
- #51599992087 CI and #51599992107 Android Build on SHA `929f33957b87cc36a15b9cf49e45d9a0d63f1ed9`; UI Evidence #51599992478 completed SUCCESS.
- #51599964987 CI on SHA `e169dc97e20227fbfd4647ae9dec13c23af7e3d9`: SUCCESS; Android Build #51599964923 remains IN_PROGRESS. UI Evidence #51599964990: SUCCESS.
- #51598833885 Android Build on SHA `8bb8f4c5da59b3705217fa2aa3b110d237704374`: SUCCESS.
No active workflow was cancelled, stopped, or replaced.

## SQLite and release constraints
- SQLite remains the sole operational durable data store and the only source for Timeline backup snapshots. JSON is not to be reactivated as an operational backup source.
- Android backup privacy-policy gate passed on the exact PR head.
- Production signing credentials remain owner-controlled; no signing secret was invented, changed, or bypassed. This PR does not constitute a production release.
- Product/device acceptance and remaining roadmap gates remain open; automated tests do not alone establish full product completion.

## Follow-up — Release Readiness artifact collision and fix
- Previous Android run #51600088116 on SHA `78cf6314d4da7073979ce67f967b8ca04209dbe0`:
  - Android build, Android widget tests, release-mode candidate creation, candidate identity/provenance checks, and emulator install/launch/storage-recovery job succeeded.
  - Release-readiness gate failed because the workflow downloaded a duplicate/stale artifact with the shared name `yadnegar-smoke-result`; inspection of the downloaded ZIP showed only `status=failure` and `exit_code=1`, while the successful recovery job had separately uploaded a complete `status=success` proof artifact.
  - The successful proof included `sqlite_integrity=passed`, `foreign_key_check=passed`, `sqlite_migration_marker=passed`, `legacy_json_not_reactivated=passed`, and `staging_cleanup=passed`.
- Root cause: artifact naming was not isolated by workflow run attempt, allowing the release-readiness consumer to select an artifact from a different attempt with the same name.
- Corrective workflow change committed to PR #1896:
  - Smoke result artifact name now includes `github.run_id` and `github.run_attempt`.
  - Release-readiness downloads the matching run/attempt-specific artifact.
  - Release-readiness explicitly requires `status=success` before accepting the individual proof lines.
- Corrective SHA: `b08bd6d7b2f0d9c2e68ace8b9549b936221609f6`.
- Exact-SHA CI run #51604886288: SUCCESS; Flutter Analyze, formatter, and **526 Flutter tests passed**; Recovery Controller tests passed.
- Exact-SHA UI Evidence run #51604886324: SUCCESS.
- Exact-SHA Android Build run #51604886501: IN PROGRESS at checkpoint update. Debug APK build and identity verification succeeded; Android widget date-parser unit tests are still running; release candidate and readiness gates have not yet completed.
- The previous SHA run #51604813460, plus the corrective SHA's CI/UI runs, were not cancelled. No active run was stopped.
- PR #1896 remains OPEN / NOT MERGED. Do not merge until the exact-SHA Android Build, smoke recovery, and Release Readiness all pass.

## Final verification and merge
- Corrective PR #1896 was merged after every required exact-SHA check passed.
- Merged main SHA: `b15d6fc85677a4095fe1f079dec62c05332f7eaa`.
- Pre-merge corrective SHA fully verified: `b08bd6d7b2f0d9c2e68ace8b9549b936221609f6`.
- Corrective Android workflow run #51604886501: SUCCESS across all five jobs:
  - android-build: SUCCESS (debug APK, Android widget tests, release-mode candidate, manifest/provenance).
  - android-smoke-recovery: SUCCESS (full install, launch, recovery, storage marker, SQLite checks).
  - release-readiness: SUCCESS.
  - release-draft: SUCCESS.
  - release-approval: SUCCESS (approval package emitted; production signing remains explicitly blocked).
- Corrective CI run #51604886288: SUCCESS; 526 Flutter tests passed, Analyze and formatter passed, Recovery Controller tests passed.
- Corrective UI Evidence run #51604886324: SUCCESS.
- Attempt-specific smoke proof artifact: `yadnegar-smoke-result-51604886501-1`, ID `17775079353`; downloaded and inspected. It contains `status=success` and all expected proof fields, including SQLite integrity, foreign-key check, migration marker, legacy JSON non-reactivation and staging cleanup.
- Release-readiness artifact ID `17776137342`: `candidate-ready-production-release-blocked`.
- Release candidate artifact ID `17777016344`; manifest source SHA matches the tested SHA. APK SHA-256 independently recomputed from downloaded artifact: `6e6813c3ff0b1453d6ebdd60fe166c039d2923a67a8369486558487f109229ff`; manifest and SHA256SUMS agree. APK is non-debuggable and release-mode, but signed with debug key; it is NOT a production-signed release.
- Release approval correctly reports `production_signing=blocked`, `approval_state=blocked-production-signing`, and `mutation_performed=none`. No tag, GitHub Release, store publication, or production signing operation was performed.
- Post-merge main workflows triggered on SHA `b15d6fc85677a4095fe1f079dec62c05332f7eaa`: CI #51607018240, UI Evidence #51607018228, Android Build #51607018347. They were queued at the time of this checkpoint update and were not cancelled.
- Main merge is complete; post-merge verification remains a separate gate.

## Status
- Test coverage change: IMPLEMENTED.
- Exact-SHA CI: VERIFIED.
- Exact-SHA UI Evidence: VERIFIED.
- Exact-SHA Android Build on initial test SHA: FAILED at Release Readiness due to artifact collision; underlying Android build and smoke proof succeeded.
- Corrective SHA CI/UI: VERIFIED; Android Build / Release Readiness: IN PROGRESS.
- PR #1896: OPEN / NOT MERGED.
- Main branch unchanged by this checkpoint.
- Next action: verify CI/UI/Android workflows on merged main SHA `b15d6fc85677a4095fe1f079dec62c05332f7eaa`; production publication remains blocked until valid owner-controlled signing material is available. If Android fails, fix the root cause without cancelling any other active run and rerun on the new exact SHA.


## Final post-merge verification — supersedes earlier pending statuses
Date: 2026-12-24

- PR #1896 is MERGED. The resulting main SHA is `b15d6fc85677a4095fe1f079dec62c05332f7eaa`.
- Post-merge CI run #51607018240: SUCCESS on this exact main SHA. Analyze, formatter, 526 Flutter tests, and Recovery Controller tests passed.
- Post-merge UI Evidence run #51607018228: SUCCESS on this exact main SHA.
- Post-merge Android Build run #51607018347: SUCCESS on this exact main SHA. Debug APK identity, Android widget date-parser tests, release-mode candidate, and provenance manifest passed.
- Post-merge Android smoke/recovery job #159514647090: SUCCESS. Exact-run proof artifact `yadnegar-smoke-result-51607018347-1`, ID `17778125901`, was downloaded and inspected. It reports full release install/launch/recovery, startup, storage marker preservation, SQLite integrity, foreign-key check, migration marker, legacy JSON non-reactivation, and staging cleanup all passed.
- Post-merge Release Readiness job #159515942176: SUCCESS. Artifact ID `17777007540` was downloaded and inspected; source SHA and APK SHA-256 match the candidate manifest.
- Release candidate artifact ID `17777362920`; APK size 58,260,079 bytes; SHA-256 `eae62174898f88d20bf173a24cccffd46e82ca3c331e81f1bd823c24db3f3c31`. Manifest source SHA is exactly the merged main SHA. Candidate is release-mode and non-debuggable, but uses the debug signing key; it is NOT production-signed.
- Release readiness status is `candidate-ready-production-release-blocked`.
- Production Signing workflow run #51609043393 failed at its guard because all four owner-controlled GitHub Actions secrets were absent: `YADNEGAR_KEYSTORE_B64`, `YADNEGAR_STORE_PASSWORD`, `YADNEGAR_KEY_ALIAS`, and `YADNEGAR_KEY_PASSWORD`. This is a credentials/configuration prerequisite, not an application or SQLite test failure. No credentials were fabricated, no signing guard was bypassed, and no tag, GitHub Release, store publication, or production signing operation was performed.
- Release approval artifact ID `17777162274` explicitly reports `approval_state=blocked-production-signing` and `mutation_performed=none`.
- SQLite remains the sole operational durable data store and the only backup source; post-merge recovery proof confirms integrity and that legacy JSON backup was not reactivated.
- No active workflow was cancelled. The separate checkpoint-documentation PR #1902 is not a product-code change and must not be counted as technical progress.

### Final state
- Code/test/CI/UI/Android/recovery/readiness gates on merged main SHA: VERIFIED.
- Production signing and public release: BLOCKED pending owner-provided production keystore and credentials.
- No APK is represented as production-signed or ready for store publication.
- Next action: owner must configure the four production signing secrets in repository Actions secrets, then rerun the production-signing workflow against the exact current main SHA. After signing, verify certificate fingerprint, APK signature, SHA-256, and provenance before tagging or publishing.


## Post-merge verification update — main SHA 6100091c — 2026-12-24

This section supersedes any earlier pending status for the post-merge runs listed below.

- Verified main SHA: `6100091c85b9ccb5d4aef2f30cb9941ad7591044` (Checkpoint 215 documentation merge).
- CI run #51614094216: SUCCESS. Quality job #159533337903 and Recovery Controller job #159533338415 both succeeded. Credential leakage guard, locked dependency resolution, dependency inventory, OSV scan, Analyze and Dart formatting passed. Flutter test log explicitly reports **526 tests passed**. Quality evidence artifact ID `17779743279`.
- Android Build run #51614094295: SUCCESS across android-build, android-smoke-recovery, release-readiness, release-draft and release-approval jobs. Android widget date-parser unit tests and release candidate/provenance validation passed.
- Smoke/recovery job #159538742499: SUCCESS. Artifact `yadnegar-smoke-result-51614094295-1`, ID `17779918130`, independently inspected: install, launch, recovery, startup, storage marker, SQLite integrity, foreign-key check, migration marker, legacy JSON non-reactivation and staging cleanup all passed.
- Full smoke evidence artifact ID `17781235274` was downloaded and inspected. Its SQLite database was independently opened: `PRAGMA integrity_check` returned `ok`; `PRAGMA foreign_key_check` returned no violations. The observed database contains the canonical application tables; no parallel JSON backup source was activated.
- Release candidate artifact ID `17781125195`; APK size 58,260,079 bytes. Independently recomputed APK SHA-256: `d9dbd2ee7a81660b95976607e3c86ee5be5cdb08dae01f58ef12483685e1b080`, matching both candidate manifest and readiness artifact. Manifest source SHA matches this exact main SHA; application ID `com.mobinpda.lab.yadnegar`; version `0.1.0+1`; debuggable=false.
- Release Readiness artifact ID `17779203852`: candidate verified, install/launch verified, storage recovery verified; production signing blocked because candidate uses debug key and is not production-signed.
- Release Approval artifact ID `17780816018`: `approval_state=blocked-production-signing`, `mutation_performed=none`; no tag, GitHub Release or store publication was performed.
- No active workflow was cancelled.

### Updated status
- Exact-SHA CI on `6100091c...`: VERIFIED — 526 Flutter tests passed.
- Exact-SHA Android build, widget tests, smoke/recovery, Release Readiness and approval package: VERIFIED.
- SQLite integrity and foreign-key validation on captured emulator database: VERIFIED.
- Production signing/public release: BLOCKED pending owner-provided production keystore and credentials. Do not bypass the signing guard or represent the debug-key candidate as a production release.
- SQLite remains the sole operational durable data store and backup source. Simple version remains out of scope and must not be reintroduced.
- This update records verification evidence; it does not claim that all open product/device acceptance work or the full product roadmap is complete.


## 20. Calendar preference implementation and exact-SHA verification — 2026-12-27

See the complete evidence ledger in `docs/checkpoints/CHECKPOINT_242_2026-12-27.md`.

- PR #2377, `feat(calendar): add system/Jalali/Gregorian calendar preference`, merged to main as `a31480bcfb63a75a82f500b613832565298b3e3d`.
- Calendar selection now supports System / Jalali / Gregorian; Android ICU detection falls back to Jalali when unsupported. Shared formatter and shared single-date/date-range pickers use the active calendar; Gregorian grid respects the independent week-start preference. Existing Jalali picker, 24-hour time picker, temporal engine, Timeline model, SQLite schema, reminder scheduler and Home ordering were not rebuilt or changed.
- Root causes fixed during exact-head validation: missing AppFontWeights import on an intermediate SHA, formatter diffs, and two range-picker widget tests tapping below the scroll viewport. The tests now ensure visibility before taps; no valid test/assertion was removed.
- Pre-merge exact head `b4ff1cd9681aeb84d4ff2f15fcec9a7c3aa01586`: CI SUCCESS (**630 Flutter tests passed**), UI Evidence SUCCESS, Android Build SUCCESS, smoke/recovery SUCCESS, readiness SUCCESS. PR #2377's post-merge exact main SHA was then independently revalidated.
- Post-merge main SHA `a31480bcfb63a75a82f500b613832565298b3e3d`: CI run `52140183502` SUCCESS (**630 Flutter tests passed**); UI Evidence run `52140185644` SUCCESS; Android run `52140187751` SUCCESS across Android Build, smoke/recovery, Release Readiness, Release Draft and Release Approval workflows.
- Post-merge release candidate APK SHA-256 `14f9deaaff4b2dea4d12ff9a5711c6d02e3e863f47ef60420f545bcec8b398ec`; manifest source SHA matches main. Candidate is release-mode and non-debuggable, but signed with the debug key, not production-signed.
- Exact-run SQLite recovery evidence independently inspected: `PRAGMA integrity_check=ok`, `PRAGMA foreign_key_check` returned no rows, SQLite schema version 3, legacy JSON not reactivated. SQLite remains the sole operational data store/source for recovery.
- Production signing/public release remains BLOCKED by the debug-key candidate; approval artifact states `blocked-production-signing` and `mutation_performed=none`. No tag, GitHub Release, store publication or production signing occurred.
- The full product roadmap is NOT claimed complete. Physical-device calendar detection, device-local IANA timezone/DST and reminder acceptance, and the complete consumer-by-consumer calendar audit remain open. Existing Universal Event Timing, four-pattern detail system, Home ordering and central design foundations are reused, not recreated.


---

## Checkpoint 243 — 2026-12-27

- Calendar-label centralization merged through PR #2405.
- Main SHA: `0f671f4f80ade42257393487fdd97ae1d20fbf67`.
- Exact PR-head SHA `f2eaf012eed3c2e0585e8891c44cf866e60669f7`: 631 Flutter tests passed; UI Evidence, Android Debug/Widget tests, Release-mode candidate, provenance and SQLite smoke/recovery all passed.
- SQLite proof: integrity `ok`, foreign-key check empty, migration marker preserved, legacy JSON not reactivated.
- Release candidate is verified but production release remains blocked because it is not signed with the owner-controlled production key. No tag or production release was created.
- Post-merge main CI and UI Evidence passed; main Android Debug APK/package identity passed. The post-merge Android widget test was still active when this checkpoint was written and was not stopped.
- Remaining work is explicitly tracked in `docs/checkpoints/CHECKPOINT_243_2026-12-27.md`: UTC Instant persistence/display, per-event IANA zone identity for Planned/Next Action/Reminder, foreground timezone-change handling, full consumer audit, physical-device acceptance, remaining Central Design System migration and production signing.
- Full product completion is not claimed.


---

## Checkpoint 246 — 2026-12-28 — Event-scoped IANA timezone identity

This section supersedes earlier open status for persistence of event timezone identity and reminder scheduling by device-only zone. Full evidence is in `docs/checkpoints/CHECKPOINT_246_2026-12-28.md`.

- PR #2445 merged to main as `b8ebebc9e7b2ae3753433cabccd142c17d8951e1`. Exact tested PR head: `27de2ce599bb2b2d74af69c6fbf5fa2410ccab73`.
- `TimelineItem.timeZoneId` now stores the event IANA zone for Planned wall-clock values. Actual and Created/Recorded instants remain UTC.
- SQLite schema v4 adds nullable `time_zone_id`; legacy rows remain null and are not bulk-backfilled. JSON interchange/backup schema v22 persists the field; schema v21 and older remain readable with null zone.
- Existing ReminderScheduler uses the event zone for one-off, date-only, daily and weekly reminders. Legacy null-zone reminders keep device-local behavior; invalid zone IDs fail closed without mutating existing notifications.
- Exact-head CI run `52192276588`: SUCCESS, **653 Flutter tests passed**, Tehran contract 7/7 and Berlin contract 7/7, Analyze, Formatter, security scan and Recovery Controller passed.
- Exact-head UI Evidence run `52192277085`: SUCCESS.
- Exact-head Android run `52192276513`: Android Debug build, widget date parser, release-mode candidate, emulator Full install/launch/SQLite recovery and release workflow jobs succeeded.
- SQLite smoke evidence confirms integrity, foreign keys, migration marker and legacy JSON non-reactivation. All 15 changed main-file blob SHAs match the tested branch.
- Candidate APK SHA-256: `322cb586751941be943c0d5d1d41348b8499f5fd785b9976a63d18a4b5869bbf`; version `0.1.0+1`; application ID `com.mobinpda.lab.yadnegar`; debuggable=false. It remains debug-key signed and is not production-signed.
- Release Approval remains `blocked-production-signing`; no tag, GitHub Release, store publication or signing mutation occurred.

### Remaining product work

- Refresh already-open Home/Detail/Timeline views from SQLite after system time/date/timezone changes.
- Add event-zone presentation in relevant UI/export consumers and decide whether manual event-zone selection is required.
- Define and test DST gap/overlap behavior and cross-zone travel.
- Verify protected system broadcast delivery and actual reminder rescheduling on physical devices.
- Continue the consumer-by-consumer temporal audit. Calendar preference PR #2377, shared Jalali/24-hour picker, four-pattern detail system, approved Home sorting and SQLite remain existing foundations and must not be rebuilt.

**Status:** event-scoped IANA zone identity is IMPLEMENTED, exact-head tested and merged. The remaining items are not claimed complete; overall product completion is NOT CLAIMED.


## Checkpoint 247 — 2026-12-28 — Central project and taxonomy color ownership

Full evidence: `docs/checkpoints/CHECKPOINT_247_2026-12-28.md`.

- PR #2473 merged to main as `76a2663ced7211d5a40b1f75d0151512c6a33070`; validated PR head: `a8e66ce02b0e47af86653e32ce980d5df189f0ea`.
- Project and taxonomy color palettes now have one central owner, `YadNegarProductColors`, while preserving the existing swatches and intentional eighth-color difference.
- Inline category and tag creation now use the same central default identity color.
- No existing SQLite color values, schema, backup contract or user records were changed.
- Exact-head CI: 662 Flutter tests passed; Analyze, formatting and Recovery Controller passed. Tehran contract 7/7 and Berlin portability contract 7/7.
- Exact-head UI Evidence, Android Build, full emulator install/launch, SQLite recovery/integrity/foreign-key checks, Release Readiness and Release Draft workflows passed.
- Release candidate source SHA: `a8e66ce02b0e47af86653e32ce980d5df189f0ea`; APK SHA-256: `848d55025a36f70f7f1da65263069a53f1c26d9910022bb785118a4969be2ff3`.
- Production signing/publication remains blocked because the candidate uses the debug signing configuration. No tag or public release was created.
- Source audit confirmed that OS time/date/timezone broadcasts and app resume already refresh the shared temporal context; Home, Timeline and Detail consumers reload from SQLite. See Checkpoint 247 section 6. This is implemented and is not a remaining task.
- Owner clarified the product market is Iran only. The next code audit must reconcile the supported `Asia/Tehran` product contract with the already-implemented event-scoped IANA zone persistence and legacy records. No historical timestamp conversion or bulk reminder rescheduling is authorized without exact data-preservation tests.
- Overall product completion remains OPEN.


## Owner architecture decision — SQLite-only persistence and backup (2026-12-30)

This decision supersedes all earlier statements in this historical completion record that allowed JSON interchange, legacy import, JSON backup, or JSON restore.

- SQLite is the sole source of truth for persistent application data and the sole storage/backup/restore infrastructure.
- There is no legacy dataset and no JSON migration requirement. JSON repository, JSON snapshot adapter, JSON backup service, JSON startup import, JSON restore selection and JSON-based encrypted envelope are removed.
- Plain backups are native SQLite database files. Encrypted backups are a binary authenticated container containing the same SQLite database payload.
- Restore must validate SQLite schema version, integrity and foreign-key relationships before atomically replacing application records; stable IDs, relations, event history and date/time precision must survive.
- Active implementation: PR #2833, branch `architecture/sqlite-only-storage-backup-2026-12-30`. The PR is Draft and has not been merged. Do not mark the decision VERIFIED until CI, Android Build, UI Evidence and migrated regression tests pass on the same final SHA and post-merge evidence is green.

