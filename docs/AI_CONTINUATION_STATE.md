# YadNegar — Live Continuation State

**Last verified:** 2026-12-23  
**Repository:** mobinpda-lab/YadNegar  
**Branch:** main  
**Exact main SHA:** e727c4521070f98ed43639beab7d8d18fcc49e4f  
**Product scope:** Full-only

## Execution contract

GitHub live main and exact-SHA workflow evidence are authoritative. The required chain is:

Root cause → minimal code/test correction → exact-SHA tests → inspect logs/artifacts → merge after gates → post-main proof → checkpoint.

- Never cancel or stop an active test run.
- Never remove or weaken a valid test/assertion to obtain a green result.
- Do not create speculative code changes without a reproducible defect.
- A documentation-only commit is not product progress.
- Keep one canonical implementation for Timeline, medication, reminders, persistence and scheduling.
- No active Simple product path; historical Git records remain only for audit.
- Do not merge or rebase the historical divergent PR #339.

## Latest merged product correction — PR #1806

- Fix: medication consumption edit UI now uses canonical `parseMedicationAmount` for both validation and save.
- Root cause: duplicated UI parser accepted Persian numerals but rejected Arabic-Indic numerals/separator.
- Regression: D-054 RTL Light/Dark widget test enters `٢٫٥` and verifies `2.5`, stable event ID and unchanged event count.
- PR head `30ffa66becc3178a4a4440548b878e5e493a1133`; merged main before CI standardization `c6700e862691a1365af14758f14e21acfcd9f819`.
- Exact PR CI: 518 tests + Analyze success; UI Evidence success; Android full chain success.
- Post-main c670 CI, UI Evidence and Android full chain all succeeded. Candidate checksum independently matched: `e6ab315e5b436a550e91b558f583b223a3b7b6f5b2cec0322463dc14f488b460`.

## CI standardization — PR #1807

- Added Dart formatter enforcement to the existing CI quality job for every changed Dart file.
- Uses `dart format --output=none --set-exit-if-changed`; full git history is fetched for exact base/head diff.
- Baseline audit: 139/165 Dart files need formatting (48 lib, 90 test, 1 tool); 26 already clean. A full-tree check exposed this debt. It was not hidden or mass-reformatted in a broad unrelated change.
- Policy: changed Dart files must be formatted; legacy debt is reduced incrementally.
- Exact PR head `5ee73f03db1a6738e50e7735a6dc3c989bf09479`: CI 518 tests + Analyze + OSV + formatter check success; Android full chain success; candidate checksum independently matched: `aa7fa349299e19eeef479bbefd5c47f493faf3f04f867a64e29b68dbd9041f2d`.
- Merged current main: `e727c4521070f98ed43639beab7d8d18fcc49e4f`.

## Current-main post-merge evidence

### CI run 51415931891 — SUCCESS
- Analyze clean.
- **518 Flutter tests passed.**
- Credential leakage guard passed.
- OSV scanner returned no findings.
- Changed-Dart formatter gate passed; no Dart files changed in the workflow-only merge.

### Android Build run 51415932203 — IN PROGRESS at Checkpoint 210
- Current active step when checkpoint was prepared: Build Full debug APK.
- Do not claim post-main Android success until the run and its dependent smoke/recovery/readiness/release jobs complete.
- PR-head Android full chain for the same workflow change passed on `5ee73f03db1a6738e50e7735a6dc3c989bf09479`; this is separate evidence and is not transferred to current main.

## Product architecture invariants

- One canonical subject root and child events in one shared Timeline.
- Canonical persistence: TimelineItem / JsonFileTimelineRepository; current schema v19.
- Each medication consumption is an independent Timeline event with stable identity; no parallel medication store, repository or scheduler.
- Scheduled/planned time and actual consumption time remain independent.
- Medication schedule modes: floating-from-last, fixed-from-first, daily-times.
- First actual consumption anchors schedule; setup-only future plan must not classify first actual event as early/late.
- Editing a consumption event updates its stable event; it must not append a duplicate or mutate siblings.
- One active reminder drives notifications; history events never schedule independent notifications.
- Persian/Jalali date handling and 24-hour analog clock: outer ring 1–12, inner ring 13–23 and 00.
- Date/time standardization applies only where date/time is displayed or edited.
- Full-only; no Simple code/UI/build/test/workflow/artifact path.

## Current acceptance queue

1. **#1448 and #560 — personal-beta physical-device acceptance:** install exact Full candidate on a real Android device; record device model/Android version; exercise create/read/update/delete, force-close/restart, persistence, background/resume and notifications with sanitized evidence.
2. **#1506 / D-054 — medication event editing acceptance:** planned time, actual time, amount and unit; stable event ID; no duplicate; unchanged siblings; all three schedule modes; early/on-time/late/unknown boundaries; notifications enabled/disabled; scheduler reconciliation; restart; backup/restore; write-failure atomicity; RTL light/dark. Arabic-Indic amount parsing defect is fixed; full matrix remains open.
3. **#224 — real notification acceptance:** permissions, delivery, cancellation/replacement, restart/reboot and restore reconciliation on a physical device.
4. **#19 — Required Checks:** repository ruleset administration gap; do not weaken branch protection.
5. **#185 — production signing:** owner/admin provisions release credentials only through GitHub Secrets or an approved secret manager. Never place signing credentials in chat, issues, commits or logs. Workflow must fail closed; never fall back to debug signing for production.

## Current standardization state

- Analyze clean; 518 Flutter tests green; credential leakage guard passed; OSV scan no findings.
- Changed Dart files now have an enforced formatter gate.
- 139 legacy Dart files remain formatter-drift debt; reduce incrementally without mass unrelated diffs.
- No physical-device acceptance is claimed from emulator tests.
- Release-mode candidate is not production-signed; no public release is claimed.

## Next steps

1. Let Android run 51415932203 finish without cancellation; inspect exact-main candidate, checksum, smoke and readiness artifacts.
2. If it fails, diagnose from the exact log and fix the root cause. If it passes, record exact-main proof.
3. Continue D-054/#1506 and real-device #1448/#560/#224 acceptance.
4. Reduce legacy formatting debt incrementally as product files are changed.

**Current status:** product fix merged and verified; formatter gate merged; current-main CI verified; current-main Android post-merge proof still in progress.
