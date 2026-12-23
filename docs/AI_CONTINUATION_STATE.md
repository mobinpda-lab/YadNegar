# YadNegar — Live Continuation State

**Last verified:** 2026-12-23  
**Repository:** mobinpda-lab/YadNegar  
**Branch:** main  
**Exact main SHA:** ca2bada47f89d9cfb7869d01072a35777a80722e  
**Product scope:** Full-only

## Source of truth and execution contract

GitHub live main and exact-SHA workflow evidence are authoritative. Do not infer success from stale checkpoints or transfer evidence between SHAs. The required chain is:

Root cause → minimal code/test correction → exact-SHA tests → inspect logs/artifacts → merge after gates → post-main proof → checkpoint.

- Never cancel or stop an active test run.
- Never remove or weaken a valid test/assertion to obtain a green result.
- Do not create speculative code changes without a reproducible defect.
- A documentation-only commit is not product progress.
- Keep one canonical implementation for Timeline, medication, reminders, persistence and scheduling.
- No active Simple product path; historical Git records remain only for audit.
- Do not merge or rebase the historical divergent PR #339.

## Exact-main evidence — ca2bada47f89d9cfb7869d01072a35777a80722e

### CI run 51396000390
- SUCCESS; both quality and recovery-controller-tests jobs passed.
- Flutter Analyze: `No issues found!`
- Flutter tests: **518 passed**.
- No target hit-test warning was found in the CI log.

### Android Build run 51396005529
- SUCCESS; all five jobs passed: android-build, android-smoke-recovery, release-readiness, release-draft and release-approval.
- Full debug APK and identity verification passed.
- Android widget date parser tests passed.
- Full release-mode candidate and provenance manifest passed.
- Emulator install, launch, startup, storage recovery, storage-marker preservation and staging cleanup passed.

### Exact-SHA artifacts
- Debug APK: `17689324625`
- Release candidate: `17691155340`
- Smoke/recovery evidence: `17691251305`
- Release readiness: `17690632806`
- Release draft: `17690881421`
- Release approval / rollback: `17690687813`
- Smoke result: `17690382308`

Candidate identity:
- Package: `com.mobinpda.lab.yadnegar`
- Label: یادنگار
- Version: `0.1.0+1`
- Source SHA: `ca2bada47f89d9cfb7869d01072a35777a80722e`
- APK SHA-256: `eea3237ebbd88c4c4d5e71e973716d3932ca1fd72c277704bf2a3ebe20ec4c17` (independently recalculated and matched)
- `debuggable=false`
- Signing: debug key; not production-signed.

Release state:
- Candidate ready for further personal-beta acceptance.
- Public production release blocked by missing production signing provisioning.
- No tag, GitHub Release or store publication was created.
- Signing is not a reason to stop product implementation or personal-beta testing.

### UI Evidence
No UI Evidence workflow was triggered for this exact SHA because the main update was documentation-only and the workflow path filters exclude these docs. Previous UI Evidence run `51387567108` belongs to parent product SHA `ccdec19b3b64370f0eaafa213ff4e01d080d7729`; do not claim it as an exact-`ca2bada47f89d9cfb7869d01072a35777a80722e` result. UI Evidence for this SHA is NOT RUN / NOT VERIFIED.

## Product architecture invariants

- One canonical subject root and child events in one shared Timeline.
- Canonical persistence: TimelineItem / JsonFileTimelineRepository; current schema v19.
- Each medication consumption is an independent Timeline event with stable identity; no parallel medication store, repository or scheduler.
- Scheduled/planned time and actual consumption time remain independent.
- Medication schedule modes remain floating-from-last, fixed-from-first and daily-times.
- First actual consumption anchors the schedule; setup-only future plan must not classify the first actual event as early/late.
- Medication consumption event edit updates the existing stable event; it must not append a duplicate or mutate siblings.
- One active reminder drives notifications; history events never schedule independent notifications.
- Persian/Jalali date handling and 24-hour analog clock: outer ring 1–12, inner ring 13–23 and 00.
- Date/time standardization applies only where date/time is displayed or edited.
- Full-only; no Simple code/UI/build/test/workflow/artifact path.

## Current acceptance queue

1. **#1448 and #560 — personal-beta physical-device acceptance:** install exact Full candidate on a real Android device; record device model/Android version; exercise create/read/update/delete, force-close/restart, persistence, background/resume and notifications with sanitized evidence.
2. **#1506 / D-054 — medication event editing acceptance:** planned time, actual time, amount and unit; stable event ID; no duplicate; unchanged siblings; all three schedule modes; early/on-time/late/unknown boundaries; notifications enabled/disabled; scheduler reconciliation; restart; backup/restore; write-failure atomicity; RTL light/dark.
3. **#224 — real notification acceptance:** permissions, delivery, cancellation/replacement, restart/reboot and restore reconciliation on a physical device.
4. **#19 — Required Checks:** repository ruleset administration gap; do not weaken the existing branch protection.
5. **#185 — production signing:** owner/admin provisions release credentials only through GitHub Secrets or an approved secret manager. Never place signing credentials in chat, issues, commits or logs. Workflow must fail closed; never fall back to debug signing for production.

## Latest continuation result

No reproducible product-code defect was found in this pass; therefore no speculative code change was made. D-054 event editing/deletion and active-schedule recalculation already exist in main with automated coverage. Physical-device acceptance remains the real product gate, not another documentation commit.

**Status:** exact-main CI and Android automation VERIFIED; exact-SHA UI Evidence NOT RUN; physical-device beta/notifications OPEN; public production release NOT PUBLISHED.
