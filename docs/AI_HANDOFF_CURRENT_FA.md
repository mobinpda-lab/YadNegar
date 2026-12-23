# YadNegar — Live AI Handoff

**Source of truth:** GitHub live main + exact-SHA workflow evidence.  
**Repository:** `mobinpda-lab/YadNegar`  
**Current main:** `e727c4521070f98ed43639beab7d8d18fcc49e4f`  
**Product scope:** Full-only.

## Continue from

Read `docs/AI_CONTINUATION_STATE.md` and the latest entry in `docs/checkpoints/CHECKPOINT_191_2026-12-23.md`. This file is a short pointer, not an independent source of project status.

## Execution rules

- Root cause first; minimal real code/test correction; exact-SHA validation; inspect artifacts; merge only after required gates; post-main proof; then checkpoint.
- Never cancel an active test, weaken a valid assertion, or claim a result from another SHA.
- Avoid duplicate Timeline/storage/reminder/scheduler/search foundations. Reuse canonical implementations.
- No Simple product path; no merge/rebase of historical divergent PR #339.
- Reports and documentation commits alone are not product progress.

## Latest verified work

- PR #1806 fixed Arabic-Indic medication amount parsing by reusing canonical `parseMedicationAmount`; regression uses `٢٫٥`. Merged and post-main CI/UI/Android proof succeeded on `c6700e862691a1365af14758f14e21acfcd9f819`.
- PR #1807 added changed-Dart-file formatter enforcement to existing CI; baseline audit found 139/165 legacy Dart files need formatting. Gate merged to current main `e727c4521070f98ed43639beab7d8d18fcc49e4f`.
- Current-main CI run 51415931891 passed (518 tests, Analyze, OSV, formatter gate). Current-main Android run 51415932203 was still running at Checkpoint 210; inspect its final status before claiming Android post-main proof.

## Open acceptance

- #1506 D-054 full medication edit/schedule/atomicity/notification/backup/restart matrix.
- #1448 / #560 real-device personal-beta acceptance.
- #224 physical notification delivery/reconciliation.
- #19 required-check ruleset administration.
- #185 production signing provisioning (separate from implementation and personal beta).

**Trigger:** `ادامه یادنگار`
