
# YadNegar — Live AI Handoff

Source of truth: GitHub live main + exact-SHA workflow evidence.  
Repository: mobinpda-lab/YadNegar  
Current main: 75d1669b7c01315a0f9787715dd1c08c61c2cb20  
Product scope: Full-only.

## Continue from
Read docs/AI_CONTINUATION_STATE.md and the latest entry in docs/checkpoints/CHECKPOINT_191_2026-12-23.md. This file is a short pointer, not a second source of truth.

## Execution rules
- Root cause → minimal code/test correction → exact-SHA evidence → safe merge → post-main proof → checkpoint.
- Never cancel active tests, weaken assertions, or transfer evidence across SHAs.
- Reports/docs alone are not progress.
- Reuse canonical Timeline/storage/reminder/scheduler/backup/search foundations.
- Full-only; no Simple product path.
- Production signing must remain fail-closed; no debug-key public release.

## Latest verified changes
- PR #1806: fixed Arabic-Indic medication amount parsing using canonical parser; regression enters ٢٫٥; see Checkpoint 210.
- PR #1807: changed-Dart-file formatter gate added. Legacy drift remains 139/165 Dart files; reduce incrementally.
- PR #1811: fixed Android backup privacy policy. Cloud backups require E2E encryption; D2D transfer continuity remains; policy regression is part of Android Build.
- Current main 75d1669b7c01315a0f9787715dd1c08c61c2cb20: CI 51427403252 passed (518 tests + Analyze), UI Evidence 51427403341 passed, Android full chain 51427403189 passed all five jobs.
- Current Full candidate artifact 17703328406; APK SHA-256 5fd9914d8fb088c16cc720290436bef873313c3aea687f80e626659f020252db; 57,719,175 bytes; independently verified.
- Emulator install/launch/recovery and storage marker passed. This is not physical-device acceptance.

## Open acceptance
- #1506 D-054 full medication edit/schedule/atomicity/notification/backup/restart matrix and owner-device acceptance.
- #1448 / #560 physical-device personal-beta acceptance.
- #224 physical notification delivery/reconciliation.
- #19 required-check ruleset administration.
- #185 production signing provisioning (separate from implementation and personal beta).

Trigger: ادامه یادنگار
