# YadNegar — Live AI Handoff

**Source of truth:** GitHub live `main` plus exact-SHA workflow evidence.  
**Repository:** `mobinpda-lab/YadNegar`  
**Product:** YadNegar Full only.  
**Last handoff refresh:** 2026-12-26.

## Continue from
1. Read `docs/AI_CONTINUATION_STATE.md`.
2. Read the latest numbered Checkpoint; current documentation continuation is Checkpoint 225.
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
- PR #1972's shared floating system and four-pattern foundations are already merged; see Checkpoint 224. Do not duplicate them.
- PR #2045 is OPEN / DRAFT / UNMERGED according to the latest audit. Freshly inspect its exact head, diff and checks. Its open questions include start-date mutability (`createdAt` is a creation timestamp), inline subject editing, mockup-level Timeline composition and long-press action affordance.
- Do not claim any PR #2045 checks passed until verified on its exact current SHA.

## Execution rules
- Root cause → minimal source/test change → exact-SHA tests → inspect logs/artifacts → merge only after required gates → post-main proof → Checkpoint.
- Never cancel active tests, weaken assertions or transfer evidence across SHAs.
- Documentation-only commits are not product progress.
- Preserve owner decisions; distinguish APPROVED, IMPLEMENTED and VERIFIED.
- Physical-device installation, real notification lifecycle, real-use backup/restore and owner acceptance remain separate gates.
- Production signing must remain fail-closed; no debug-key public release.

## Latest continuation — Checkpoint 226

- Current main SHA: `8367aa1b79626956c3c02229759ad406064f949e`.
- Read `docs/checkpoints/CHECKPOINT_226_2026-12-26.md` before making further changes.
- PR #2045: OPEN / DRAFT / UNMERGED; exact head `8833a4a940917d3fcafb1e689d6b4632e36cde8e`; CI/UI/Android runs queued.
- PR #2060: OPEN / DRAFT / UNMERGED; exact head `e37185cec196a7c61c1884ae279b72154f4cb129`; CI/UI queued and Android Build in progress.
- PR #2061: OPEN / DRAFT / UNMERGED; exact head `75dcd99ac92f4f1de2a729c3ee1ed25c01fcbfa0`; CI/UI/Android runs queued.
- PR #2059 is merged documentation only; do not count it as app implementation.
- Do not cancel active or queued tests. Never transfer results from an older SHA to a newer head.
- Preserve the approved detail mockup, four-pattern supplement, independent medication consumption/follow-up actions, date-only semantics and the +7-day detail preset contract.
- SQLite remains the only operational data source. No database or migration changes were made in these date/time PRs.
- Latest heads have not passed all required gates; do not merge or release until exact-SHA CI, UI Evidence and Android Build are green and source review is complete.
