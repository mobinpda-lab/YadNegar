# Owner clarification D-054 — 2026-12-16 — card spacing

This clarification supersedes only the exact 1 px external-gap requirement recorded in older D-028 / D-029 wording and Issues #723/#724.

- Adjacent item cards must have a small, visually balanced and consistent gap: enough to distinguish neighboring cards, never so large that the list feels loose.
- No exact pixel value is required for the external gap. Choose the rendered spacing according to content density, screen width, and Light/Dark presentation.
- Keep the remaining shared-card requirements: quiet neutral 1 px outline, approximately 16 px radius, low-contrast surface, no heavy shadow or nested cards, all item-owned content/actions and elapsed labels inside the card, readable internal padding, RTL and responsive wrapping.
- This is a presentation-only correction; it does not change product behavior, data, persistence or Simple/Full feature boundaries.
- The exact-gap wording in historical sections below is retained as history, but is no longer an active requirement.

---

# YadNegar — Current State & Continuation Checkpoint
Last reconciled: 2026-12-09 08:14 UTC — live exact-head reconciliation
Repository: mobinpda-lab/YadNegar
Default branch: main
Owner: Mobin

## Exact repository baseline

> Historical details below are retained for audit. The authoritative live candidate and gate results are in the final “Live exact-head reconciliation” section; older SHAs/statuses are not current.
- main SHA: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`
- Canonical consolidation branch created from the latest TimeJot UI candidate: `canonical-development`
- Initial canonical branch SHA: `2551efb10db6587fd563bfc638cc6bbfd4930b90`
- Canonical candidate recorded in the historical opening snapshot: `f3828bf496f234aa2a9ea93d10cd0ee80c4104bd` (SUPERSEDED by the live checkpoint appended below).
- Sole official PR to main: [#339](https://github.com/mobinpda-lab/YadNegar/pull/339), open draft; latest base main SHA `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- The source commit is PR #332 head. Its full change set is preserved as the canonical branch starting point. PR #332 was closed as superseded after creating official PR #339; no code was discarded.
- Main was not modified by this consolidation checkpoint.

## Live open PRs at audit
| PR | Head branch | Head SHA | Role / disposition |
|---|---|---|---|
| #335 | fix/timeline-reference-integrity-2026-12-06 | e1faa814a7880fad31a69b4f8899213b25734572 | Temporarily retargeted to canonical-development as a consolidation input; not an independent main PR |
| #332 | feat/timejot-inspired-home-ui-2026-12-06 | 2551efb10db6587fd563bfc638cc6bbfd4930b90 | CLOSED / SUPERSEDED; source changes preserved in canonical-development and official PR #339 |
| #331 | fix/android-build-on-test-changes-2026-12-06 | f26c84cca235b2255ed6745981bb943a71e691fd | Temporarily retargeted to canonical-development as a consolidation input; not an independent main PR |
| #283, #245, #242, #240 | docs/* | see GitHub PRs | Historical documentation proposals; reconcile unique content into canonical docs, then close as superseded |
| #223, #222, #217, #214, #213, #211, #210, #209 | factory/docs/automation | see GitHub PRs | Legacy automation/governance work; classify by current product value and dependencies; no separate product-development route |

## Exact-head workflow evidence — PR #332 candidate
Candidate SHA: `2551efb10db6587fd563bfc638cc6bbfd4930b90`
- Latest candidate before this checkpoint commit `29951651da78bdccf505d5aecf10ef19692feaf5`: Quality run #47655863997 on exact head `f3828bf496f234aa2a9ea93d10cd0ee80c4104bd`: SUCCESS (Analyze, dependency scan, full Flutter Test).
- Latest candidate before this checkpoint commit `29951651da78bdccf505d5aecf10ef19692feaf5`: Android Build run #47655863973 on exact head `f3828bf496f234aa2a9ea93d10cd0ee80c4104bd`: APK build SUCCESS; debug artifact `15990268398`; release-mode candidate artifact `15990596918`; Android emulator smoke/recovery job `146103775039` was still running at checkpoint. Artifact signing is debug-key release mode, NOT production signed.
- Latest candidate before this checkpoint commit `29951651da78bdccf505d5aecf10ef19692feaf5`: UI Evidence run #47655863962 on exact head `f3828bf496f234aa2a9ea93d10cd0ee80c4104bd`: SUCCESS.
No exact-head final acceptance is claimed.

## Consolidation PR state
- Official PR #339: `canonical-development` → `main`; draft and open. It is the only PR authorized to integrate product development into main.
- PR #332: closed as superseded; canonical branch starts from its exact head.
- PR #331 and #335: temporarily retargeted to `canonical-development` to transfer their unique CI and data-integrity changes. They are staging/consolidation inputs only and must be merged serially into canonical-development, then closed. They must never be merged to main independently.
- PR #339 latest live state before this checkpoint: `mergeable=true`, `mergeable_state=unstable`; draft remains open.

## Current product implementation carried into canonical branch
- TimeJot-inspired minimal subject home.
- Three bottom destinations: Events, Timeline, More.
- Date-range filter button beside Timeline search; active range chip and separate clear action.
- Subject detail uses a vertical history rail and next-action countdown/count-up.
- Mandatory «بسم الله الرحمن الرحیم» marker and widget test.
- Existing canonical TimelineItem/FollowUp and repository reused; no parallel Entry store.
- Photos and typed numeric variables remain future scope.
- Current UI code and tests must be re-audited after consolidation.

## Current main capabilities (from main README and canonical feature records)
- Flutter / Dart, Persian RTL.
- Shared TimelineItem / JSON persistence foundation.
- Quick Capture, Timeline, Search, Type and Date Range filters.
- occurredAt and createdAt semantics.
- Root subject and persistent follow-up history.
- Projects / taxonomy, reminders, Next Action, medication consumption history (Schema v11 implementation merged via PR #302).
- PDF / Print / Share and encrypted backup/restore.
- Crash-recovery and fail-closed restore regression coverage.

## Remaining work — execution order
1. Complete canonicalization of PRs #331 and #335: transfer unique changes into canonical-development serially; do not merge them to main separately.
2. Retest the combined candidate SHA: formatter, analyze, full Flutter test, migration/backup/restore, dependency/security, UI Evidence and Android Build.
3. Audit old open PRs #209–#283 and all branch pages; classify every branch as source to preserve, duplicate, stale/historical, or safely disposable. Never delete before compare and provenance review.
4. Close/mark superseded all extra PRs after their unique content is incorporated or explicitly rejected; maintain only one official PR from canonical-development to main.
5. Verify the three-tab UX, global Timeline correctness, query/date filter composition, inclusive end date, and that clearing date preserves query.
6. Complete real-device Android acceptance for reminders/notifications, restart, restore, permissions and critical data flows.
7. Resolve Issue #19 required-check enforcement or record an explicit Owner-approved risk exception.
8. Resolve Issue #185 signing through Owner-managed GitHub Secrets; do not request secret values in chat.
9. Decide Issue #292 native calendar synchronization; until approved, no calendar auto-sync or permission request.
10. Keep photos and numeric variables out of implementation until separate product/data decisions.
11. Run post-main exact-SHA CI/Android after the single official merge.
12. Complete release manifest, production signing, immutable release and rollback/monitoring evidence.
13. Obtain explicit Owner acceptance against every required row in the Unified Acceptance Matrix.

## Continuation command
When the user says «ادامه یادنگار», read this file and Canonical Governance first, fresh-audit GitHub, and work only on `canonical-development`. Do not recreate another PR/branch chain. Report concise Persian status with exact SHA and real evidence. This checkpoint is subordinate to fresh GitHub state and must be updated after every material change.


## Branch inventory and cleanup risk
- Live branch listing spans 3 pages: 219 branch refs in total, including `main` and `canonical-development` (217 other refs at audit time).
- There are many legacy feature, documentation, factory, CI, test, release and rebase branches. They are not all presumed disposable: some contain unique commits not yet merged into main. The available GitHub connector in this session exposes no branch-delete operation; no mass deletion was attempted.
- The first open-PR inventory returned 15 entries. PR #332 was closed as superseded; legacy PRs #209, #210, #211, #213, #214, #217, #222, #223, #240, #242, #245 and #283 were closed as non-canonical proposals (not merged; their source branches/commits were retained for audit). Exactly 3 PRs remain open: #339 (sole official PR to main), and #331/#335 (temporary staging PRs targeting canonical-development only).
- No mass branch deletion has been performed. Deleting branches before comparing their unique changes would risk losing product, release or recovery work. Branch cleanup remains BLOCKED pending full source/ancestry audit and a branch-delete-capable GitHub operation; the end-state requirement is not yet fully met.
- Repository default branch remains `main`; no repository default-branch change was made.


## PR retirement record
Closed as non-canonical, not merged: #209, #210, #211, #213, #214, #217, #222, #223, #240, #242, #245, #283. Their branch refs and commit SHAs are retained pending audit; closure does not mean their code was integrated or accepted.


## Latest execution details — 2026-12-06
- Quality run #47655863997: SUCCESS on SHA f3828bf496f234aa2a9ea93d10cd0ee80c4104bd; full Flutter tests passed, including the corrected 320px Home test.
- Android Build run #47655863973: build SUCCESS on same SHA; debug APK artifact 15990268398; release-mode candidate artifact 15990596918. This is explicitly debug-key signed and is not a production release.
- Android smoke/recovery sub-job 146103775039: still RUNNING at checkpoint; no emulator recovery pass claimed yet.
- UI Evidence run #47655863962: SUCCESS on same SHA.
- Exact-SHA evidence is invalidated by this checkpoint commit; fresh workflows must pass on the resulting latest PR #339 HEAD.
- PR #339 remains Draft; merge is blocked until latest SHA gates, device acceptance, branch hygiene and Owner approval are resolved.
- Open PR inventory: only #339. Non-main/non-canonical branch refs remain 217 at last inventory; safe branch deletion not performed because provenance/unique commits need review and no delete operation is exposed in the available GitHub connector.

## Product-first execution checkpoint — 2026-12-06 (latest)
- Latest canonical UI change: Events home vertical spacing tightened to reduce the dashboard feel and bring the subject list higher on screen; existing stats, next-action filters, project access, search and subject actions are retained.
- Regression guard added: on a 320px-wide home viewport, the «موضوعات» list heading must begin before 560 logical pixels; existing bismillah, navigation, no-date and history checks remain.
- Source commit: `9f546d90f2d7cdc5229feb23a66e347f1d41ab0d`.
- UI test commit: `611ce0e4284d8660605d88776f4ef218c3f91c39`.
- Previous exact candidate `df03d370a0875e352b312c86d6f895305f99fa22`: Quality run #47667909529 SUCCESS; UI Evidence #47667909482 SUCCESS; Android Build run #47667909523 build stage SUCCESS, including Debug and release-candidate APK artifact verification/upload. Android emulator storage-recovery proof was still running at last live read; do not mark complete.
- The two commits above advance the candidate beyond those successful runs. All exact-head checks must rerun on the new current SHA before integration.
- Latest UX evidence screenshot confirms the list-first Events direction, but physical-device acceptance is still required.
- Current delivery blockers remain: physical Android acceptance; required-check enforcement (Issue #19); Owner-managed production signing (Issue #185); native calendar synchronization decision (Issue #292); safe audit of legacy branch refs. No production release can be claimed until all gates pass.
- No main merge or release performed in this checkpoint.

## Execution checkpoint — 2026-12-06T15:46Z
- Canonical head: `1272f49ffd31f3a42e66fa99620c23e6538e5257`; canonical branch: `canonical-development`; official integration PR: #339 (open, Draft); main base: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Exact-head UI Evidence run #47668763806: SUCCESS. Deterministic UI evidence rendered and uploaded.
- Exact-head Quality run #47668763733: IN_PROGRESS at Test step. Dependency vulnerability scan and Analyze completed successfully; test suite not yet concluded.
- Exact-head Android Build run #47668763760: IN_PROGRESS at Debug APK build. Java/Flutter toolchain, font restoration step, and dependency resolution completed successfully; release candidate not yet built/verified.
- Previous candidate `df03d370a0875e352b312c86d6f895305f99fa22` had Quality and UI Evidence SUCCESS and Android build stage SUCCESS, but emulator storage-recovery proof was cancelled. These results are not substituted for exact-head validation.
- Latest UX change remains the compact Events home spacing and 320px list-position regression assertion. No feature removal or data-model rewrite was made in this cycle.
- Current top delivery gates: exact-head full test result; Android debug and release-candidate artifact verification; emulator/physical-device recovery acceptance; owner-configured production signing (Issue #185); required CI checks (Issue #19); calendar-sync product contract (Issue #292); safe legacy-branch audit.
- No merge, release, or destructive branch cleanup performed.


## Data-integrity execution checkpoint — 2026-12-06T15:54Z
- Latest source baseline before this checkpoint: `c7f0230cf6c41d56e5988ec5d01e8d7dfd71c7bc`; official PR #339 remains the only open integration route and remains Draft.
- Fresh exact-head evidence on that baseline: UI Evidence run #47669226013 SUCCESS; Quality run #47669225904 reached Analyze SUCCESS and was still executing full Flutter tests; Android Build run #47669225947 completed toolchain/dependency setup and was still building the debug APK. These runs are no longer exact-head evidence after the following test-fixture commit.
- Source audit confirmed the canonical entity model: Tracked Subject / root TimelineItem; FollowUp as child TimelineItem via parentId; Project; Category; Tag; Reminder metadata; Next Action; medication consumption records/history. There is no separate Entry database. Per-entry photos and typed numeric variables are not implemented and remain future scope. Native calendar sync is not verified/approved.
- Root data validation now applies to primary, staged, backup and explicit restore snapshots; it enforces unique IDs and parent/project/category/tag relationships. Schema remains v11.
- A real test-fixture defect was found: the Schema v10 medication migration test created a medication FollowUp pointing to `subject-1` but omitted the parent subject. This fixture became invalid when ordinary reads were hardened to validate relationships. Fixed the fixture by adding a valid parent subject while preserving the original v10 medication fields and migration assertions.
- Fixture correction commit: `3fcfb6b25e0a0ac499fd5373697bbd1b24bf00e9`.
- New candidate SHA is the commit above until this checkpoint update advances it. Fresh CI/Android evidence must run on the resulting latest SHA. No migration/schema behavior was weakened; no user data is transformed by this test-only correction.
- Remaining highest-risk validation: full migration matrix and identity/reference-preserving encrypted backup/restore; then Android restart/reminder acceptance on a physical device. Production signing (Issue #185) and required-check enforcement (Issue #19) remain external release blockers.
- No merge, production signing, release, or destructive branch cleanup performed.


## Cross-entity restore acceptance checkpoint — 2026-12-06T15:56Z
- Added a single end-to-end encrypted backup/restore regression covering stable IDs and links across Subject, child FollowUp, Project, Category and Tag.
- The test verifies both the entity identities and the persisted relationship fields after decrypt + restore through the existing JsonFileTimelineRepository. It introduces no second repository, data store or schema change.
- Test commit: `ea0f29fb4b6598da834cc3f6eafb3bc9bcaa8b52`.
- Combined with the preceding migration fixture correction, the new candidate requires fresh Quality, UI Evidence and Android runs. Existing runs on earlier SHAs are historical only.
- Product model remains Schema v11; no destructive migration or data rewrite was introduced.


## CI trigger root-cause checkpoint — 2026-12-06T15:58Z
- A second real delivery defect was found in `.github/workflows/android-build.yml`: the `push` path filter included `test/**`, but the `pull_request` path filter did not. This contradicted the documented requirement that test-only PR changes must run the full Android proof chain.
- Fixed the pull_request path filter to include `test/**`; no workflow stages or acceptance criteria were bypassed.
- Workflow fix commit: `3c7ed2e1af349491d974674a887f15bffb167e01`.
- The current exact candidate is advanced by this change; all prior workflow evidence is stale for merge and new exact-head Quality/UI/Android runs are required.
- The Android workflow includes debug APK, release-mode candidate, emulator startup/storage recovery, readiness, release draft and approval/rollback evidence. The release candidate is explicitly debug-key signed and cannot satisfy production signing.


## Failed-restore data preservation checkpoint — 2026-12-06T16:02Z
- Audited encrypted restore call chain: ciphertext authentication/decryption and full snapshot validation happen before the target repository write. Added a regression test that starts with existing target data, attempts restore using an incorrect password, and verifies the existing subject remains unchanged and source-backup data was not partially imported.
- Test commit: `dd8cd9b19397f56ce08128d9cba015db2360c4fc`.
- This test-only commit advances canonical-development; previous Quality/Android run results on SHA `88376906da18d3114bfc9d587bd5b021cc1e3865` are historical for merge purposes. UI Evidence on that prior SHA succeeded; its result does not certify this new commit.
- Latest exact-head CI/Android/UI must be observed before any readiness or merge decision.


## Schema v10 migration fixture correction — 2026-12-06T16:08Z
- Fresh exact-head Quality run #47670139576 on SHA 2fe6474bbd5ffeaff0866df878906268b8467cda failed: 247 tests passed and one failed.
- Root cause isolated from test logs: the Schema v10 migration fixture added a valid parent Subject for its medication FollowUp, but the parent record omitted required v10 serialized defaults `reminderRecurrence`, `reminderKind`, and `followUpStatus`. The decoder correctly rejected the malformed fixture; this was not evidence that valid v10 data migration failed.
- Corrected only the fixture by adding the canonical root defaults (`none`, `standard`, `open`). No production decoder validation was weakened and no schema version changed.
- Fixture correction commit: `3d43ee22a8ec113f06ae9e85be501a6f63d1651e`.
- On the previous SHA, analysis and dependency vulnerability scan passed; 247 tests passed, one failed on this fixture. UI Evidence succeeded. Android debug APK build and artifact verification succeeded; release-candidate APK build was still running at last poll.
- All evidence above belongs to SHA 2fe6474... and is historical after the fixture commit. Fresh exact-head Quality/UI/Android runs are required on the new HEAD before merge.
- Next action: verify the corrected migration test and complete full Flutter suite, then inspect Android release-candidate/emulator recovery result. PR #339 remains Draft; no merge or release.


## Migration fixture hardening follow-up — 2026-12-06T16:11Z
- Extended the Schema v10 migration test to read back the parent Subject and assert its required default recurrence, reminder kind and follow-up status survive decoding. This guards the exact fixture defect found in run #47670139576 and verifies the root/child relationship remains valid.
- The earlier fixture correction adds canonical v10 serialized defaults to the parent Subject; decoder validation remains strict.
- Follow-up test commit: `4da974434411fe386155020694cb1e66ab77ff74`.
- The workflow run on the prior fixture-only commit was cancelled after the subsequent checkpoint commit advanced the PR head. Do not treat it as a pass; latest-head Quality/Android/UI proof is still required.


## TimeJot home UX consolidation checkpoint — 2026-12-06
- Owner request implemented on `canonical-development`: bottom navigation labels are Persian («موضوعات»، «خط زمانی»، «بیشتر»); bottom navigation hides while the vertical list scrolls upward and returns while the user scrolls toward the top.
- Removed Home dashboard statistics, next-action filter strip and project quick-filter strip. The three-line menu now owns next-action, project, category and tag filters. Search remains the primary visible find control; filter selections compose with search.
- The Home remains list-first: subject rows, latest follow-up context, no-date subject visibility and quick capture are retained. No schema, repository, scheduler or data migration change.
- Reused the product lessons from Arvin's filter-sheet and primary-navigation patterns without importing Arvin models or coupling the repositories.
- Regression coverage updated for Persian labels, menu-based filtering, undated subjects and bottom-navigation auto-hide/show. The obsolete Today Center UI test was converted to verify the new menu behavior.
- Code candidate SHA: `f311a42b8edb550497100f8c5574ce3c12da474c`.
- Exact-candidate evidence on that SHA: Quality run #848 passed (Analyze, dependency vulnerability scan and 249 Flutter tests); UI Evidence run #304 passed; Android Build run #490 passed with verified/uploaded Debug APK and release-mode candidate manifest/checksum. The release-mode candidate is explicitly debug-key signed and is NOT production-signed.
- Official PR #339 remains open Draft and unmerged. No merge or production release performed.
- Remaining blockers: real Android device acceptance (Issue #16/A-16), production signing secrets (Issue #185/A-20), required status-check enforcement (Issue #19/A-19), accessibility and broader acceptance gates, and safe audit of old branches.
- This checkpoint documentation commit advances HEAD; all exact-SHA evidence above is for the preceding code candidate. Fresh Quality/UI/Android checks are required on the resulting documentation SHA before any merge decision.


## Exact candidate evidence reconciliation — 2026-12-06
- Candidate SHA recorded in official PR #339: `8c3fb60ccabf3b62e798a08d044f80b37c57a605`.
- Quality run #849 (`47675431343`): SUCCESS. Dependency vulnerability scan, Analyze and full Flutter Test steps all completed successfully.
- UI Evidence run #305 (`47675431268`): SUCCESS. Deterministic screenshot rendering and artifact upload succeeded.
- Android Build run #491 (`47675431280`): SUCCESS. Debug APK build/verification/upload and release-candidate build/verification/upload succeeded.
- Android emulator smoke/recovery job `146166184515`: SUCCESS. Exact-run debug APK download/verification, emulator startup/storage recovery proof and evidence upload all succeeded.
- Android release-readiness, release-draft and release-approval evidence jobs all succeeded. These are automation/evidence jobs, not production signing or Owner acceptance.
- Release candidate uses debug signing; no production-signed artifact or production release is claimed.
- This checkpoint update itself advances the branch SHA; all evidence above remains evidence for the preceding candidate only. Rerun exact-head workflows after this documentation commit.
- Still blocked: physical-device acceptance, required status-check enforcement (Issue #19), Owner-managed production signing (Issue #185), safe legacy branch provenance audit, remaining matrix gates and explicit Owner acceptance.
- No merge to main, release, or destructive branch deletion performed.


## Latest live checkpoint — concurrent data integrity hardening — 2026-12-06

### Exact GitHub state before this checkpoint-document commit
- Repository: `mobinpda-lab/YadNegar`.
- Main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Canonical branch: `canonical-development`.
- Source candidate before register updates: `d4a0fa58cf797b994e58873532e9457f3ea22318`.
- Sole open PR: #339, base `main`, Draft, not merged; live PR head matched the source candidate before this documentation commit.
- Compare: canonical-development ahead 105, behind 0. No direct main write or merge was performed.

### Highest-priority root cause addressed
- The canonical JSON repository previously allowed independent public operations to interleave their read-modify-write sequences. Calls from separate repository instances pointing at the same file path had no common transaction boundary; concurrent updates could therefore overwrite another update.
- Implemented a shared static operation queue keyed by absolute storage path. All public reads, mutations, snapshot export and restore now run through the same queue; the existing single JSON file, Schema v11, validation, migration and crash-safe write path are retained.
- Source commit: `82bbc64937ef1b57d4881c00da4d2c5327c0299d`.
- Added regression test: 40 concurrent upserts distributed across two repository instances sharing the same file; it asserts 40 unique records survive reload.
- Test commit: `d4a0fa58cf797b994e58873532e9457f3ea22318`.
- This is IMPLEMENTED, not yet VERIFIED: the current exact-head full Flutter suite has not been executed.

### Entity and relationship state from current source
- **Tracked Subject:** root TimelineItem where `parentId == null`.
- **FollowUp:** child TimelineItem linked through `parentId`; not a separate table/store.
- **Project:** optional root-level reference.
- **Category:** optional root-level reference.
- **Tag:** zero-to-many root-level references.
- **Reminder:** scheduling metadata on the canonical TimelineItem; distinct from `nextActionAt`.
- **Medication history:** append-only `MedicationConsumptionRecord` list nested in the canonical item; schema v11.
- Parent, project, category and tag references are validated on reads/restores; duplicate IDs are rejected. Deleting a parent with children or an in-use project/category/tag is blocked. FollowUps cannot own root-only metadata.
- One `JsonFileTimelineRepository` remains the canonical store. No new schema or parallel store was added in this cycle.

### Current workflow evidence
- UI Evidence #312 succeeded on preceding SHA `b304360a8e4de5b23e9afd86b9b39a67c61c9a01`; it is not exact-head evidence for the concurrent-write change.
- Quality #856 and Android Build #498 on that preceding SHA were cancelled after later branch updates. Android had uploaded a debug artifact before cancellation, but the cancelled run is not accepted as current-head build proof.
- Exact-head workflow lookup for `d4a0fa58cf797b994e58873532e9457f3ea22318` returned no completed runs/status checks. Do not claim tests or APK are verified.

### Remaining release blockers
1. Execute Analyze, dependency scan and full Flutter tests on the exact latest SHA, including the new concurrent-write regression.
2. Execute Android Build and verify fresh debug APK artifact on the same SHA.
3. Re-run UI Evidence on the same SHA.
4. Complete physical-device acceptance for reminders, restart, permissions, widget and restore.
5. Enforce required checks (Issue #19), configure production signing via Owner-managed GitHub Secrets (Issue #185), then complete release manifest, signature, checksum and rollback evidence.
6. Finish safe audit of legacy branch refs; do not bulk-delete branches with unreviewed unique commits.
7. Complete the unified acceptance matrix and record Owner acceptance before merge/release.

### Continuation rule
Use the live PR #339 head as the canonical SHA after this checkpoint documentation commit. Read this latest section first, then fresh-read PR, main, workflows and exact-head checks. Continue only on `canonical-development`; no duplicate PR or branch.


## Atomic history and Persian Timeline test reconciliation — 2026-12-06

### Source candidate before this checkpoint update
- Latest candidate before register refresh: `29e35caafcd7308b01332c5b40e03a438acfe82c`.
- Main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; only official PR #339 remains open/Draft to main. Main has not been changed.

### Expanded transaction integrity fix
- In addition to serializing all public operations by absolute storage path, added `AtomicTimelineItemRepository.updateById` to perform a read-modify-write update under the same per-file queue.
- Medication consumption now requires the atomic capability; the previous non-atomic fallback was removed. It reads the latest stored reminder, appends the consumption event, recalculates next due from actualTakenAt, and persists in one transaction.
- Added concurrent medication test: two repository instances record two separate actualTakenAt events at the same time; both events must survive and the active reminder remains one item.
- The 40-concurrent-upsert test across two repository instances remains in place.
- Schema remains v11; no new data store, schema migration or second reminder engine was introduced.

### Exact-head evidence and failure diagnosis
- UI Evidence #322 succeeded on candidate `31b1ea6200d0f215799454c96803d38cd4fdf9d6`; artifact `16001156970`.
- Quality #866 on the same candidate: dependency scan PASS, Analyze PASS, Flutter Test FAIL (240 passed, 12 failed).
- All 12 test failures were old UI assertions expecting Gregorian dates/Latin digits, while current Timeline correctly emits Jalali dates/Persian digits. The affected existing assertions were updated; no tests were removed or weakened.
- UI Evidence workflow now includes `test/**` in its PR path filter so test-only changes receive exact-candidate evidence too.
- The candidate above is historical after subsequent test/doc commits. The current live PR #339 head must receive fresh Quality, UI Evidence and Android Build runs.

### Entity model status
- Tracked Subject and FollowUp remain the root/child forms of TimelineItem, linked by parentId.
- Project, Category and Tag remain optional root references, validated on read and restore.
- Reminder and Next Action remain separate; medication consumption records remain nested in the same canonical item.
- Schema v11 and one JSON repository remain canonical.
- Photos, typed numeric variables and native calendar synchronization remain unimplemented/future or awaiting a product decision; do not infer them from the TimeJot reference.

### Next execution
1. Run Quality on the corrected test set and confirm the two concurrency regressions pass.
2. Verify UI Evidence and Android Build on the same exact SHA; download/verify the debug APK artifact if the build succeeds.
3. Continue the unified acceptance matrix; physical-device notification/restart/restore acceptance, required checks, production signing and release proof remain separate blockers.


## Owner UX direction — full-app unified TimeJot-inspired UI (2026-12-06)
- Owner decision D-020 is APPROVED: TimeJot is now the visual and interaction reference for the entire YadNegar application, not only Home.
- Authoritative specification: `docs/product/TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md`.
- Scope includes Home/موضوعات, subject detail, follow-up history, add/edit follow-up, Timeline, search/filters, projects/categories/tags, reminders, next action, medication history, More/settings, backup/restore, reports/export, and all dialogs/sheets/loading/empty/error/success states.
- The supplied TimeJot Add Entry screenshot is the reference for a focused follow-up-entry flow: parent subject context, grouped date/time, prominent note, clear Save/Cancel and optional attachment only if real persistence is approved and supported.
- All screens must share Persian RTL, Jalali/Persian date-time presentation, typography, spacing, colors, iconography, reusable surfaces/controls, and consistent light/dark behavior.
- D-006/D-007 remain binding: exactly three bottom destinations (موضوعات، خط زمانی، بیشتر); date filtering remains inside Timeline. No separate Calendar tab.
- No branding/assets copying, fake attachment controls, duplicate repositories, schema changes for visual-only work, or parallel UI rebuilds.
- Next implementation sequence: inventory all routes and shared widgets; audit current theme/components; define common tokens/primitives; migrate existing screens in vertical slices; add cross-screen widget/accessibility regression tests; run exact-SHA Quality, UI Evidence and Android Build.
- This is an approved design direction and governance checkpoint, NOT a claim that the full UI has already been implemented. PR #339 remains the only official integration route.


## Full-app TimeJot UI source audit — 2026-12-06T19:18Z
- Audited canonical-development exact SHA `47c93f7e18a89b3ea3ca0422d7cd992e7b7924b6`; main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- D-020 and the full-app TimeJot design specification are confirmed present and approved.
- Source-level inventory covers app shell, Subjects/Home, Subject Detail/history, Add/Edit Follow-up, Timeline, Subject Editor, More/Tools, Taxonomy and Projects.
- Confirmed UI fragmentation: app-wide ThemeData is incomplete; Home owns local palette and navigation theme; Tools/Taxonomy/Projects hard-code white surfaces; detail, Timeline and editors use inconsistent Card/ListTile/form compositions; Follow-up create remains a full-page form rather than the focused sheet/modal specified by D-020.
- Audit artifact: `docs/product/TIMEJOT_UI_IMPLEMENTATION_AUDIT_2026-12-06.md`.
- A-26 updated to PARTIAL — SOURCE AUDIT. This is not visual acceptance and does not mean full-app UI implementation is complete.
- Exact-head workflows on audited SHA `47c93f7e18a89b3ea3ca0422d7cd992e7b7924b6`: CI #47688876353 SUCCESS; UI Evidence #47688876344 SUCCESS; Android Build #47688876395 SUCCESS. These results validate pipeline execution only; they do not prove D-020 screen-family acceptance or physical-device readiness.
- Next implementation slice: establish one semantic light/dark theme and shared UI primitives; migrate Tools, Taxonomy and Projects first to remove explicit white-only surfaces, then migrate Home/detail/follow-up and Timeline in coherent vertical slices.
- Governance unchanged: work only on `canonical-development`; PR #339 remains the sole official integration PR and remains Draft; no direct main write, merge, release or mass branch deletion.



## Shared UI and Home migration checkpoint — 2026-12-06
- Latest canonical-development HEAD: `7a480c0cfdb3bcd83c258852d83f93d9bf51e67c`; PR #339 remains the only integration PR (Draft/open/unmerged).
- Shared semantic Material 3 light/dark theme is implemented in `lib/theme/app_theme.dart` and wired at app root. Tools, Taxonomy and Project management surfaces consume the shared theme. Theme contract tests exist at `test/theme/app_theme_test.dart`.
- Home/موضوعات has now been migrated away from its private static primary/surface/background/muted palette to semantic ThemeData getters. Fixed white surfaces now resolve from the active theme; this is the first major Home migration pass, not final TimeJot visual acceptance.
- Exact-head Quality run #880 on prior candidate `ce322373467e317f4d7e74eee2ff98cec5675336` failed at Analyze because the new test incorrectly queried `ThemeData.fontFamily`. The assertion was corrected to inspect `textTheme.bodyMedium.fontFamily` in commit `80cb4e1a0c5d45f92b9a504c073a66d1c54a9ccc`.
- Home migration was then committed at `7a480c0cfdb3bcd83c258852d83f93d9bf51e67c`. No workflow run has yet been recorded for this latest SHA. Earlier UI Evidence success and Android Build activity on `ce322...` do not validate the latest candidate. No exact-head PASS is claimed.
- Next: trigger/obtain exact-head Quality, UI Evidence and Android Build; resolve any analyzer/test/build findings; then continue Home card/filters and Subject Detail/Follow-up/Timeline migration. A-26 remains PARTIAL until screen-family visual and functional acceptance.
- No schema/storage changes, no direct main write, no merge or release authorization.


## Subject Detail UI migration — 2026-12-06
- Latest source candidate: `3c1b8c04e0979ba6a179891a193f1e5e9ff256c4` on `canonical-development`.
- Subject Detail typography now consumes shared semantic text styles for section labels and the follow-up history heading. Existing detail content, keys, reminder display, elapsed-time display, medication consumption history, and navigation/save flows were intentionally left unchanged.
- Follow-up creation/editing remains a full-page route. Existing widget flow test `test/features/timeline/presentation/tracked_subject_follow_up_flow_test.dart` covers creation, editing, canonical parent linkage, timestamp values and preservation of the subject's follow-ups. Do not convert it to a sheet until equivalent route/result and persistence behavior is preserved and test coverage is adapted.
- Current candidate has no exact-head Quality, UI Evidence or Android Build runs/check-runs recorded at checkpoint. UNVERIFIED; prior SHA evidence is not transferable.
- Next: migrate Follow-up editor typography/surfaces without changing picker or save behavior; then decide/implement focused modal presentation with explicit test parity. Continue Timeline shared-component migration and verify all screens in light/dark and RTL. A-26 remains PARTIAL.


## Follow-up editor UI checkpoint — 2026-12-06
- Candidate: `40d752f2584f7c53df7c4f1ac31d1abc7f62488a` on `canonical-development`.
- Follow-up editor reminder section heading now uses the shared semantic text theme. Existing Persian date/time picker calls, date/time side-by-side layout, reminder controls, medication fields, save/edit use cases and route result contract remain unchanged.
- Corrected lifecycle cleanup: all three medication text controllers are now disposed alongside the title controller when the editor closes.
- The editor remains a full-page route; no sheet conversion was made in this slice. This avoids changing Navigator result handling until a separate focused presentation change has equivalent regression coverage.
- Exact-head workflows were subsequently observed running on this candidate: YadNegar CI #47696678008 (quality: in progress), UI Evidence #47696678095 (in progress), Android Build #47696677938 (in progress). These are not completed results; acceptance remains UNVERIFIED until all conclude and artifacts are inspected.
- Next: add/extend widget tests for editor disposal-safe create/edit flows and medication reminder validation, then implement modal presentation in an isolated slice if behavior parity is demonstrated. Continue Timeline screen shared UI migration. A-26 remains PARTIAL.


## Live continuation checkpoint — D-021 implementation batch started (2026-12-07)
- Last validated pre-change source SHA: b375b71ee27cf647647a5e3f00b77778403d28a4.
- Product rule D-021: Vazirmatn is the sole global/default Flutter UI font; no substitute or caller override without explicit Owner order.
- Root cause confirmed: pubspec registered Vazirharf; AppFonts aliased Vazirmatn to Vazirharf; main selected licensed IRANSansX when assets were present; Theme accepted arbitrary fontFamily.
- The bundled Vazirmatn Regular/Medium/SemiBold/Bold assets are present. This batch replaces the registered Flutter family, removes runtime font switching and makes Theme font selection non-configurable; adds strict theme regression tests.
- This is a source-level correction, not yet accepted until exact-HEAD CI, UI Evidence and Android build/smoke pass. Device acceptance remains separate.
- Next comprehensive batch after this gate: continue full-app TimeJot screen-family audit/migration (D-020/A-26), then data/backup/reminder device acceptance and release gates.
- Never infer completion from historical green workflows; all evidence must match the new exact SHA.


## D-021 CI root-cause correction — follow-up batch
- First exact-head CI on 61d4a583f98262739c173ded492527154837b5b5 exposed two test-only issues, not application runtime failures: ThemeData has no public fontFamily getter; UI Evidence still loaded the retired Vazirharf asset path.
- Corrected the assertions to verify the effective TextTheme/control font family; changed UI Evidence to load the actual bundled Vazirmatn family and use it in fixture themes.
- Removed the Android workflow's legacy IRANSansX secret injection step. It was no longer used by the app and contradicted the one-font product rule.
- Re-run all workflows on the next exact HEAD; do not carry the previous failed evidence forward.


## Exact-head test root cause — 2026-12-07
- Candidate 68d7895d1183c7aebded436b37d2ac372e36588f: Analyze PASS and UI Evidence PASS; full Flutter Test FAILED with 255 passed / 1 failed.
- The single failure was the PDF document test still loading old VazirHarf asset paths, while production PDF generation already loads bundled Vazirmatn. Updated the PDF regression fixture to use the exact same bundled Vazirmatn regular/bold assets and corrected its test description.
- No production PDF implementation change was needed. Run full exact-head CI/UI/Android again after this correction.


## Timeline Jalali picker correction — 2026-12-07
- Canonical branch: `canonical-development`; official integration PR: #339 → `main`.
- New source commit: `6518f80faf579c04c9fd52da45bd972009506c67` — `fix(timeline): use Jalali pickers for default date flows`.
- Root cause: `TimelineHome` used Flutter's Gregorian `showDateRangePicker`, `showDatePicker` and `showTimePicker` for its default date-range filter, quick-capture occurred-at and quick-capture reminder flows. This contradicted D-007 and the existing shared Persian/Jalali picker contract.
- Fix: default Timeline date-range now delegates to `pickPersianTimelineDateRange`; occurred-at uses `pickPersianTimelineDateTime`; reminder uses `pickPersianFutureReminderDateTime` from the existing `timeline_persian_pickers.dart`. No new picker, data model, scheduler, repository or storage was created.
- Existing injectable picker callbacks remain intact, preserving testability and custom host integration.
- No date storage, chronology, query/date composition, inclusive-end filtering or persistence logic was changed.
- Exact-head Quality/UI Evidence/Android runs were not returned by the connected GitHub Actions read operation for this commit. Validation is therefore PENDING / NOT VERIFIED; predecessor evidence is not transferable.
- Current compare: candidate is 171 commits ahead / 0 behind main. PR #339 remains OPEN, DRAFT, unmerged; no merge or release.
- Next: obtain exact-SHA Quality, UI Evidence and Android Build results; add/verify default Jalali picker widget coverage if existing tests do not exercise default paths; then continue Timeline visual/interaction migration and full-app D-020.

**Checkpoint: SOURCE FIX COMMITTED; TEST/BUILD EVIDENCE PENDING; PRODUCT PARTIAL; MERGE BLOCKED; RELEASE NOT AUTHORIZED.**

## Taxonomy dialog lifecycle correction — 2026-12-07
- Latest source fix: `30f04ce680ba81eac72562006920c93ea2a07d7e` — `fix(taxonomy): dispose draft controller after dialog`.
- Root cause: `TaxonomyManagementScreen._draftDialog` allocated a `TextEditingController` for category/tag create/edit dialogs but never disposed it after the dialog closed. Repeated open/cancel/edit cycles could retain controller resources for the lifetime of the screen.
- Fix: await the dialog result inside `try/finally` and always dispose the controller, covering save, cancel and exceptional completion. Category/tag persistence and color selection are unchanged.
- Exact-head workflows: Quality #911 and Android Build #553 are pending; UI Evidence #367 is in progress. No validation result is claimed yet.
- Current compare: 175 commits ahead / 0 behind `main`. PR #339 remains the only official integration route, Draft/open/unmerged. No merge or release.

**Checkpoint: TAXONOMY CONTROLLER LIFECYCLE FIX COMMITTED; EXACT-HEAD VALIDATION RUNNING; PRODUCT PARTIAL; MERGE/RELEASE BLOCKED.**

## Subject detail title hierarchy correction — 2026-12-07
- Source commit: `d7cf50c5cd9879f20c73db2bef9ba67cc951b363` — `fix(subject-detail): remove duplicated subject heading`.
- Root cause: subject title was rendered both in the AppBar and again as the first heading inside the summary card. This duplicated the primary information and weakened the compact, content-first D-020 hierarchy.
- Fix: keep the canonical subject title in the AppBar; summary surface now starts with the optional description and the next-action/reminder metadata. No data, navigation, history, or persistence behavior changed.
- Regression test added in `tracked_subject_description_ui_test.dart`: title appears once in the detail screen while description remains visible.
- Latest code/test source SHA: `f0ed0ac7fa20abaf503992c4743b5a4845296ece`. Exact-source workflows completed successfully: Quality #917 / run `47719941728` SUCCESS (Analyze and full Flutter Test); UI Evidence #371 / run `47719941829` SUCCESS; Android Build #557 / run `47719941755` SUCCESS across all jobs, including emulator startup/storage recovery and release evidence packaging. These workflows were triggered for canonical HEAD `6fe6ed9094e585a34d1296ab08a37984c668caf7`; changes after the tested source commit were documentation-only. DEF-020 narrow defect is RESOLVED / AUTOMATED VALIDATION PASSED. This does not complete whole-app D-020/A-26 or physical-device acceptance.
- Previous source commit `30f04ce680ba81eac72562006920c93ea2a07d7e` passed Quality #911, UI Evidence #367 and Android Build #553, including emulator storage recovery smoke. Those results do not validate this new subject-detail change.
- PR #339 remains Draft/open/unmerged. No merge or release.

**Checkpoint: SUBJECT DETAIL TITLE DUPLICATION FIX COMMITTED; REGRESSION TEST ADDED; EXACT-HEAD VALIDATION RUNNING; D-020 PARTIAL.**

## Subject detail exact-source acceptance — 2026-12-07
- Quality #917 / run `47719941728`: SUCCESS; all steps completed, including full Flutter Test.
- UI Evidence #371 / run `47719941829`: SUCCESS.
- Android Build #557 / run `47719941755`: SUCCESS; Android build, debug/release-candidate artifact verification, emulator storage recovery, release-readiness, release draft and approval/rollback evidence jobs all completed successfully.
- All three workflow runs are associated with canonical HEAD `6fe6ed9094e585a34d1296ab08a37984c668caf7`; app source under test includes subject detail fix/test from `f0ed0ac7fa20abaf503992c4743b5a4845296ece`. Intervening changes were documentation-only.
- DEF-020 narrow defect: RESOLVED / AUTOMATED VALIDATION PASSED. Full-app D-020/A-26 remains PARTIAL. Physical-device acceptance, required-check enforcement, production signing and explicit Owner acceptance remain open; PR #339 stays Draft/open/unmerged and release is NOT AUTHORIZED.


## Critical data-recovery root fix — 2026-12-07
- Latest canonical branch SHA: e10cc01441fe76c0304d7f18f606477a39bd8c8b; official PR #339 remains the only open integration route to main.
- Root defect found in JsonFileTimelineRepository._readStorage(): UnsupportedTimelineStorageSchemaException inherits FormatException, so generic backup recovery treated a newer/unknown schema as ordinary corruption and could replace the only newer user-data snapshot with an older .bak file.
- Fixed by catching and rethrowing UnsupportedTimelineStorageSchemaException before the generic FormatException recovery path. The app now fails closed and preserves both the unsupported primary and backup.
- Added regression test: seed older backup, place schemaVersion 99 in primary, assert the specific exception, and assert byte-for-byte preservation of both files.
- Source commit: 6781e8330565ebc5664d1ae3b790533e437d7ae9; regression-test commit/current HEAD: e10cc01441fe76c0304d7f18f606477a39bd8c8b.
- New exact-head CI / Android / UI workflows have started for SHA e10cc014...; first observed UI Evidence run #47758328463 is IN PROGRESS; CI run #47758328428 and Android Build #47758328537 are IN PROGRESS. No pass is claimed yet.
- DEF-021 and Acceptance A-28 record this data-loss prevention gate. Full migration, backup/restore and concurrent transaction acceptance remains exact-SHA bound.
- No main merge, tag or release performed. Branch hygiene remains 217 noncanonical refs pending provenance review; only PR #339 remains open.

**Checkpoint: FORWARD-SCHEMA DOWNGRADE ROOT CAUSE FIXED IN SOURCE + REGRESSION ADDED; EXACT-HEAD VALIDATION RUNNING; MERGE/RELEASE BLOCKED.**


## Recovery path extension — staged snapshot downgrade prevention — 2026-12-07
- A second instance of the same root defect was found in _recoverMissingPrimary(): if the primary file was absent, an unsupported newer schema in .tmp was caught as FormatException, deleted, and replaced by an older .bak.
- Fixed with a dedicated UnsupportedTimelineStorageSchemaException rethrow before the generic invalid-stage cleanup. Both the staged newer snapshot and older backup are preserved; recovery fails closed.
- Source commit: ceca5622d6138c12ae052078ad66293c0256e823. Regression test commit/current code-test SHA: 986eeb2dadd75366f9f5e32e402d169709ac3761.
- A-28 and DEF-021 now cover both unsupported primary and unsupported staged snapshots. Exact-head validation required on the current source/test SHA.


## Live execution checkpoint — 2026-12-07 06:25 UTC
- Reconciled live refs: `canonical-development` HEAD is `9d00b5ab894871a097c4d0192126447cca2470a8`; `main` is `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; compare is 209 commits ahead / 0 behind. PR #339 is the sole open PR, remains Draft/open/unmerged.
- Exact-head UI Evidence run `47758571727`: SUCCESS. Exact-head Android Build run `47758571728`: SUCCESS. These do not replace the quality gate.
- Exact-head Quality run `47758571798` (job `146436643203`, attempt 3): FAILURE. Credential guard, dependency/security scan and Analyze passed; Flutter test stage completed with 259 passed and 1 failed. The sole failure was `test/features/timeline/presentation/timeline_vertical_slice_test.dart`: “global Timeline shows follow-up owner and opens subject history”, timed out after 10 minutes. No Quality PASS is claimed.
- Log inspection shows the test successfully seeds a root subject and child follow-up, mounts TimelineHome, waits for the follow-up row, taps it, then expects Subject Detail and the history row. The failure is a timeout, not an assertion mismatch. The current test helper uses bounded polling; production flow loads subjects and timeline from the same JsonFileTimelineRepository and navigates to TrackedSubjectDetail. Exact hang point still requires a focused rerun/diagnostic; do not guess a production defect or weaken the assertion.
- Immediate action: GitHub rerun of the failed Quality job was requested successfully for the same SHA; inspect its new run/job result before changing source. If it reproduces, add stage-level diagnostics and isolate the blocked await; preserve the end-to-end assertion.
- Data recovery: source now explicitly fails closed for unsupported future schemas in both primary and staged `.tmp` snapshots; regression tests assert preservation of the newer snapshot and older backup. Exact-head test acceptance is still pending because the Quality gate above failed.
- Branch hygiene: repository branch inventory spans three pages; many noncanonical refs remain. No mass deletion or force-move was performed. Keep them until ancestry/content provenance is reviewed and a branch-retirement-capable operation is available.
- Product architecture remains Schema v11, one `TimelineItem` / `JsonFileTimelineRepository`, root subjects plus child follow-ups via `parentId`; no parallel store. Migration/restore, concurrent writes, full-app TimeJot-style UI and device acceptance remain separate gates.

**Checkpoint: EXACT-HEAD UI + ANDROID PASS; QUALITY FAILS ON ONE 10-MINUTE GLOBAL-TIMELINE TEST; FAILED JOB RETRIED; DATA-LOSS FIXES IMPLEMENTED BUT NOT YET ACCEPTED; PR #339 HOLD; NO MERGE/RELEASE.**


## Latest live ref after governance-record commits — 2026-12-07 06:45 UTC
- Current canonical HEAD: `48b7411e7f2f384affc71b44ce32f7a0efeba78f`; main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; compare: 212 ahead / 0 behind. The three commits after source/test candidate `9d00b5a...` update the checkpoint, defect register and acceptance matrix only; no application source/test files changed.
- Fresh exact-HEAD workflows for `48b7411...`: CI `47766041474` IN PROGRESS; UI Evidence `47766041377` QUEUED; Android Build `47766041406` QUEUED. No result is claimed yet.
- The failed Quality job for source/test SHA `9d00b5a...` was rerun successfully requested. Run `47758571798` is now attempt 4, IN PROGRESS (job `146451137068`). Its earlier attempt 3 failed only at the 10-minute global Timeline follow-up navigation test; retry has not completed.
- Branch inventory reconciled across all three pages: 219 branch refs total = `main` + `canonical-development` + 217 noncanonical refs. No bulk deletion/force update was performed; full provenance review and safe retirement remain outstanding.
- PR #339 remains the only open PR, Draft/open/unmerged. The current branch is 212 commits ahead / 0 behind main. Do not merge until the exact-current-SHA gates pass and all data recovery/migration and acceptance requirements are satisfied.

**Checkpoint: DOCUMENTATION + REGISTERS UPDATED; CURRENT-SHA VALIDATION RUNNING; RETRY OF FAILED TEST RUNNING; 217 NONCANONICAL BRANCHES STILL TO AUDIT; NO MERGE/RELEASE.**


## Live continuation checkpoint — 2026-12-07 07:00 UTC
- Current source/test candidate: `540c0c008fbe3a2e537439a3447783617210092e` on `canonical-development`; latest main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Root-cause clarification for DEF-022: CI run `47766380323` on prior diagnostic SHA `b05e06f72d2dcdd94dfe8a4c771a3104092380b8` failed at `flutter analyze`, not at the Timeline test. Seven temporary `print` calls triggered `avoid_print`; Flutter Test was skipped. UI Evidence `47766380393` passed. Android Build `47766380365` passed, including Android build, emulator storage-recovery smoke and release evidence packaging.
- Corrective test-only commit `540c0c008fbe3a2e537439a3447783617210092e` changes the seven diagnostic calls to `debugPrint`. No production code, assertions, polling thresholds or timeout settings were changed. This preserves stage-level evidence while complying with lint rules.
- Exact-head Quality/UI/Android validation for `540c0c0...` is pending; do not infer test outcome from the previous run. If Quality reaches Test, inspect the seven stage markers to identify the precise blocked await. DEF-022 remains OPEN until full Flutter Test passes.
- No merge, tag or release. PR #339 remains the sole official integration route and remains Draft/open/unmerged. Noncanonical branch provenance audit and product/device acceptance remain open.

**Checkpoint: ANALYZER-ONLY FAILURE ROOT CAUSE CORRECTED; DIAGNOSTIC TEST READY FOR EXACT-SHA RERUN; DEF-022 OPEN; MERGE/RELEASE HOLD.**


## Latest live execution checkpoint — 2026-12-07 07:34 UTC
Repository: `mobinpda-lab/YadNegar` — this checkpoint is YadNegar-only.

### Exact candidate and CI evidence
- Tested source/test SHA: `344fae412d8ed1ae855edb0b99b238d619990003` on `canonical-development`.
- Main SHA: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; compare: 219 commits ahead / 0 behind.
- Quality run `47771094934`: SUCCESS. Dependency/security scan passed; Flutter Analyze reported no issues; full Flutter Test passed 260 tests. The previously blocked Global Timeline vertical slice completed all seven diagnostic stages, including navigation into Subject Detail and visibility of the owning follow-up history row.
- UI Evidence run `47771094927`: SUCCESS on the exact candidate SHA.
- Android Build run `47771094980`: SUCCESS. Debug APK and release-mode candidate APK built and verified. Android emulator smoke/recovery job `146469984031`: startup PASS, recovery PASS, storage marker preserved, staging cleanup PASS.
- Data evidence from the exact Quality run includes schema migration compatibility (v4/v7/v10 and taxonomy/reminder/medication), relationship validation, concurrent writes across repository instances, unsupported newer primary and staged snapshot preservation, encrypted backup/restore, wrong-password/tamper/unsupported-cipher fail-closed behavior, medication history round-trips and destination-byte preservation on failed restore.

### Candidate artifacts and release state
- Release candidate artifact ID: `16038317169`; APK SHA-256: `7f40bb7edc08604adfed0847f1cf9aa4f0dc0301805b262161582e93c5b4ea13`.
- Proposed version `0.1.0+1`, proposed tag `v0.1.0` only.
- Release approval artifact says `candidate-ready-production-release-blocked`, `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`.
- No tag, GitHub Release, store publication, signing mutation, or repository ref mutation occurred. The approval workflow job being green only means the blocked approval evidence was successfully packaged.
- Emulator evidence is not physical-device acceptance. No claim of production release or executable rollback readiness.

### Canonical path and branch inventory
- Exactly one open PR: #339, `canonical-development → main`; Draft, unmerged, label `orchestrator:hold`; current tested head `344fae4...`; live mergeability reported `clean`. This does not override outstanding acceptance/release gates.
- Total PR inventory: 171; only #339 open. Total branch refs: 219 = main + canonical-development + 217 noncanonical.
- Exact branch-head provenance buckets: 136 refs match merged PR heads; 33 match closed-unmerged PR heads; 49 have no exact PR-head match. This is not a full ancestry/content audit; unique content in the latter groups still requires review.
- No safe branch deletion/archival operation is exposed by the connected GitHub tool set. Do not force-move refs or mass-delete as a workaround.
- Ruleset/branch-protection endpoint returned 403 (integration permission unavailable); required-check enforcement is not verified or changed.

### Defect and acceptance changes
- DEF-016 concurrent storage transactions: verified resolved by full tests.
- DEF-017 Jalali/Persian date test expectations: verified resolved.
- DEF-021 unsupported forward-schema primary/staged snapshot preservation: verified resolved.
- DEF-022 Global Timeline test: verified resolved; root cause was fake-async file seeding plus ambiguous global finder. No production Timeline code was changed for this test-only issue.
- A-03 migration/relationship suite, A-04 backup/restore, A-15 Android candidate build, A-17 Quality, A-18 UI Evidence, A-21 candidate manifest/checksum, A-25 concurrent storage and A-28 forward-schema preservation have exact-candidate PASS evidence.
- Still PARTIAL/BLOCKED: full-app TimeJot-style UI acceptance, Persian RTL/accessibility on physical device, default Jalali picker widget acceptance (DEF-018), reminders after restart on real hardware, native calendar sync type mapping, production signing, ruleset enforcement, branch retirement, owner acceptance.

### Next execution order
1. Commit this unified documentation/checkpoint reconciliation as one tree/commit; then rerun exact-head workflows for the new documentation descendant before merge.
2. Continue default Jalali picker acceptance and full-app UX regression without creating a parallel picker or changing data semantics.
3. Run real-device acceptance for daily capture/follow-up, reminder notifications, restart, restore, permissions, RTL and date/time flows.
4. Complete branch ancestry/content audit and safe retirement only when a deletion-capable authorized operation is available.
5. Resolve Issue #19 ruleset enforcement and Issue #185 production signing through Owner-managed GitHub settings/secrets.
6. Keep PR #339 Draft/open/unmerged until all required gates and Owner acceptance pass. No merge or release now.

**Current product state: the 260-test exact candidate is green and a debug-key release-mode candidate exists; product-wide acceptance and production release remain blocked by real-device, full-app UX, governance and signing gates.**

## Live delivery checkpoint — 2026-12-07 09:06 UTC
Repository: mobinpda-lab/YadNegar — YadNegar only.
- Validated source/test SHA: 3a6ecaee54a629005d604ae6fa18aa97d28161ce; main SHA: bc97f20525d56dfadd5bb17914b728c11d3fdc30.
- Quality run 47785032552: PASS — Flutter Analyze clean, dependency/security scan PASS, 264 Flutter tests PASS.
- UI Evidence run 47785032380: PASS on the same exact SHA.
- Android Build run 47785032512: PASS. Debug APK and release-mode candidate APK built and verified.
- Android emulator smoke/recovery job 146516628865: PASS. App startup, storage recovery and preserved storage marker verified. The exact-run screenshot was inspected: all three Home navigation labels now sit fully above the Android system navigation bar.
- Release-readiness job 146517663685, release-draft job 146517737770, and release-approval job 146517806296: all jobs completed as evidence-generation steps. The approval artifact is explicitly BLOCKED on production signing; successful packaging is not release authorization.
- Release candidate artifact 16044022466; version 0.1.0+1; application ID com.mobinpda.lab.yadnegar; APK size 57,190,911 bytes; SHA-256 dafc9386cb786b4315bcd5ee298ffcc88ef868a8d778c9d4a04f9199e3413f9d; signing debug-key-release-mode-not-production-signed.
- No tag, GitHub Release, store publication, signing mutation or main merge occurred. There is no verified previous production release to serve as a rollback target.
- Official PR #339 remains the only open PR: canonical-development → main, Draft, unmerged, label orchestrator:hold. Live comparison: 226 commits ahead / 0 behind. Main remains unchanged.

### Entity and relationship state
- Subject/root record: TimelineItem with parentId == null; no separate Subject/Entry database.
- Follow-up: child TimelineItem linked by parentId; history uses the same canonical repository and stable identities.
- Project, Category, Tag: separate metadata records in the same JsonFileTimelineRepository; root items may reference optional project/category and multiple tags. Child follow-ups cannot own these root-level relations.
- Reminder: persisted reminder metadata and daily/weekly recurrence; independent from Next Action.
- Next Action: nextActionAt on the root record; not a reminder and not a separate scheduler.
- Medication consumption: durable append-only MedicationConsumptionRecord history; actual consumption time anchors the next interval.
- Timeline and Search: derived views/use cases over the same repository, not parallel stores.
- Storage schema remains v11. Relationship validation, serialized writes, migrations, encrypted backup/restore, wrong-password/tamper rejection and forward-schema fail-closed preservation are covered by the exact-head 264-test suite.
- Not implemented / decision-gated: per-follow-up photos/attachments and typed numeric custom variables. Native Android Calendar Provider sync is approved scope but blocked on the Owner's canonical Task-eligibility mapping; current item types are note/event/call/idea/activity and there is no explicit Task type.

### Full-app UI source re-audit
- A shared app theme now exists in lib/theme/app_theme.dart; the app shell and Home, Subject Detail, Follow-up Editor, Timeline, Subject Editor, More/Tools, Taxonomy and Project surfaces use the shared semantic theme.
- The previous audit's claims that Tools/Taxonomy/Projects still hard-code white surfaces and that Home owns a local palette are superseded by current source: sampled files no longer contain those hard-coded white surfaces/local Home palette.
- Follow-up creation uses the shared focused bottom-sheet entry point; date and time controls are adjacent.
- D-020/A-26 remains PARTIAL: current golden UI Evidence covers Home and Jalali calendar, not every screen family, dark/light states, accessibility and narrow layouts. Emulator screenshot is not physical-device acceptance.

### Canonical branch and legacy branch audit
- Live inventory: 219 branch refs; 217 noncanonical. PR inventory: 171 total, 136 merged, 34 closed-unmerged, exactly one open (#339).
- Exact branch-head provenance among noncanonical refs: 136 match merged PR heads, 33 match closed-unmerged PR heads, 48 have no exact PR-head match. This is provenance, not full ancestry/content proof.
- 25 stale feature/widget/taxonomy refs share commit 3211ebed6b554e0cd7b233b0b163cf6f80c247b0, 271 commits behind canonical. Two refs share 46fa1f6c9027383aa02c6d19e0d8f0eecee40ed9, 253 commits behind. Two picker/export refs share d1a5ee09406310881265ec831f15a5a7bccdd3c5, diverged by 5 commits ahead / 296 behind; their formatter and formatter test match current canonical, while current Jalali date picker is more complete and the old custom time picker is superseded by the current 24-hour RTL picker.
- Sampled closed-unmerged PR content: #163 next-action regression test is byte-identical to canonical; #150 home-data loader source is byte-identical; #278 backup tests have evolved into broader canonical coverage; #164 Today Center presentation is superseded by the current approved list-first Home direction. No old branch was merged blindly.
- All 217 noncanonical refs still exist. The connected GitHub tools expose no safe branch-delete operation; full per-ref review and retirement remain incomplete. Do not force-move refs or bulk-delete.

### Latest defects and acceptance
- DEF-018 default Persian/Jalali picker paths: RESOLVED / VERIFIED on 3a6ecaee54a629005d604ae6fa18aa97d28161ce (default Timeline range, Quick Capture event date/time and reminder date tests).
- DEF-023 Android Home bottom navigation overlap: RESOLVED / VERIFIED on 3a6ecaee54a629005d604ae6fa18aa97d28161ce; see exact safe-area test and emulator screenshot evidence.
- A-03, A-04, A-06 automated vertical slice, A-07, A-15, A-17, A-18, A-21, A-25 and A-28 have current exact-candidate automated evidence.
- Still blocked/partial: physical-device acceptance; full-app UI acceptance (A-26); main ruleset/required-check enforcement (A-19 / Issue #19); production signing and publication (A-20/A-22 / Issue #185); calendar type mapping (A-27 / Issue #292); full branch retirement (A-01); Owner acceptance (A-24).

### Next execution order
1. Continue D-020 full-app screenshot/accessibility acceptance across all screen families, light/dark and narrow layouts; do not mark A-26 PASS from Home-only evidence.
2. Complete real-device installation and daily-flow acceptance, especially reminders/notifications after restart, restore, permissions and RTL.
3. Obtain Owner-managed production signing setup in GitHub Secrets; never paste secret values into chat.
4. Verify required-check ruleset on main and resolve Issue #19.
5. Finish full ancestry/content review of all 217 noncanonical refs and retire only with an authorized delete/archive operation.
6. Obtain the Owner's Task-to-calendar eligibility decision before implementing calendar sync.
7. Keep PR #339 Draft/open/unmerged until all required gates pass. No merge or release now.

Current product state: the automated candidate is green and a release-mode APK candidate exists, but it is debug-key signed. Product-wide acceptance and production release remain blocked by physical-device, full-app UX, governance and signing gates.


## Live continuation checkpoint — 2026-12-07 12:52 Iran time

This section supersedes earlier live counts and run references above where they differ. Fresh GitHub reads were performed for this continuation.

- `main`: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- `canonical-development`: `f2840dd60cb20177d92212066f6b9157f4fc526d`.
- Official PR #339: OPEN, DRAFT, UNMERGED, base `main`, head `canonical-development`; `orchestrator:hold` remains. Compare is 227 commits ahead / 0 behind, 55 changed files.
- Current exact-HEAD workflows on `f2840dd...`: Quality run #47787064331 SUCCESS (Analyze clean; dependency/security scan successful; **264 Flutter tests passed**); UI Evidence #47787064316 SUCCESS; Android Build #47787064334 SUCCESS. Android Build's five jobs all succeeded, including emulator startup/storage-recovery, readiness, release-draft and approval-evidence generation.
- Android artifacts from run #47787064334: debug APK artifact `16044827397`; release-mode candidate artifact `16045965862`; emulator evidence `16046385267`; readiness `16046380806`; release draft `16045992762`; approval evidence `16044524231`. The candidate is not production-signed; successful generation of approval evidence is not permission to publish.
- Physical-device acceptance remains BLOCKED/not evidenced. Full-app UI acceptance A-26 remains PARTIAL: shared theme migration and focused follow-up sheet exist, but UI Evidence does not yet cover every screen family, light/dark states, accessibility and narrow layouts.
- Issue #19 remains open: main requires PRs, but platform-level required status-check enforcement is not verified; available connection has no ruleset write capability.
- Issue #185 remains open: production signing secrets are Owner-managed; do not request or expose signing credentials.
- No GitHub Release exists. No tag, merge, production signing, or publication was performed.
- Branch inventory remains 219 refs total / 217 noncanonical at the last full inventory; safe retirement is incomplete and no branch deletion was attempted. Exact branch-head provenance is not a full ancestry/content audit.
- Product decisions remain binding: TimeJot-inspired unified UI across the whole app; exactly three bottom destinations; Persian/Jalali presentation; Vazirmatn-only global font; one TimelineItem / JsonFileTimelineRepository data core; no parallel stores/schedulers; no native calendar auto-sync until Task eligibility is explicitly resolved under Issue #292.

### Next execution order
1. Continue the D-020/A-26 full-app UI audit and acceptance by screen family; add evidence for dark/light, accessibility and narrow layouts without duplicating theme/components.
2. Complete real physical Android acceptance, especially notifications/reminders across restart, permission denial, restore and RTL.
3. Keep production signing, required-check enforcement, branch retirement and calendar eligibility as explicit blockers; do not bypass them.
4. Keep PR #339 Draft/open/hold until every required gate and Owner acceptance are satisfied.


## Continuation checkpoint — 2026-12-07 (latest live GitHub pass)

Latest canonical-development HEAD: `d4b152b09712dd608836202e87738616d513159d`.

### Code changes in this continuation
- `2bc2365f2ea9f5b01a00abfd952a5bb6c1f3a476`: simplified Project Management list presentation to compact TimeJot-style rows while preserving create/edit/delete behavior.
- `d4b152b09712dd608836202e87738616d513159d`: aligned Category/Tag management with compact divider-separated rows; added stable row keys; destructive deletion now requires explicit confirmation. Existing in-use protection remains in place.
- These are presentation/interaction changes only. No schema, repository, scheduler, or canonical data-store changes.

### Exact-HEAD validation
Three GitHub Actions runs were triggered for `d4b152b...`:
- CI: run #47790257478 — IN PROGRESS at checkpoint.
- UI Evidence: run #47790257518 — IN PROGRESS at checkpoint.
- Android Build: run #47790257521 — IN PROGRESS at checkpoint.
Do not claim these changes passed until all relevant runs finish successfully.

### Governance
- PR #339 remains the sole official path: OPEN, DRAFT, UNMERGED; head points to this exact SHA.
- Main merge and publication remain unauthorized until the established acceptance gates pass.
- Continue full-app UI audit by screen family; physical-device acceptance, signing, required-check enforcement and branch retirement remain unresolved blockers.


## UI consistency continuation — 2026-12-07

Additional changes after the prior checkpoint:
- `23f6a4e116f2d2e9ffecd182a76a2a86f98e1304`: Tools & Settings navigation changed from separate cards to a compact, divider-separated list, consistent with the approved full-app UI direction.
- `c386d0170469ae860459e9ac72a43c3a07d447cc`: Project deletion now asks for confirmation before attempting deletion; the existing non-empty-project protection remains.
- `03fa30092573148ae86f4ad9d9c3eed9d631c6f0`: corrected and verified the Tools Hub list structure after the first edit.
- No domain, persistence, schema, or reminder behavior was changed.

Latest canonical HEAD at this checkpoint: `03fa30092573148ae86f4ad9d9c3eed9d631c6f0`.
PR #339 remains the only official integration PR and remains OPEN / DRAFT / UNMERGED.
Exact-HEAD CI, UI Evidence and Android Build must be checked for this final SHA before claiming validation. Earlier SHA runs do not validate this latest commit.


## Live execution checkpoint — 2026-12-07 09:33 UTC (12:03 Iran)

- Canonical branch HEAD at checkpoint: `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`; main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; sole official PR #339 remains OPEN / DRAFT / UNMERGED, canonical-development → main.
- Exact-head Quality run `47790619107`: SUCCESS on `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`; dependency/security scan PASS, `flutter analyze` clean, full Flutter suite **264 tests passed**.
- Exact-head UI Evidence run `47790619140`: SUCCESS on `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`.
- Exact-head Android Build run `47790619282`: IN PROGRESS on `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`; Java/Flutter setup and dependency resolution completed; debug APK build still running. No APK artifact, emulator recovery or release-readiness pass is claimed yet.
- Recent canonical UI changes on this lineage: project, taxonomy and Tools Hub management lists use compact divider-separated rows; project/category/tag destructive actions require confirmation while existing relationship-use protection remains. These are UI/interaction changes; no schema or repository changes were made in those commits.
- Canonical product data model verified from source: one `TimelineItem` aggregate in Schema v11; root tracked subjects have `parentId == null`, FollowUps are TimelineItems with a parent reference, and project/category/tag references are optional validated relations. Reminder, Next Action and medication-consumption history remain fields/records in this same canonical model. Projects, Categories and Tags are persisted in the same `JsonFileTimelineRepository` storage envelope. There is **no separate Task entity** in `TimelineItemType` (current values: note/event/call/idea/activity); do not infer calendar-sync eligibility.
- Storage integrity source includes per-absolute-file-path serialization across repository instances, atomic `updateById`, duplicate-ID and dangling-reference checks, protection against deleting parents with FollowUps or deleting referenced taxonomy/project records, schema migration and fail-closed unsupported-schema recovery. Automated regression evidence for concurrent writes, migration and forward-schema preservation is recorded against earlier exact tested SHAs; current exact-head full suite is green.
- Live branch/PR inventory: 219 branch refs total; 217 are noncanonical. 171 PRs total; exactly one is open (#339). Among noncanonical branch heads, 136 exactly match merged PR heads, 34 match closed-unmerged PR heads, and 48 have no exact PR-head match. These are provenance buckets only—not proof of ancestry or content equivalence. The connected GitHub tools expose no branch/ref deletion or ruleset-write operation; no refs were deleted, force-moved or falsely marked archived. Canonical-development is not protected by the currently observed main-only ruleset.
- Active `main-protection` ruleset applies to `main` and enforces PRs, deletion blocking and non-fast-forward blocking; it does **not** require status checks. Issue #19 remains open. Production signing remains blocked by Owner-managed credentials in Issue #185. Physical-device acceptance remains outstanding. Full-app UI acceptance A-26 remains PARTIAL. Calendar Provider contract Issue #292 remains blocked until canonical Task eligibility is explicitly resolved.
- No merge, tag, GitHub Release or publication was performed. PR #339 remains on hold pending remaining gates and Owner acceptance.


## Checkpoint — 2026-12-07 09:42 UTC (12:12 Iran)

- Latest product-code/test candidate: `3c583ca8df676f1cb1c1bf731b5f5d2368967e09`.
- One coherent UI vertical slice was changed across subject detail, follow-up editor, subject edit form and the follow-up-flow widget test. Decorative Cards were replaced with simple padding/list rows and dividers; follow-up row identity key was retained. A regression assertion now verifies the focused follow-up BottomSheet has no Card widgets. No domain model, repository, schema or persistence logic changed.
- Exact-candidate UI Evidence run `47792099133`: SUCCESS; screenshot artifact `yadnegar-ui-evidence` uploaded.
- Exact-candidate CI run `47792099151`: IN PROGRESS; Analyze completed successfully; full Flutter Test step is running. No test count/pass claim for this candidate yet.
- Exact-candidate Android Build run `47792099139`: IN PROGRESS; toolchain/dependency setup completed; debug APK build running. No artifact pass claim for this candidate yet.
- Earlier source candidate `911f6d2...` has 264 Flutter tests passed, clean Analyze, dependency/security scan PASS, UI Evidence PASS and a successful debug APK artifact; its release-candidate build remains in progress. This older evidence does not replace validation of the current UI candidate.
- Official route remains canonical-development → PR #339 → main. PR #339 is OPEN / DRAFT / UNMERGED. No merge, tag, release or publication.
- Overall product remains NOT ACCEPTED / NOT RELEASE-READY pending exact-head CI/Android, physical-device acceptance, A-26 full-app UI acceptance, production signing (Issue #185), required-check enforcement (Issue #19), safe retirement of 217 noncanonical refs, Issue #292 Task-type mapping and Owner acceptance.


## Follow-up UI regression checkpoint — 2026-12-07 09:44 UTC (12:14 Iran)

- UI source candidate: `3c583ca8df676f1cb1c1bf731b5f5d2368967e09`; follow-up row identity contract fix: `08f1db5090cf9824b10009aac1ddab0cf2f9c097`.
- The 3c583 candidate's UI Evidence passed. Analyze passed. Flutter test suite reported 263 passed / 1 failed. Failure: `tracked_subject_medication_consumption_test.dart:205` expected the stable `follow-up-<id>` key to remain on an ancestor containing the ListTile; the UI simplification had moved the key onto ListTile itself. This is an existing interaction/test contract, not a medication persistence failure.
- Root-cause correction committed as `08f1db5...`: stable row key restored to the Padding ancestor, preserving descendant lookup and row identity while keeping Card removed. The test suite must be rerun against the corrected candidate before claiming acceptance.
- Android build #47792099139 on 3c583 remains in progress; it does not validate the key correction. Earlier debug APK artifact from 911f6d2 is not evidence for the corrected source.
- The corrected source still has no domain/repository/schema/persistence changes. PR #339 remains the only open official route and stays Draft/open/unmerged.
- Release remains BLOCKED: exact-head full test pass, Android artifact verification, physical-device acceptance, A-26 full-app UI acceptance, signing, required-check enforcement, safe retirement of 217 noncanonical refs, Issue #292 mapping and Owner acceptance are still required.

## Exact-head validation — 2026-12-07 09:51 UTC (13:21 Iran)

- Corrected source/test SHA: `08f1db5090cf9824b10009aac1ddab0cf2f9c097`.
- Documentation-only child checkpoint: `b66e7c4c26fd989095d6f31bd9d780d058350812`; GitHub commit inspection confirms its parent is `08f1db5...` and it changes only four governance documents (28 insertions, no source/test changes).
- Quality run `47792605260`: SUCCESS on exact source/test SHA `08f1db5...`; dependency/security scan PASS, Analyze clean, full Flutter suite **264 tests passed**.
- UI Evidence run `47792605354`: SUCCESS on the same exact source/test SHA.
- Android Build run `47792605374`: SUCCESS on the same exact source/test SHA. Debug APK artifact `16046983648`; release-mode candidate artifact `16047746867`; release candidate APK SHA-256 `3791ce13425b265ae3f7d2e019037eee2800db0f79a4ad59e8b66b40575ca9ee`.
- Android emulator smoke/recovery job `146542351342`: startup PASS, recovery PASS, storage marker preserved, staging cleanup PASS. This is emulator evidence only, not physical-device acceptance.
- Release-readiness, release-draft and release-approval jobs all completed. Approval artifact `16048905637` explicitly reports `approval_state=blocked-production-signing`, `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `mutation_performed=none`. No tag, release, signing mutation or publication occurred.
- Canonical branch HEAD is docs-only descendant `b66e7c4...`; PR #339 remains OPEN / DRAFT / UNMERGED, base main `bc97f205...`, compare is 240 commits ahead / 0 behind. No merge.
- The validated change in `08f1db5...` restores the stable follow-up row key to the Padding ancestor. This resolves the prior widget-test regression without changing domain, repository, schema or persistence behavior.
- Next product work: finish full-app UI acceptance A-26 (all screen families, light/dark, accessibility and narrow widths), then verify the remaining product/data contracts against current source and tests. Do not re-open already-green CI/Android gates without a source change.
- Remaining blockers: physical-device acceptance; production signing (Issue #185); required-check enforcement (Issue #19); safe retirement of noncanonical branch refs; canonical calendar eligibility/type decision (Issue #292); full-app UI acceptance and Owner acceptance.

## Shared UI convergence — 2026-12-07 10:00 UTC

- UI source/test candidate: `d42656aedc6de57053e0bfdb274f80ddcded5405`.
- Timeline rows now use plain ListTile rows with restrained dividers instead of individual Cards; the stable `timeline-item-<id>` key remains on the interactive row.
- Subject Home bottom navigation now inherits the shared app NavigationBar theme; the duplicate feature-local NavigationBarTheme override was removed. Existing three destinations, safe-area reservation, scroll hide/show behavior and navigation callbacks are preserved.
- Regression guard added to the global Timeline vertical-slice test: the keyed row must not contain a Card and remains discoverable/tappable.
- Exact-head workflows triggered on `d42656a...`: Quality `47797230731`, UI Evidence `47797230668`, Android Build `47797230669`. All were IN_PROGRESS at this checkpoint; no test/build pass is claimed yet.
- Prior exact-head validation `08f1db5...` remains green (264 tests, UI Evidence, Android Build and emulator recovery), but it does not validate this new UI change.
- Next: wait for all three exact-head workflows; if any fail, inspect logs and fix the root cause without weakening tests. Then continue the full-app UI inventory against the approved design-system acceptance criteria.


## Official TimeJot source-reference audit — 2026-12-07
- Added `docs/product/TIMEJOT_SOURCE_REFERENCE_AUDIT.md` in commit `d0b8ad622313149c0eeac39f2774a2b259203141`.
- Audit uses TimeJot's official website, official download/Google Play listing, official changelog and help pages. No public repository containing the TimeJot app source was identified; the unrelated `kizitonwose/Time` Kotlin time-calculation library is explicitly excluded as an app-source reference.
- Current YadNegar UI source was inspected at SHA `690d89d20f367f6227f5c5661c9eef71f455e85c`: Home is list-first but subject rows still expose many metadata layers; Timeline uses plain rows after the shared-UI convergence; a shared Follow-up Editor Sheet exists; global theme and Vazirmatn font are centralized, while several feature rows/forms remain inline.
- The audit records a prioritized full-app implementation sequence and separates observed source facts from proposed visual refinements. It introduces no data/schema changes and does not change product scope or authorize merge/release.
- Exact SHA `690d89d...` workflows: Quality `47797403985` SUCCESS; UI Evidence `47797403916` SUCCESS; Android Build `47797404070` SUCCESS including emulator smoke/recovery. These runs validate that candidate only; the new documentation commit does not change application source.
- PR #339 remains Draft/open/unmerged with hold. Full-app UI acceptance, physical-device acceptance, signing, required-check enforcement, branch retirement and Owner acceptance remain outstanding.


## Master remaining-work reconciliation — 2026-12-07 10:58 UTC

- Durable execution register created: [YADNEGAR_MASTER_REMAINING_WORK.md](YADNEGAR_MASTER_REMAINING_WORK.md). It is the continuation entry point after conversation/account changes and lists remaining work, priority, acceptance gates, and anti-rework rules.
- Audited exact current product/test SHA: `11f6bdcb17b38132f882a2d25fae8e64b6cd229f`.
- Exact-head Quality run `47802968041`: SUCCESS; 264 Flutter tests passed, Analyze and dependency/security checks passed.
- Exact-head UI Evidence run `47802967645`: SUCCESS; artifact `16051098249`. Screenshot review found Material/icon glyphs displayed as empty squares on Home and calendar. This is a visible UI defect despite workflow success.
- Exact-head Android Build run `47802967514`: SUCCESS; debug APK artifact `16051378232`, release-candidate artifact `16051408837`; emulator smoke/recovery job `146577624626` SUCCESS.
- Release approval job `146578939062` generated an explicit BLOCKED decision: `production_signing=blocked`, `approval_state=blocked-production-signing`, debug-key release candidate is not production-signed, `mutation_performed=none`. No tag, release, signing mutation or publication.
- New defect Issue #398 records the empty-square icon rendering and its required root-cause investigation, fix, regression test and exact-head validation.
- PR #339 remains the sole official integration route, OPEN / DRAFT / UNMERGED, head `11f6bdcb...`, base main `bc97f205...`. No merge.
- Product status remains NOT ACCEPTED / RELEASE BLOCKED. Full-app UI acceptance A-26, real-device acceptance A-16, medication notification/restart/restore acceptance #224, production signing #185, required-check enforcement #19, calendar type mapping #292, safe audit/retirement of 217 noncanonical refs, and explicit Owner acceptance remain outstanding.
- The previous acceptance/current-state documents contained stale checkpoint statuses; the master register explicitly supersedes their older continuation snapshots while preserving historical evidence. Exact-SHA rules remain mandatory.


## Reminder / alarm comparative audit — 2026-12-07

- Owner approved the comparative audit and reuse boundary (D-022). Work remains on `canonical-development`; PR #339 is the sole official integration route.
- Live PR #339 baseline before this documentation-only checkpoint: head `9ed28ae502e2288d73c962fe96781bb78970272e`, base main `bc97f20525d56dfadd5bb17914b728c11d3fdc30`, OPEN / DRAFT / UNMERGED.
- YadNegar has one existing scheduler: `TimelineReminderScheduler` / `AndroidLocalTimelineReminderScheduler`, backed by canonical `TimelineItem` and `JsonFileTimelineRepository`. It schedules through `flutter_local_notifications.zonedSchedule` using `AndroidScheduleMode.inexactAllowWhileIdle`; startup reconciliation is wired in `main.dart`. Android manifest declares `RECEIVE_BOOT_COMPLETED` and the plugin's `ScheduledNotificationBootReceiver` for BOOT_COMPLETED / MY_PACKAGE_REPLACED.
- Arvin's current main source has an independent app-specific pattern: one `AndroidFollowUpReminderScheduler` alarm (`oneShotAt`, exact + wakeup + reboot reschedule), a background delivery runner, and persisted delivery identities. Current Arvin manifest includes `SCHEDULE_EXACT_ALARM`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, and an enabled AlarmManager reboot receiver. A historical Arvin document records an earlier manifest mismatch; current manifest was inspected and contains the enabled receiver. This is reference evidence only, not YadNegar device acceptance.
- No runtime source, schema, storage, dependency or notification behavior changed in this audit. No second scheduler/store was created.
- Current acceptance: DEF-005 OPEN / NOT VERIFIED; A-09 and A-10 PARTIAL; A-16 BLOCKED pending physical-device acceptance. Issue #224 remains open. Exact-vs-inexact delivery, special-access UX and any full-screen/alarm-like behavior must be decided only after Android policy review and physical-device evidence.
- Durable comparative findings: `docs/product/ARVIN_YADNEGAR_REMINDER_COMPARATIVE_AUDIT.md`.
- Next: trace YadNegar notification initialization/permission flow and every create/edit/delete/restore scheduling call; inspect tests for permission denial and reconciliation failure; then define a minimal physical-device acceptance matrix. Any runtime change must be on this branch and validated on the exact new SHA.


## Reminder reconciliation failure-safety finding — 2026-12-07

- Follow-up source trace confirmed `AndroidLocalTimelineReminderScheduler.reconcile()` cancels every pending YadNegar notification before attempting to schedule the persisted reminders again. `_scheduleWithoutPermission()` also cancels the existing matching payload before scheduling its replacement.
- If a scheduling call fails part-way through reconciliation, the existing set may already have been removed and the new set may be incomplete. The application correctly surfaces a reconciliation failure, but the prior notification set is not transactionally preserved.
- This is a source-level failure-safety risk, not yet a reproduced physical-device incident. DEF-005 and A-09 were updated; proposed fix and test requirements are in the comparative audit section 9.
- No runtime change was made in this checkpoint. Do not claim the risk fixed. Next implementation slice: add failure-safe reconcile ordering and tests without introducing a second scheduler, then run exact-head Quality/UI/Android checks.


## Arvin-style Persian calendar and clock — 2026-12-07

- Owner explicitly approved using Arvin's calendar and clock model for YadNegar (D-023).
- Replaced YadNegar's basic Jalali date dialog with the Arvin interaction model: selected-date summary, month navigation, year dropdown, Persian day labels, today/selected states, bounded dates and responsive dialog. Kept YadNegar's `PersianDateTimeFormatter` and `DateTime` contract.
- Replaced the Material time dialog with the Arvin 24-hour clock model: selectable hour/minute stages, 24-hour inner ring, Persian digits, manual Persian/Arabic/Latin `HH:mm` entry, validation, cancel/save and responsive scrollable dialog. Colors come from YadNegar Theme; no Arvin package or palette dependency.
- Existing call sites continue through YadNegar's current picker APIs. No TimelineItem schema, reminder engine, persistence or recurrence behavior changed.
- Implementation source/test SHA: `9060f6a48d9eefd2e81569e0993936f6d200923f`. Added focused clock widget test; date-picker regression test and exact-head CI evidence are pending this checkpoint.
- PR #339 remains the only integration path and is OPEN / DRAFT / UNMERGED. No merge or release action.


## Arvin-style picker candidate exact-SHA note — 2026-12-07
- Final candidate SHA after picker implementation, focused date/time widget tests and documentation reconciliation: `74e4685c59c0920dbc4d39e881cbb26d896de473`.
- The candidate has not yet produced a visible GitHub Actions run in the current check. Treat picker Quality/UI/Android acceptance as NOT VERIFIED until runs are available and inspected.


## Arvin-style picker gate results — 2026-12-07
- Exact source/test/evidence-harness SHA `28744f1676c608e76730ea79b62545ddfe8c444b`: Quality `47820857869` SUCCESS (Analyze clean; 266 tests passed); UI Evidence `47820857910` SUCCESS (artifact `16059673111`, six screenshots including new Jalali date and 24-hour time picker captures; visually reviewed).
- Android Build `47820858053` was still in progress at checkpoint. No Android build pass is claimed yet.
- Picker UI and tests are integrated into the canonical branch; physical-device acceptance remains outside this widget/UI evidence and is not claimed.


## Owner decision update — 2026-12-07 17:18 +03:30
- Latest live canonical branch HEAD at reconciliation start: `ffc3094874b8ffd007ba4a3abb2c4b0bfa9ef163`; official PR #339 remains open, Draft, unmerged, base `main`.
- Quality run `47833030406` on exact docs HEAD `ffc3094874b8ffd007ba4a3abb2c4b0bfa9ef163`: SUCCESS.
- UI Evidence run `47833030650` on the same exact docs HEAD: SUCCESS.
- Application/test evidence remains bound to source/test SHA `727ded45a7107d620f274d3de85d03904c4bb643`; the later `ffc3094...` commit was documentation-only. Do not claim Android Build ran on `ffc3094...`.
- Owner decision D-024: Android Calendar synchronization is not required in the current phase. Issue #292 is deferred to a future phase. No calendar implementation, permission, type mapping, Task entity, storage or migration work is in scope.
- Current active product work should continue on reminder safety/delivery, full-app TimeJot-inspired UI acceptance, Persian date/time UX, physical-device verification, signing and release governance. No merge or release authorization is implied.


## Live exact-head reconciliation — 2026-12-07 15:00 UTC

- Canonical branch HEAD: `5ab04214de11008d26dc0d2045ca61dae8e0cf7d`; main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; compare: 303 commits ahead / 0 behind. PR #339 is OPEN / DRAFT / UNMERGED, head matches this SHA. No main write, merge, tag or release occurred.
- Exact-head Quality run `47843032621`: SUCCESS; 270 Flutter tests passed, Analyze clean, dependency/security scan passed. Exact-head UI Evidence `47843032619`: SUCCESS. Exact-head Android Build `47843032655`: SUCCESS; debug APK and release-mode candidate built and verified; emulator startup/storage-recovery job succeeded; release-readiness, release-draft and approval-evidence jobs succeeded.
- Exact-run artifacts: debug APK `16069433644`; release candidate `16071475569`; emulator evidence `16071387102`; release approval evidence `16071322410`. Approval evidence is a gate artifact only: production signing remains blocked because the candidate is debug-key signed. No production release is authorized.
- Scheduler source audit: the earlier destructive cancel-before-reschedule ordering has been corrected in canonical source. Reconciliation schedules desired notifications first and only then removes stale/duplicate YadNegar requests; a failed replacement does not pre-cancel the existing notification. Automated coverage is included in the 270-test exact-head pass. Actual notification delivery, permission-denied/granted behavior, reboot/restart and restore remain unaccepted until physical Android testing (Issue #224 / A-16).
- D-024 is authoritative: Android Calendar synchronization is deferred outside this phase. Issue #292 is future-scope only; no permission, adapter, mapping, Task entity or calendar storage is to be implemented now. Any older D-012 / Task-mapping / calendar-approval text in historical sections is superseded for the current phase.
- Current blockers: A-16 physical-device acceptance; A-26 full-app TimeJot-style visual/accessibility acceptance; Issue #185 production signing; Issue #19 required-check enforcement; safe provenance audit/retirement of noncanonical refs; explicit final Owner acceptance. Emulator proof is not physical-device proof.
- Important documentation debt found and corrected in this reconciliation: older checkpoint sections and the master remaining-work list contained stale candidate SHAs and pre-D-024 calendar instructions. This live block supersedes those historical snapshots. Keep PR #339 Draft/open/unmerged until all required gates pass.


## Owner-supplied TimeJot visual reference pack — full-app mandate (2026-12-07)

- Owner supplied a ZIP containing nine TimeJot screenshots and explicitly confirmed: make YadNegar as similar as practically possible to TimeJot across **all** existing sections, not only Home.
- The existing D-020 full-app UI decision was reaffirmed and expanded into a concrete visual contract in `docs/product/TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md` section 9. It records the observed list-first visual language, restrained light/lavender surfaces, rounded search/forms/dialogs, compact menus, category/archive panel, date-grouped history and focused add/edit interactions, plus a screen-family mapping and visual-proof rules.
- The acceptance matrix A-26 now enumerates the required screenshot/inspection coverage for Events, Timeline, subject detail/history, follow-up editor, search/sort/filter, taxonomy/projects, reminders/medication, More/settings/backup/export, overlays and system states. A-26 remains PARTIAL / NOT ACCEPTED.
- Adaptation constraints: Persian RTL and Vazirmatn D-021; preserve YadNegar's Events/Timeline/More navigation; preserve Arvin-derived Jalali/24-hour picker D-023; do not copy TimeJot branding/assets, English labels, unsupported fields, its two-tab navigation, or incompatible data semantics. Keep the existing shared YadNegarTheme and canonical data core. No duplicate theme, schema, storage, scheduler or Android Calendar sync; D-024 remains authoritative.
- UI evidence candidate `86fd949d9c8e1ff4e00a1f2b1f59cfd17b498a28` adds a follow-up editor visual test for paired date/time controls, status and reminder fields. Quality run `47874955030` and UI Evidence run `47874955437` passed on that exact source/test SHA. Android Build `47874955036` was still in progress at the time of this checkpoint. The golden is generated evidence, not visual acceptance until the artifact is opened and reviewed.
- Design-system documentation commit: `ee95225b6d427761763565dbbd84aac3ea91d6af`; acceptance-matrix documentation commit: `bc0dcddf6a7a696095f9ce7cafff4ff5c62ae4bc`. The latter is the current canonical branch/PR head at this checkpoint. Exact-head CI/UI/Android evidence for this final documentation head must be reconciled before using it as a validated checkpoint.
- Remaining visual coverage includes subject edit, taxonomy/project screens, More/settings and the remaining screen/overlay/system states. Every capture must be opened and visually inspected; a passing golden workflow alone does not close A-26.
- PR #339 remains OPEN / DRAFT / UNMERGED, base `main`. No merge, tag or release.


## Visual inspection — follow-up editor compared with TimeJot reference (2026-12-07)

- UI Evidence artifact `16082494676` from run `47874955437` was downloaded and opened; `yadnegar_follow_up_editor.png` is now visually inspected (not merely generated).
- Observed YadNegar candidate: a nearly full-height editor surface with large vertical gaps, filled grey dropdown fields, a large multiline description field, and a full-width bottom action area.
- Compared with the Owner's TimeJot Add Entry reference: TimeJot uses a compact centered dialog, a clearly grouped date/time summary surface, a compact type/note row, and tightly grouped Cancel/Save actions. The current YadNegar editor is functionally readable but is not yet visually close to that interaction pattern.
- Required next UI slice: redesign the follow-up create/edit presentation toward a compact TimeJot-like centered dialog or appropriately constrained responsive sheet, preserving the existing fields and behavior (date/time, reminder, recurrence, status and medication fields). Keep date and clock controls adjacent. Do not remove YadNegar capabilities or force all advanced fields into the initial compact view; use clear progressive grouping/scrolling.
- This is a concrete visual gap, not an accepted redesign. No code change for this visual correction has been made yet. A-26 remains PARTIAL.


## Live UI follow-up editor checkpoint — 2026-12-07 17:33 UTC

- Current source candidate at this checkpoint: `12a26f7cdac3e86aaea76b6abe980b273d4bd7da` on `canonical-development`, PR #339. PR remains OPEN / DRAFT / UNMERGED; no merge, tag or release.
- Follow-up editor presentation changed from bottom sheet to constrained centered dialog in prior commits; the latest compactness pass reduces inner padding, vertical gaps and initial description field height without removing status, reminder, recurrence or medication controls. Date and time remain adjacent.
- UI Evidence run `47879590990` on exact SHA `12a26f7cdac3e86aaea76b6abe980b273d4bd7da` completed SUCCESS. Artifact `16085554071` was downloaded and opened. `yadnegar_follow_up_editor.png` was visually inspected: compact centered dialog, paired Jalali date/time buttons, reminder kind/status, reminder time, recurrence and Cancel/Save are visible together at the captured state. This is a visual review of this form/state only, not full A-26 acceptance.
- The same artifact's Home, subject-detail and Timeline screenshots were also opened. They show a shared light/lavender RTL language and distinct screen structures. Remaining visual audit observations include checking focus/outline appearance on add actions and reviewing list/detail density, chronology, metadata and responsive states against the owner TimeJot reference pack. Do not infer accessibility or dark-mode acceptance from these screenshots.
- Exact-head Quality run `47879591004` and Android Build run `47879590985` were still IN_PROGRESS at this checkpoint. Their outcomes must be polled; no pass claim is made.
- The prior visual-inspection note above describes the pre-dialog candidate and is historical; this section supersedes it for the latest form presentation. A-26 remains PARTIAL / NOT ACCEPTED. Physical-device notification proof, production signing (Issue #185), required-check enforcement (Issue #19), and owner acceptance remain open gates.


## Live UI and workflow checkpoint — 2026-12-07 17:36 UTC

- Exact PR #339 head: `a8585b2eef22b5d9dbe43aeb4ff35c977d20b5e7` on `canonical-development`; PR remains OPEN / DRAFT / UNMERGED, base `main`. No merge, tag or release.
- UI Evidence run `47880380545`: SUCCESS. Artifact `16088285724` was downloaded and opened. The follow-up editor image was visually inspected: compact centered dialog; description field reduced; Jalali date and 24-hour time controls remain adjacent; reminder kind, status, reminder time, recurrence and Cancel/Save remain present. This confirms only the captured form state, not full UI acceptance.
- The same artifact's Home and subject-detail screenshots were also opened. Initial review: Home keeps the RTL lavender visual language and readable subject rows; subject detail presents next action, reminder, latest follow-up and a chronological history. Detail-page vertical spacing and the add-action focus/outline appearance merit a targeted source-level review against the supplied TimeJot references. These observations are not accessibility or responsive acceptance.
- Exact-head Quality run `47880380466`: still IN_PROGRESS; dependency resolution, vulnerability scan and Analyze completed successfully; Test step still running.
- Exact-head Android Build run `47880380482`: still IN_PROGRESS; dependency resolution completed; debug APK build still running.
- Do not claim exact-head CI or Android success until the runs reach terminal success. A-26 remains PARTIAL / NOT ACCEPTED; physical-device acceptance, production signing (Issue #185), required-check enforcement (Issue #19), and Owner acceptance remain open.


## Subject-detail visual inspection — 2026-12-07

- Reviewed the actual UI Evidence artifact `16086368775` from run `47881495888`; screenshot `yadnegar_subject_detail.png` opened at 412×915.
- Confirmed visible content hierarchy: subject title, description, next action, reminder, latest follow-up, elapsed time and chronological follow-up history.
- The captured floating add button has a conspicuous thick black rounded outline. The golden test builds the detail screen and captures it without tapping/focusing the FAB, so a simple post-tap focus explanation is not supported by this evidence. Do not remove focus indication blindly; inspect FAB/theme/rendering behavior and preserve keyboard accessibility before changing it.
- Shared theme `lib/theme/app_theme.dart` has no explicit `floatingActionButtonTheme`; this is a lead for investigation, not yet a proven root cause.
- On exact head `f3b3ea1616d89ad78a020396fc2b96fa39c165a9`, UI Evidence run `47881495888` completed SUCCESS. Quality `47881496064` remains IN_PROGRESS at Test; Android Build `47881495981` remains IN_PROGRESS at debug APK build. No final pass claim for these two.
- PR #339 remains OPEN / DRAFT / UNMERGED, base `main`. A-26 remains PARTIAL / NOT ACCEPTED.


## CI regression triage — 2026-12-07

- Quality run `47881496064` completed FAILURE: 268 tests passed, 2 failures were reported in the Home swipe-to-follow-up test. The actionable causes were (1) a 4 px horizontal RenderFlex overflow in the reminder-kind dropdown at `follow_up_editor_screen.dart:266`, and (2) a stale test expectation for a BottomSheet after the editor had intentionally moved to a centered Dialog.
- Fix committed on `canonical-development`: `bd35beeded46f82aff97164f72fdaddb6021762f` sets the reminder-kind dropdown to expand within available width; `789419b7e5770a8f6185b162c1b59784b411ae56` updates the Home swipe test to assert the current Dialog contract.
- New exact-head CI runs started on `789419b7e5770a8f6185b162c1b59784b411ae56`: UI Evidence `47883134032`, Quality `47883133979`, Android Build `47883133957`. All were IN_PROGRESS at checkpoint; results pending.
- Prior Android Build `47881495981` and emulator startup/storage recovery job completed SUCCESS. This is emulator evidence, not physical-device notification acceptance.
- Visual review of Home and Follow-up Editor screenshots from artifact `16086368775`: Home is clean and legible with RTL list, search and bottom navigation; editor is a centered compact dialog with date/time controls side-by-side and reminder/status/recurrence fields preserved. Full TimeJot parity is not yet accepted.


## Follow-up dialog contract regression — 2026-12-07

- Exact-head Quality run `47883133979` completed an attempt with 269 passing tests and 1 failure in `tracked_subject_follow_up_flow_test.dart`. The remaining failure was a stale BottomSheet assertion in the existing tracked-subject follow-up flow test; the product code already uses the centered Dialog contract.
- Corrected that test to assert Dialog and absence of BottomSheet, commit `137bb848de83f685face3c965c8ebd1d1f3ec797`.
- Latest PR head is now `137bb848de83f685face3c965c8ebd1d1f3ec797`; fresh CI runs not yet visible at checkpoint. Earlier UI Evidence `47883134032` succeeded. Earlier Quality attempt had 269 passed / 1 failed. Android build run `47883133957` was still running when last checked; do not treat it as final.
- Reviewed Timeline tab golden: Persian event list and quick-capture action render, but the quick-capture button shows an unusually thick black outline. The subject-detail FAB also shows a similar outline. The evidence test captures these screens without tapping the controls; therefore do not assume it is a post-tap focus state. Root cause remains unverified; inspect Flutter Material button/focus/contrast rendering and the test harness before changing app styling.
- Full UI acceptance remains PARTIAL / NOT ACCEPTED. Emulator smoke evidence is not physical-device acceptance.



## موضع بازبینی جامع و نقطه ادامه ضدفراموشی — 2026-12-07

این بخش بر تمام snapshotهای قدیمی‌تر همین سند اولویت دارد و وضعیت زنده PR و Actions را در زمان بازبینی ثبت می‌کند.

### وضعیت دقیق مخزن
- شاخه توسعه یگانه: `canonical-development`.
- مسیر رسمی ادغام: [PR #339](https://github.com/mobinpda-lab/YadNegar/pull/339) به `main`.
- PR #339 در زمان بازبینی: OPEN / DRAFT / UNMERGED؛ head برابر `45c2d06b620c1c2853484bd19185c143f399178f`؛ base برابر `bc97f20525d56dfadd5bb17914b728c11d3fdc30`؛ 330 commit و 65 فایل تغییرکرده. هیچ merge، tag، release یا انتشار انجام نشود.
- Actions دقیق همین head: Quality run `47883785455` = SUCCESS؛ UI Evidence run `47883785390` = SUCCESS؛ Android Build run `47883785533` = IN_PROGRESS، job `146855257644` هنوز در Build debug APK است. بنابراین مجموعه سه‌گانه روی این head هنوز کامل نیست و هیچ نتیجه Android PASS ثبت نمی‌شود.
- UI artifact جدید run `47883134032` با شناسه `16087777883` موجود است؛ وجود artifact به معنی بازبینی بصری آن نیست.
- یک آزمون قدیمی در run `47883133979` ابتدا 269 موفق / 1 ناموفق داشت؛ علت، انتظار قدیمی BottomSheet در برابر Dialog جدید بود. آزمون در commit `137bb848de83f685face3c965c8ebd1d1f3ec797` اصلاح شد و این موضوع باید با نتیجه Quality روی head فعلی سنجیده شود؛ سبز بودن run فعلی Quality تأیید می‌کند آزمون‌های جاری عبور کرده‌اند.

### تصمیمات الزام‌آور و تثبیت‌شده
1. محصول مستقل YadNegar با مدل canonical `TimelineItem`، مخزن `JsonFileTimelineRepository` و یک Scheduler؛ نه fork اجرایی آروین و نه معماری/ذخیره‌سازی موازی.
2. اولویت PRODUCT FIRST + Factory Minimal؛ تکمیل محدوده مصوب پیش از افزودن قابلیت تازه؛ تغییرات هم‌بسته در بسته‌های منسجم، بدون ریزکاری تکراری و بدون ادعای بی‌مدرک.
3. تمام رابط کاربری باید تا بیشترین شباهت عملی به بسته ۹ تصویری TimeJot یکپارچه شود؛ هویت فارسی، RTL، قابلیت‌های فعلی، ناوبری سه‌گانه موضوعات/خط زمانی/بیشتر و مدل داده YadNegar حفظ شوند. A-26 همچنان PARTIAL / NOT ACCEPTED است.
4. فونت یگانه و اجباری UI: Vazirmatn طبق D-021؛ VazirHarf، IRANSansX و fallback ناخواسته دستگاه ممنوع.
5. تقویم جلالی و ساعت ۲۴ ساعته با الگوی تجربه آروین، اما پیاده‌سازی مستقل و با API/مدل/تم YadNegar طبق D-023.
6. Reminder از Next Action مستقل است؛ Scheduler فعلی حفظ شود. تغییر exact/inexact یا مجوز ویژه بدون بررسی سیاست Android و آزمون گوشی واقعی انجام نشود.
7. D-024 حاکم است: همگام‌سازی Android Calendar در فاز فعلی DEFERRED است؛ Issue #292 فقط آینده‌نگر است و هیچ permission، adapter، mapping، Task entity، storage یا sync نباید اکنون ساخته شود. هر متن قدیمی A-27 یا D-012 درباره mapping تقویم برای فاز جاری SUPERSEDED است.
8. تاریخچه مصرف دارو و زمان واقعی مصرف باید حفظ شوند؛ هیچ موفقیت ظاهری پیش از ذخیره پایدار نشان داده نشود. اعلان و restart/restore هنوز پذیرش گوشی واقعی می‌خواهد.
9. تنها مسیر توسعه `canonical-development` و تنها PR ادغام #339 است. main مستقیم تغییر نکند؛ PR باز و Draft بماند تا تمام gateها و پذیرش مالک کامل شوند.
10. هیچ PASS از SHA قبلی به SHA جدید منتقل نمی‌شود؛ هر تغییر سورس/تست، سه workflow روی همان SHA می‌خواهد.

### اصلاحات وضعیت که در بازبینی کشف شد
- Issue #398 مربوط به نمایش مربع‌های خالی آیکون‌ها اکنون CLOSED (به‌روزرسانی 2026-12-07 13:39 UTC) است؛ دیگر نباید به‌عنوان blocker باز یا اولویت جاری معرفی شود. با این حال A-26 مستقل از آن همچنان ناقص است.
- اسناد قبلی هنوز در بخش‌هایی Issue #398 را OPEN، Issue #292 را مانع تصمیم mapping، و snapshotهای قدیمی SHA/run را وضعیت زنده معرفی می‌کنند. این addendum آن موارد را برای ادامه فعلی supersede می‌کند.
- فهرست قبلی 219 branch ref / 217 ref غیرcanonical، snapshot تاریخی است؛ در این بازبینی شمارش تازه یا ممیزی ancestry تمام شاخه‌ها انجام نشده است. تا انجام ممیزی provenance، حذف گروهی ممنوع است.
- Issue #19: الزام required status checks در ruleset اصلی هنوز نیازمند اقدام مدیر مخزن است.
- Issue #185: امضای تولید باید توسط مالک در GitHub Secrets/secret manager تنظیم شود؛ هیچ کلید یا رمز در گفتگو/سورس/Issue درج نشود.
- Issue #224: پذیرش واقعی اعلان، مصرف دارو، مجوز، ویرایش/لغو، recurrence، reboot/restart و restore روی گوشی واقعی باز است.
- تصمیم نهایی مالک برای پذیرش محصول هنوز ثبت نشده است.

### ترتیب اجرایی از این نقطه
P0: (الف) منتظر پایان Android Build run `47883785533` و بررسی همه jobها/artifactها روی SHA دقیق `45c2d06...`؛ (ب) دانلود و بازبینی تصاویر run `47883134032` و تکمیل بررسی باقیمانده screen familyها؛ (ج) بررسی ریشه‌ای outline ضخیم مشکی دکمه‌های FAB/quick-capture بدون حذف نشانه focus یا تضعیف دسترس‌پذیری؛ (د) ادامه A-26 با پوشش موضوعات، ویرایش موضوع، تاریخچه، Timeline، جست‌وجو/مرتب‌سازی/فیلتر، پروژه/دسته/برچسب، یادآور/دارو، بیشتر/تنظیمات/پشتیبان‌گیری/خروجی، دیالوگ‌ها و وضعیت‌های سیستم، RTL، Light/Dark و viewport باریک.
P1: آزمون روی گوشی واقعی برای A-16 و Issue #224؛ بررسی backup/restore و مجوزها و اعلان‌ها.
P1: اقدام مدیر مخزن برای Issue #19 و اقدام امن مالک برای Issue #185.
P2: ممیزی ancestry و محتوای یکتای تمام refهای غیرcanonical، سپس فقط با ابزار/مجوز امن آرشیو یا حذف؛ شمارش قبلی به‌تنهایی مجوز حذف نیست.
P2: تکمیل ماتریس پذیرش و پذیرش صریح مالک؛ سپس بررسی mergeability و base/head تازه، ادغام کنترل‌شده، Post-main CI/Android و تنها در صورت مجوز، انتشار production-signed.

### فرمان ادامه برای هر گفتگو/حساب
با عبارت «ادامه یادنگار»: ابتدا این بخش و `docs/YADNEGAR_MASTER_REMAINING_WORK.md`، `docs/CANONICAL_GOVERNANCE.md`، `docs/DECISION_LOG.md`، `docs/DEFECT_REGISTER.md`، `docs/ACCEPTANCE_MATRIX.md` و `docs/RELEASE_PIPELINE.md` خوانده شود؛ سپس وضعیت زنده PR #339، branch head و workflowها تازه‌سازی شود. از SHA قدیمی ادامه نده؛ هیچ شاخه/PR موازی نساز؛ تقویم Android را وارد فاز فعلی نکن؛ و فقط اقدام واقعی و مدرک‌دار را گزارش کن.



## ثبت نهایی ممیزی و زنجیره مستندات — 2026-12-07

- چهار سند مرجع در همین ممیزی به‌روزرسانی شدند:
  - `docs/CURRENT_STATE.md` — `bc8aaf97c2a855529b8a32b49319ef4bac89c131`
  - `docs/ACCEPTANCE_MATRIX.md` — `2dc02ca3139e6d43b2d1ce9c0c83e5bb1e81be9d`
  - `docs/DEFECT_REGISTER.md` — `7812791847b3b1374e4d4ceaa45c39e8c7bfbfae`
  - `docs/YADNEGAR_MASTER_REMAINING_WORK.md` — `c3305ffa04bd35a3a5da6bcbae966b4a4fe39263`
- آخرین head شاخه پس از این چهار commit مستنداتی: `c3305ffa04bd35a3a5da6bcbae966b4a4fe39263`. این چهار commit فقط مستندات را تغییر داده‌اند؛ candidate سورس/آزمون که workflowهای تازه روی آن اجرا شده‌اند `45c2d06b620c1c2853484bd19185c143f399178f` است.
- روی candidate سورس/آزمون `45c2d06...`: Quality `47883785455` و UI Evidence `47883785390` موفق‌اند؛ Android Build `47883785533` هنوز در حال اجراست و در آخرین بررسی مرحله ساخت Release-candidate APK را اجرا می‌کرد. پس هنوز سه‌گانه کامل نیست.
- PR #339 همچنان OPEN / DRAFT / UNMERGED؛ 334 commits پس از ثبت چهار commit مستنداتی. هیچ merge، tag، release یا انتشار انجام نشده است.


## تصحیح شناسه آخرین commit مستندات — 2026-12-07
- پس از ثبت زنجیره چهار سند، این یادداشت نهایی در commit `661d9023fc43da4cd8fa2ca69985ed69c3203b5e` اضافه شد.
- بنابراین head فعلی شاخه `canonical-development` و PR #339 برابر `661d9023fc43da4cd8fa2ca69985ed69c3203b5e` است؛ PR در این لحظه OPEN / DRAFT / UNMERGED و دارای 335 commit است.
- این commit فقط مستندات را تغییر می‌دهد. candidate سورس/آزمون `45c2d06b620c1c2853484bd19185c143f399178f` باقی می‌ماند؛ Quality و UI Evidence روی همان candidate موفق‌اند و Android Build `47883785533` در آخرین بررسی هنوز در حال اجرا بود.


## بازبینی واقعی شواهد UI روی head فعلی — 2026-12-07

- UI Evidence run `47884823802` روی head `87b0dee71e6dcc6eb35a1e826bf5a3cbd8da882f`: SUCCESS؛ artifact `16090360069` دریافت و فایل‌های PNG استخراج شدند.
- هر ۸ تصویر artifact بازبینی شدند: Home، جزئیات موضوع، کارت آخرین پیگیری، Timeline، ویرایش پیگیری، انتخاب تاریخ جلالی، تقویم جلالی و انتخاب ساعت ۲۴ساعته.
- موارد مثبت: فونت Vazirmatn و RTL در تصاویر خوانا هستند؛ صفحه Home جستجو، ردیف موضوع‌ها و ناوبری سه‌گانه را نشان می‌دهد؛ جزئیات موضوع تاریخچه و اقدام بعدی/یادآور را نمایش می‌دهد؛ ویرایش پیگیری یک Dialog جمع‌وجور با تاریخ و ساعت کنار هم و فیلدهای یادآور/وضعیت/تکرار دارد؛ انتخاب ساعت ۲۴ساعته قابل مشاهده است.
- نواقص/محدودیت‌های مشاهده‌شده: کادر مشکی ضخیم دور FAB در Home و Subject Detail و دکمه «ثبت سریع» در Timeline دیده می‌شود؛ علت آن هنوز اثبات نشده است. منبع هر دو FAB از FloatingActionButton استاندارد استفاده می‌کند و app_theme.dart هنوز floatingActionButtonTheme اختصاصی ندارد. تا بررسی focus/highlight و رندر Android، تغییر ظاهری حدسی ممنوع است.
- تصاویر Dialog و Picker در artifact با حاشیه مشکی بیرونی ثبت شده‌اند؛ این موضوع می‌تواند از نحوه crop/alpha شواهد باشد و به‌تنهایی رنگ پس‌زمینه واقعی برنامه محسوب نمی‌شود.
- این ۸ تصویر فقط نمونه‌هایی از چند صفحه/حالت هستند؛ screen familyهای ویرایش موضوع، جست‌وجو/فیلتر، پروژه/دسته/برچسب، بیشتر/تنظیمات، پشتیبان‌گیری/بازیابی، خروجی، خطا/خالی/بارگذاری، Light/Dark و دسترس‌پذیری هنوز کامل بازبینی نشده‌اند.
- Quality run `47884823881` روی همین SHA: SUCCESS؛ Analyze، تست‌ها و بررسی وابستگی‌ها موفق.
- Android Build run `47884824363` در زمان ثبت هنوز IN_PROGRESS؛ بنابراین gate سه‌گانه کامل نیست.
- A-26 همچنان PARTIAL / NOT ACCEPTED.


## TimeJot Add Event / Add Entry parity — owner direction 2026-12-08

- The owner supplied `time.zip` (9 screenshots; ZIP integrity PASS) and explicitly directed that YadNegar's new Subject form match TimeJot Add Event and its child-entry/FollowUp form match TimeJot Add Entry, while removing `Iran Standard Time` entirely from YadNegar's user-facing product.
- Requirement tracked in Issue #454: https://github.com/mobinpda-lab/YadNegar/issues/454.
- Source audit baseline: PR #339 / `canonical-development` HEAD `1702804513e2cccad37033469277be2175436516`.
- Existing root Subject dialog is `_createSubject()` in `tracked_subject_home.dart`; it currently has title, description, next action, reminder/recurrence, project and type. It lacks Add Event's Single/Range date-entry style, Minutes/Seconds precision and inline Category selection.
- Existing child-entry editor is `follow_up_editor_screen.dart`; it has title, date/time, reminder, status and medication fields. It lacks the Add Entry Note and durable image attachment flow.
- Existing canonical `TimelineItem` has one `occurredAt` value; no range end, event-level date-entry style, time precision or attachment metadata exists. Do not ship a cosmetic Single/Range switch that loses data. Extend the existing canonical model/repository and schema/JSON/backup contract backward-compatibly; do not create a parallel Entry store.
- Product interpretation: Add Event configuration belongs to the root Subject; Add Entry uses that parent's date/precision configuration and stores one instant or a start/end range on the child FollowUp. Preserve Project, Next Action, Reminder, recurrence, status, medication history, Jalali picker, 24-hour time and RTL.
- The inspected shared Persian formatter emits Jalali date/time without a timezone-name label. `Iran Standard Time` appears in the supplied TimeJot Add Entry screenshot only and must not be copied. Keep timestamp/scheduler correctness while ensuring the phrase never appears in YadNegar UI, exports or reports.
- This latest owner request explicitly brings durable entry attachments into the requested scope, superseding the older future-scope deferral for this Add Entry parity. Attachments must survive restart and encrypted backup/restore; no paperclip-only UI.
- No source or schema changes have been made for this request yet. No merge, main write, tag or release. Required next work: design the additive model/migration and attachment storage contract, then implement both dialogs and full regression/backup tests, compare fresh screenshots with the archive, and run exact-HEAD Quality/UI Evidence/Android Build.


## Owner clarification — Add Entry activity types (2026-12-08)

- Supersedes the earlier Issue #454 interpretation: do NOT implement Single/Range date-entry mode or Minutes/Seconds time precision. The owner explicitly rejected both options.
- Correct requirement: when the user presses the `+` Add action within a subject, present an activity-type chooser / Add Entry flow modeled on the supplied TimeJot Add Entry interaction. It must allow multiple kinds of work/activity to be added, including ordinary note/follow-up and medication reminder/activity, plus other relevant supported YadNegar activity types.
- Each selected activity type opens an appropriate form with its own fields. Medication uses existing medication-specific behavior (including taken/amount where supported); ordinary entries support note content and requested attachments.
- New Subject form remains visually aligned with TimeJot Add Event as appropriate, without the rejected date-mode or precision options.
- Keep date/time controls simple and use existing Jalali date/time controls. The literal phrase `Iran Standard Time` must not appear in any YadNegar UI, helper text, exports or reports; retain correct underlying timestamp handling.
- Preserve canonical FollowUp/TimelineItem storage and existing reminder/medication behavior; no parallel Entry database.
- This clarification is recorded in Issue #454 and supersedes its earlier Single/Range, Minutes/Seconds, range-end and precision-metadata requirements. No code implementation is claimed by this clarification alone.


## Add Entry chooser — source-grounded implementation checkpoint (2026-12-08)

Issue #454 body was rewritten to the owner's clarified requirement. The rejected Single/Range and Minutes/Seconds controls are explicitly out of scope. Pressing + inside a Subject must open a chooser for activity kinds, then the matching form; the user-facing phrase `Iran Standard Time` is prohibited.

Live source inspection on canonical-development:
- `TimelineItemType` currently has only `note`, `event`, `call`, `idea`, `activity`.
- `TimelineReminderKind` currently has `standard` and `medicationConsumption`; medication details and consumption history already persist on the canonical TimelineItem, and `RecordMedicationConsumption` updates the same aggregate.
- The existing FollowUp editor already exposes a reminder-kind selector (standard vs medication consumption) and medication name/amount/unit/interval fields. It uses the existing Jalali date and time pickers and saves through `AddTimelineFollowUp` into the canonical repository.
- New FollowUp currently inherits the parent's `TimelineItemType`; it does not yet carry an independent activity kind. The existing type presentation labels only Note, Event, Call, Idea and Activity.
- The Subject create dialog currently has title/description, next action and reminder/recurrence. The subject edit screen has title/description, project, next action and reminder/recurrence. Taxonomy repositories and category CRUD already exist, but inline category selection/creation is not yet wired into the Subject create dialog.
- The current FollowUp editor has no dedicated note body/description field and no durable attachment field/flow. Do not expose a fake attachment action.

Implementation direction:
1. First build the + activity chooser using only options that route to real persisted workflows. Initial safe set: Note, Follow-up, Reminder, Medication reminder / intake, Call and Event/Meeting (using existing event/call support where semantics fit). Task and attachment must not be presented as working until their own required fields/storage/backup flows exist.
2. Add an explicit child activity-kind representation compatibly to the canonical TimelineItem model and JSON serializer/parser, preserving old records and not changing parent-child identity. Review backup/restore schema compatibility before adding fields.
3. Keep medication reminder and medication intake behavior on the existing medication model/history; do not duplicate medication storage or create a second reminder engine.
4. Add Note content and durable attachment persistence only with restart + encrypted backup/restore tests.
5. Wire existing taxonomy/category selection and inline category creation into the New Subject flow.
6. Preserve existing Jalali picker and reminder scheduling semantics. No Single/Range, no Minutes/Seconds, no user-facing timezone label.
7. Add widget/application/storage/backup tests for each chooser option and verify exact-head Quality/UI Evidence/Android Build.

No application source, schema or tests were changed in this checkpoint. Issue #454 is the active implementation contract; PR #339 remains Draft/open/unmerged and no release or main merge is authorized.


## Date/time default and clear behavior — execution checkpoint (2026-12-08)

- Owner-confirmed behavior: new entry forms prefill the current date and time automatically; the user may change them or clear them. The default is a convenience, not a required field.
- Implemented on `canonical-development`:
  - `AddTimelineFollowUp.add` now accepts `clearOccurredAt`; this preserves an explicit user clear instead of silently replacing it with the current time.
  - The FollowUp editor initializes new entries with the current date/time, preserves an existing null `occurredAt` when editing, and exposes a clear action for the combined date/time value.
  - Added an application test asserting that an explicitly cleared date/time persists as null while `createdAt` remains recorded.
- Source commits: `5f37fcf0fb0aedcc54f08b4510234d56aa5eabb6` and `a4261a34adef82788ba4a65f7f913fee08a3dcd9`; test commit: `c0b258e63b5726bb4dead546ec02999b76738435`.
- Current canonical candidate at this checkpoint: `c0b258e63b5726bb4dead546ec02999b76738435`.
- No GitHub Actions runs or commit statuses were returned for this candidate at the time of inspection. Do not claim analyzer, test-suite, UI evidence or Android build success until exact-candidate checks are available.
- PR #339 remains the sole official integration PR to main and remains Draft/open/unmerged. PR #455 is a separate staging PR and is not the canonical integration route; reconcile its unique work into the canonical path before any promotion.
- No main merge or release was performed.


## Owner decision correction and Add Entry integration — 2026-12-08

- **Attachment scope is explicitly NONE.** The owner rejected attachments and said they do not want them. This later decision supersedes any older paragraph in this historical document that says attachments should be added or brought into scope. Do not implement file/image/document attachments, pickers, attachment persistence, or attachment backup flows.
- No Android calendar synchronization in this phase. No Single/Range date-entry mode, no Minutes/Seconds precision selector, and no user-facing "Iran Standard Time" wording.
- New entry date/time (`occurredAt`) defaults to the current date/time. The user can change it or clear it; clearing persists null and must not silently refill it on save/edit.
- For the Add Entry chooser, the generic Reminder and Medication Reminder options prefill their reminder schedule (`reminderAt`) with the current date/time. The user can change or clear the reminder schedule. Follow-up, note, call, event and idea do not receive an alarm schedule unless the user explicitly sets one.
- Ported the unique Add Entry chooser slice from staging PR #455 into the single canonical branch:
  - Subject + now opens a chooser for Note, Follow-up, Reminder, Medication Reminder, Call, Event/Meeting and Idea.
  - The chosen child type is now passed through the existing editor and persisted on the canonical TimelineItem child; default titles are type-specific.
  - Medication Reminder preselects the existing medication reminder kind and preserves existing medication validation/scheduling.
  - Existing `occurredAt` clear behavior is preserved while the chooser was integrated.
- Source/test commits in this slice: `f0501394e07098f21533430011237054f808f9a9`, `902e236056c94081b097d3c55980a779f83503eb`, `10add8dabc6a99dca96ec476fc13b33e9e6eada0`, `fa4e11c02fad791696ec8ac116a9f29d9a986d95`, `76db98a1e08e30b65d334c6f1d58fe11a98532af`, `6de67f16b899ea918c1f4d8dccb36186fca1314f`, `41c8642a36c90a6ad82ee26eb3bbe040fa2c083d`, `6edaf43fdfb1507cbc45498d4d36399b507b3237`.
- Added an application test that verifies selected child activity type and type-specific default title are persisted. Existing test also covers clearing `occurredAt`.
- **Known remaining gap:** Reminder and Follow-up currently both use `TimelineItemType.activity`; the chooser is implemented, but their semantic distinction is still based on reminder scheduling rather than a dedicated independent activity type. Verify whether a distinct model concept is necessary before introducing a schema change.
- Latest candidate at checkpoint before this documentation commit: `6edaf43fdfb1507cbc45498d4d36399b507b3237`. No exact-head Quality, UI Evidence, Android Build, or physical-device results have been observed for this candidate. Do not claim the new code compiles or tests pass until fresh evidence is available.
- PR #339 remains the sole official PR to main and is Draft/open/unmerged. PR #455 was closed as SUPERSEDED / PORTED after its unique chooser changes were transferred into canonical-development. Its branch ref is retained for audit; no branch deletion was performed. PR #339 remains the only open integration PR. No merge to main, tag, or release.


## Live execution checkpoint — 2026-12-08 17:20 UTC

This checkpoint supersedes older status statements above where they conflict with the fresh GitHub state or the owner's latest execution command.

### Canonical authority and exact source checkpoint
- Repository: `mobinpda-lab/YadNegar`
- Development branch: `canonical-development` only.
- Sole integration PR: #339, target `main`, open / Draft / unmerged.
- `main` remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; no main write, merge, tag or release was performed.
- Source checkpoint before this documentation update: `1412c90cfe0a307961f7aa06e68155ce9f5b2b13`.
- Compare against main at the previous source checkpoint: canonical branch was ahead and not behind; refresh the count before any integration decision.

### Implementation changes in this execution
- Added `TimelineReminderKind.general` as a persisted semantic discriminator for standalone reminders. Follow-up remains `standard`; medication reminder remains `medicationConsumption`. All continue to use the canonical TimelineItem / TimelineRepository / existing scheduler.
- Bumped JSON storage schema from v11 to v12. v11 remains explicitly accepted and is read as its existing standard reminder kind; old records are not reinterpreted.
- Generic reminder creation now persists its distinct kind and default title «یادآور».
- Entry editor titles and occurrence date/time labels now reflect Note, Follow-up, Reminder, Medication Reminder, Call, Event/Meeting and Idea. Follow-up-only status and reminder-kind controls are hidden for unrelated entry types.
- Medication reminder schedule time is optional. Clearing it is allowed on create/edit, and recording a dose does not reactivate a reminder that was already cleared. The next due time can still be calculated for medication history, while notification scheduling remains disabled when `reminderAt == null`.
- Added repository/schema tests for v12 general-reminder round-trip, backup/restore and v11 compatibility; added medication schedule-clear tests; added a widget flow test covering all seven Add Entry choices and reopening their saved editors.
- Updated UI evidence expectations so a Call entry is shown as «ویرایش تماس» and does not display Follow-up-only controls.

### Exact-head verification status
- The previous verified source SHA `d81081adf8fd757ee7fbb2001858750a354af55d` had Quality SUCCESS (277 tests) and UI Evidence SUCCESS (7 tests). Its Android Build was still running at the last recorded check; those results do not verify the new implementation.
- An intermediate run on SHA `62718a0cb71a53d61a96047c046ded4791d46d34` failed Analyze because the newly added edit-clear test was placed outside `main()`, and UI Evidence because an old screenshot assertion still expected «ویرایش پیگیری» for an item whose persisted type is Call. Both defects were corrected in later commits before source checkpoint `1412c90cfe0a307961f7aa06e68155ce9f5b2b13`.
- No Quality, UI Evidence or Android Build result is yet accepted for source checkpoint `1412c90cfe0a307961f7aa06e68155ce9f5b2b13`. Do not infer a pass from earlier runs. Fresh exact-head runs are required.

### Remaining acceptance gaps
- Fresh exact-head Quality, UI Evidence and full Android Build are mandatory.
- Add Entry delete/reopen/persistence coverage still needs review beyond the newly added create/edit flows.
- TimeJot UI is only partially accepted. Fresh screenshot evidence still shows the unwanted dark FAB edge; DEF-025 / Issue #453 remains OPEN. Do not disable keyboard/focus/accessibility indication as a shortcut.
- Full-screen-family review, narrow viewport, dark theme and accessibility checks remain incomplete.
- Physical-device notification and restart/restore verification remain Owner/device-dependent.
- Production signing and required-check enforcement remain separate Owner/admin tasks (Issues #185 and #19).
- PR #339 remains Draft/open; merge and release are not authorized by this execution checkpoint.


### Validation feedback and corrective changes — 2026-12-08 17:23 UTC
- Exact source SHA `1412c90cfe0a307961f7aa06e68155ce9f5b2b13`: Analyze SUCCESS; Flutter tests reported 282 passed / 2 failed.
- Failure 1: the schema-v10 migration test still hard-coded schema v11. Corrected to assert the repository's current schema version (v12) in commit `8e93c4f52b0f341cfe19dc08ec046a8778eea1ab`.
- Failure 2: the new seven-choice widget flow used a 600px default test viewport; the chooser sheet overflowed and the follow-on edit tap was off-screen. Corrected the test viewport to a full-height 1080×1920 test surface in commit `e9fd5edc95906281c2d62f4d6d1d1ac81d608caf`. This is a test harness correction, not a change that suppresses layout assertions.
- UI Evidence run `48116918921`: SUCCESS, 7/7 on source SHA `1412c90cfe0a307961f7aa06e68155ce9f5b2b13`.
- Android Build run `48116918742` was still executing the debug APK step at last check; no build pass is claimed.
- Fresh exact-head Quality, UI Evidence and Android Build are required after the two corrective commits. The failures above remain recorded as historical failures, not silently erased.


### Subject-history deletion completion work — 2026-12-08
- The Subject Detail history previously exposed edit but no delete action. This did not satisfy the owner’s explicit create/edit/delete contract.
- Reused the existing `DeleteTimelineItem` and `RestoreTimelineItem` use cases; no parallel repository or delete service was created.
- Wired those existing use cases from `main.dart` through `TrackedSubjectHome` into `TrackedSubjectDetail`.
- Added a compact overflow menu on each history row with Edit and Delete; deletion requires confirmation, cancels any existing reminder schedule, and offers undo through the existing restore use case. Undo only reschedules when the restored record still has a non-null reminder time.
- Added widget-flow coverage for deleting a saved child record and restoring it from the undo action.
- Commits: `aed2ae861de1528ba11cf39c86bc7e94806acafa` (implementation), `92ae6421772ae9afa7a049bb6fe897cd0e1ab701` (delete/undo widget test).
- These changes are not yet verified by CI. Exact-head Quality, UI Evidence and Android Build must run after this change; do not reuse the older `e9fd5edc` run results.


### Final verification preparation — 2026-12-08
- Corrected the v10 migration test to expect the current schema v12 rather than the former v11.
- Expanded the new Add Entry widget test viewport to 1080×1920 so the seven-choice sheet and editor are tested without a test-harness-induced viewport overflow; no production overflow checks were disabled.
- Added Subject Detail row overflow actions for Edit/Delete. Delete is confirmed, uses the existing `DeleteTimelineItem`, cancels the item's scheduled notification, and offers Undo through the existing `RestoreTimelineItem`; Undo only reschedules when the restored item's reminder time is still set.
- Wired the existing delete/restore actions from `main.dart` through the subject list into Subject Detail.
- Added a widget test for delete and undo. Updated UI Evidence setup to inject the same delete/restore actions as production, so screenshots reflect the actual Subject Detail controls.
- Source implementation/test checkpoint: `92ae6421772ae9afa7a049bb6fe897cd0e1ab701`; UI Evidence harness update: `6f78d884190ae46919fa6234c7f8da072af8b242`.
- These latest changes remain unverified until the fresh exact-head Quality, UI Evidence and Android Build workflows complete. The older failed run on SHA `1412c90c` is retained as historical evidence and must not be presented as a pass.


### Subject timeline terminology alignment — 2026-12-08
- Home and Subject Detail previously called every child TimelineItem a «پیگیری», even when it was a note, call, event, idea or standalone reminder.
- Updated user-facing labels to neutral «ثبت‌ها / آخرین ثبت / خط زمانی موضوع / هنوز موردی ثبت نشده است» and corrected the empty Home copy to say «موضوع» rather than «کار».
- Updated elapsed-time and interval wording to «از آخرین ثبت» and «فاصله از ثبت قبلی»; Follow-up status labels remain specific to actual Follow-ups.
- Updated UI Evidence assertion for the Subject Detail timeline heading.
- Source/test checkpoint: `e435551636dc032eb1ce11220181af327e09f34e`. Exact-head Quality, UI Evidence and Android Build remain pending for this later change set.


### Reminder scheduler regression coverage — 2026-12-08
- The seven-choice Subject Detail widget test now injects a recording implementation of the existing `TimelineReminderScheduler`.
- The medication-reminder edit flow asserts that clearing the reminder time invokes cancellation for that exact TimelineItem ID; the same test still verifies the persisted `reminderAt` and `scheduledAt` are null.
- This verifies the application-level cancellation call; Android notification delivery and cancellation still require the Android Build/emulator and physical-device checks.
- Latest source/test checkpoint: `b61b69cc2b9e74e655f98af38a842eb7dfd9a96b`. Fresh exact-head workflows are still required.


### FAB dark-edge root-cause fix — 2026-12-08
- Reviewed the exact Flutter SDK source used by CI (Flutter 3.35.0), rather than guessing from the screenshot.
- `FloatingActionButton` delegates to `RawMaterialButton`; Flutter 3.35.0 `RawMaterialButton` passes `Theme.of(context).shadowColor` to its Material when Material 3 is enabled:
  - https://github.com/flutter/flutter/blob/3.35.0/packages/flutter/lib/src/material/floating_action_button.dart
  - https://github.com/flutter/flutter/blob/3.35.0/packages/flutter/lib/src/material/button.dart
- YadNegar had no explicit FAB border side; it set elevations but inherited the app-wide dark Material shadow color. The visible rim was therefore the FAB Material shadow, not a custom outline.
- Applied a local Theme override with transparent `shadowColor` around both Subject Home and Subject Detail FABs. The override is local to the two FABs; it does not flatten cards/dialogs or change global shadows, focus feedback, splash feedback or tap-target sizing.
- UI Evidence now asserts the local shadow color for both FABs and will regenerate the screenshots.
- Implementation checkpoint: `d9fdd4ce4fc55293318955e10563df8b293b3374`. Fresh exact-head Quality, UI Evidence and Android Build are still required before marking DEF-025 resolved.


### Delete-flow analyzer correction — 2026-12-08
- Quality run on source SHA `b61b69cc2b9e74e655f98af38a842eb7dfd9a96b` reached Analyze and failed on one `use_build_context_synchronously` lint after the asynchronous delete call.
- Added an explicit `mounted` guard immediately after the delete await in `_deleteFollowUp` (commit `50221060bdb6a8e12e7659195668d0d96f042024`).
- Strengthened the delete/undo widget test to delete a scheduled general Reminder rather than a Note, assert cancellation for its exact ID, and assert Undo re-schedules that same reminder (commit `7658c4fd28b364097c7feeaca5995c96a1375c8a`).
- Fresh exact-source Quality, UI Evidence and Android Build are required after these fixes; the b61 Analyze failure remains historical evidence.

 
## Live continuation checkpoint — 2026-12-08 21:50 Iran time
This block supersedes older checkpoints above where they conflict. GitHub PR #339 is the only official integration route; branch canonical-development remains the only development branch.
### Exact repository state
- Canonical source/test head: 4f748816f037dec2083a2a0ca4687f492bdc43c4.
- PR #339: OPEN / DRAFT / UNMERGED; base main; no merge, tag, release or publication.
- No direct main writes and no parallel product PR were created.
- No schema or migration change was introduced by this checkpoint.
### Implemented on canonical-development; exact-head verification pending
- Timeline extended Quick Capture FAB now has the same local transparent-shadow treatment as the circular Home and Subject Detail FABs. The override is local and preserves focus/splash behavior.
- UI Evidence artifact 16196255893 from predecessor 4081abe5f2759f60ea7119adf4fb0c00afd08e26 was downloaded; all eight PNGs were opened. The former dark rim is absent on Home, Subject Detail and Timeline. Follow-up editor and Jalali/24-hour pickers are visible. This is visual evidence on the predecessor, not full-app A-26 acceptance.
- Add Entry flow has seven choices and child record type persistence. The medication reminder edit test now scrolls to the clear control and checks the child reminder field by stable key.
- Reminder semantics: reminderAt controls notification scheduling. Clearing it must cancel the existing notification and not recreate it. scheduledAt is separate planned-dose/history metadata and is intentionally preserved; actualTakenAt remains the real consumption time. Do not conflate these three values.
- App-resume reconciliation already exists in main.dart through WidgetsBindingObserver, with overlap protection and error feedback; dedicated lifecycle widget tests cover resume, repeated resume and failure. Physical permission round-trip still requires device/emulator acceptance.
- New Subject form now includes category selection and inline category creation. Subject Edit now includes category selection/change. Both reuse ManageTaxonomy and TimelineItem/JsonFileTimelineRepository; no parallel store or schema was added. New widget tests cover inline category creation and changing a subject category. Exact-head CI is pending.
### Exact-head workflow status
- Previous Quality run 48123130786 on predecessor f9c12534c024b2e6e3b8b91cdbe867e575493dc3: FAIL, 283 passed / 1 failed. The failure was a test selector matching both subject-level and child-level “یادآوری تعیین نشده است” text; the test now targets follow-up-reminder-value by key.
- Previous UI Evidence run 48123130733 on f9c1: SUCCESS; artifact 16196255893 visually reviewed.
- Previous Android Build run 48123130713: QUEUED at last check.
- Latest exact-head workflows on 4f748816f037dec2083a2a0ca4687f492bdc43c4: Quality 48123739216 QUEUED; UI Evidence 48123739217 QUEUED; Android Build 48123739273 QUEUED. Do not transfer predecessor results to this head.
### Remaining product and acceptance gaps
- A-26 full-app TimeJot UI remains PARTIAL / NOT ACCEPTED. Current eight-image artifact does not cover Subject create/edit, category display, taxonomy/project management, More/settings, backup/restore, export/PDF, all dialogs/states, narrow layouts, accessibility and dark mode. Selected category display in Home/Detail still needs visual review.
- A-16 physical-device acceptance remains BLOCKED: notification permission grant/denial, resume, reboot, delivery, cancellation, recurrence and restore reconciliation.
- Issue #185 production signing remains BLOCKED pending Owner-managed secure signing credentials.
- Issue #19 required-check enforcement remains PARTIAL; the main ruleset does not yet prove platform-enforced required status checks.
- A-01 remains PARTIAL; the last known inventory listed 217 noncanonical refs, but a fresh ancestry/content audit and safe retirement were not completed in this checkpoint.
- Issue #292 / Android Calendar Sync remains DEFERRED by D-024 and is not a current acceptance gate.
- Attachments, image/document pickers for subject attachments, attachment storage, Single/Range date mode, Minutes/Seconds precision and user-facing “Iran Standard Time” remain explicitly out of scope under Issue #454.
### Current disposition
PRODUCT: PARTIAL. A-26: PARTIAL. Exact-head Quality/UI/Android: PENDING. Device acceptance: BLOCKED. Production signing: BLOCKED. PR #339: DRAFT / UNMERGED. RELEASE: NOT AUTHORIZED.


## Live execution reconciliation — 2026-12-08 21:58 Iran time
This section supersedes the 21:50 checkpoint above. Authority remains canonical-development + sole PR #339; no merge, tag, release or direct main write.

### Exact refs
- Current canonical HEAD at this docs update: `4361f6367dd6ffd36a9b4f9d180208194f0697c7`.
- Latest implementation/test candidate: `f7bc52f245ffcedd00d20bf2558fda5c91a0dfb0`; current HEAD is its docs-only descendant.
- main: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- PR #339: OPEN / DRAFT / UNMERGED, canonical-development → main; only open PR. No main write or release.

### Newly reconciled product work
- Add Entry seven-choice flow remains on canonical TimelineItem / TimelineRepository.
- New Subject supports existing category selection and inline category creation; Subject Edit supports category selection/change. Reuses ManageTaxonomy and existing canonical persistence; no second taxonomy store/schema.
- Home and Subject Detail timeline copy uses neutral «آخرین ثبت» / «فاصله از ثبت قبلی» rather than labeling all activity as Follow-up.
- Subject history supports confirmed delete and Undo via existing DeleteTimelineItem / RestoreTimelineItem; deletion cancels the exact reminder schedule and Undo re-schedules only when reminderAt remains set.
- Medication reminder clearing: the test scrolls to the actual editor control, asserts its keyed cleared value, and checks cancellation. reminderAt controls notification scheduling; scheduledAt remains planned-dose/history metadata and actualTakenAt remains consumption history.
- FAB dark-edge fix: Flutter 3.35.0 inherited Material 3 shadowColor was the cause. Local transparent shadowColor overrides exist on Home and Subject Detail FABs; Timeline quick-capture FAB has the same treatment. UI Evidence artifact `16196255893` was opened and Home, Subject Detail and Timeline captures showed no previous dark rim. This does not equal full A-26 acceptance.
- Existing app-resume reminder reconciliation and lifecycle tests are present; physical notification permission round-trip remains device-only.

### Exact-head validation evidence
- UI Evidence run `48123526839` on `8fc735ca17cdc26acd745aab31a3892a1747cad5`: SUCCESS; eight screenshots generated. The screenshot artifact was downloaded and inspected.
- Quality run `48123526782` on the same source candidate: Analyze SUCCESS; 283 tests passed / 1 failed. Remaining failure was an incorrect expected schedule-call count: the same general reminder is scheduled on initial save, rescheduled on edit, and scheduled after Undo (three legitimate upserts). Test expectation corrected in commit `f7bc52f245ffcedd00d20bf2558fda5c91a0dfb0`.
- Earlier exact-source Android Build on `12777669b349222900285e03a6b770558392450e`: debug APK and release-candidate APK built and verified; Android emulator startup/storage-recovery smoke succeeded. This is not the current source SHA.
- Current-head workflows for `4361f6367dd6ffd36a9b4f9d180208194f0697c7`: Quality `48124277675`, UI Evidence `48124277759`, Android Build `48124277620` were queued at this checkpoint. Do not transfer predecessor passes to this head.
- Historical intermediate Analyze failure on `4c4bd071650d136a4022eaf5753679ea2ea24619` was an ordering issue while taxonomy injection was being wired; subsequent commits added the editor constructor parameter and category tests. Current exact-head Analyze still must pass.

### Open acceptance / owner dependencies
- A-26 full-app TimeJot UI remains PARTIAL: screenshots do not yet cover Subject create/edit, category display, taxonomy/project management, More/settings, backup/restore, export/PDF, all dialogs and system states, narrow layouts, accessibility and dark theme.
- A-16 physical-device acceptance remains BLOCKED: notification permission revoke/restore, foreground resume, reboot, delivery, cancellation, recurrence and restore reconciliation.
- Issue #19: main required-check ruleset enforcement remains PARTIAL; the connected GitHub integration cannot verify/write required checks.
- Issue #185: production signing remains BLOCKED pending Owner-managed secure signing credentials.
- Owner final UX acceptance and explicit merge/release authorization remain required.
- Explicit exclusions remain: subject attachments/file pickers/storage, Android calendar sync, parallel database/repository/scheduler/search, Single/Range date mode, Minutes/Seconds precision and user-facing “Iran Standard Time”.

### Disposition
PRODUCT: PARTIAL. A-26: PARTIAL. Current-head exact Quality/UI/Android: PENDING. Device acceptance: BLOCKED. Production signing: BLOCKED. PR #339: DRAFT / UNMERGED. RELEASE: NOT AUTHORIZED.


### Dashboard head refresh — 2026-12-08 22:02 Iran time
- Current canonical HEAD: `90fbe80b04f1777db756d1dea23f55c247d8d14b`; this is a documentation-only descendant of the implementation/test candidate `f7bc52f245ffcedd00d20bf2558fda5c91a0dfb0`.
- PR #339 head matches canonical-development; OPEN / DRAFT / UNMERGED. main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Exact-head workflows on current HEAD: Quality `48125270087`, UI Evidence `48125270029`, Android Build `48125270008`; all queued at the latest live read.
- The most recent executed full Quality run is still predecessor `8fc735ca...` (283 passed / 1 failed); the one failure was corrected in `f7bc52f...` but has not yet been rerun on an exact current head.
- No merge, tag, release or direct main write.


## Live exact-head reconciliation — 2026-12-08 20:37 UTC
This checkpoint supersedes older status snapshots above. The product source/test SHA is exact and distinct from later documentation-only descendants.

### Canonical governance
- Product source/test SHA: d2f319453083d1f011678523a1ac5c214123cfcf.
- canonical-development is the only active product-development branch.
- PR #339 head matches the source/test SHA; target main at bc97f20525d56dfadd5bb17914b728c11d3fdc30; OPEN / DRAFT / UNMERGED with orchestrator:hold.
- main remains unchanged. No merge, tag, release or publication.

### Newly verified product change
- Commit a602df75ff66fcfc1ce23e92daa36d5ff407aadb displays a subject's category in Home and Subject Detail using existing ManageTaxonomy; Home refreshes the same taxonomy after a new subject is saved. Widget coverage was added for both screens.
- Commit d2f319453083d1f011678523a1ac5c214123cfcf corrects the single analyzer style diagnostic in the new category-row key. No test was removed or weakened.

### Exact-head validation on the product source/test SHA
- Quality run 48155159292: SUCCESS; Flutter Analyze clean; full Flutter suite 287 passed / 0 failed; dependency/security scan passed.
- UI Evidence run 48155159318: SUCCESS; artifact 16212476619; eight screenshots generated and opened: Home, Subject Detail, Timeline, follow-up editor, latest-entry card, Jalali calendar, date picker and time picker. The prior dark FAB rim is absent in Home, Detail and Timeline at this SHA. Evidence is light-theme and sampled-screen only.
- Android Build run 48155159296: RUNNING at this checkpoint. Do not carry forward predecessor APK evidence. Previous full Android pipeline success on 3ef36ee783d9679c3c8ee42e8a2153cf2c149336 is historical, not current-head acceptance.

### Defect and owner disposition
- Issue #521: CLOSED / SUPERSEDED after the older category-edit test failure was corrected and the newer exact-head Quality run passed.
- Issue #453: CLOSED / VERIFIED for the narrow FAB dark-outline defect on this exact SHA; full A-26 remains PARTIAL.
- Issue #451: source and automated resume-reconciliation tests VERIFIED on this SHA; physical notification permission round-trip and delivery remain open under A-16.
- Issue #19: main required-check enforcement PARTIAL / owner-admin capability required.
- Issue #185: production signing BLOCKED pending owner-managed secure signing credentials.
- Full TimeJot screen-family review, dark theme, accessibility, narrow layouts, physical-device checks and owner UX acceptance remain outstanding.

### Disposition
PRODUCT: PARTIAL — not complete. Quality: PASS. UI Evidence: PASS (sample only). Android Build: RUNNING. Device acceptance: BLOCKED. Production signing: BLOCKED. PR #339: DRAFT / UNMERGED. RELEASE: NOT AUTHORIZED.


## Live exact-head checkpoint — 2026-12-08 21:04 UTC

**Product source/test SHA:** `f11b039aeed1b4b40b2f186a284fb37a34a83183`  
**Canonical documentation parent SHA:** `f11b039aeed1b4b40b2f186a284fb37a34a83183`  
**PR #339:** OPEN / DRAFT / UNMERGED / `orchestrator:hold`  
**main:** `bc97f20525d56dfadd5bb17914b728c11d3fdc30` (unchanged)

### Exact-SHA evidence
- Quality run `48160266152`: SUCCESS; Analyze clean; **288 passed / 0 failed**; dependency/security scan passed. This run includes the new regression for editing an old entry with `occurredAt == null` while retaining its independent `reminderAt`.
- UI Evidence run `48160266223`: SUCCESS; artifact `16213978547`; eight screenshots downloaded and opened: Home, Subject Detail, Timeline, follow-up editor, latest-entry card, Jalali calendar, date picker and time picker. The sampled FAB dark rim is absent. This is sampled light-theme evidence, not full-app acceptance.
- Android Build run `48160266178`: RUNNING at this checkpoint on the same exact product source/test SHA. No exact-head APK or emulator result is claimed yet.

### Product work added in this continuation
- General reminder edit test now clears `reminderAt`, proves `occurredAt` remains unchanged, checks scheduler cancellation, and proves Undo does not recreate the notification.
- Legacy empty-date edit regression proves `occurredAt` remains null while the independent reminder time is retained and scheduled.
- Existing Add Entry test continues to cover all seven entry choices and matching edit forms.

### Remaining acceptance
- A-15 Android build + emulator recovery chain pending on exact SHA.
- A-16 physical-device permission/delivery/reboot/restore checks BLOCKED pending owner/device.
- A-19 required-check enforcement PARTIAL; Issue #19 requires owner/admin ruleset capability.
- A-20 production signing BLOCKED; Issue #185 requires owner-managed signing credentials.
- A-26 full TimeJot-inspired UI acceptance PARTIAL; remaining screens, dark theme, responsive layouts, accessibility and empty/loading/error states still need review.
- No merge, main write, tag, release or public publication.


## Live exact-head reconciliation — 2026-12-09 00:48 Iran time
This checkpoint supersedes the 2026-12-08 21:04 status above. Live branch ref, PR metadata, exact-head workflow records and Quality job log were re-read.

### Canonical refs and governance
- canonical-development HEAD: `5bcb9135f9c8f33945d5d255b10263a6156e7f6e`.
- The latest product source/test SHA remains `f11b039aeed1b4b40b2f186a284fb37a34a83183`; compare confirms the sole commit between it and current HEAD changes governance/acceptance documentation only (six docs; no application or test source changes).
- main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- PR #339 is OPEN / DRAFT / UNMERGED, canonical-development → main, mergeable=true. It remains the only official integration route. No merge, tag, release or direct main write was performed.

### Exact current-head CI evidence — SHA `5bcb9135f9c8f33945d5d255b10263a6156e7f6e`
- Quality run `48161106503`: SUCCESS; Analyze clean; full Flutter suite **288 passed / 0 failed** (confirmed from the job log); dependency/security scan passed.
- UI Evidence run `48161106487`: SUCCESS; screenshot artifact generated. This is evidence generation, not full-app visual/accessibility acceptance.
- Android Build run `48161106492`: SUCCESS. Debug APK and release-candidate APK built and verified; emulator startup/storage-recovery proof passed; release-readiness and draft evidence jobs completed.
- Release approval job explicitly emitted `approval_state=blocked-production-signing`, `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, and `rollback_state=pre-release-no-mutation`. Therefore this is a candidate-ready build, NOT a production-approved release. No tag or release was created.

### Product source/test work carried by the exact validated source SHA
- Seven-choice Add Entry flow and matching child record type persistence remain in the shared TimelineItem / TimelineRepository path.
- Reminder clearing, notification cancellation/no recreation, and legacy null occurredAt preservation are covered by the 288-test suite.
- The tracked-subject follow-up widget flow now exercises the type chooser → Follow-up form → save/display/edit path.
- The current source candidate is validated by the exact-head Quality/UI/Android workflow set above; this does not by itself establish complete product acceptance.

### Remaining acceptance and owner dependencies
- A-26 full TimeJot UI remains PARTIAL: all screen families, full dialog/state coverage, dark theme, narrow layouts and accessibility still require review.
- A-16 physical-device notification permission/delivery/reboot/restore acceptance remains BLOCKED.
- A-19 required-check enforcement remains PARTIAL pending owner/admin ruleset verification (Issue #19).
- A-20 production signing remains BLOCKED pending owner-managed credentials (Issue #185).
- Branch provenance/retirement audit and final Owner UX acceptance remain open.
- Explicit exclusions in D-025 remain binding: record attachments/file pickers, Android Calendar sync, parallel storage/repository/scheduler/search/backup, new Single/Range date mode, Minutes/Seconds precision and user-facing “Iran Standard Time”.

### Disposition
PRODUCT: PARTIAL — not complete. Exact-head Quality: PASS (288/288). UI Evidence: PASS (generation only; A-26 remains PARTIAL). Android Build + emulator recovery: PASS. Production release: BLOCKED by signing. Physical-device acceptance: BLOCKED. PR #339: OPEN / DRAFT / UNMERGED. RELEASE: NOT AUTHORIZED.


## 2026-12-09 execution — file-backed Add Entry regression and UI evidence
- Product/test commit: `9c5024617763b35833f186aa2b8634e877701d42` on `canonical-development`; sole changed file is `test/features/timeline/presentation/tracked_subject_add_entry_types_test.dart` (29 additions / 36 deletions).
- The seven-choice subject-detail widget test now uses the production `JsonFileTimelineRepository` against a temporary JSON file instead of an in-memory fake. It seeds the subject in the real store, saves each semantic choice, opens a fresh repository instance to verify persisted type and parent relation, edits reminder state, then checks persisted clear/cancel, delete and undo. Legacy-null occurredAt plus independent reminderAt is also exercised against a fresh repository instance.
- Exact-head Quality run `48164722776`: dependency/security scan PASS; Flutter Analyze PASS; full Flutter tests still running at the time of this checkpoint. No test count or pass is claimed until the run completes.
- Exact-head UI Evidence run `48164722786`: SUCCESS; artifact `16220072646`, eight PNGs. The eight screens were downloaded and visually inspected: Home, Subject Detail, Timeline, follow-up editor, Jalali date picker, time picker, date range picker and latest-follow-up card. Sampled light-mode RTL layout is coherent and date/time controls remain side-by-side. This does not prove dark mode, all screens, accessibility or narrow-screen behavior.
- Exact-head Android Build run `48164722736`: IN_PROGRESS at checkpoint; no APK/emulator result claimed yet.
- Live source inventory correction: More bottom sheet in `tracked_subject_home.dart` already exposes project management, plain backup, encrypted backup, encrypted restore and tools. The separate `TimelineToolsHub` exposes taxonomy management and legacy Timeline tools. Do not duplicate backup/export. A dedicated general Settings/preferences page is not present; current app theme mode is hardcoded to system. This is an open A-26 product gap, not a reason to introduce a parallel store without design review.
- TimeJot official product page, changelog and Google Play listing were rechecked. Current UX references include minimal list, light/dark themes, timeline, relative time-between/since, search, reminders, categories, filter chips and overflow actions. Owner exclusions remain binding.


## 2026-12-09 verified execution checkpoint — source/test SHA 1e854a9

### Current validated source/test state
- Product/test SHA: `1e854a9b8cfda3b29a703b05fee581b1fe1ea497` on `canonical-development`.
- The existing seven-choice widget test remains on its deterministic in-memory repository. A file-backed widget-test experiment was attempted, but real file I/O during initial widget loading caused `pumpAndSettle timed out`; that experiment was reverted. Its failures are retained as historical evidence, not hidden.
- A separate production-JSON repository test now creates all seven semantic entry types through `AddTimelineFollowUp`, reconstructs the repository, verifies type/parent/occurredAt/reminderAt/medication schedule, edits a call, clears a general reminder without changing occurredAt, and deletes an idea.
- Exact-head Quality run `48166385988`: SUCCESS; Analyze PASS; **289 tests passed / 0 failed**; dependency/security scan PASS.
- Exact-head UI Evidence run `48166386112`: SUCCESS; artifact `16219289800`, eight PNGs. The set includes Home, Subject Detail, Timeline, editor, Jalali date picker, time picker, date-range picker and latest-follow-up card. The light-mode sample was reviewed; full dark-mode, narrow-screen and accessibility acceptance remains open.
- Exact-head Android Build run `48166386075`: IN PROGRESS at this checkpoint; debug APK build step not yet completed. No APK or emulator result is claimed for this SHA yet.

### Product/UI inventory correction
- More bottom sheet in `tracked_subject_home.dart` already exposes project management, plain backup, encrypted backup, encrypted restore and Tools. Do not duplicate these flows.
- `TimelineToolsHub` exposes taxonomy management and legacy Timeline tools.
- A dedicated general Settings/preferences page is absent; `YadNegarApp` currently fixes `ThemeMode.system`. This remains an A-26 gap; no parallel preference store has been introduced.
- Official TimeJot product page, changelog and current screenshots were rechecked. Reference principles include minimal list, light/dark themes, timeline, relative intervals, search, reminders, categories, filter chips and overflow actions. Owner exclusions remain binding.

### Disposition
PRODUCT remains PARTIAL. A direct widget-to-file-backed repository integration test remains a verification gap; the UI widget contract and JSON persistence contract now have separate green coverage. PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no merge, tag, release or main write.


## 2026-12-09 final exact-source Android / quality checkpoint — SHA `1e854a9b8cfda3b29a703b05fee581b1fe1ea497`
- Quality `48166385988`: SUCCESS; Analyze clean; **289 passed / 0 failed**; dependency/security scan passed.
- UI Evidence `48166386112`: SUCCESS; eight PNG artifact `16219289800` generated and reviewed as a light-mode sample.
- Android Build `48166386075`: SUCCESS; debug APK and release-mode candidate APK built and verified. Artifacts: debug `16220238630`, release candidate `16221610811`.
- Android emulator smoke/recovery: SUCCESS. Job `147837458696`; artifact `16221671107`. Exact-run evidence confirms startup, storage recovery, marker preservation and staging cleanup. This is emulator evidence, not physical-device notification acceptance.
- Release readiness: SUCCESS; artifact `16219519245`; candidate and smoke/recovery verified.
- Release draft: SUCCESS; artifact `16221066742`; proposed version `0.1.0+1`, proposed tag `v0.1.0` (available, NOT created).
- Release approval gate: SUCCESS as a verification job, but its explicit result is `approval_state=blocked-production-signing`, `production_signing=blocked`, `debug-key-release-mode-not-production-signed`, `mutation_performed=none`. No tag, Release, publication or repository ref mutation occurred.
- Current product status remains PARTIAL: direct UI-widget-to-file-backed repository integration remains a gap (separate widget and JSON persistence contracts are green); full A-26 UI acceptance, physical-device notifications, dedicated Settings/preferences, required-check enforcement, branch provenance audit and Owner UX acceptance remain open.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. main remains unchanged. RELEASE remains NOT AUTHORIZED.


## 2026-12-09 latest canonical execution checkpoint — `573ad6192274fd05ba68437607c300324d29b13a`

### Exact-head evidence
- `canonical-development` head: `573ad6192274fd05ba68437607c300324d29b13a`.
- Quality / CI run `48168794834`, job `147840810660`: SUCCESS. Flutter Analyze PASS; **289 tests passed, 0 failed**; dependency vulnerability scan and credential-leakage guard passed.
- Android Build run `48168794798`, job `147840810647`: SUCCESS. Debug APK and release-mode candidate APK were built. Artifacts: debug `16221612704`; release candidate `16222520754`.
- Emulator smoke/recovery job `147844996420`: SUCCESS; artifact `16220957707`. This is emulator-only evidence, not physical-device notification acceptance.
- Release readiness job `147846221254`: SUCCESS. Release draft job `147846325936`: SUCCESS; draft artifact `16222008171`. Release approval job `147846465610`: verification job SUCCESS, but its explicit decision is BLOCKED because release-mode candidate is debug-key signed. Artifact `16221278989` states `approval_state=blocked-production-signing`, `production_signing=blocked`, `mutation_performed=none`. No tag, GitHub Release, publication, signing mutation or ref mutation occurred.
- UI Evidence run `48168794828`, job `147840811252`: SUCCESS; artifact `16220444650`, 13 screenshots. Evidence includes light/dark Home, light/dark Subject Detail, light/dark follow-up editor, narrow Home, More sheet, Timeline, Jalali/date/time pickers and latest-follow-up card. The montage was visually reviewed: Persian RTL hierarchy is coherent, dark/light variants are consistent, narrow layout remains legible, and calendar/time controls remain adjacent in the editor. This is sampled screenshot review, not full accessibility or all-screen acceptance.

### Important correction to prior checkpoint wording
- `tracked_subject_add_entry_types_test.dart` still uses `_MemoryTimelineRepository` for the seven-choice widget flow. It verifies chooser → correct editor → save → type-specific edit/clear/delete/undo behavior, but **does not itself exercise the production JSON repository**.
- `json_file_timeline_repository_test.dart` separately exercises real file persistence, reopen, migration from schema v1 through canonical v11, backup/staging recovery, corrupt-primary fallback, relationship constraints, ordering and delete behavior. These are separate green contracts, not one end-to-end widget-to-file integration test.
- A direct UI-widget-to-file-backed-repository test remains a verification gap. Do not report it as completed or silently equate the separate tests.

### Current product disposition
- Product status: PARTIAL / NOT YET COMPLETE.
- A-06: PARTIAL — seven-choice widget behavior and JSON repository persistence/migration are separately covered; direct integration and full semantic type persistence through the UI remain to prove.
- A-15: PASS — Android debug and release-mode candidate builds exist; production signing remains blocked.
- A-17: PASS — 289 passed / 0 failed on this exact SHA.
- A-18: PASS — 13 screenshot evidence generated and sampled visually reviewed.
- A-26: PARTIAL — sampled dark/light and narrow UI evidence improved, but dedicated Settings/preferences remains absent; complete screen-family review, accessibility and owner UX acceptance remain open.
- Physical-device notification behavior, production signing credentials, required-check enforcement/branch protection and owner acceptance remain separate gates.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`; main remains unchanged. No merge, tag, release or publication is authorized.


## Live exact-head checkpoint — 2026-12-09
- Canonical branch exact HEAD at reconciliation: `f3884877ae5fe7f533263a944e8f1f31da62ae2a`; this checkpoint records evidence for that exact SHA. Main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; no main write occurred.
- Sole official PR #339: OPEN / DRAFT / UNMERGED, base `main`, head `canonical-development` at the same SHA. No merge, tag, GitHub Release, publication, signing mutation or release ref mutation was performed.
- Exact-head CI run `48180594205` (run #1154): SUCCESS. Quality job `147882185795`: Flutter Analyze PASS; Flutter Test PASS, 289 passed, 0 failed; dependency inventory/security checks completed successfully.
- Exact-head Android Build run `48180594252` (run #796): SUCCESS. Debug APK and release-mode candidate APK built and artifact checks passed. Emulator startup/storage recovery job `147885535904`: SUCCESS. This does not prove physical-device acceptance.
- Exact-head UI Evidence run `48180594226`: SUCCESS; screenshot artifact `16226850976` (13-screen evidence set). This is evidence capture, not full manual acceptance of every route, empty/error/loading state, accessibility or physical device.
- Release readiness/draft/approval workflow stages completed. Approval artifact `16228176054` explicitly records `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`. Candidate build success is not production release approval.
- Follow-up flow test `test/features/timeline/presentation/tracked_subject_follow_up_flow_test.dart` now asserts add → type chooser → follow-up selection → editor → save/display/edit. It uses an in-memory repository. Separate `json_file_timeline_repository_test.dart` exercises actual file persistence, v1–v11 migration/reopen, recovery, relationship validation and medication history. Do not describe these separate test suites as one end-to-end widget-to-disk test.
- Product gaps remain: direct widget-to-production-file integration acceptance; persistent user-selectable theme/settings; full UI/accessibility/state acceptance; physical-device notification and storage acceptance; owner UX acceptance. Settings hub currently exposes taxonomy and legacy timeline tools; app theme remains system-controlled. Existing `TimelineItem` / `TimelineRepository` and Schema v11 remain canonical; no parallel store/scheduler/search/backup system added.
- Governance: `main` reports protected but the connected GitHub integration cannot read its branch-protection details (403); canonical-development is unprotected. Required-check enforcement must be confirmed by an owner/admin with repository administration access.
- Next development slice: close the persistence/UI integration gap and implement the minimal settings/theme preference through the existing architecture only after checking current settings/data persistence boundaries; then rerun exact-head tests/build/UI evidence. Physical device, production signing, branch rules and owner acceptance remain separate gates.


## Exact-head workflow closure — 2026-12-09
- The three workflows triggered for exact HEAD `9d7777e4726e95e5a8cea4d6022f4fd24ab60405` are now complete: CI run `48182125808` SUCCESS; Android Build run `48182126017` SUCCESS; UI Evidence run `48182126338` SUCCESS.
- CI quality job `147887596122`: `flutter analyze` completed successfully and `flutter test` reports **289 tests passed** (zero failures in the successful run). Dependency inventory completed.
- Android build job `147887596492`: debug APK and release-candidate APK built and verified. Emulator smoke/recovery job `147892435421` completed successfully. UI screenshots job `147887597508` succeeded; artifact `16227626426` (13-screen evidence set).
- Release approval artifact `16228411432` is explicitly blocked: `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`, `mutation_performed=none`. No tag or release was created.
- TimeJot official reference reviewed: official site describes a minimal interface with light/dark themes, event timeline, search by date/notes, reminders, dashboard, categories and offline/privacy focus; changelog notes visible filter chips and bottom-sheet entry counts. YadNegar must adapt these usability principles only within its owner-approved scope; TimeJot attachments/photos and other excluded features are not to be copied. Sources: https://timejot.app/ and https://timejot.app/changelog/.
- Product remains PARTIAL, not COMPLETE: user-selectable persistent theme/settings missing; widget-to-file-backed integration test missing; all-screen accessibility/empty/error/loading state acceptance and physical-device notifications remain unverified. Release remains blocked by production signing and owner acceptance.

## 2026-12-09 owner-command reconciliation — source/schema correction
- Live PR #339 metadata: OPEN / DRAFT / UNMERGED; base `main` at `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; canonical head at reconciliation `a7032176a167ceb9cac5a8e18991c5409bb563be` (documentation-only descendants of the application source/test SHA below).
- Application source/test SHA: `9d7777e4726e95e5a8cea4d6022f4fd24ab60405`. Exact-head workflows also completed on documentation HEAD `a7032176a167ceb9cac5a8e18991c5409bb563be`: CI `48187496368` SUCCESS (Analyze, 289 tests passed / 0 failed, dependency/security checks); UI evidence `48187496372` SUCCESS; Android build `48187496527` SUCCESS, including emulator startup/recovery.
- Release approval job `147911385118` emitted `approval_state=blocked-production-signing`, `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `mutation_performed=none`. No tag/release/publication was performed.
- **Schema source-of-truth correction:** inspection of `lib/features/timeline/data/json_file_timeline_repository.dart` at application SHA `9d7777e4726e95e5a8cea4d6022f4fd24ab60405` shows `schemaVersion = 12` and `generalReminderSchemaVersion = 12`. Older checkpoint statements that call Schema v11 current are historical and superseded; v11 remains the medication-history milestone, not the current repository schema. Do not downgrade, migrate, or change the schema as part of this documentation correction.
- Add-entry follow-up widget test still uses an in-memory repository. JSON repository tests separately cover actual disk persistence/reopen/migrations/recovery. Direct widget-to-file-backed integration remains NOT PROVEN and is a required open acceptance item.
- Current product disposition remains PARTIAL / NOT COMPLETE. Persistent user-selectable theme/settings, complete UI/accessibility/state acceptance, physical-device notification/storage checks, branch protection/required-check confirmation and owner UX acceptance remain open. Production signing remains blocked.
- TimeJot reference checked directly at https://timejot.app/ and https://timejot.app/changelog/. Apply only the owner's allowed UX principles; excluded attachments, native calendar sync, and other prohibited scope remain excluded.


## Live continuation checkpoint — 2026-12-09 06:25 UTC (Iran 09:55)
- Canonical product/test checkpoint: `6671172b701ac5a96110eb98fb4745d9b866ddcc`. This commit only corrects the JSON migration test description from “canonical v11” to “canonical v12”; the test still iterates every supported schema through `JsonFileTimelineRepository.schemaVersion` and no assertions or production behavior were weakened.
- Exact-head CI run `48243092709`, job `148094754056`: SUCCESS. `flutter analyze` PASS; `flutter test` reports **289 passed, 0 failed**; credential guard and dependency/security scan completed successfully.
- Exact-head UI Evidence run `48243092744`, job `148094753720`: SUCCESS; artifact `16255242611`, 13 PNGs. Reviewed current captures for light/dark Home, narrow Home, Subject Detail, editor, More sheet, Timeline and Persian date/time pickers. This is sampled visual evidence, not full screen/accessibility acceptance.
- Exact-head Android Build run `48243092737`: RUNNING at this checkpoint; do not claim APK or emulator success for this SHA until its jobs complete.
- Repository integration audit: `lib/main.dart` creates one `JsonFileTimelineRepository` and injects that same repository into the Add/Load/Edit/Delete/Backup/Restore use cases. The UI widget tests remain in-memory; separate JSON repository tests exercise all seven semantic entry types across repository reconstruction, edit, reminder clear and delete. Direct widget-to-file-backed automated integration remains PARTIAL.
- Current JSON storage schema is v12; v11 is the medication-history milestone and v12 adds general reminder persistence. No schema change was made in this checkpoint.
- TimeJot official source and changelog were rechecked. Apply only permitted UX principles; owner exclusions (attachments/file pickers, Android calendar sync, new date Single/Range mode, seconds precision and “Iran Standard Time” display) remain binding.
- Live governance: PR #339 remains OPEN / DRAFT / UNMERGED, `canonical-development` → `main`; main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. Compare reports 490 commits ahead / 0 behind. Open-PR search returns only the official PR.
- Product remains PARTIAL. A-16 physical-device notification/storage acceptance, A-19 required-check enforcement/admin confirmation, A-20 production signing, A-26 complete screen/state/accessibility acceptance and persistent user theme/settings remain open. Production signing issue #185 requires owner-managed credentials; ruleset issue #19 requires admin capability.
- No merge, tag, GitHub Release, publication, or main write was performed. The Android workflow’s release-draft/approval jobs only produce evidence artifacts; scripts explicitly state no tag/release/ref mutation and fail closed while production signing is blocked.


## Android + release-readiness evidence — 2026-12-09 06:35 UTC
- Exact PR candidate at verification: `8d36853a4778488ceb3d4dc92ae47f195c455cd2` (`canonical-development` → PR #339 → `main`). PR is OPEN / DRAFT / UNMERGED.
- Exact candidate workflows all COMPLETED / SUCCESS:
  - CI run `48243579280`, job `148096394827`: Analyze PASS; **289 Flutter tests passed, 0 failed**; credential guard and locked-dependency security scan succeeded.
  - UI Evidence run `48243579220`: success; artifact `16255621607` (`yadnegar-ui-evidence`, 399,940 bytes). Artifact generated; visual review of this newer capture set remains separate from previous 13-image sampled review.
  - Android Build run `48243579243`: all five jobs succeeded: Android build, emulator smoke/recovery, release-readiness evidence, release-draft evidence and release-approval evidence.
- Android build evidence:
  - Debug APK built: `build/app/outputs/flutter-apk/app-debug.apk`; artifact `16256036567`.
  - Release-mode candidate APK built: `build/app/outputs/flutter-apk/app-release.apk`, 56.8 MB; artifact `16255772467`; SHA-256 `9a289162636ce68144018372028b8a179813ec001af2f7d721ddea0336eac76f`.
  - This release-mode APK is NOT production-signed. Workflow explicitly records `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`.
- Emulator smoke/recovery: job `148099697439` SUCCESS; log evidence `startup=passed`, `recovery=passed`, `storage_marker=preserved`, `staging_cleanup=passed`. This is CI emulator evidence, not physical-device acceptance.
- Release readiness job `148100480388` SUCCESS. Release draft job `148100568134` SUCCESS and artifact `16255039193`; proposal is version `0.1.0+1`, proposed tag `v0.1.0`; tag was not created or uniqueness-checked. Release approval job `148100674264` SUCCESS means evidence/policy gate generated, not owner authorization or production release.
- No tag, GitHub Release, main write, merge or public publication occurred.
- Product remains PARTIAL: A-06 direct UI-to-file-backed integration, A-16 physical device, A-19 admin-enforced required checks, A-20 production signing, A-26 complete screen/state/accessibility and persistent theme/settings remain open. Existing JSON schema remains v12; no migration in this checkpoint.


## 2026-12-09 — live reconciliation on PR #339 head 67ce3c55a0f3f0dcb177a806490d2a25fa224a23

- Live PR #339 head: `67ce3c55a0f3f0dcb177a806490d2a25fa224a23`; base `main` remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. PR is OPEN / DRAFT / UNMERGED. The PR description contains a stale documentation SHA that does not match the live PR head; this checkpoint is authoritative for the live head.
- Theme preference implementation is present in `lib/theme/theme_mode_preference.dart`, wired app-wide in `lib/main.dart`, and exposed in the Persian Tools screen. It stores only the light/dark/system preference separately from timeline data; no parallel database or schema migration. Theme tests, including the visible selector persistence test, are included but remain pending the current full CI result.
- Add-entry regression is updated to exercise the chooser → Follow-up form → save/display/edit route. The separate Add Entry type test covers note, follow-up, general reminder, medication reminder, call, event and idea, including independent occurrence/reminder values and clearing/cancellation behavior. These widget tests use an in-memory repository; direct single-widget-to-file-backed integration remains open.
- CI run `48245332747` on this exact source SHA: credential guard, dependency scan and Flutter Analyze PASS; Flutter Test is still RUNNING at this checkpoint. No test count is claimed yet.
- UI Evidence run `48245332741` SUCCESS; artifact `16256695214` (13 screenshots, SHA-256 `2c98b6486f5290022207881182a78cfcc5a67fcabf16b643a96dcaa5ec32b580`). The 13-image set was visually sampled. Home, narrow layout, dark mode, subject detail, timeline, editor, pickers and More sheet render coherently; this is not full all-screen/state/accessibility acceptance. No obvious thick FAB outline is visible in the reviewed Home capture.
- Android Build run `48245332820`: all jobs SUCCESS, including Android build, emulator startup/recovery, release-readiness, release-draft and release-approval evidence. Emulator job `148105153556` passed; this is CI emulator proof, not physical-device acceptance.
- Debug APK artifact `16256551113`. Release-mode candidate artifact `16256303115`; APK size 56,864,455 bytes; SHA-256 `9f98b9c4c8891f2abfc06b313fd99c3d992e2f516c154f409cccf847ce48f764`. It is signed with the debug key, not production-signed.
- Release evidence: readiness job `148105923898`, draft job `148105975737`, approval-evidence job `148106025053` all SUCCESS. Approval evidence explicitly says `approval_state=blocked-production-signing`, `production_signing=blocked`, `tag_status=proposal-only-not-created-or-uniqueness-checked`, `mutation_performed=none`. Proposed version `0.1.0+1` / tag `v0.1.0`; no tag, release, merge or publication.
- Current schema source is v12; historical references that describe v11 as current are superseded. No schema migration was introduced for theme settings.
- Remaining product gaps: A-06 direct UI-to-file-backed integration; A-16 physical-device and real notification acceptance; A-19 administrator-enforced required checks; A-20 production signing; A-26 full screen/state/accessibility acceptance. DEF-014 noncanonical branch provenance audit remains separate.
- Owner actions: production signing secrets for Issue #185; Ruleset write/required checks for Issue #19; physical-device notification/storage test; final UX acceptance and explicit merge/release approval.


## Live exact-head reconciliation — 2026-12-09

This section is the current authoritative checkpoint for the product state. It supersedes earlier run IDs, screenshot counts, APK hashes, and pending-test notes in historical sections below. Source validation SHA: `ab99330ef08690205fa28577a905da3374a67944`.

### Repository and governance
- Canonical development branch: `canonical-development`; current validated source SHA: `ab99330ef08690205fa28577a905da3374a67944`.
- Main SHA at reconciliation: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; compare: 509 commits ahead, 0 behind.
- The only open PR is #339, targeting `main`; it remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No main write, merge, tag, GitHub Release, or public publication occurred.
- GitHub reports `main` protected and `canonical-development` unprotected. Required-check enforcement and branch-rule administration remain owner/admin work (Issue #19).

### Exact-head quality evidence
- CI run `48248595317`: SUCCESS on `ab99330ef08690205fa28577a905da3374a67944`; Flutter Analyze passed; 293 tests passed, 0 failed, 0 skipped; credential scan and dependency vulnerability scan passed.
- UI Evidence run `48248595374`: SUCCESS on `ab99330ef08690205fa28577a905da3374a67944`; 14 evidence tests passed; artifact `16258305465` contains 15 screenshots. Captures include Home, subject detail, timeline, Jalali date/time pickers, new-subject form, Add Entry chooser, follow-up editor, dark theme, and narrow-phone Home. The Add Entry bottom sheet overflow was fixed and verified at 320×640.
- Android Build run `48248595325`: SUCCESS on `ab99330ef08690205fa28577a905da3374a67944`; all five jobs passed: Android build `148113108286`, emulator smoke/recovery `148117140391`, release readiness `148117913874`, release draft `148118003395`, release approval evidence `148118104130`.
- Emulator evidence: `startup=passed`, `recovery=passed`, `storage_marker=preserved`, `staging_cleanup=passed`. This is CI-emulator evidence only, not physical-device acceptance.

### Android candidate
- Version `0.1.0+1`; application ID `com.mobinpda.lab.yadnegar`.
- Release-mode candidate: 56,864,455 bytes; SHA-256 `5544094d9ae917a1887ba2f197531f1f937b88ce513a024432cf7e23368befeb`.
- Signing is `debug-key-release-mode-not-production-signed`. Readiness and approval evidence state `candidate-ready-production-release-blocked` / `blocked-production-signing`.
- Proposed tag `v0.1.0` is available but remains proposal-only; no tag or release was created; `mutation_performed=none`.

### Acceptance status and remaining gates
- Add Entry: UI type-choice/form flows are covered by widget tests; the JSON use-case integration test covers seven record types plus file-backed reopen, edit, delete, and restore. Direct single-test widget-to-file integration remains separate, so A-06 is PARTIAL rather than fully closed.
- A-16: CI emulator startup/storage recovery passed; physical-device storage and actual notification delivery/cancel/restart remain NOT RUN.
- A-19: required-check enforcement remains BLOCKED / OWNER ADMIN; `canonical-development` is not protected.
- A-20: production signing remains BLOCKED pending owner-provided production signing configuration (Issue #185).
- A-26: 15 screenshot artifacts and 14 UI evidence tests exist, but full Settings/search/filter/backup-restore/error-empty-state/accessibility and owner UX acceptance are not all complete. Status PARTIAL.
- DEF-014 noncanonical branch provenance/content audit remains separate and open.

### Current product and release decision
Product status remains PARTIAL, not COMPLETE. The code/test/UI/Android candidate evidence is green on the exact source SHA, but production release remains blocked by signing, physical-device acceptance, required-check administration, remaining UX acceptance, and final owner approval. Do not merge, tag, publish, or claim production readiness until those gates are explicitly satisfied.


## Live execution reconciliation — 2026-12-09 07:14 UTC — PR #339 head `14d55153ca66b80b3cc4c6ce9c98a145913e7717`

This checkpoint supersedes the earlier 06:35 UTC dashboard checkpoint for the current PR head. The latest commit is documentation-only, parent source SHA `ab99330ef08690205fa28577a905da3374a67944`.

- Canonical branch HEAD: `14d55153ca66b80b3cc4c6ce9c98a145913e7717`; PR #339 head matches it. PR #339 remains OPEN / DRAFT / UNMERGED, base `main` at `bc97f20525d56dfadd5bb17914b728c11d3fdc30`, label `orchestrator:hold`; mergeable state reported as `unstable`.
- Exact-head CI run `48250334548`: SUCCESS; credential guard, dependency vulnerability scan, Analyze and Test steps all succeeded. The available run/job metadata does not expose the Flutter test count; do not copy the prior 293 count onto this run.
- Exact-head UI Evidence run `48250334513`: SUCCESS; screenshot-generation and upload steps succeeded; artifact `16258900440` (`yadnegar-ui-evidence`, 459,079 bytes). The artifact is generated; this checkpoint does not claim full visual/accessibility acceptance.
- Exact-head Android Build run `48250334571`: IN PROGRESS at last live read. Java/Flutter setup and dependency resolution succeeded; debug APK build and all subsequent artifact/release-evidence steps had not completed. No Android build pass or APK hash is claimed for this head yet.
- Latest source implementation remains the parent source SHA `ab99330ef08690205fa28577a905da3374a67944`. It includes the Add Entry chooser and seven semantic UI choices; updated follow-up chooser regression; a JSON repository integration test for all seven semantic types with fresh-repository reopen/edit/delete/restore; and app-wide persisted light/dark/system preference.
- A-06 remains PARTIAL: widget-level Add Entry flow uses an in-memory repository, while the separate JSON integration test exercises use cases/repository directly. A single widget-to-production-file end-to-end test is not evidenced.
- UI Evidence is not full A-26 acceptance. Complete Settings/search/filter/backup-restore/error-empty/loading/accessibility review and owner UX acceptance remain open.
- A-16 physical-device storage and real notification delivery/cancel/restart acceptance remains NOT RUN. CI emulator evidence from the prior exact source candidate is not a physical-device substitute.
- A-19 required-check enforcement remains OWNER/ADMIN BLOCKED; `main` is protected but `canonical-development` is not.
- A-20 production signing remains BLOCKED pending owner-managed signing configuration (Issue #185). The prior APK candidate is debug-key signed and cannot be called a production release.
- DEF-014 noncanonical branch provenance/content audit remains open.
- No main write, merge, tag, GitHub Release, or public publication occurred.

**Overall product status: PARTIAL.** Latest CI and UI evidence are green on the docs-only PR head; Android is still running at the last read, and A-06/A-16/A-19/A-20/A-26 remain open or partial.

## Live execution checkpoint — 2026-12-09 07:26 UTC — latest canonical SHA at checkpoint `e4171615c30e337d8d33386b648ac74daa4ef021`

This section supersedes prior status snapshots for the current candidate. Earlier records remain historical evidence.

- Canonical branch HEAD: `e4171615c30e337d8d33386b648ac74daa4ef021`; PR #339 points to this exact head, base `main` remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no main write, merge, tag, release or public publication.
- New A-06 improvement: `test/features/timeline/presentation/tracked_subject_add_entry_types_test.dart` now drives the seven-choice Add Entry widget flow against `JsonFileTimelineRepository` rather than the in-memory fake. It reopens a fresh repository instance after writes/edits and verifies persistence, deletion and undo restoration. Functional test change: `8e174f5ae25f38f5251c796e30e6d798a67ffdbb`; latest descendant `e4171615c30e337d8d33386b648ac74daa4ef021` only formats that test. The separate use-case integration test continues to cover all seven semantic types across repository reconstruction.
- Exact latest-head CI run `48251676113`: Analyze PASS; full Flutter Test still IN PROGRESS at last read. Do not copy the 293-pass result from the prior SHA `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468` onto this head. That prior run `48251111143` did report 293 passed.
- Exact latest-head UI Evidence run `48251676126`: SUCCESS; artifact `16259371253`, 459,079 bytes, generated from `e4171615c30e337d8d33386b648ac74daa4ef021`. The related 15-screen evidence set was visually inspected at 412x915 and 320x640 in light/dark modes: home, subject detail, Add Entry chooser, editor, More sheet and Persian pickers. No obvious narrow-screen clipping or heavy FAB outline was observed; date and time controls remain adjacent. This is a focused screenshot review, not full A-26 acceptance.
- Exact latest-head Android Build run `48251676086`: IN PROGRESS at last read. Java/Flutter setup and dependency resolution passed; debug APK build was still running. No APK success/hash is claimed yet.
- Scope check: `FilePicker` occurrences in `lib/main.dart` are confined to selecting JSON/YDB backup files for restore; no subject attachment/photo/document picker or attachment storage was found in the inspected app composition.
- A-06 has moved from PARTIAL to IMPLEMENTED AT WIDGET-TO-JSON REPOSITORY TEST LEVEL, pending green CI on the latest head. Full physical-app restart and device persistence remain part of A-16.
- A-16 physical-device storage and real notification delivery/cancel/restart acceptance remains NOT RUN. A-19 required-check enforcement remains OWNER/ADMIN BLOCKED; `canonical-development` is unprotected. A-20 production signing remains BLOCKED pending owner-managed signing configuration (Issue #185). A-26 full screen/state/accessibility review and owner UX acceptance remain PARTIAL. DEF-014 noncanonical branch provenance audit remains open.
- No merge, tag, release or public publication was performed. Product status remains PARTIAL until the remaining acceptance gates pass.

## Follow-up after A-06 fake-async hardening — 2026-12-09 — source/test SHA `385c6ea6f1371f7c5c58e47c0d2f3637001d466c`

- The widget-level seven-type Add Entry test now delegates to the production `JsonFileTimelineRepository` through a test adapter that runs real filesystem operations with `WidgetTester.runAsync`. This avoids blocking file I/O inside Flutter's fake-async widget zone; no production repository, database, schema, or migration was added.
- Exact-source CI run `48252675193`: Analyze PASS; full Test still IN PROGRESS at last live read.
- Exact-source Android run `48252675545`: Java/Flutter setup and dependencies PASS; debug APK build still IN PROGRESS at last read.
- Exact-source UI Evidence run `48252675224`: SUCCESS; artifact `16259776911`, 459,079 bytes, 15 PNGs.
- Earlier source SHA `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468` had 293 Flutter tests pass and Android debug/release-candidate + emulator startup/storage-recovery workflows pass. Its release approval artifact explicitly blocks production release because the candidate is debug-key signed. These results are historical for that SHA and are not attributed to `385c6ea6f1371f7c5c58e47c0d2f3637001d466c`.
- Theme preference is implemented: `TimelineToolsHub` exposes persistent system/light/dark selection through `ThemeModePreference`, with unit/widget coverage. Broader Settings and full A-26 screen/state/accessibility acceptance remain PARTIAL; do not describe theme settings as absent.
- Main-protection ruleset `20952887` is active for `refs/heads/main` only and has no required-status-check rule. Issue #19 remains OPEN. Production signing Issue #185 remains OPEN.
- PR #339 remains the only open PR, OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, main write, tag, release, or public publication.
- Product status remains PARTIAL. A-06 code is implemented at widget-to-JSON test level, pending exact-head CI success. A-16 physical-device acceptance, A-19 required-check administration, A-20 production signing, A-26 full UX/accessibility acceptance, and DEF-014 branch provenance audit remain open.

## Current continuation reconciliation — 2026-12-09 — source/test checkpoint `b6fbc19d00175b5d137f045e4fa8da68db6dec97`

- The experimental widget-to-file integration test was **not accepted**: three attempts to perform real `JsonFileTimelineRepository` I/O from the Flutter fake-async widget harness timed out at `pumpAndSettle`. These failures are recorded, not hidden.
- The widget Add Entry test has been restored to its known-green deterministic in-memory version from SHA `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468` by commit `b6fbc19d00175b5d137f045e4fa8da68db6dec97`. The separate `tracked_subject_add_entry_file_integration_test.dart` remains intact and tests all seven semantic types through production `JsonFileTimelineRepository`, fresh-repository reconstruction, edit/delete/restore. Production `main.dart` uses the canonical JSON repository for UI use cases. A single widget-to-file automated proof is **PARTIAL / NOT CLOSED**; no production architecture or schema changed.
- Failed experimental CI runs: `48252675193` and `48253161374`; each reported 292 passed / 1 failed, with the experimental widget test timing out. The known-good widget test has been restored; exact-head CI run `48253799891` was QUEUED at last read. Do not report the experimental 292/1 as the current baseline.
- Latest UI evidence on the preceding code-equivalent candidate SHA `82a326b05f443cc7d4ad8324a4a1fecfae5fb85e`: run `48253161408` SUCCESS; artifact `16258379773`, 459,079 bytes, 15 PNGs. The app code/UI was unchanged by the test-only restoration.
- Android Build on source SHA `989d70e247cbdc41ed736f95d8e03954db107bba`: debug APK, release-mode candidate, verification and emulator startup/storage-recovery all PASS. Release-readiness artifact `16259593207`: candidate verified, APK SHA-256 `db6f37f11573d27debcb31fceb34b4ff915f0a4613f8e83916d216e025d34716`; production signing BLOCKED because the release-mode candidate is debug-key signed. No tag or release.
- Persistent system/light/dark appearance preference is implemented in `TimelineToolsHub` via `ThemeModePreference`, with unit/widget tests. Broader Settings and full A-26 screen/state/accessibility acceptance remain PARTIAL.
- Main-protection ruleset `20952887` applies only to `refs/heads/main` and has no required-status-check rule. Issue #19 remains OPEN. Issue #185 production signing remains OPEN.
- PR #339 remains the only open PR, OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, main write, tag, release, or public publication.
- Product status remains PARTIAL. A-06 widget-to-file test remains partial; A-16 physical-device acceptance, A-19 required-check administration, A-20 production signing, A-26 full UX/accessibility acceptance, and DEF-014 branch provenance audit remain open.


## Live execution checkpoint — 2026-12-09 — current source/test/UI SHA `226117732e4554cdc731c7fb4db922ea1cda114d`

- Canonical branch HEAD: `226117732e4554cdc731c7fb4db922ea1cda114d`. PR #339 points to this SHA, remains OPEN / DRAFT / UNMERGED, base `main` at `bc97f20525d56dfadd5bb17914b728c11d3fdc30`, and retains `orchestrator:hold`. This remains the only open PR; no direct main write, merge, tag, release, or public publication occurred.
- Product UI fixes: taxonomy loading failures now show a Persian error and retry action; taxonomy and project edit dialogs retain their input state through dismissal and prefill the existing title when editing. No schema, database, repository, scheduler, or storage architecture was added or changed.
- Added widget coverage for taxonomy category/tag create, edit, delete, blank-title validation, in-use category protection, and loading retry; added project sheet create/edit/delete and in-use project protection.
- UI Evidence run `48256678865` on this exact SHA: SUCCESS, 17 tests passed; artifact `16261261663` (`yadnegar-ui-evidence`, 528,015 bytes), including the new Project Management screen evidence.
- Quality run `48256248882` on parent source/test SHA `e4351e619e2461a918227968874c5fa181933b14`: SUCCESS; Flutter Analyze clean; 299 tests passed; credential and dependency checks passed. The current SHA `226117732e4554cdc731c7fb4db922ea1cda114d` adds only the UI evidence test for Project Management; exact-head CI run `48256678821` is still IN PROGRESS at this checkpoint. Do not attribute the 299 count to the newer SHA until that run completes.
- Android Build run `48256678745` for the current SHA is IN PROGRESS; no APK/build pass or artifact hash is claimed for this SHA yet. The earlier exact-source candidate remains debug-key signed, not production-signed.
- The earlier taxonomy/project widget-test attempt on SHA `4f8e245b641d96476f53aa4e00cfd5538f26fc07` failed because the dialogs disposed their text controllers before the exit transition completed (294 passed / 5 failed). The lifecycle defect was corrected; exact run `48256127671` on `bb7fe8454d6a66ce49c048048b45649c803a1474` then passed 299 tests, and the later `e4351e6...` run also passed 299 tests. Failed runs remain historical evidence, not current failures.
- A-06 remains PARTIAL: the UI flow and JSON file-backed use-case integration tests exist, but a single direct widget-to-production-file proof is not claimed. A-16 physical-device storage and actual notification acceptance, A-19 required-check enforcement/admin action, A-20 production signing (Issue #185), A-26 full-screen/state/accessibility and owner UX acceptance, and DEF-014 noncanonical branch provenance audit remain open.
- Overall product status remains PARTIAL. Build, UI evidence, owner acceptance, merge authorization, and production release remain separate gates.


## Live execution checkpoint — 2026-12-09 — HEAD `28613d49b41249a6a3bcbfbaa2259ff3c1673d29`

- Canonical HEAD is `28613d49b41249a6a3bcbfbaa2259ff3c1673d29`; PR #339 points to the same HEAD, OPEN / DRAFT / UNMERGED, base main `bc97f20525d56dfadd5bb17914b728c11d3fdc30`, label `orchestrator:hold`. There are 542 commits ahead / 0 behind and #339 is the only open PR. No main write, merge, tag or release occurred.
- Taxonomy and project UI fixes/tests remain as recorded in the previous checkpoint. UI Evidence run `48257128257` on this SHA: SUCCESS, 17 tests passed; artifact `16261371883` (`yadnegar-ui-evidence`, 528,015 bytes), including Project Management.
- Added `test/features/timeline/presentation/tracked_subject_add_entry_widget_json_integration_test.dart`: the real Add Entry UI now writes all seven types through `JsonFileTimelineRepository`; the test reopens the file and checks persisted type, parent, occurrence/reminder independence and medication fields. This closes the previously identified test-design gap only after the exact-head CI passes; status remains PENDING until then.
- CI run `48257128351` on this exact SHA is IN PROGRESS at Test. Parent SHA `226117732e4554cdc731c7fb4db922ea1cda114d` passed Analyze and 299 tests in run `48256678821`; do not attribute that count to the new exact SHA before run `48257128351` completes.
- Android Build run `48257128543` on this exact SHA is IN PROGRESS. No APK, release manifest, smoke/recovery pass or hash is claimed yet.
- A-06 remains PARTIAL / PENDING exact-head evidence until the direct widget-to-JSON test passes. A-16 physical-device storage and notification acceptance, A-19 Required Checks administration, A-20 production signing (Issue #185), A-26 complete UX/accessibility and owner acceptance, and DEF-014 noncanonical branch provenance audit remain open.
- Overall product status remains PARTIAL. Build, UI evidence, owner acceptance, merge authorization and production release are separate gates.

 
## Live exact-head reconciliation — 2026-12-09 08:14 UTC
**Canonical source/test SHA:** `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`
**Canonical branch:** `canonical-development`
**Official PR:** #339 → `main`; OPEN / DRAFT / UNMERGED; label `orchestrator:hold`.
**Main SHA:** `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. No main write, merge, tag, release, or public publication occurred.
- **CI run 48257645820:** still IN PROGRESS at Test on the exact source/test SHA. Credential guard, dependency scan, dependency inventory, and Flutter Analyze steps completed successfully. Full test count/result is NOT YET AVAILABLE; do not inherit counts from parent SHAs.
- **UI Evidence run 48257645803:** SUCCESS on the exact SHA; artifact `16261277755`, 528,015 bytes. 17 screenshots were generated in the artifact and visually inspected; narrow home, light/dark home/detail, type chooser, follow-up editor, Persian date/time pickers, taxonomy and project screens are included.
- **Android Build run 48257645796:** APK build job SUCCESS on exact SHA. Debug APK artifact `16262475590`; release-mode candidate artifact `16261907895`. Emulator startup/storage-recovery job remained IN PROGRESS at reconciliation; do not call the full Android workflow complete yet.
- **Release candidate verification:** APK `app-release.apk`, version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`, 56,848,155 bytes; SHA-256 `3b5726041468fbd96bae3ddccf7cbda04f9250b833ece8a05de406a29f16bc96`. Manifest explicitly says debug-key signed / NOT production-signed. This is not a public-release APK.
- **A-06 direct Add Entry persistence:** the new test `tracked_subject_add_entry_widget_json_integration_test.dart` exercises all seven Add Entry choices through the actual JSON repository and reopens the file. Status remains PENDING exact-head CI until run 48257645820 completes.
- **A-16:** physical-device storage and real notification delivery/cancel/restart acceptance NOT RUN.
- **A-19:** required checks are not enforced; branch protection/ruleset administration remains an owner/admin gate.
- **A-20:** production signing credentials and production-signed APK remain blocked (Issue #185).
- **A-26:** full-screen/state/accessibility and final owner UX acceptance remain PARTIAL; UI screenshot evidence is not full acceptance.
- **DEF-014:** noncanonical branch provenance/content audit remains OPEN.
**Overall product status: PARTIAL.** Build job and UI evidence are successful; full CI, emulator recovery, direct persistence acceptance, device tests, UX acceptance, signing, owner approval and release gates are not all complete.

 
## Android smoke/recovery result update — 2026-12-09 08:16 UTC
- Android Build run `48257645796` on source/test SHA `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`: APK build job SUCCESS; emulator startup/storage-recovery job SUCCESS; release-readiness job SUCCESS. Release-draft and approval-evidence jobs were still running at last read.
- Exact-run candidate APK remains version 0.1.0+1, 56,848,155 bytes, SHA-256 `3b5726041468fbd96bae3ddccf7cbda04f9250b833ece8a05de406a29f16bc96`, debug-key signed and not production-signed.
- CI run `48257645820` on the same source/test SHA remains IN PROGRESS at full Flutter Test; no current-head test count is available.
- UI Evidence run `48257645803` remains SUCCESS with artifact `16261277755`.
- Emulator proof is CI-emulator evidence only; it does not replace A-16 physical-device storage and real-notification acceptance.
- Overall product remains PARTIAL; PR #339 remains OPEN / DRAFT / UNMERGED / held; no merge, tag or release.

 
## Full Android workflow completed — 2026-12-09
- Android Build workflow `48257645796` on source/test SHA `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`: **SUCCESS**, all five jobs successful: APK build, emulator startup/storage recovery, release readiness, release draft evidence, and release approval/rollback evidence.
- This is CI evidence generation only. It did not create a Git tag, GitHub Release, or public publication; production signing remains blocked.
- Candidate APK manifest: version `0.1.0+1`, app ID `com.mobinpda.lab.yadnegar`, 56,848,155 bytes, SHA-256 `3b5726041468fbd96bae3ddccf7cbda04f9250b833ece8a05de406a29f16bc96`, debug-key signed / NOT production-signed.
- UI Evidence `48257645803`: SUCCESS on same SHA.
- CI `48257645820`: still IN PROGRESS at Test on same SHA at last read; no current-head test count/result claimed.
- CI emulator recovery does not replace physical-device A-16 testing.


## Owner-approved product variant — 2026-12-09 — YadNegar Simple / Issue #562

- Owner decision D-026 approves a second, separately installable app target named **یادنگار نسخه ساده (YadNegar Simple)** inside this repository.
- Product scope: Event + Entry only; per-Event chronological Entry history; Persian/Jalali date and 24-hour time; minimal search; TimeJot-referenced UI. No projects, taxonomy, people, reminders, medication, recurrence, checklists, attachments, calendar sync, dashboards or advanced reports.
- The simple app must have its own Android applicationId, app label, app lifecycle, preferences and local data. Its local store is isolated from the full app. This is a narrow D-026 exception for a distinct app boundary, not permission to add a parallel store inside the full app.
- The full YadNegar app, Issue #454, canonical TimelineItem/JsonFileTimelineRepository and all existing data/workflows remain unchanged.
- Durable scope: `docs/product/YADNEGAR_SIMPLE_PRODUCT_BRIEF.md`; decision: D-026 in `docs/DECISION_LOG.md`; governance: Section 12 in `docs/CANONICAL_GOVERNANCE.md`; acceptance: A-27 in `docs/ACCEPTANCE_MATRIX.md`.
- Issue #562: https://github.com/mobinpda-lab/YadNegar/issues/562
- Development remains on `canonical-development` and through the sole official PR #339. No second branch/PR, no direct main write, no merge or release authorization.
- Current status: SCOPE APPROVED; IMPLEMENTATION NOT STARTED. Next action: inspect Flutter package layout, Android Gradle/applicationId configuration, app bootstrap, persistence and UI reference assets; design a separate app target with isolated storage before coding.


## YadNegar Simple technical audit — canonical PR head `616a7f5ab50d0bc2108c8a25f9482759b4cd44be` — 2026-12-09

- Current Android app ID: `com.mobinpda.lab.yadnegar`; Android configuration is currently one Flutter target (`:app`) and one entry point (`lib/main.dart`).
- Full-app bootstrap initializes notifications, widget integration, backup/export and the canonical `JsonFileTimelineRepository` at `timeline.json` in the app support directory.
- Shared Vazirmatn theme/font assets and Persian Jalali date/time pickers already exist. These are candidate neutral utilities for reuse after dependency review.
- Do not import the full app's TimelineItem/repository, notification scheduler, widget, backup or export runtime into Simple.
- The existing Android manifest declares full-app widgets and notification receivers. The Simple target must not inherit/activate those app-specific behaviors.
- Architecture direction: distinct Android flavor/applicationId and app label; dedicated Simple Flutter entry point; isolated local JSON storage in the Simple application's private support directory; full app remains the default target.
- Next action: inspect picker/formatter dependencies and Android manifest merging, then implement the flavor/entry point and minimal Event/Entry vertical slice. Extend CI to build and verify both APKs and test side-by-side installation.
- PR #339 remains OPEN / DRAFT / UNMERGED; current canonical HEAD at this audit is `616a7f5ab50d0bc2108c8a25f9482759b4cd44be`. No merge, tag or release.
- Status: scope and architecture direction APPROVED; implementation PARTIAL / NOT VERIFIED; A-27 PARTIAL. Entry blank-text fallback, immediate sheet dismissal, bidirectional swipe-to-add, and no-timezone-label criteria are implemented with widget tests; exact-SHA CI and visual review remain pending.


## YadNegar Simple — durable exact-head audit — 2026-12-11

- Dedicated continuation contract: `docs/AI_HANDOFF_YADNEGAR_SIMPLE_FA.md`; product scope and owner decisions remain in Issue #562 and D-026/D-027.
- Source/test HEAD audited: `ebc57a9e95b31acd94110fafe093c512730ed5a8`. Quality run `48678051420` FAILED: 335 passed / 1 failed. The failure is a duplicate global date finder in `test/simple/simple_app_widget_test.dart:528`; two widgets display `۱۴۰۵/۰۹/۱۸` (history row and edit form), while the test expects one. Scope the finder to the edit form; preserve date/time assertions.
- UI Evidence `48678051259`: SUCCESS. Android Build `48678051258`: SUCCESS, all five jobs; emulator side-by-side install, Simple data isolation, smoke/recovery and candidate verification passed.
- Current exact-head Simple APK candidate SHA-256: `104ab451cd8edf54ae0d16e98682062fa7f64bcf81ec676d0d11b23a19dbd824`; full app candidate SHA-256: `e183f273f651b3f03cdb82fae937522768cf670f17ac33dbc231b0fd9430b24f`. Both release-mode candidates remain debug-key signed; production signing blocked (Issue #185).
- Physical-device acceptance, hands-on backup/restore, full TimeJot visual/accessibility review, owner UX acceptance, Required Checks administration (Issue #19), and DEF-014 branch provenance audit remain open.
- Simple acceptance key is `YS-01` in the unified matrix to avoid colliding with the existing deferred A-27 Android Calendar gate.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. No merge, tag, GitHub Release or public publication.
- This checkpoint is a documentation-only descendant of the source/test SHA above; any source/test change requires fresh exact-head CI, UI and Android evidence.


## Live exact-SHA checkpoint — 2026-12-11 — YadNegar Simple — `a4c2ca79cba6872e9b673f68ded83ada5862f5c6`

This checkpoint supersedes older status rows above that describe the Simple CI as failing on `ebc57a9` or `d091e08`. Historical failures remain history only.

- **Quality / CI:** SUCCESS, PR run `48711292755`; push run `48711283927` also SUCCESS.
- **UI Evidence:** SUCCESS, PR run `48711292675`; artifact `16486775334`.
- **Android Build:** SUCCESS, PR run `48711292637`; all five jobs passed: APK build, emulator smoke/recovery, release readiness, release draft evidence, release approval evidence.
- **Emulator proof:** artifact `16486273488`; full-app startup and storage recovery passed with marker preserved; Simple app installed and launched side-by-side; data isolation passed. Simple CRUD smoke passed: Event create, two Entry creates, process force-stop/relaunch persistence, Event rename and delete.
- **Release readiness artifact:** `16486193607`; version `0.1.0+1`; full app ID `com.mobinpda.lab.yadnegar`; Simple ID `com.mobinpda.lab.yadnegar.simple`; both candidates verified; side-by-side install, Simple data isolation and smoke/recovery verified. Simple candidate SHA-256: `2654fb9bd93bd1f8a8b3b6bed402e68e0d7be40fddf8a96ad6242a4aee4714d2`; full app candidate SHA-256: `5461b7ebc9669eb765f79f256bafc739b370f0e9cd79ffd7439d683000b8a3af`.
- **Release approval artifact:** `16487395284`; `production_signing=blocked`, `approval_state=blocked-production-signing`; candidate remains debug-key signed. No tag, GitHub Release, publication or repository ref mutation was performed.
- **Still open:** physical-device acceptance; hands-on backup export/import and invalid-file preservation; owner UX/accessibility acceptance; production signing provisioned by owner/admin (Issue #185); Required Checks administration (Issue #19); DEF-014 noncanonical branch provenance audit.
- **Governance:** PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag or release is authorized.

Overall Simple status: **AUTOMATED QUALITY + UI + EMULATOR GATES PASS; PRODUCT ACCEPTANCE PARTIAL; PRODUCTION RELEASE BLOCKED.** CI emulator evidence does not equal physical-device acceptance.


---

## Live continuation audit — 2026-12-11 12:35 Iran time — Simple + cross-app UI decision

This is the newest operational checkpoint and supersedes stale next-action/status statements in earlier historical sections above. See `docs/AI_HANDOFF_YADNEGAR_SIMPLE_FA.md` for the full durable action register and `docs/DECISION_LOG.md` D-028 for the owner-approved visual rule.

- PR #339 is OPEN / DRAFT / UNMERGED / `orchestrator:hold`; base `main` SHA `bc97f20525d56dfaddbb17914b728c11d3fdc30`; canonical HEAD `b906faaa7cbeaf8124c7f31325a444657d05f386`. No merge/release authorized.
- Simple source/test SHA `a4c2ca79cba6872e9b673f68ded83ada5862f5c6`: CI `48711292755` SUCCESS; UI Evidence `48711292675` SUCCESS; Android Build `48711292637` SUCCESS (all five jobs). This evidence is exact-SHA only. Emulator side-by-side install/data isolation/CRUD/restart/recovery passed; physical-device acceptance is still open.
- Release candidate remains debug-key signed; production signing blocked (#185). Required checks are not platform-enforced (#19). No publication.
- Product scope: Simple remains Event + Entry only under D-026; no full-app-only features are imported.
- New visual decision D-028 / Issue #723: one rounded outlined card per item; 1px quiet outline, ~16px radius, low-contrast surface, no heavy shadow; complete item text/date/time/menu/elapsed interval inside card; no floating gap label outside; exactly 1px external gap between adjacent cards; preserve readable internal padding. Presentation-only; shared consistently wherever item cards exist in Simple and full app.
- Scope reconciliation: applying the same card style in both apps does not expand Simple feature scope. Do not add Today/dashboard/next-action or other full-app features to Simple merely because #723's earlier wording mentioned those surfaces.
- Open actions: #723 implement/test card system; #719 physical-device acceptance; #720 real backup/restore acceptance; #721 UX/accessibility owner acceptance; #722 semantic review of 135 divergent branch tips after ancestry triage; #19 required checks; #185 production signing.
- DEF-014 compare-level inventory: 220 branch refs (pages 1–3), 193 unique tip SHAs, 27 refs share duplicate tips; 56 tips are already contained in canonical history, 135 diverge with commits outside canonical ancestry. This is not semantic proof that all 135 contain unique useful product work. No branch was deleted or rewritten.
- Overall status: automated Simple CI/UI/Android-emulator gates PASS; product acceptance PARTIAL; physical-device and owner acceptance pending; production release BLOCKED.


---

## Owner decision D-029 — full app Home/detail UX alignment (2026-12-11)

- Full YadNegar must adopt the Simple-aligned Home hierarchy wherever compatible: chronological compact task/subject list, no statistical dashboard/cards or redundant Home content; each row shows title, latest activity, elapsed time, optional next action, optional reminder and date status; undated subjects remain visible; selecting a row opens its detail.
- Preserve full-app features and create/edit/delete/follow-up/reminder behavior. Swipe-to-add-follow-up remains where compatible with existing gestures.
- Detail: show reminder date + time distinctly; remove visible “آخرین ثبت” field (do not delete underlying data); timeline newest action first; each follow-up uses Simple's format; its elapsed-time label immediately below and inside its D-028 card.
- D-028 shared visual treatment remains binding: 1 px quiet outline, ~16 px radius, exact 1 px gap between adjacent cards, readable internal padding, all item-owned content inside card.
- Preserve data models, repositories, persistence and reminderAt/occurredAt semantics. Do not copy TimeJot branding/assets.
- Simple remains Event + Entry only; no full-app-only features added to Simple.
- Implementation/action tracking: Issue #724; design cards #723; acceptance #721; parent product register #562.
- Governance unchanged: PR #339 OPEN/DRAFT/UNMERGED/hold; no direct main, parallel PR, merge or release.


## Owner UX clarification D-030 — 2026-12-11

- Full-app Topics tab + must create a new topic. Detail-page Add must add content to the selected topic (especially a follow-up), not create a topic or contain actions belonging to Topics home. Audit and move misplaced topic-level actions from detail Add to Topics tab.
- All follow-up creation routes must save exactly «پیگیری» for null/empty/whitespace-only description; successful save closes the form; verify correct parent topic and persistence.
- Full-app Add New Topic dialog must match Simple's corresponding dialog in field order, base fields, RTL/date-time controls, validation, save and dismissal. Add only essential Full-specific fields without disrupting the Simple pattern.
- Binding decision D-030 is in `docs/DECISION_LOG.md`; detailed checklist in Issue #724 and `docs/AI_HANDOFF_YADNEGAR_SIMPLE_FA.md`. Comments also posted to #562 and PR #339.
- Implementation status: NOT YET IMPLEMENTED / NOT TESTED. These are approved requirements, not completion claims.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no parallel PR, merge, tag or release.


## Owner UX decision D-031 — 2026-12-11

- Full-app task detail reminder is inline: absent → «یادآور: افزودن یادآور»; tap opens existing Jalali date/24-hour picker; after save show «یادآور: [date] - [time]» (example «یادآور: ۲۵ خرداد ۱۴۰۵ - ۱۲:۲۱»).
- Tap existing date/time to edit/reschedule. Clear reminder cancels prior notification and restores «افزودن یادآور». No full task-edit form required.
- Reuse the single reminder scheduler/repository. reminderAt remains independent from occurredAt/latest follow-up; no timezone label; preserve permission and scheduling semantics.
- Acceptance tests include add/edit/clear, notification cancellation, correct task binding, restart persistence and no timeline regression. Details: Issue #724; decision: D-031 in `docs/DECISION_LOG.md` and continuation: `docs/AI_HANDOFF_YADNEGAR_SIMPLE_FA.md`.
- Implementation status: NOT YET IMPLEMENTED / NOT TESTED.


---

## Owner product decision D-032 — two-type Home Add chooser — 2026-12-11

- Home «افزودن» / «+» now has exactly two creation choices: «یادآور کار» and «یادآور دارو».
- Selecting either choice opens its matching creation form. The form includes a «موضوع» field; default type is «یادآور کار». Choosing «یادآور دارو» reveals medication-specific fields/options.
- Persisted subject type controls its detail screen: medication subjects expose medication-specific options; work-reminder subjects expose work-reminder options.
- Remove the other choices shown in the supplied Add sheet (note, follow-up, generic reminder, contact, event/meeting, idea) from this Home Add chooser. Follow-up and other subject-owned content are added from the selected subject's detail page.
- This is a Home creation-menu and UX decision. It does not authorize deleting legacy records, erasing stored capabilities/data, or creating a parallel model/repository/scheduler. Audit the existing TimelineItem and medication flows before implementation and preserve historical data.
- Decision register: D-032 in `docs/DECISION_LOG.md`; execution and acceptance: Issue #724; parent product register: #562.
- Implementation status: APPROVED REQUIREMENT / NOT YET VERIFIED AS IMPLEMENTED. Do not claim code completion without exact-SHA tests and UI evidence.
- Governance unchanged: `canonical-development` → PR #339 only; PR remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no merge, tag or release.


## D-032 implementation checkpoint — 2026-12-11

- Implemented on canonical-development: Home + now opens a chooser with exactly «یادآور کار» and «یادآور دارو»; the previous free-form TimelineItemType selector was removed from subject creation.
- The selected kind is persisted through the existing TimelineItem.reminderKind field via QuickCapture; no new schema/model/repository/scheduler was introduced.
- Subject-detail + no longer shows the generic seven-choice sheet. It opens the standard follow-up editor for work subjects and the medication-consumption follow-up editor for medication subjects.
- Added a widget test covering both Home choices and persisted reminderKind.
- Exact implementation/test HEAD: 92b393a11a99021c8442c9798544a23da204cb7b. CI run 48777215277, UI Evidence run 48777215464 and Android Build run 48777215264 were IN PROGRESS at checkpoint. Do not call this verified until all three complete and the exact SHA is green.
- Medication subject form currently identifies/persists the subject type; medication-specific dose/name/interval entry on the root subject itself is not yet implemented. Detail + routes to the existing medication follow-up editor, which contains medication fields. Review whether the owner intended additional medication setup fields at subject creation before expanding scope.
- PR #339 remains OPEN / DRAFT / UNMERGED / hold. No merge/release.


## D-032 medication subject form/detail completion — 2026-12-11

- Medication subject creation now conditionally displays medication name, amount, unit and interval fields; validation rejects incomplete medication setup.
- Existing QuickCapture persists these values on the root subject using the existing TimelineItem medication fields, including scheduledAt when available.
- Medication subject detail now displays the saved medication setup summary. Detail + continues to route to the existing medication-consumption follow-up editor.
- Added/updated widget and QuickCapture tests for both subject types, medication field persistence and invalid incomplete setup.
- Latest source SHA at this checkpoint: 5f55b851e96ec70cb5c85920e682178e7b142165 (detail UI); related commits: 94b8a4dfe36f896c7411d034f58fa2f9ba842eb9, 85bc9a2c30815edb8032d45f620ecbf847af248d, 93240be7c9425d57a203a1a8a3c1e6d225abc622, cce8e180b7bfd8b151a6ef9791d3b5cbac4da241, 446a42c1f43dc6c245fe825dafad9946e347dbe8, ed7bfe9fb3022776e0c304e8c804c02259cd1915.
- The latest six GitHub check runs for SHA ed7bfe9fb3022776e0c304e8c804c02259cd1915 were QUEUED at the last check; prior UI Evidence run for earlier SHA 92b393a11a99021c8442c9798544a23da204cb7b failed. Do not mark verified until new exact-SHA checks finish green.
- PR #339 remains OPEN / DRAFT / UNMERGED / hold.



## Owner correction D-033 — simple Home add; all configuration in subject edit — 2026-12-11

**Authoritative correction:** D-032's two-choice Home Add and medication fields in the create form are superseded. Home + in the Full app must match YadNegar Simple: create one plain/base subject only. No type chooser, category/project/tag, reminder, medication setup or advanced configuration in this quick-create flow.

- New subject creation is deliberately minimal and follows the Simple add form's field order, behavior, validation and dismissal.
- All advanced fields/settings belong in the subject/task Edit screen: subject type, category, project, tags, description, next action, reminder, and type-specific configuration.
- Subject type is selected/changed in the Edit screen. Default for a new subject is «یادآور کار»; existing subjects retain their stored type when opened for editing unless the owner changes it.
- Selecting «یادآور دارو» reveals medication setup fields in Edit (name, amount, unit, interval/schedule as supported by the existing model). Detail, timeline and follow-up/consumption entry then use medication-specific behavior.
- Selecting another type activates that type's appropriate configuration and entry behavior. Do not expose a seven-choice sheet from Home.
- Detail-page Add is scoped to content of that subject only (ordinary follow-up, medication-consumption entry, or the matching type-specific entry); never create a new subject there.
- Reminder settings are created/edited/cleared in the subject Edit screen. Detail may display the saved reminder. D-031's inline date-picker editing behavior is superseded by this later owner correction; keep reminderAt distinct from occurredAt and actual medication taken time.
- Preserve all existing data/history and reuse the existing TimelineItem, repository, reminder scheduler and medication flow. No parallel architecture and no destructive conversion.

### Required implementation and acceptance work
1. Inventory and map Simple add form vs Full Home Add and Full subject Edit fields/actions.
2. Restore Full Home + to one plain Simple-style subject-create path; remove medication fields/type chooser from create.
3. Move subject-type selector and all medication setup fields to TrackedSubjectEditScreen; wire EditTimelineItem persistence and validation.
4. Ensure changing type updates detail UI and the follow-up editor's type-specific flow; handle work↔medication transitions without orphaned medication data or timeline records.
5. Audit QuickCapture and create path so medication setup is not required or stored during quick-create.
6. Verify reminder settings only through Edit, while preserving notification scheduling/cancellation and time-field separation.
7. Add tests for plain create, edit type selection, conditional fields, save/reopen persistence, type changes, old records, detail Add routing, medication timeline/consumption, reminder scheduling, restart persistence and regression of all other types.
8. Capture RTL/light/dark/narrow-screen screenshots and obtain owner acceptance.

**Audit finding:** current TrackedSubjectEditScreen contains title/description/category/next-action/reminder/project fields but no subject-type selector or medication setup controls. The recent D-032 work instead added medication fields to the Home create dialog/QuickCapture and a medication summary to detail. This is the wrong placement and must be refactored, not treated as accepted UX. Current Home and editor source must be re-audited before code changes.

Source audit baseline at correction: PR #339 HEAD ad702c28e1c220a06b0625ced4f6be38d287c341; Home 38a7b8aff5bb4a04a93a8397f7bd80e91ddcf544; detail f584eb0fe3edae729ad7e17d4c23a0cf8b3bcc37; subject Edit f76fea886e43ae2935f7ac9e0a8ea680a8b647c2; QuickCapture 30245d45f5c1bc423135c2265dbcbc2a07cdccd7; TimelineItem d34496d981266f45ce22b1bc6d9fae4d0f2abf32.

Governance: canonical-development → PR #339 only. PR remains OPEN / DRAFT / UNMERGED / hold. No merge/tag/release.


## D-034 — seven subject types, type-aware timeline and tab filters — 2026-12-11

D-034 extends D-033; it does not restore the old Home Add chooser. The seven subject types are selected only in Edit Subject and then used for subject filtering:
1. پیگیری (default)
2. یادآور دارو
3. یادداشت
4. یادآور
5. تماس
6. رویداد/جلسه
7. ایده

The Edit form conditionally shows only fields appropriate to the selected type. Subject detail, its Add action, and its timeline/entry behavior follow the selected type. Medication subjects use medication-specific setup and timeline: show consumption events, latest taken time and elapsed time since last consumption, applying existing medication interval/due rules. Blank follow-up text is never a required-field error. For ordinary follow-up, preserve the existing automatic «پیگیری» fallback; for a medication consumption entry, blank text is stored as «مصرف کردم». Other types must also allow empty description/text and use an appropriate system fallback without forcing user input.

Filtering:
- Topics tab: add a subject-type filter button immediately to the LEFT of the search field, following the Simple UI control pattern. It filters root subjects by the seven types plus «همه انواع».
- Timeline tab: remove the current «نوع» dropdown and «یادآور» presence dropdown. Preserve the existing timeline date-range filter button to the LEFT of search.
- Subject-type filtering operates on root subject classification, not child entry type. Timeline date filtering remains event/time based.

Architecture audit required before coding: TimelineItem currently has TimelineItemType (note/event/call/idea/activity) and TimelineReminderKind (standard/medicationConsumption/general); neither should be casually repurposed as the seven-way root subject type. Inspect persisted root-vs-entry semantics and introduce/reuse a compatible explicit root subject type mapping without parallel repositories or destructive migration. Keep reminderAt, scheduledAt and actualTakenAt distinct. Preserve legacy records/history and map them safely.

Implementation checklist: persist seven-way root subject type; set default پیگیری for new subjects; type-specific Edit fields/validation; type-specific detail and Add; medication fallback and consumption timeline; optional text across all types; subject filter beside Topics search; remove type/reminder filters from Timeline; retain Timeline date filter; tests for legacy mapping, all seven types, empty text, medication elapsed time, both tab filter placements, and no regressions. PR #339 remains OPEN/DRAFT/UNMERGED/hold.


## Full app implementation progress — 2026-12-11

- Scope: Full YadNegar only. The Simple app is outside this mission and its source was not changed.
- Canonical branch: `canonical-development`; official PR: #339 → `main`.
- Current audited PR head at this update: `fe4428e9bd21a2e4a3e5c3912ff8f712dc4d26e2`.
- Root subject type is now a separate persisted semantic field with deterministic legacy mapping. Seven types: follow-up (default), medication reminder, note, reminder, contact, event/meeting, idea.
- JSON storage schema advanced to v14 for medication schedule mode and daily clock-time list; existing schema migration, backup and restore paths were extended and regression tests added.
- Home + creates a plain follow-up subject only. Type, description, category, tags, project, next action, reminder, occurrence and medication configuration are edited in the Full Edit flow.
- Edit now includes the seven-type selector, conditional fields, category/project/tag configuration, medication amount/unit (including custom unit), fixed-interval or daily clock-time schedules, and contact/event occurrence date/time.
- Detail/Home Add routes to the entry type appropriate to the root subject; blank follow-up text is exactly `پیگیری`, blank medication consumption text exactly `مصرف کردم`. Medication setup is inherited from the root subject rather than re-entered in every consumption entry.
- Medication schedule, planned dose (`scheduledAt`), notification (`reminderAt`) and actual consumption (`actualTakenAt`) remain separate. Consumption advances the planned next dose and only reschedules notifications when notifications were enabled.
- Timeline tab no longer filters by entry type or reminder presence; the date-range filter remains. Topics tab filters by root subject type, not child entry type.
- Tests were updated to the new D-033/D-034 behavior and new coverage was added for root type mapping, migration/backup, custom Persian numeric input, medication daily scheduling, actual-consumption history, tag assignment and type-specific Add/Edit behavior.
- **Verification status at this update:** CI, UI Evidence and Android Build for the current head are queued; no pass claim is made yet. Previous baseline at `1f122f842aea9ce256c6739d691cf8168c9ae3c1` had 334 passed / 5 failed Flutter tests, 18 passed / 2 failed UI evidence tests, and a successful Android build. Those old results do not validate this new head.
- PR #339 remains OPEN / DRAFT / UNMERGED. No merge, tag, production signing or release has been performed. Next gate is to obtain current-head workflow results, fix all real failures, then verify backup/restore, device behavior and production signing before any release decision.


## Durable continuation checkpoint — 2026-12-11 (latest observed head)

- Repository: `mobinpda-lab/YadNegar`; canonical branch: `canonical-development`; official PR: #339; product decisions/acceptance tracking: Issue #724; legacy/simple scope reference: Issue #562.
- Latest branch head observed in this continuation: `dc5464cf0ac225f336c39d4b54a9704a469ff9c6`. Always refresh before acting; this SHA is a checkpoint, not a permanent assumption.
- Current-head CI runs were queued when inspected: PR runs #48830086693 (CI), #48830086887 (UI Evidence), #48830086784 (Android Build); push runs #48830073839 (CI), #48830073797 (UI Evidence), #48830074026 (Android Build). Do not call them pass until their completed conclusions and logs are read.
- Additional autonomous/factory workflow runs were repeatedly created/cancelled on SHA `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; these are not evidence of application quality. Inspect workflow configuration and prevent noisy/redundant orchestration from obscuring the three authoritative quality gates.
- Latest code/doc summary in this head records implementation work around D-033/D-034: root subject types, type-specific Edit/Add behavior, topic root-type filtering, timeline date-range filter behavior, medication schedule modes and localized amount parsing, tag assignment, migration/backup coverage, and UI evidence. Treat each as **implemented but not verified** until current-head CI and runtime/device evidence pass.
- D-035: fixed-interval medication schedule or specified daily clock times. D-036: selectable standard dose units plus custom typed unit. Full specifications are in this file's decision log section and Issue #724; read both before changing medication behavior.
- Product scope: Full only; Simple is not to be developed. Keep the single canonical branch and PR #339. PR remains OPEN / DRAFT / UNMERGED; no merge, tag, signing or release has been performed.
- Release gates: all current-head CI tests pass; UI Evidence passes; Android build succeeds; root-type migration and old-data preservation verified; backup/restore round-trip verified; medication schedule/reminder/actual-consumption semantics verified; real-device UX and notifications verified; production signing/certificate verified; explicit owner release approval recorded.
- Next action: fetch the six current-head runs above, inspect all failing jobs/logs, fix root causes on the same canonical branch, then rerun the gates. Do not start release steps while any gate is pending or failed.


# OWNER BINDING — DO NOT FORGET (D-037 / Issue #961)

**This section is an active, permanent product constraint. It is not historical context.**

1. Across both YadNegar Simple and YadNegar Full, «کار» and «موضوع» mean the same one canonical primary trackable item. They are synonyms/contextual wording, not separate domain entities, types, records, IDs, repositories, lifecycles or workflows. Existing technical names (Subject/Event/Task/TimelineItem) must map to that same concept. Child follow-ups/events remain content belonging to the parent item. Never split UI, filters, tests, documentation or data because one screen says «کار» and another says «موضوع».
2. The approved YadNegar Simple outlined-card treatment is mandatory in corresponding Full-app screens: neutral 1px outline, about 16px radius, quiet near-background surface, no heavy shadow, no nested cards, exactly 1px gap. D-038 (2026-12-12) is the authoritative Owner correction for content placement: Full Home subject cards match the concise Simple Home card (subject title, latest follow-up text, date, time capsule, elapsed-since; or a compact add-follow-up action when empty). Project/category/tags/reminder/next-action/medication metadata are removed from the Home card but not deleted; they appear on the dedicated Full subject page. Simple History and Full Timeline rows share the Simple History order: entry text, parent subject title, elapsed-since, date, time capsule. Full dedicated subject page holds the full subject metadata and child timeline. D-038 supersedes any conflicting metadata-placement wording in D-037.
3. Apply and verify across all relevant screen families, Light/Dark, RTL, narrow Android widths, long text, text scaling and accessibility. A CardTheme declaration or structural widget test alone is not visual acceptance; exact-SHA UI screenshots must be inspected.
4. This is terminology + visual parity only. Preserve Simple's independent app/data lifecycle (D-026), all Full-only capabilities, existing data models, persistence, reminders and behavior. No destructive migration, capability deletion, parallel store/repository/scheduler, or premature merge/release.
5. At the start of every new session/agent and before coding, read D-037 in `docs/DECISION_LOG.md`, this section, Issue #961, Issues #723/#724 and PR #339. Any conflicting old wording is superseded and must be corrected when touched; never silently revive it. Only a later explicit Owner instruction can change this decision.

Canonical record: https://github.com/mobinpda-lab/YadNegar/issues/961
Execution/visual acceptance: https://github.com/mobinpda-lab/YadNegar/issues/723 and https://github.com/mobinpda-lab/YadNegar/issues/724


## D-038 continuation — exact-source UI placement audit (2026-12-12)

- Audited canonical Full Home (tracked_subject_home.dart): subject card body already renders only title, latest follow-up/consumption text, Jalali date, time capsule and elapsed-since label (or the first-entry action). Subject metadata is not rendered in the card body.
- Audited Full Timeline (timeline_screen.dart): each entry row currently renders entry text, parent subject title, elapsed-since, date and time capsule in the D-038 order.
- Audited Full detail (tracked_subject_detail.dart): the main subject detail surface retains description, subject type, medication configuration/history, project/category/tags, next action and reminder; child timeline remains separately rendered.
- Shared YadNegarTheme.cardTheme supplies a neutral 1px outline, 16px radius, zero elevation and quiet surface in Light/Dark.
- Added a D-038 regression test asserting medication/subject metadata is absent from the Home card and present on the dedicated detail page. This test is committed but remains UNVERIFIED until exact-head CI runs.
- Exact-head run status after CI trigger cleanup: CI, UI Evidence and Android Build are still QUEUED; no test count, APK or pass claim is made. GitHub Actions jobs report no assigned runner (runner_name empty), so this is currently an execution-capacity/queue blocker rather than a confirmed Flutter test failure.
- Workflow cleanup commit: 865e3dd18568d765ca3aabf8128018cdc958c4d6. It removes redundant canonical push triggers and adds per-PR concurrency cancellation while preserving all three validation gates.
- PR #339 remains OPEN / DRAFT / UNMERGED / hold. No merge, tag, signing or release.

- Added a structural order assertion to the real file-backed Global Timeline vertical-slice test: parent subject, elapsed-since, date and time capsule must remain in D-038 order after entry text. This supplements the D-038 Home/detail metadata-placement regression test; both await exact-head CI.


## D-042 — owner-confirmed subject type dropdown (2026-12-12)

- Owner approved retaining a standard, clear Dropdown for subject type in Full create and edit forms.
- This explicitly supersedes only D-041's ListBox/RadioListTile presentation requirement. Keep all seven existing types and default to «پیگیری».
- Selecting medication continues to reveal medication fields; changing type must not silently discard entered values. Preserve medication title/name synchronization.
- Do not change YadNegar Simple. All other D-041 requirements remain binding: card actions, safe D-040 deletion reuse, tap/swipe preservation, canonical edit route, spacing parity and regression coverage.
- Required next work: update/create/edit form widgets and tests to use the standard Dropdown; validate RTL/narrow layouts and type-switch value retention. Then run exact-HEAD CI, UI Evidence and Android Build.
- Work only on canonical-development / PR #339. Keep OPEN / DRAFT / UNMERGED / orchestrator:hold; no merge, tag, public release or production signing.


## Live continuation checkpoint — 2026-12-14 (Iran time)

- Repository: mobinpda-lab/YadNegar. Canonical development branch: `canonical-development`. Sole integration PR: #339 → `main`; it remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`.
- Audited source/test candidate before this repair: `982553d8c360303552c1b149ee3e6f296cd0eff6`.
- Exact-head automation on that candidate: UI Evidence run `49239897567` SUCCESS; Android Build run `49239897554` SUCCESS; CI run `49239897968` FAILURE. Main quality job: 414 passed / 1 failed. Simple quality job: SUCCESS.
- Root cause from CI log: `test/features/timeline/presentation/tracked_subject_reference_home_test.dart` expected key `tracked-subject-scroll-subject-*`, but production cards expose `tracked-subject-swipe-*` (see `lib/features/timeline/presentation/tracked_subject_home.dart`, _buildSubjectCard). The failure occurred before the scroll gesture could start; it is a stale finder contract, not evidence that bottom-navigation scroll behavior itself failed.
- Corrective test-only change committed to `canonical-development`: dynamic hit-testable card finder now targets `tracked-subject-swipe-scroll-subject-$index`. Commit: `c189059ac3dd26430aa0faf39693488d3c5bc455`. No production behavior, model, persistence, notification or schema changed.
- Exact-head CI/UI/Android runs for the corrective commit have not yet been returned by the workflow-run lookup; therefore the repair is committed but NOT YET VALIDATED. Do not mark CI green until all exact-HEAD workflows finish.
- The first write attempt used a stale blob SHA and was rejected with HTTP 409; no data was overwritten. The file was re-fetched from current `canonical-development` and updated using its current blob SHA.
- Preserve D-047: first medication use follows the canonical «ثبت مصرف دارو» confirmation sheet; cancel performs no write; confirm records actual consumption; planned schedule and actual time remain distinct; reminderAt remains independent. Preserve append-only medication history and encrypted-backup restore guarantees.
- No merge, tag, GitHub Release or public publication in this checkpoint. The owner's new broad execution authorization does not waive unresolved validation, device acceptance, production signing (Issue #185), required-check governance (Issue #19), DEF-014 branch audit or explicit final product acceptance.

### Immediate continuation
1. Verify PR #339 head equals `c189059ac3dd26430aa0faf39693488d3c5bc455` and fetch exact-head CI/UI Evidence/Android Build runs. If workflows did not start, investigate Actions dispatch/permissions without creating another source commit.
2. If CI passes, confirm UI and Android on the same SHA; if it fails, inspect the precise failing assertion/log and fix the root cause without weakening coverage.
3. Refresh this checkpoint with exact workflow IDs, conclusions and APK artifact/checksum only when returned by GitHub.
4. Continue remaining product/device/release acceptance in the existing canonical branch and PR #339 only.


## Live continuation checkpoint — 2026-12-14 08:45 UTC

**Mission:** YADNEGAR-FULL-COMPLETION-001  
**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**Only official integration PR:** #339 → `main` (OPEN / DRAFT / UNMERGED)  
**Main base:** `bc97f20525d56dfadd5bb17914b728c11d3fdc30`  
**Current source/test HEAD:** `ffa70f6b6d7fc7e198300ce6bdebc454e322d015`

### Exact-head failure diagnosis and correction
- Prior exact-head CI run `49244975838` on parent HEAD `0805014bb6e830b0fec59b4d606d45342d8d3cae`: Full quality failed with **414 passed / 1 failed**; Simple quality passed; credential guard, dependency resolution, vulnerability scan and Analyze passed.
- Sole failure: `test/features/timeline/presentation/tracked_subject_reference_home_test.dart`, test **“bottom navigation hides while scrolling down and returns while scrolling up”**. Its helper searched for a visible/hit-testable subject-card child and threw “No visible, hit-testable subject card was found” before it could exercise scrolling. This is a test gesture-target fragility, not proof of a production navigation defect.
- Corrected in commit `ffa70f6b6d7fc7e198300ce6bdebc454e322d015`: the test now drags the canonical `tracked-subject-home-scroll` ListView viewport directly for all three gestures (small noise, downward, upward). All assertions about bottom navigation height/visibility remain. No production source, schema, repository, scheduler, or user data code changed; no assertion was removed or weakened.

### Parent exact-head UI / Android evidence (historical for parent SHA only)
- UI Evidence run `49244975833`: SUCCESS on parent SHA `0805014...`.
- Android Build run `49244975827`: APK build/verification jobs SUCCESS; emulator side-by-side install and full-app recovery smoke job SUCCESS. Release-readiness job was still queued at last read. These results do **not** validate the new source/test SHA.

### Validation of current source/test HEAD — `ffa70f6...`
- CI run `49247061087`: IN PROGRESS (Full and Simple quality jobs started; no conclusion yet).
- UI Evidence run `49247061080`: IN PROGRESS.
- Android Build run `49247061384`: QUEUED.
- Do not claim a current-head pass until all exact-SHA runs complete. Recheck these exact run IDs before any further source commit.

### Scope and data-integrity guardrails
- This correction is test-only. Full and Simple app scopes, existing product decisions, medication event history, backup/restore guarantees, and single canonical storage/scheduler architecture remain unchanged.
- Do not create a second integration PR, repository, database, scheduler, or parallel implementation. Continue on `canonical-development` and PR #339 only.
- Existing D-047 first-dose flow remains authoritative: the same «مصرف کردم» action opens «ثبت مصرف دارو»; cancel writes nothing; confirm records actual consumption; explicit root scheduledAt is preserved; next dose derives from actualTakenAt; reminderAt remains independent.

### Release / acceptance status
- Product remains **PARTIAL**; exact-head CI/UI/Android validation is pending.
- Physical-device acceptance (real notifications, cancel/restart, data persistence, medication history, encrypted backup/restore) remains open.
- Full UX/accessibility acceptance, Issue #185 production signing, Issue #19 required-check/branch protection administration, and DEF-014 noncanonical branch provenance audit remain open.
- PR #339 remains OPEN / DRAFT / UNMERGED with the release hold; no merge, tag, GitHub Release, or public/production publication is performed by this checkpoint.

**Next action:** inspect exact-head CI run `49247061087` first; if it fails, diagnose its first failing assertion/log before making another change. Once CI passes, verify UI Evidence and all Android Build/recovery/readiness jobs on the same SHA. Avoid extra commits until these runs conclude.


## Live continuation checkpoint — 2026-12-14 09:40 UTC

**Mission:** YADNEGAR-FULL-COMPLETION-001  
**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**Sole integration PR:** #339 → `main` (OPEN / DRAFT / UNMERGED; `orchestrator:hold`)  
**Validated source/test SHA:** `6dd2333a90605b1408a9bcd611eda8672b69fca7`

### Exact-SHA validation evidence

- CI run #49253513690: SUCCESS. Full quality: **415 tests passed**. Simple quality: **38 tests passed**. No failing tests.
- UI Evidence run #49253513587: SUCCESS. **22 UI evidence tests passed**; 25 screenshot files uploaded.
- Android Build run #49253513673: still IN PROGRESS at last live read because the separate `simple-apk` job #151537808417 is still building. Do not mark the overall workflow complete yet.
- Android full build job #151537811023: SUCCESS.
- Android smoke/recovery job #151537812271: SUCCESS. Exact-run evidence confirms startup, recovery, storage marker preservation, staging cleanup, Simple install/launch and data isolation all passed.
- Release-readiness job #151537812458: SUCCESS.
- Release-draft job #151537812556: SUCCESS.
- Release-approval evidence job #151537813283: SUCCESS as a gate artifact only; its content explicitly records **approval blocked by production signing**. It does not authorize release.
- Exact-run release readiness artifact #16736505053 records Full APK SHA-256 `aec2f0a4a4ffefc5bd9618679742c870033872ab7cc98ac419cf77f16663b471` and Simple APK SHA-256 `8426d9b97acef5aacbe50f8e2fb54de681a3501f0d788bfa148b8935a17fa99d`; candidate, side-by-side install, data isolation and smoke/recovery are verified. Signing remains `debug-key-release-mode-not-production-signed`.
- Exact smoke result artifact #16736121700 confirms `startup=passed`, `recovery=passed`, `storage_marker=preserved`, `staging_cleanup=passed`, `simple_install=passed`, `simple_launch=passed`, `data_isolation=passed`.

### Transient build issue

- The first `simple-apk` job attempt failed while resolving Kotlin artifacts because Maven Central returned HTTP 429 (Too Many Requests). This is an external dependency-rate-limit failure, not a demonstrated source/test failure.
- A subsequent job attempt #151537808417 is running in the same Android workflow. It was not cancelled or replaced. Its final result must be checked before declaring Android Build complete.
- No code change or retry that interrupts an active job was made.

### Scope, governance and release state

- This mission remains Full-app completion. The existing Simple app was not modified in this continuation; its independent CI/build and isolation checks remain part of the repository's pipeline.
- Preserve D-047 medication first-use confirmation, planned/actual/reminder time separation, append-only consumption history, encrypted backup/restore and existing user data.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. The owner's broad execution authorization is recorded, but no merge or publication is justified while Android workflow completion, physical-device acceptance, production signing and repository governance remain unresolved.
- Release candidate is **candidate-ready / production-release-blocked**. Debug-key-signed APKs must never be represented as production-signed or published as a production release.
- Still open: physical-device notification schedule/cancel/restart and data/backup acceptance; full UX/accessibility owner acceptance; Issue #185 production signing; Issue #19 required-check/branch-protection administration; DEF-014 noncanonical branch provenance audit.
- No tag, GitHub Release, production publication or destructive branch cleanup was performed.

### Immediate continuation

1. Recheck Android workflow #49253513673 and Job #151537808417 without cancelling it.
2. If the transient dependency retry succeeds, record the final workflow conclusion and Simple APK artifact manifest/checksum. If it fails again, inspect the new exact log and address the network/dependency source without weakening build validation.
3. Continue device and release-gate acceptance on the existing canonical branch/PR only.
4. Do not create another source commit until the running Android job completes; this documentation-only checkpoint is excluded from the Android workflow path filters.


## Live continuation checkpoint — 2026-12-14 (post-retry diagnosis)

**Validated source/test SHA:** `6dd2333a90605b1408a9bcd611eda8672b69fca7`  
**Canonical branch:** `canonical-development`  
**Sole PR:** #339 → `main` (OPEN / DRAFT / UNMERGED; `orchestrator:hold`)

### Exact results and retry diagnosis

- CI #49253513690: SUCCESS — Full quality **415 passed**; Simple quality **38 passed**.
- UI Evidence #49253513587: SUCCESS — **22 UI tests**, 25 screenshots.
- Android Build run #49253513673, attempt 1: overall FAILURE because separate Simple APK job #151529267977 failed. Its logs identify Maven Central HTTP **429 Too Many Requests** while Gradle resolves Kotlin 2.0.21 artifacts (stdlib, Gradle plugin, plugin API and BOM). Flutter dependencies resolved; no source compilation/test defect was shown.
- Android full-build job #151529267447: SUCCESS. Smoke/recovery #151535007186: SUCCESS. Release readiness #151537296945, release draft #151537441760 and approval evidence #151537632630: SUCCESS as pipeline steps.
- Android Build attempt 2 was started as a retry. Its independent Simple APK job #151537808417 ended **CANCELLED**; the available run/job record does not establish the cancellation cause. Do not mislabel it as a code failure or claim it passed.
- The exact-run readiness artifact #16736505053 confirms Full APK SHA-256 `aec2f0a4a4ffefc5bd9618679742c870033872ab7cc98ac419cf77f16663b471` and Simple APK SHA-256 `8426d9b97acef5aacbe50f8e2fb54de681a3501f0d788bfa148b8935a17fa99d`.
- Readiness artifact marks candidate, side-by-side install, Simple data isolation and smoke/recovery verified, but production signing BLOCKED: `debug-key-release-mode-not-production-signed`. Approval artifact #16736435511 says `approval_state=blocked-production-signing`, `mutation_performed=none`, and rollback state `pre-release-no-mutation`. No tag/release/publication was created.
- A targeted rerun of only the cancelled Simple APK job was accepted by GitHub. New job #151563872574 is **IN_PROGRESS** at checkpoint time. Do not cancel it or start a competing Android workflow. Its final artifact and conclusion remain pending.

### Scope and safety

- No source-code changes were made. The only repository write in this continuation is this documentation checkpoint; Android workflow path filters exclude `docs/**`.
- Do not change dependencies or workflow logic based solely on a Maven Central rate-limit response. If the targeted retry fails again with HTTP 429, then consider a bounded Gradle retry/backoff or a reliable dependency mirror/cache after the active job concludes; do not weaken verification or pin arbitrary artifacts.
- Preserve the Full/Simple boundary, D-047 medication confirmation and timestamp semantics, append-only consumption history, existing user data, and encrypted backup/restore.
- PR #339 remains OPEN / DRAFT / UNMERGED / hold. Product remains **PARTIAL**. Physical-device acceptance, full UX/accessibility acceptance, Issue #185 production signing, Issue #19 required-check/branch-protection administration, and DEF-014 branch provenance audit remain open.
- No merge, tag, GitHub Release, signing mutation, store publication or destructive branch cleanup was performed.

### Immediate continuation

1. Poll only Job #151563872574 and Android run #49253513673; do not interrupt it.
2. On success, verify the exact-run Simple candidate artifact and manifest/checksum, then record the final run conclusion. On failure, inspect the new exact log before any workflow edit.
3. Keep source SHA fixed until the targeted retry concludes. Continue remaining device/governance/signing gates on the existing canonical branch and PR only.



## Live continuation checkpoint — 2026-12-14 (beta criteria + exact-SHA verification)

**Repository:** `mobinpda-lab/YadNegar`  
**Canonical branch:** `canonical-development`  
**Checkpoint source SHA (before this documentation-only commit):** `4f1e2bc8ff9805a2522250125f8e8dba028770ad`  
**Sole integration PR:** #339 → `main` (OPEN / DRAFT / UNMERGED; label `orchestrator:hold`)  
**Beta exit criteria:** Issue #1448 — https://github.com/mobinpda-lab/YadNegar/issues/1448

### Exact-SHA automated validation

All three workflow runs below completed successfully on the exact same source SHA `4f1e2bc8ff9805a2522250125f8e8dba028770ad`:

- CI run #49263805481: SUCCESS. Full quality **415 tests passed**; Simple quality **38 tests passed**. Quality evidence artifact #16738168734.
- UI Evidence run #49263805534: SUCCESS. **22 UI evidence tests passed**; screenshot artifact #16739233943.
- Android Build run #49263805442: SUCCESS. Full and Simple debug APKs and release-mode candidates built; manifest/checksum verification passed. Debug APK artifact #16740450796; release candidates artifact #16738259506; Simple APK candidate artifact #16739552208.
- Android smoke/recovery job #151569491151: SUCCESS. Logs explicitly report startup, recovery, staging cleanup, Simple install/launch and Full/Simple data isolation as passed. Emulator evidence artifact #16740845321; machine-readable smoke result artifact #16739313534.
- Release readiness job #151571877134: SUCCESS as a verification/gate artifact. It explicitly records production signing blocked; this is not release authorization.
- Release approval job #151572241359: SUCCESS as a gate-artifact generation step only. Its evidence explicitly says `approval_state=blocked-production-signing`; no approval mutation or release was performed.

### Candidate identity and signing

Exact-run readiness manifest artifact #16738589623 was downloaded and inspected:

- Source SHA: `4f1e2bc8ff9805a2522250125f8e8dba028770ad`
- Version: `0.1.0+1`
- Full application ID: `com.mobinpda.lab.yadnegar`
- Simple application ID: `com.mobinpda.lab.yadnegar.simple`
- Full APK SHA-256: `2df0a3a503cc92a432ca1af69f79c20b17f845452c9f4a9fde6cb4f44023b967`
- Simple APK SHA-256: `b700fc3f97d4ae8c0cc5ba4a54631fc92c521f1d5929620d1b78a5ddf69a9d3c`
- Candidate, side-by-side install, Simple data isolation and emulator smoke/recovery: VERIFIED.
- Signing: `debug-key-release-mode-not-production-signed`.
- Release status: `candidate-ready-production-release-blocked`.

The owner has explicitly deferred production signing because YadNegar is for personal use. Debug-signed APKs are acceptable for private beta testing; they must not be described as production-signed. Production signing, public/store publication, tag and GitHub Release are not beta-exit requirements unless the owner changes this decision.

### Beta exit criteria

Issue #1448 now defines the required exit criteria: same-SHA CI/UI/Android success; physical-device acceptance of core workflows, notifications and persistence; medication event correctness; backup/restore safety; RTL and accessibility review; at least seven days of real/pilot use; no unresolved critical defects; security and owner acceptance. Automated emulator evidence does not satisfy the physical-device or seven-day usage criteria.

### Remaining blockers / honest status

- Automated validation for `4f1e2bc8ff9805a2522250125f8e8dba028770ad`: PASS.
- Product beta: **NOT EXITED**. Physical-device tests, owner UX/accessibility review, backup/restore acceptance, and seven-day usage evidence remain unverified/open.
- Issue #1401 approved physical-beta feedback remains the acceptance source for subject deletion/type selection, medication timing/colors/history cards, project-management relocation and scroll-driven bottom navigation.
- Repository branch protection was read from GitHub and reports `protected=false`; required checks/administrative governance are not enforced on this branch at present. Do not bypass or silently weaken this governance gap.
- PR #339 remains OPEN / DRAFT / UNMERGED / hold. No merge, tag, GitHub Release, production publication, signing mutation or destructive cleanup was performed.

### Next action

Continue the Full-app beta acceptance on the existing canonical branch and PR only. Prioritize physical-device validation and backup/restore; do not equate emulator smoke with device acceptance. Avoid additional commits until the newly triggered exact-head workflows for this checkpoint commit complete. Preserve D-035 and D-039–D-050, D-047 first-consumption flow, append-only medication history, independent `scheduledAt` / `actualTakenAt` / `reminderAt`, encrypted backup/restore and Full/Simple isolation.


## Exact-head verification completed — 2026-12-14 — `463fa684649f8569a758a7efd93ea3219923d95d`

**Canonical branch:** `canonical-development`  
**Sole integration PR:** #339 → `main` (OPEN / DRAFT / UNMERGED; `orchestrator:hold`)  
**Beta criteria:** Issue #1448 — NOT EXITED.

### Exact-SHA workflow results

All three required workflow runs completed successfully on the same exact HEAD `463fa684649f8569a758a7efd93ea3219923d95d`:

- CI run #49282858240: SUCCESS — Full quality **415 tests passed**; Simple quality **38 tests passed**.
- UI Evidence run #49282858348: SUCCESS — **22 UI evidence tests passed**.
- Android Build run #49282858365: SUCCESS — Full and Simple APK candidates built; all reported jobs completed successfully:
  - Android build and Simple APK jobs: SUCCESS.
  - Android smoke/recovery job #151637841662: SUCCESS; final assertions report startup, recovery, staging cleanup, Simple install/launch and Full/Simple data isolation passed.
  - Release-readiness job #151640294175: SUCCESS as candidate-verification artifact only.
  - Release-draft job #151640446808: SUCCESS as draft-artifact generation only.
  - Release-approval job #151640581284: SUCCESS as gate-artifact generation only; evidence explicitly records `approval_state=blocked-production-signing`. No approval mutation or publication occurred.

The smoke log contains transient emulator/ADB and graphics-buffer errors during the run; the script completed its recovery/retry path and the final machine-readable smoke assertions passed. This is emulator evidence, not physical-device acceptance.

### Exact-run artifacts

All artifacts below belong to Android Build run #49282858365 and exact source SHA above:

- Debug APK bundle: artifact #16749199933.
- Release-mode candidate bundle (not production-signed): artifact #16750671857.
- Simple APK candidate: artifact #16750441391.
- Smoke/recovery evidence: artifact #16751381449.
- Machine-readable smoke result: artifact #16751256564.
- Release readiness: artifact #16748913803.
- Release draft: artifact #16749873464.
- Release approval gate evidence: artifact #16749083861.

Artifacts were listed from the exact workflow run; APK SHA-256 values were not independently re-extracted in this checkpoint and are therefore not restated here. Signing remains `debug-key-release-mode-not-production-signed`; candidate readiness is not release authorization.

### Current governance and remaining acceptance

- Branch HEAD at verification: `463fa684649f8569a758a7efd93ea3219923d95d`.
- Branch protection API reports `protected=false`; required checks are not enforced by branch protection. This governance gap remains open.
- PR #339 is still OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge, tag, GitHub Release or public publication was performed.
- Issue #1401 remains OPEN. Its approved product feedback remains the source for physical-device acceptance of subject cascade deletion, type selection, medication title synchronization and adherence display, canary-yellow early state, individual medication-history cards, project-management relocation and scroll-direction bottom navigation.
- Issue #1448 remains OPEN. Physical-device acceptance, owner UX/accessibility review, backup/restore safety, notification/restart behavior, and at least seven days of real/pilot use remain unverified.
- Emulator/CI success does not close those acceptance items. Production signing remains deferred per D-051 and is not a reason to stop private-beta testing.

### Next execution order

1. Keep the source code and PR path unchanged until a fresh defect audit identifies a concrete unmet acceptance requirement.
2. Prioritize the open Issue #1401 requirements against current implementation/tests, then fix only verified gaps in one coherent change set; preserve Full/Simple isolation and existing medication semantics.
3. Continue physical-device and backup/restore acceptance; never use real user data for destructive tests.
4. Preserve PR #339 as OPEN / DRAFT / UNMERGED / hold until the applicable acceptance and governance gates are satisfied.
5. Do not describe this build as production-signed or the product as beta-complete.


## Continuation checkpoint — 2026-12-14 — exact-head build and private-beta APK handoff

**Canonical branch:** `canonical-development`  
**Exact source SHA:** `86c8b2b01e7144ae254f0d441a395700b53466d7`  
**Official integration PR:** #339 → `main` (OPEN / DRAFT / UNMERGED; `orchestrator:hold`)  
**Beta exit:** Issue #1448 remains OPEN / NOT EXITED.

### Exact-SHA workflow verification

All required workflows completed successfully on the exact source SHA above:

- CI run #49294904597: SUCCESS — jobs `quality` and `simple-quality`.
- UI Evidence run #49294904648: SUCCESS — `screenshots` job.
- Android Build run #49294904567: SUCCESS — `android-build`, `simple-apk`, `android-smoke-recovery`, `release-readiness`, `release-draft`, and `release-approval` all completed SUCCESS.
- Smoke/recovery artifact #16756700399 and machine-readable result #16756550552 were uploaded. Emulator smoke/recovery passed; this is not physical-device acceptance.
- Readiness artifact #16756288358 was inspected. It identifies source SHA `86c8b2b01e7144ae254f0d441a395700b53466d7`, version `0.1.0+1`, Full application ID `com.mobinpda.lab.yadnegar`, Simple application ID `com.mobinpda.lab.yadnegar.simple`, candidate verified, side-by-side install verified, Simple data isolation verified, smoke recovery verified, and production signing blocked.
- Release draft artifact #16756485791 is proposal-only. No tag, GitHub Release, merge, signing mutation or publication was performed.

### Private-beta APK handoff

Debug APK bundle artifact #16754891649 was downloaded and inspected. It contains:
- `app-full-debug.apk` — SHA-256 `243dcba7074a63f848f2823452f6c0cfff757ed324a0f08580bfa4a2d7900433`
- `app-simple-debug.apk` — SHA-256 `b5c2cf1ba42126d06b9acd9429cf3185070cc1a1993563470634d7692e6ada2a`

Both files are structurally valid Android APK packages. They are Debug-signed private-beta builds, not production-signed. Exact-run artifact link: https://github.com/mobinpda-lab/YadNegar/actions/runs/49294904567/artifacts/16754891649

The release-readiness APK hashes are not the hashes of this Debug bundle; do not conflate release-mode candidates with the installable Debug APKs.

### Root-cause / change decision

No new reproducible source-code failure was established by this run: all exact-SHA automated quality, UI, Android build, emulator smoke/recovery and release-gate jobs passed. Therefore no application source changes were made merely to create activity or duplicate already-passing work. Existing approved product decisions, medication timing semantics, append-only history, Full/Simple isolation and user data protections remain unchanged.

### Remaining acceptance and governance blockers

- Physical-device owner testing remains unverified: create/edit/search/delete, cascade deletion, medication confirmation/history, notifications, restart persistence and real-device navigation.
- Backup/restore safety acceptance remains open; use safe test data only.
- Owner UX/RTL/accessibility review and at least seven days of real/pilot use remain open.
- Repository branch protection / required-check governance was previously observed as disabled; recheck and resolve through authorized repository administration before any integration.
- PR #339 remains OPEN / DRAFT / UNMERGED / hold.
- Production signing remains deferred per D-051 and is not a private-beta blocker.

### Next execution order

1. Deliver the verified Full and Simple Debug APKs for private device testing; make no production-signing claims.
2. Capture the owner's physical-device acceptance results against Issue #1448 and the approved requirements in Issue #1401.
3. Fix only concrete reproduced defects in one coherent change set, then rerun CI, UI Evidence and Android Build on the same exact SHA.
4. Keep PR #339 on hold until all required acceptance and governance gates are satisfied. Do not interrupt active workflows or make overlapping commits.


## Continuation checkpoint — 2026-12-14 — all exact-SHA workflows completed

**Canonical branch HEAD:** `8915c8540fec6bff72acb6e3c7cdbc8739202d52`  
**Official integration PR:** #339 → `main` (OPEN / DRAFT / UNMERGED; label `orchestrator:hold`)  
**Beta exit:** Issue #1448 remains OPEN / NOT EXITED.

### Workflow results on exact source SHA

All three required workflows completed successfully on SHA `8915c8540fec6bff72acb6e3c7cdbc8739202d52`:

- CI run #49297581442: SUCCESS — `quality` and `simple-quality`.
- UI Evidence run #49297581387: SUCCESS — `screenshots`.
- Android Build run #49297581384: SUCCESS — `android-build`, `simple-apk`, `android-smoke-recovery`, `release-readiness`, `release-draft`, and `release-approval`.
- No workflow was cancelled or interrupted. No source code changes were made by this checkpoint update.

### Verified install candidates

Artifacts from Android Build run #49297581384 were downloaded and inspected:

- Release readiness artifact #16759191110 reports source SHA `8915c8540fec6bff72acb6e3c7cdbc8739202d52`, version `0.1.0+1`, Full ID `com.mobinpda.lab.yadnegar`, Simple ID `com.mobinpda.lab.yadnegar.simple`, candidate/side-by-side install/Simple data isolation/smoke recovery verified, production signing blocked.
- APK bundle artifact #16759770226 contains:
  - Full: `app-full-release.apk`, 57,241,231 bytes, SHA-256 `93c9c287699c81c9a26de666bf167eba0f6dce48bb96bf3be1e667d485620300`.
  - Simple: `app-simple-release.apk`, 48,272,159 bytes, SHA-256 `0d3e43db770a5ccbc581d3abc7a0902edfabf5c2eabae68ab622bfd56f41d4c7`.
- Both extracted APK files were independently SHA-256 checked against the readiness manifest and the artifact's SHA256SUMS; both matched exactly.
- These are Release-mode candidates signed with the Debug key, **not production-signed**. They are suitable for private testing only.
- Emulator smoke/recovery passed; physical-device acceptance remains open.

### Current acceptance and governance status

Issue #1401 remains OPEN and continues to hold approved owner acceptance requirements, including atomic cascade deletion, type selection, medication title binding, elapsed-time color, planned-vs-actual medication display, canary-yellow early status, separate history cards, project-management relocation, and scroll-direction-driven bottom navigation. Green CI/UI/Android workflows do not by themselves prove these behaviors were accepted on a physical device.

Issue #1448 remains OPEN / NOT EXITED. Still unverified:
- Physical-device CRUD/search/delete and cascade integrity.
- Medication confirmation/history/timing behavior and notifications.
- Real-device persistence/restart.
- Backup/restore safety on disposable test data.
- Owner RTL/accessibility/theme/narrow-screen review.
- At least seven days of real/pilot use and owner approval.

Branch protection was previously observed as disabled; the current integration could not read the protection endpoint due API permission limits. Treat branch-protection state as **unverified**, not fixed or enabled. Do not weaken checks or bypass governance.

### Integration / release decision

PR #339 is confirmed OPEN / DRAFT / UNMERGED on this SHA with `orchestrator:hold`. No merge, tag, GitHub Release, prerelease, production signing or publication was performed. Although broad development authorization exists, the issue #1401 acceptance instructions and beta exit criteria still require owner/device acceptance before integration or release. D-051 continues to defer production signing.

### Next action

Use the verified Full APK for the owner's physical-device acceptance; use Simple only for side-by-side isolation checks. Record concrete failures against Issue #1401, fix reproduced root causes in one coherent source change, then require CI, UI Evidence and Android Build to pass on that exact new SHA before updating the beta status.


## Live continuation — 2026-12-14 — medication timeline & form redesign audit

- Canonical HEAD at audit: `e07d28f59b5398562e66f8ad458ffb0b576b90e1`; code parent: `8915c8540fec6bff72acb6e3c7cdbc8739202d52`.
- Exact-head CI #49313098720, UI Evidence #49313098836 and Android Build #49313098772 all completed SUCCESS. All jobs/steps were checked; no in-progress run was found for this HEAD.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. Branch protection endpoint reports `protected=false`. Issue #1401 and #1448 remain OPEN; beta exit is not complete.
- Confirmed defects: medication consumption history is rendered inside the active medication follow-up card; each embedded record has no independent edit action; date/time and schedule/reminder controls in the shared follow-up editor are fragmented and visually inconsistent; first-consumption timestamp is sampled when the confirmation sheet opens rather than at final confirmation if the user waits.
- Owner-approved D-052: each medication consumption must appear as an independent timeline event and be individually editable; preserve stable IDs, other events and active reminder; capture first actual-consumption time once at final confirmation; redesign forms using Microsoft To Do's clarity and structure, with harmonious semantic color variety and compatible Arvin visual references only. No Simple scope or product identity transfer.
- D-052 recorded in `docs/DECISION_LOG.md`; full audit and execution handoff in `docs/YADNEGAR_COMPLETION_CHECKPOINT.md` section 65.
- Source implementation and regression tests are still pending. Do not claim D-052 implemented or verified. Next: atomic single-event update on existing Timeline source of truth, independent timeline presentation/editor, exact timestamp capture, shared-form redesign, then same-SHA CI/UI/Android.
- No source files changed, no active workflow interrupted, no merge/release performed. PR hold remains.


## Live continuation — 2026-12-14 — medication consumption timeline correction

- Source candidate: `canonical-development`; a single atomic change set moves medication consumption history to independent sibling cards, adds stable-ID per-record actual-time editing, and captures the first actual-consumption timestamp at final confirmation unless the user explicitly chose a date/time.
- Existing TimelineItem / MedicationConsumptionRecord persistence remains the only source of truth. Planned time, actual time, reminder schedule and sibling records are kept separate. No schema change and no Simple-app change.
- Application regression coverage added for editing one record while preserving sibling history and the active reminder.
- This is an implementation candidate only until exact-SHA CI, UI Evidence and Android Build all pass. Physical-device acceptance remains required by Issue #1448.


## Live continuation — 2026-12-14 — code SHA `6ca5404cd82c4ef0af3dd5ddbfb34b6d37eb3524`

- D-052 medication-history timeline correction is implemented on this exact code SHA: each medication consumption is a sibling timeline event, independently editable, and sorted chronologically with follow-ups.
- Exact-SHA CI #49404665195 and UI Evidence #49404665445 passed.
- Android Build #49404665244 attempt 2: Full/Simple APK builds and emulator side-by-side/recovery smoke passed. The dependent `release-readiness` job was still queued at checkpoint time, so the workflow is not yet fully complete.
- The previous Android attempt was cancelled by GitHub; it was retried without changing the source SHA. No active test was cancelled by this continuation.
- The Microsoft To Do-inspired shared form-layout redesign (paired date/time controls and consistently grouped reminder/scheduled-time sections) remains pending. Physical-device acceptance and beta exit remain open; PR #339 stays OPEN/DRAFT/UNMERGED/hold.


## Live continuation checkpoint — 2026-12-15 — reconciled after section 68

- Current canonical route: `mobinpda-lab/YadNegar` / `canonical-development` / PR #339 → `main`.
- PR head before this state-document sync: `bdca4ad517ee03f70b4a05f3d0f2dcf96aed05e1`.
- Current source/test SHA: `6ca5404cd82c4ef0af3dd5ddbfb34b6d37eb3524`. Git compare confirms that the two commits after this source SHA changed documentation only; no product source or tests changed.
- Latest exact-PR-head validation on the unchanged source/test content: CI #49409246049 SUCCESS (Full and Simple), UI Evidence #49409246107 SUCCESS, Android Build #49409246008 SUCCESS (all six jobs, including APK verification, emulator install/recovery and readiness evidence). All completed; no active runs from this set.
- Medication timeline D-052 implementation is present and validated by the above exact-head workflows. Every consumption appears as an independently editable chronological event, backed by existing TimelineItem / MedicationConsumptionRecord. No parallel data layer and no Simple source change.
- **Still pending:** D-052 shared form redesign; remaining physical-device acceptance and UX feedback in #1401; real notification/restart, backup/restore, owner review and seven-day personal-use acceptance in #1448.
- Per #1448, debug APK is acceptable for private personal beta; production signing, tag and GitHub Release are deferred and are not beta-exit prerequisites.
- PR #339 remains OPEN / DRAFT / UNMERGED. No merge or public release. The owner's broad authorization does not waive data-integrity, test, physical-device or acceptance gates.
- Detailed current status and anti-duplication rules are in section 68 of `docs/YADNEGAR_COMPLETION_CHECKPOINT.md`.


## Continuation checkpoint — 2026-12-15 — editor widget-key root fix validated

- Canonical branch: `canonical-development`; code HEAD at validation: `8c8ae6dd7955de443c52fabb583ba616158ea680`.
- PR #339 → `main`: OPEN / DRAFT / UNMERGED. No merge, tag, GitHub Release or public publication.
- The shared editor/form integration was previously recorded at `06886b6145546c1d0f61a6f124a6846a32217d04`. Its CI/UI runs exposed duplicate Widget-key failures.
- Root cause was a parent key being forwarded again to an internal child in `lib/features/timeline/presentation/timeline_editor_fields.dart`. Fix commit `8c8ae6dd7955de443c52fabb583ba616158ea680` removes only the duplicate child key forwarding; the outer widget identity is retained. Tests/assertions were not weakened.
- Exact-SHA validation on `8c8ae6dd7955de443c52fabb583ba616158ea680`: CI #49483555922 SUCCESS (Full and Simple); UI Evidence #49483555925 SUCCESS; Android Build #49483555972 SUCCESS. Android jobs verified: android-build, simple-apk, android-smoke-recovery, release-readiness, release-draft and release-approval.
- These are automated CI/UI/emulator and build-evidence results. Physical-device acceptance, real notification behavior, backup/restore owner acceptance and final UX review remain pending; release remains NO-GO until required acceptance gates close.
- No active workflow from this exact-SHA validation set remains. Do not cancel any later active runs. Keep PR #339 open/draft/unmerged until acceptance requirements are satisfied.

## Continuation — 2026-12-15 — current PR-head workflows reconciled

- Live canonical branch and PR #339 HEAD: 7d42d7102fd18f404695dc2e7ea57e572f6320ea (documentation-only after code SHA 8c8ae6dd7955de443c52fabb583ba616158ea680).
- Exact PR-head CI #49486938378, UI Evidence #49486938348 and Android Build #49486938361 all completed SUCCESS. CI Full/Simple jobs, UI screenshot job, and all Android jobs (Full/Simple APK, artifact verification, emulator install/recovery, readiness and release evidence) passed.
- Latest 100-run Actions inventory: zero active/queued runs. No active test was cancelled.
- Shared Full form refactor (06886b6145546c1d0f61a6f124a6846a32217d04) and duplicate Widget-key root fix (8c8ae6dd7955de443c52fabb583ba616158ea680) are included in the tested source history. Dedicated shared-field tests exist. Do not recreate a parallel editor/form.
- Remaining gates: physical-device acceptance, real notification/restart, safe backup/restore, owner UX/RTL/accessibility review and seven-day personal-use evidence in Issues #1401/#1448.
- PR #339 remains OPEN / DRAFT / UNMERGED with orchestrator:hold; no merge, tag, GitHub Release or public release. Production signing remains deferred and is not required for private beta exit.
- No source change was justified by the current automated results. Next change only for a reproduced defect or a specific open acceptance gate.

**Status: AUTOMATED GATES PASS ON CURRENT PR HEAD / PHYSICAL DEVICE AND OWNER ACCEPTANCE OPEN / RELEASE NO-GO.**

## تصمیم قطعی D-053 — سه روش برنامه‌ریزی مصرف دارو — 2026-12-15

- تصمیم مالک در Issue #1460 ثبت شد و در docs/DECISION_LOG.md با شناسه D-053 درج می‌شود.
- سه روش: (۱) ساعت‌های مشخص روزانه با یک/چند ساعت دقیق قابل‌تنظیم و بدون جابه‌جایی ساعات بعدی؛ (۲) فاصله زمانی ثابت از اولین مصرف واقعی که anchor آن بعد از اولین تأیید «مصرف کردم» ثابت می‌ماند؛ (۳) فاصله زمانی شناور که هر مصرف واقعی جدید anchor نوبت بعدی می‌شود.
- زمان ایجاد یادآور، زمان اولین مصرف نیست. زمان‌های scheduledAt، actualTakenAt، reminderAt و تاریخچه planned/actual مستقل و محفوظ می‌مانند.
- مسیر ایجاد همان «موضوع جدید ← یادآور دارو» است؛ دکمه مستقل Home ممنوع. انتخاب روش باید در create و edit قابل دسترس باشد.
- ممیزی روی SHA 67b8e60: enum دامنه فقط fixedInterval و dailyTimes دارد؛ medicationDueAfter در fixedInterval برابر anchor + interval است، اما use case ثبت مصرف آن را با takenAt فراخوانی می‌کند؛ بنابراین رفتار فعلی fixedInterval عملاً شناور است و «فاصله از اولین مصرف» هنوز پیاده نشده. فرم ایجاد از مسیر فعلی فقط فاصله ساعت را می‌گیرد و انتخاب روش ندارد؛ فرم ویرایش فقط دو روش فعلی را نشان می‌دهد. مدل فعلی medicationInterval، medicationScheduleMode، medicationDailyTimesMinutes، actualTakenAt و تاریخچه مصرف را دارد.
- این ممیزی فقط روی SHA 67b8e60da93f934587275896a3ace12664e2a7dc انجام شده؛ پیش از هر تغییر سورس باید HEAD و Actions مجدداً بررسی و فایل‌ها روی HEAD تازه بازخوانی شوند.
- وضعیت: تصمیم محصول APPROVED؛ پیاده‌سازی سه‌حالته، تست‌های اختصاصی، serialization/backup/restore و اعتبارسنجی اعلان هنوز اثبات نشده‌اند. هیچ PASS فنی از این تصمیم استنتاج نشود.
- تنها مسیر توسعه canonical-development / PR #339؛ حفظ Full/Simple isolation، داده‌های قبلی، single Timeline source of truth و scheduler canonical.
- پیش از هر commit جدید Actions بررسی شود؛ هیچ run فعالی cancel نشود. PR #339 همچنان OPEN / DRAFT / UNMERGED / orchestrator:hold بماند تا گیت‌های مستقل پذیرش بسته شوند.


## ادامه زنده — 2026-12-15 — تکمیل Android و ممیزی مجدد D-053

- HEAD شاخه `canonical-development` و PR #339: `a78896e1616cfad37330236cc7fcc65e64d96387`.
- CI run `49550059516`: SUCCESS؛ هر دو Job Full و Simple موفق.
- UI Evidence run `49550059518`: SUCCESS.
- Android Build run `49550059510`: SUCCESS؛ هر شش Job، شامل ساخت APK، candidateها، emulator smoke/recovery، readiness و release evidence موفق شدند. هشت Artifact برای همین SHA ثبت شد.
- هیچ Workflow فعال یا queued باقی نمانده و هیچ آزمایشی لغو نشده است.
- PR #339 همچنان OPEN / DRAFT / UNMERGED و دارای `orchestrator:hold` است.
- ممیزی D-053 روی HEAD جاری: enum هنوز دوحالته است؛ `fixedInterval` فعلی در عمل شناور است چون موعد بعدی از `takenAt` هر مصرف محاسبه می‌شود؛ فرم ایجاد و QuickCapture فقط interval می‌گیرند؛ فرم ویرایش فقط دو گزینه دارد؛ schema هنوز v14 است.
- موضوع ریشه تنظیمات دارو را نگه می‌دارد؛ رکورد فعال فرزند تاریخچه و برنامه جاری را نگه می‌دارد. anchor ثابت باید روی رکورد فعال ذخیره و در همه مسیرهای بازسازی/ویرایش/backup/restore حفظ شود.
- جدایی Scheduler از منطق موعد درست است: Scheduler فقط `reminderAt` را زمان‌بندی می‌کند.
- یافته‌ها در Issue #1460، comment شماره `7737063211` ثبت شده‌اند.
- D-053 هنوز پیاده‌سازی و تأیید فنی نشده است. سبز بودن آزمایش‌های این SHA به معنی تکمیل D-053 نیست.
- گام بعدی: ممیزی تمام سازنده‌ها و مسیرهای بازسازی مدل، طراحی migration سازگار با legacy، anchor مستقل، تکمیل فرم ایجاد/ویرایش و آزمون‌های persistence و restore. سپس CI/UI/Android روی یک SHA واحد.
- پذیرش گوشی واقعی، اعلان/restart، Backup/Restore عملی و تأیید UX مالک باز هستند. هیچ merge یا انتشار عمومی انجام نشود.

**وضعیت: AUTOMATED GATES PASS / D-053 IMPLEMENTATION OPEN / PHYSICAL DEVICE & OWNER ACCEPTANCE OPEN / PR #339 HOLD.**


## ادامه ممیزی و اجرای Workflowها — 2026-12-15

- HEAD فعلی شاخه `canonical-development`: `515e7ba796c0cfef08cad3be76557595cddbe927`؛ این commit مستندات است و سورس/تست تغییر نکرده.
- CI `49554761567`: موفق؛ jobهای quality و simple-quality.
- UI Evidence `49554761751`: موفق.
- Android Build `49554761807`: موفق؛ هر شش job ساخت، smoke/recovery، readiness، release draft و approval موفق. هشت Artifact غیرمنقضی موجود است.
- هیچ Workflow فعال/queued وجود ندارد و هیچ run لغو نشده است.
- PR #339 همچنان OPEN / DRAFT / UNMERGED با `orchestrator:hold`.
- ریشه نقص فرم ایجاد دارو تأیید شد: فرم Home فقط interval را می‌گیرد و `QuickCapture.capture` نیز mode و ساعت‌های روزانه را نمی‌پذیرد و interval مثبت را اجباری می‌کند. بنابراین فقط اصلاح UI کافی نیست.
- مسیرهای بازسازی مدل در EditTimelineItem، RecordMedicationConsumption و JSON باید anchor را حفظ کنند. Detail هنگام تغییر برنامه اکنون از ساعت جاری استفاده می‌کند؛ این نباید به‌عنوان اولین مصرف واقعی ثبت شود.
- قرارداد D-053 در Issue #1460 comment `7738534794` ثبت شد.
- سورس/تست در این ممیزی تغییر نکرده؛ D-053 همچنان پیاده‌سازی‌نشده و تأییدنشده است.
- مرحله بعد: پیاده‌سازی یکپارچه domain/application/UI/serialization/migration و تست‌ها در یک تغییر کنترل‌شده؛ پس از commit، تمام runها روی SHA دقیق بررسی شوند. تا قبل از گیت‌های دستگاه واقعی و تأیید مالک، PR merge/release نشود.

**وضعیت: AUTOMATED GATES PASS ON 515e7ba / D-053 ROOT CAUSE CONFIRMED / IMPLEMENTATION OPEN / PR #339 HOLD.**

## Live continuation — 2026-12-15 — Android validation completed; D-053 remains open

- Canonical HEAD: `c20b7f94a9b1c4eb82ee43a0ee4d85902cb330ff` on `canonical-development`; source/test baseline: `a78896e1616cfad37330236cc7fcc65e64d96387`. The current head commit changes documentation only.
- CI `49565104896`, UI Evidence `49565104920`, and Android Build `49565104847` all completed SUCCESS on the exact same SHA `c20b7f94a9b1c4eb82ee43a0ee4d85902cb330ff`.
- Android Build completed all six jobs: Full/Simple APKs and release candidates, emulator install/recovery smoke, release readiness, release draft, and approval/rollback evidence. Eight artifacts were available and unexpired at audit time.
- No active run from this exact validation set remains; no workflow was cancelled.
- D-053 approved product decision: three schedule modes (daily wall-clock times; fixed cadence from first actual consumption; floating interval from latest actual consumption). Implementation remains NOT IMPLEMENTED / NOT VERIFIED.
- Confirmed current blockers: domain enum still has legacy `fixedInterval` + `dailyTimes`; create dialog/QuickCapture only carry interval; edit UI only has two modes; no independent persisted anchor; schema v14. Existing history edits and TimelineItem reconstruction paths must preserve the new anchor.
- Next change must be one atomic canonical Timeline implementation with schema migration, create/edit forms, anchor semantics, legacy compatibility, and regression/backup/restore coverage. No parallel medication store, repository, scheduler or Home entry point.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag or public release. Physical-device, real-notification/restart, practical backup/restore and owner UX/accessibility gates remain open.

## Live status — 2026-12-15 — validation on `33564f82dc5d671efdf5781d8d82fd3d2bde74d2`

- CI `49571942159`: SUCCESS; UI Evidence `49571942286`: SUCCESS; Android Build `49571942323`: SUCCESS. All three are on the same SHA. Android: six successful jobs, eight available non-expired artifacts at audit time.
- No active run from this validation set remains; no workflow was cancelled.
- D-053 remains NOT IMPLEMENTED / NOT VERIFIED. The next code change must be atomic across the canonical Timeline model, application boundary, create/edit UI, anchor schema migration, reconstruction/copy paths, and regression/backup/restore tests. Keep legacy fixedInterval floating.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD. No merge or public release.


## Live state update — 2026-12-15 — exact SHA 35d94caa

- Canonical branch `canonical-development` and PR #339 head: `35d94caaabb9503aace2c824be41ec3b277ccfa2`.
- Exact-head CI `49585405119`, UI Evidence `49585405099`, and Android Build `49585405143` all COMPLETED / SUCCESS. All reported jobs and steps succeeded.
- Ten artifacts (1 CI, 1 UI, 8 Android) were available and unexpired at audit time.
- No run from this validation set remains active; no run was cancelled.
- D-053 is still NOT IMPLEMENTED / NOT VERIFIED. No source/test changes in this continuation.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD. Physical-device and owner acceptance remain open; no merge or public release.

## Live state update — 2026-12-15 — D-053 implementation, code HEAD `b26ce025bbda43005bb04b239343f132ebebcecd`

- D-053 is now implemented across the canonical Timeline model, consumption recording, QuickCapture, create/edit UI, JSON Schema v15, reconstruction paths, and backup/restore. The exact diff from prior checkpoint SHA `49b53a33d8e8aec199ac4441b8ed28352daeaeeb` contains 23 files.
- Three schedule modes are supported: fixed from first actual consumption, floating from latest actual consumption, and daily wall-clock times. Legacy `fixedInterval` remains floating from latest actual consumption.
- First-consumption anchor is persisted separately and never inferred from subject creation or notification time. `scheduledAt`, `actualTakenAt`, and `reminderAt` remain distinct.
- New explicit modes respect the persisted next planned time after schedule edits; legacy fixedInterval retains its historical derivation from latest actual consumption.
- CI `49608554668`: SUCCESS on exact code SHA; Analyze clean, 427 Full tests passed, zero failures, Simple quality passed. UI Evidence `49608554699`: SUCCESS on exact code SHA.
- Android Build `49608554692` was PENDING at this update. Previous Android run `49606923997` on SHA `108bee8e` completed all jobs successfully, including APK/release-candidate builds, emulator side-by-side install/recovery, readiness, release draft and approval evidence; this is not represented as a result for b26.
- CI/UI/Android workflows use `cancel-in-progress: false`. No active workflow was cancelled; one older pending Android run was superseded by a newer pending run.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag or public release. Physical-device, real-notification/restart, practical device backup/restore and owner UX/accessibility acceptance gates remain open.

## Android exact-head run — 2026-12-15

- Android Build run `49608554692` is IN_PROGRESS on code SHA `b26ce025bbda43005bb04b239343f132ebebcecd`.
- Jobs `android-build` and `simple-apk` are running; last observed step on both was Debug APK build. No final Android/recovery/readiness result is claimed yet.
- Do not cancel or supersede this active run. CI (427 tests, zero failures) and UI Evidence are already successful on the same code SHA.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no merge, tag or release.

## Live state — 2026-12-15 — exact-head validation complete

- Current PR head before this documentation update: `aa306582daccea0e8d90a8e62eb484b89b268d8b`. The diff from code SHA `b26ce025bbda43005bb04b239343f132ebebcecd` contains only two documentation commits and three documentation files; no source or tests changed.
- CI run `49611544820`: SUCCESS; Flutter Analyze clean; 427 Full tests passed; Simple quality passed.
- UI Evidence run `49611544846`: SUCCESS.
- Android Build run `49611544841`: SUCCESS; all six jobs passed, including side-by-side install/recovery, readiness, release draft, and approval evidence. Eight non-expired artifacts were present at audit time.
- Smoke assertions passed: startup, recovery, storage marker preservation, staging cleanup, Simple install/launch, and data isolation. Emulator emitted SwiftShader/ColorBuffer shutdown noise after assertions; the smoke job itself completed successfully.
- Release readiness is explicitly blocked for production signing: candidates are release-mode but debug-key-signed. Issue #185 remains open; four GitHub signing secrets must be provisioned securely by the repository owner. No signing credentials belong in chat or repository.
- Issue #1460 updated with implementation and exact-head evidence (comment `7745486840`), remains open for physical-device/real-notification/owner acceptance.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. No merge, tag or public release.
- Android workflow has `cancel-in-progress: false`; one older pending run was superseded before any job started; no in-progress run was cancelled. No active/queued runs remained in the last inventory before this docs update.
- Remaining gates: real physical-device acceptance, notification after restart, practical device backup/restore, owner UX/accessibility sign-off, and secure production signing.


## Live continuation checkpoint — 2026-12-15 — exact-head validation complete

**Mission:** YADNEGAR-FULL-COMPLETION-001  
**Canonical branch:** `canonical-development`  
**Integration PR:** #339 → `main`  
**Exact source/test SHA validated:** `83d612c5b371b53bddf2441a575b20f807ccd7d8`

### Exact-head GitHub Actions
All three required workflows completed successfully on the exact SHA above:
- CI [49620494691](https://github.com/mobinpda-lab/YadNegar/actions/runs/49620494691): SUCCESS — Full app 427 tests passed; Simple app 38 tests passed; analysis and dependency/security checks passed.
- UI Evidence [49620494744](https://github.com/mobinpda-lab/YadNegar/actions/runs/49620494744): SUCCESS — UI evidence artifact uploaded.
- Android Build [49620494707](https://github.com/mobinpda-lab/YadNegar/actions/runs/49620494707): SUCCESS — all six jobs passed: full and Simple debug/release-candidate builds, APK verification, emulator smoke/recovery, release readiness, release draft and approval/rollback evidence.

### Android smoke/recovery assertions
Exact-run emulator evidence confirms: full app startup and recovery passed; storage marker preserved; staging cleanup passed; Simple app installed and launched; Simple create/entries/relaunch/persistence/rename/delete assertions passed; app data isolation passed. Smoke result artifact: `16918418253`; evidence artifact: `16919736476`. Emulator SwiftShader/ColorBuffer shutdown diagnostics appeared after successful assertions; the job concluded SUCCESS. This is emulator evidence, not physical-device acceptance.

### Artifacts
- Release candidates: `16918657133` (Full + Simple candidate package).
- Debug APKs: `16916434921`.
- Simple candidate: `16916484765`.
- Release readiness: `16918762697`.
- Release draft: `16917564411`.
- Release approval/rollback package: `16918852641`.
- Smoke result/evidence: `16918418253`, `16919736476`.

### Remaining gates — not waived by green CI
1. Physical-device acceptance, including real notification delivery/cancel/restart and practical encrypted backup/restore/data preservation.
2. Full UX/accessibility/RTL/narrow-screen owner acceptance.
3. Issue #185: secure owner-managed production signing secrets and production-signed artifact verification. Current release candidates are not production-signed.
4. Issue #19: required-check/branch-protection governance.
5. DEF-014: noncanonical branch provenance/content audit.
6. Explicit owner acceptance and separate merge/release authorization.

PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`. No merge, tag, GitHub Release or public publication. Emulator smoke success does not equal physical-device acceptance. Do not cancel any future in-progress Actions; `cancel-in-progress: false` remains required. After this documentation commit, inspect new exact-head Actions and let them finish before claiming docs-head validation.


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
- Issue #1457 approves P1–P4 priorities. A-36 now records IMPLEMENTED — EXACT-SHA AUTOMATED VALIDATION PASSED; DEVICE/OWNER ACCEPTANCE PARTIAL. Exact tested source SHA `665e27b2c6359da1f364305f23b01e556f63339a` passed CI #2281, UI Evidence #1657 and Android Build #1846. Remaining manual/device acceptance is tracked in Checkpoint 107 and the current A-36 row; do not repeat implementation or create parallel model/theme/storage.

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



## UI redesign status — 2026-12-16

D-020 (whole-app TimeJot-inspired design system), D-028/#723 (universal outlined cards), D-029/#724 (Full Home/detail alignment), D-021 (Vazirmatn) and D-052 (Microsoft To Do-inspired subject/follow-up form hierarchy) are complementary binding authorities. A first Full-only form grouping slice landed: follow-up text/status sections in `d1f9765`; subject identity/description sections in `502ca2d`. Exact candidate SHA `502ca2d2a005ef0c6460227c00b2257db7a1e1ad`; CI `49676723391`, UI Evidence `49676723411`, Android Build `49676723378` were pending at the time of this update. No PASS claimed. Simple files untouched. Full UI redesign and owner acceptance remain partial; PR #339 remains OPEN/DRAFT/UNMERGED/HOLD.


## وضعیت زنده — Checkpoint 100 / 2026-12-16

کد/تست دقیق: `abbbe9eaf38a7e81db8348187ccac18ee2a7f6d8`. CI #49683285738، UI Evidence #49683285744 و Android Build #49683285764 همگی SUCCESS؛ Android هر شش Job موفق. UI Evidence شامل ۲۲ تست و ۲۵ تصویر است. Full/Simple APK و Candidateها، شناسه‌ها و برچسب‌های فارسی، نصب هم‌زمان و Smoke/Recovery در Emulator تأیید شدند.

آخرین اصلاح محصولی این SHA، حذف پنل آبی تو‌در‌توی نوبت بعد دارو و حفظ همان اطلاعات در ردیف فشرده داخل کارت خلاصه است. D-054 شرط فاصله دقیق ۱px را لغو کرده است.

ممیزی منبع فعلی در `docs/product/YADNEGAR_UI_AUDIT_2026-12-16.md` ثبت شده است. D-020/A-26 و D-052 هنوز PARTIAL هستند؛ وجود کارت و گروه فرم مشترک به معنی تکمیل یکپارچگی همه صفحه‌ها نیست. پذیرش گوشی واقعی، اعلان واقعی، Backup/Restore عملی، دسترس‌پذیری و تأیید مالک همچنان جداگانه لازم‌اند.

PR #339 باز، Draft، ادغام‌نشده و HOLD باقی می‌ماند؛ هیچ Merge/Tag/Release انجام نشده است. اجرای تست‌های جدید باید پس از بررسی وضعیت زنده و بدون لغو اجراهای فعال انجام شود.


## وضعیت زنده — Checkpoint 101 / ۱۶ دسامبر ۲۰۲۶

قابلیت اولویت P1 تا P4 طبق Issue #1457 وارد مرحله پیاده‌سازی شده است. SHA کد فعلی برای اعتبارسنجی: `5ca452ae8ccefe4a4d9b54e4ea4bfdcc12e33d52`.

مدل دامنه و ذخیره‌سازی JSON v16، مهاجرت امن نسخه‌های قدیمی به P3، جلوگیری از اولویت مستقل برای پیگیری‌ها، حفظ اولویت در ویرایش، انتخاب‌گر فرم ویرایش، توکن‌های Light/Dark، فیلتر و نشانگر کارت صفحه اصلی پیاده‌سازی شده‌اند. تست‌های مهاجرت و رفت‌وبرگشت Backup/Restore و مالکیت فقط روی موضوع اصلی اضافه شده‌اند. Simple تغییر نکرده است.

UI Evidence برای SHA فعلی #49692579647 موفق است. CI #49692579382 و Android Build #49692579354 هنوز Pending هستند؛ تا پایان آن‌ها نتیجه نهایی اعلام نمی‌شود. اجراهای قدیمی‌تر روی SHA `520bdda` نیز هنوز در حال اجرا هستند و لغو نشده‌اند.

باقی‌مانده این قابلیت: انتخاب اولویت در فرم ایجاد موضوع و QuickCapture، نمایش اولویت در جزئیات موضوع، استخراج نشانگر مشترک و تست‌های Widget. PR #339 باز، Draft، ادغام‌نشده و HOLD است.

## Checkpoint 102 — Schema migration regression fixed

CI identified two related compatibility test failures on intermediate SHA `520bdda`: schema v15 was no longer accepted after the v16 bump, and one test still asserted the old current version. Fixed atomically in `7f1eae45c08e5c8cf4bb9752f42707cc134fb77b` by restoring v15 read support and aligning assertions with v16. Latest fix-SHA CI #49693204670 and Android #49693204646 are pending. Older Android build #49692447618 remains in progress; debug builds and metadata verification succeeded, release candidates still building.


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


## Checkpoint 106 — 2026-12-16 — exact-SHA priority-test validation

- Validated source/test SHA: `665e27b2c6359da1f364305f23b01e556f63339a` (test-only theme-settle correction; no production or Simple source changes).
- Exact-SHA results: CI #2281 / `49735240952` SUCCESS (Full + Simple); UI Evidence #1657 / `49735240946` SUCCESS; Android Build #1846 / `49735240986` SUCCESS (both app candidates, emulator side-by-side install/recovery, readiness, draft and approval/rollback evidence).
- The previous dark-theme priority badge test issue is now covered by a passing exact-SHA CI run. No test was removed or weakened.
- Automated validation is green; this is not a production release. Issue #185 production signing, Issue #19 required-check governance, physical-device acceptance, hands-on encrypted backup/restore, owner UX/accessibility, DEF-014 provenance and owner release approval remain open.
- PR #339 stays OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge/tag/release/publication.
- No active workflow was stopped. This update is documentation-only; use the exact source/test SHA above when citing these results.


## Checkpoint 107 — 2026-12-16 — priority acceptance ledger reconciled

- A-36 / Issue #1457 had stale “not yet verified” wording. Updated `docs/ACCEPTANCE_MATRIX.md` to reflect implementation and exact-SHA automated validation, while retaining PARTIAL status for device/owner and remaining edge-case acceptance.
- Validated source/test SHA remains `665e27b2c6359da1f364305f23b01e556f63339a`; CI #2281, UI Evidence #1657 and Android Build #1846 all SUCCESS on that exact SHA.
- A-36 records root-only P1–P4, P3 default/legacy fallback, schema v16 persistence/backup path, create/edit/QuickCapture, Home filter/badge/detail, Light/Dark semantic colors, Full-only scope; Simple untouched.
- Issue #1457 stays open pending focused RTL/narrow-width, independence and backup/restore acceptance plus owner/device sign-off. No source or test changes in this checkpoint.
- Matrix docs commit: `4fcbe754f537aad1993daea03233f7a43d792f7c`. PR #339 remains OPEN/DRAFT/UNMERGED/HOLD. Production signing, ruleset, device and owner acceptance gates remain open; no merge/release.


## Current execution — Checkpoint 110 / 2026-12-16

- Test-only fix SHA: `d41e8c83afd27025211103ded23ce662fca95747`; priority badge Light/Dark test now supplies explicit theme and themeMode. No production code or assertions changed.
- UI Evidence #1658 (`49752771095`) SUCCESS. CI #2282 (`49752771019`) QUEUED. Android Build #1847 (`49752771208`) IN_PROGRESS at Full-app debug APK build. Exact-SHA validation is PENDING until CI and Android terminate.
- Preserve active runs; do not cancel or duplicate them. No tests weakened. PR #339 OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no merge or release.


## Current execution — Checkpoint 111 / 2026-12-16

- Exact validated source/test SHA: `d41e8c83afd27025211103ded23ce662fca95747`.
- UI Evidence #1658, CI #2282 (Simple + Full quality), and Android Build #1847 (all six jobs including recovery smoke and release readiness/draft/approval) are terminal SUCCESS on this exact SHA.
- This replaces Checkpoint 110's pending CI/Android status. No workflow was cancelled or rerun; no tests were removed or weakened. The theme fixture correction is test-only.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. A-36 / Issue #1457 remains PARTIAL pending manual/device/owner edge acceptance. Signing #185, governance #19, device, encrypted backup/restore, owner UX/accessibility, DEF-014 provenance and explicit release authorization remain outstanding. No merge/tag/release.


## Current execution — Checkpoint 112 / 2026-12-16

- Test-only acceptance expansion SHA: `fe805e1fc53ab77a9c4f5c13073c02e09795ee32`.
- Added tests for priority independence from medication schedule edits and child `waitingForResponse` state. Existing JSON/legacy/plain-backup priority tests remain in place. No production source or schema changes.
- UI Evidence #1659 (`49786746525`) SUCCESS. CI #2283 (`49786746142`) IN_PROGRESS (Full + Simple quality). Android Build #1848 (`49786746073`) IN_PROGRESS. Exact-SHA validation remains pending; do not cancel or rerun.
- PR #339 remains OPEN / DRAFT / UNMERGED / HOLD. A-36 / #1457 remains PARTIAL; device acceptance #560, ruleset #19, production signing #185, owner UX and DEF-014 provenance remain outstanding. No merge/release.


## Current execution — Checkpoint 113 / 2026-12-16

- Exact source/test SHA: `fe805e1fc53ab77a9c4f5c13073c02e09795ee32`.
- UI Evidence #1659 and CI #2283 are SUCCESS (Full + Simple quality).
- Android Build #1848 remains IN_PROGRESS: Android build SUCCESS, Simple APK SUCCESS, recovery smoke job still IN_PROGRESS. Do not report Android workflow as passed until its run is terminal.
- Existing recovery smoke run is preserved; no cancel/rerun and no new source/test commit while it is active. Checkpoint update is docs-only with `[skip ci]`.
- PR #339 OPEN / DRAFT / UNMERGED / HOLD. Device/owner, signing #185, ruleset #19, DEF-014 and UX acceptance remain open; no merge/release.


## Current execution — Checkpoint 118 / 2026-12-16

- Candidate source/test SHA: `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`. Docs-only checkpoint commits do not alter this tested code.
- CI #49812315620 SUCCESS: 443 Full tests passed; Simple Quality SUCCESS. UI Evidence #49812315693 SUCCESS.
- Android Build #49812315794: android-build, simple-apk and android-smoke-recovery jobs SUCCESS. Full/Simple debug and release-candidate artifacts verified/uploaded; emulator recovery and data isolation passed. Release Readiness #153483846244 was QUEUED at this update, so Android workflow remains non-terminal.
- Root fixes: preserve fixed-first medication anchor on metadata edits; correctly clear on schedule-mode change; correct three-mode editor summary/validation; use realistic portrait viewport in picker widget test. No test assertions removed or weakened.
- No workflows cancelled and no duplicate run launched. Preserve the exact-SHA Release Readiness job and inspect all dependent jobs before declaring Android fully green.
- PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`. Emulator success does not close physical-device #560. Production signing #185, required-check governance #19, encrypted backup/restore, owner UX/accessibility and beta acceptance #1448, DEF-014 provenance remain open. No merge/tag/release/public distribution.

### Next actions
1. Monitor Android run #49812315794 through terminal completion; inspect Release Readiness and all resulting artifacts.
2. Verify the exact-run release candidate manifests/checksums and confirm production signing remains fail-closed.
3. Arrange real-device acceptance for notification permission revoke/restore, delivery, cancellation, force-stop/relaunch, reboot and backup/restore; emulator smoke is not a substitute.
4. Continue owner UX/accessibility and beta acceptance; keep PR #339 held until all required gates are evidenced.


## Current execution — Checkpoint 120 / 2026-12-16

- Canonical branch HEAD before this docs reconciliation: `b892a4d02cd263aac3ceb3c2055e642b16967b92`; tested application/source/test SHA remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` (31 commits ahead of priority implementation baseline `665e27b2c6359da1f364305f23b01e556f63339a`, zero behind).
- Exact-SHA CI #49812315620 SUCCESS (443 Full tests + Simple Quality); UI Evidence #49812315693 SUCCESS; Android Build #49812315794 SUCCESS, all six jobs terminal SUCCESS.
- A-29 / D-053 medication scheduling and A-36 / Issue #1457 P1–P4 are implemented and automated validation is evidenced on the exact candidate. Acceptance matrix rows were reconciled to that SHA and run set. Both issues remain open only for their stated device/owner and practical backup/notification edge acceptance; do not mark fully accepted.
- No active Actions runs were found at this read. No workflow was cancelled, rerun or newly dispatched.
- Main SHA remains `a0216630646237452e74168b38e60eecd264c0cc`; exact-main CI/Android evidence is still missing. Production signing #185, required-check governance #19, physical device #560, beta/owner acceptance #1448 and DEF-014 remain blockers.
- PR #339 remains OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no merge/tag/release/publication.
- Docs-only reconciliation; no application source/test changes. Continue only after exact-main proof and manual acceptance gates are resolved.


## Checkpoint 121 delta — 2026-12-16

Historical CI #49796484012 failed only because the medication confirmation widget test could not find `jalali-day-8` under its prior test surface dimensions. The later 390×844 portrait/DPR 1 test-surface correction with teardown reset retained all assertions; candidate SHA `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` then passed 443 Full tests plus Simple Quality. UI Evidence and all six Android jobs also passed on that exact SHA. Android Release Readiness is terminal SUCCESS (not queued). Release remains blocked by missing exact-main CI/Android proof, production signing, physical-device and owner acceptance, backup/restore, required-check governance and DEF-014. No active run was present; no workflow cancelled or rerun. Full record: `docs/checkpoints/CHECKPOINT_121_2026-12-16.md`.


## Current execution — Checkpoint 122 / 2026-12-16

- Canonical HEAD: `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79`; source/test candidate: `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`. Compare confirms 20 intervening commits are documentation-only.
- Candidate exact-SHA CI #49812315620: SUCCESS (443 Full + Simple Quality); UI #49812315693: SUCCESS; Android #49812315794: SUCCESS, all six jobs terminal. This validates app code, not exact-current-HEAD workflow runs.
- Main SHA `a0216630646237452e74168b38e60eecd264c0cc`: CI push run #48962603658 SUCCESS, but orchestrator's selector requires workflow_dispatch and reports CI missing; exact-main Android is missing. No dispatch capability is exposed here.
- Latest 100 canonical workflow runs: 60 success, 16 failure, 24 historical cancelled, zero active. No workflow was cancelled/rerun/dispatched in this continuation.
- PR #339 remains OPEN / DRAFT / UNMERGED / hold; head is one commit behind main. Branch protection is disabled. No merge.
- #560 physical device and #1448 personal beta acceptance remain open. #185 blocks public production signing/release but is not a private debug-beta prerequisite. #19 and DEF-014 remain open.
- No source/test change, merge, tag or publication. See `docs/checkpoints/CHECKPOINT_122_2026-12-16.md`.


### Checkpoint 122 final audit correction
- Pre-final-checkpoint audited HEAD: `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79`; 20 commits from candidate are docs-only. The final Checkpoint 122 commit becomes the branch tip.


## Checkpoint 123 — 2026-12-17 — fresh continuation audit

- Audited canonical-development HEAD before this documentation update: `522ed5d4da41c7552eb9f59ea507e97cbff3ab4e`; PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`.
- Compared exact validated application/test candidate `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` to that HEAD: 28 documentation-only commits, zero behind; changed paths are limited to seven docs files. No app, test, workflow, dependency or schema files changed.
- Exact candidate evidence remains CI #49812315620 SUCCESS (443 Full tests + Simple Quality), UI Evidence #49812315693 SUCCESS, Android Build #49812315794 SUCCESS (all six jobs terminal, including emulator recovery/data isolation).
- Fresh exact-HEAD workflow lookup returned no runs. No active run was cancelled, rerun or dispatched. No source/test defect was demonstrated in this audit.
- Main SHA last recorded by Checkpoint 122 is `a0216630646237452e74168b38e60eecd264c0cc`: CI push #48962603658 SUCCESS, but orchestrator workflow_dispatch proof and exact-main Android proof remain missing; connected actions do not expose authorized dispatch.
- Open acceptance/gov gates: #560 physical device and notifications; #1448 personal beta and owner UX/accessibility/backup-restore; #1457 priority RTL/narrow-width/device/backup acceptance; #1460 medication device/notification/backup acceptance; #19 required-check ruleset; #185 owner-managed production signing; DEF-014 branch provenance.
- This is docs-only `[skip ci]`. No merge/tag/release/publication. See `docs/checkpoints/CHECKPOINT_123_2026-12-17.md`.


## Checkpoint 124 — 2026-12-17 — main/TEST-BETA gate audit

- Fresh main-vs-canonical compare: `main` is one commit ahead (`a0216630646237452e74168b38e60eecd264c0cc`; merge base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`). Its new commit adds `.github/workflows/test-beta-release.yml`; the workflow is not on current canonical-development head.
- TEST-BETA workflow is manual and requires exact current PR #339 SHA, successful exact-SHA PR CI + UI Evidence + Android Build, exact Android run artifacts, manifest/checksum/smoke verification. It publishes only a labeled debug-key TEST/BETA prerelease, not production.
- Available GitHub tools expose no workflow-dispatch operation; no beta release was triggered or claimed. Current canonical head `5a63cfe1becb6fe57ce558f7c3ade1aacdc92175` has no PR/push workflow runs returned; no active run cancelled or rerun.
- Previously validated source/test candidate `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` still has CI #49812315620, UI #49812315693, Android #49812315794 all SUCCESS, but these do not satisfy new exact-current-head PR workflow gate.
- No source/test changes, merge, tag or release. Preserve PR #339 HOLD. Manual gates #560/#1448/#1457/#1460, governance #19, signing #185 and DEF-014 remain open. See `docs/checkpoints/CHECKPOINT_124_2026-12-17.md`.


## Checkpoint 125 — 2026-12-17 — TEST-BETA exact-SHA integration

- Main-only TEST-BETA publisher was statically checked against canonical Android Build: artifact names and required smoke-result fields match; current app version `0.1.0+1` matches its version guard.
- Found trigger gap: CI PR trigger has no path filter, but Android Build and UI Evidence PR path filters exclude `.github/workflows/test-beta-release.yml`. Copying only the publisher to canonical would not create exact-head Android/UI proof. Both workflows expose `workflow_dispatch`, but connected GitHub tools expose no dispatch action.
- Current canonical head `79d8e0fa6d0b5842a7c07ecb97c9a0cbac294d3b` has no push/PR workflow runs returned; no active run cancelled/rerun/dispatched. Validated app/test candidate `fcbf2d77...` remains green: CI #49812315620 (443 Full + Simple), UI #49812315693, Android #49812315794.
- No app defect/source change established. PR #339 stays OPEN/DRAFT/UNMERGED/HOLD; no merge/release. Owner/device gates #560/#1448/#1457/#1460, governance #19, signing #185, DEF-014 remain. See `docs/checkpoints/CHECKPOINT_125_2026-12-17.md`.


## Checkpoint 126 — 2026-12-17 — PR merge-safety correction

- Current canonical SHA before checkpoint documentation: `dbe57ddeee8e6985308bbe61f37dcf6e0330cf55`. PR #339 remains OPEN/DRAFT/UNMERGED, but GitHub now reports `mergeable=false`, `mergeable_state=dirty`.
- Direct PR API shows 1,474 commits, 133 changed files, 33,083 additions and 3,149 deletions; `main...PR-head` is diverged (head ahead 1,474, behind 1). This corrects Checkpoint 125's mistaken inference from candidate-to-head comparison: PR-level diff is not docs-only.
- Canonical now contains TEST-BETA workflow; Android and UI path filters include its path; beta version/tag/title derive from exact-run manifest rather than hardcoded `0.1.0+1`.
- Exact final-SHA push/PR workflow lookup returned no runs; combined status empty; no active run visible; none cancelled/rerun/dispatched. These edits are not yet CI-validated. Last green source remains `fcbf2d77...` (CI #49812315620, UI #49812315693, Android #49812315794).
- Decision: do not merge #339 while dirty. Establish a clean branch from current main and transplant only reviewed required changes; preserve tests; validate CI/UI/Android on one SHA. Workflow dispatch unavailable in connected tools. No merge or release. Full details: `docs/checkpoints/CHECKPOINT_126_2026-12-17.md`.


## Checkpoint 127 — 2026-12-17 — fresh live continuation audit

- Audited canonical HEAD: `be967385278185b046ce91706785163d5a1c113c`; PR #339 remains OPEN/DRAFT/UNMERGED/`orchestrator:hold`, with live `mergeable=false`, `mergeable_state=dirty`.
- Direct main comparison: DIVERGED, canonical ahead 1,478 and behind 1; main `a0216630646237452e74168b38e60eecd264c0cc`, merge base `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. PR reports 1,478 commits, 134 changed files, 33,192 additions, 3,149 deletions.
- Four commits after Checkpoint 126 are documentation-only. No application, test, workflow, dependency or schema paths changed in those commits.
- Live Actions query reports zero in-progress runs; exact current-HEAD push/PR lookup returns none. No run was cancelled, rerun or dispatched.
- Last green source/test SHA remains `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`: CI #49812315620 (443 Full + Simple Quality), UI #49812315693 and Android #49812315794 SUCCESS. These do not validate the later workflow integration or current HEAD.
- Do not merge #339 while dirty. Recover via clean branch from current main and reviewed, dependency-aware transfer of required changes across the 134-file PR diff; preserve tests and provenance. Connected GitHub actions do not expose safe rebase/cherry-pick or workflow dispatch.
- No application defect was reproduced or source/test change made in this audit. No merge/tag/TEST-BETA/production release. Open gates: #560/#1448/#1457/#1460, #19, #185 and DEF-014.
- Full record: `docs/checkpoints/CHECKPOINT_127_2026-12-17.md`.


## Checkpoint 128 — 2026-12-17 — clean integration underway

- Created `fix/clean-integration-from-main-2026-12-17` from current main `a0216630646237452e74168b38e60eecd264c0cc`; integration commit/PR #1480 head `0adfd9adde9637293d9b66080c4173d9cf24918d`. PR is OPEN/DRAFT/UNMERGED; initial mergeable true / unstable.
- Transferred 106 non-documentation paths from the last validated candidate `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`; excluded 20 docs/README paths; preserved main's TEST-BETA workflow. PR diff 106 files (+21,665/-3,053), one commit ahead, zero behind.
- New exact-SHA runs: CI #50026265105, UI #50026265112, Android #50026265107 — all in progress at checkpoint. No run cancelled/rerun; no PR-head edits after launch; workflow concurrency is cancel-in-progress false.
- Historical green candidate evidence remains CI #49812315620 (443 Full + Simple), UI #49812315693, Android #49812315794; not a substitute for new exact-SHA runs.
- Old PR #339 remains HOLD/dirty and is not the integration route. No application defect yet reproduced in this continuation. Do not merge #1480 until all exact-SHA runs pass and owner/device gates close.
- Open gates #560/#1448/#1457/#1460, #19, #185 and DEF-014. No merge/tag/release. Details: `docs/checkpoints/CHECKPOINT_128_2026-12-17.md`.


### Checkpoint 128 progress — exact SHA `0adfd9adde9637293d9b66080c4173d9cf24918d`
- UI Evidence #50026265112 COMPLETED/SUCCESS.
- CI #50026265105: Simple Quality SUCCESS; security/dependency scan and Flutter Analyze SUCCESS; Full Flutter Test still IN_PROGRESS.
- Android Build #50026265107: Full-app debug APK build IN_PROGRESS; remaining APK/release-candidate verification steps pending.
- No failed steps seen so far; full CI and Android workflow conclusions remain pending. No run cancelled/rerun; PR head unchanged.


## Checkpoint 130 — 2026-12-17 — latest continuation
- Added `docs/checkpoints/CHECKPOINT_130_2026-12-17.md` after reconciling latest main commit `28f20ff18615b44777219b710dc65b3d0409709b` and canonical Checkpoint 129.
- Confirmed the latest medication timing correction compares picker-minute buckets while retaining precise elapsed-difference reporting. The correction is separate from D-052.
- D-052 remains open; medication history migration to first-class Timeline events, deterministic legacy migration, atomic/idempotent persistence and backup/restore compatibility are not claimed complete.
- PR #339 remains dirty/divergent and is not safe to merge or rewrite. Recent focused PRs #1480–#1482 were merged to main.
- No source/test code changed; no workflow was cancelled, stopped, rerun or dispatched. No merge, tag, signing change or publication occurred.
- Remaining gates: #560, #1448, #185, #19 and DEF-014. Full record: `docs/checkpoints/CHECKPOINT_130_2026-12-17.md`.


## Checkpoint 131 — 2026-12-17 — D-052 architecture reconciliation
- Corrects the specific D-052 interpretation in Checkpoint 130: the approved design does not require migrating consumption records into separate persisted TimelineItems. Preserve canonical TimelineItem + stable-ID MedicationConsumptionRecord and avoid parallel storage; schema changes require demonstrated necessity.
- Read-only audit confirms separate chronological presentation cards, stable-ID edit of one record, preservation of sibling records/active schedule, atomic first-dose creation/idempotency, persistence/restore coverage and descendant deletion behavior in the current canonical source.
- D-052 is core-flow implemented but presentation/acceptance remains PARTIAL; current exact-SHA validation and owner/device acceptance are not newly established.
- Live branch comparison: canonical-development 1510 commits ahead and 5 behind main; PR #339 remains OPEN/DRAFT/UNMERGED/HOLD. No source/test/workflow/release mutation; no Actions run cancelled, stopped, rerun or dispatched.
- Full record: `docs/checkpoints/CHECKPOINT_131_2026-12-17.md`.


## Checkpoint 132 — 2026-12-17
- Main source tip observed: `28f20ff18615b44777219b710dc65b3d0409709b`.
- PRs #1480, #1481 and #1482 are merged. PR #1480 exact-head CI/UI/Android evidence is fully SUCCESS; no new exact-head run evidence was exposed for latest main after #1482.
- D-052 source audit found independent chronological presentation cards backed by stable-ID records in the canonical Timeline aggregate; no parallel store or schema migration is justified by a reproduced defect.
- No workflow was cancelled/stopped/rerun/dispatched. Empty commit-filtered workflow results are inconclusive and do not prove global Actions idleness.
- PR #339 remains OPEN/DRAFT/UNMERGED/HOLD and substantially diverged. Remaining gates: #560, #1448, #1457/#1460, #19, #185 and DEF-014.
- Detailed record: `docs/checkpoints/CHECKPOINT_132_2026-12-17.md`.


## Checkpoint 133 — 2026-12-17
- D-052: added an unbounded-width widget regression and hardened shared TimelineEditorSection so unbounded layouts shrink-wrap without Expanded/stretch; bounded layouts preserve existing full-width behavior.
- Test commit `a30892a3530e535062d4ac14aa96d2f5116da589`; fix/source SHA `edc88eacedc66f7483a3fe7d2cd42582b1678aea`.
- Exact-head push/PR run queries and combined status returned no evidence. Validation remains PENDING; no CI/UI/Android pass is claimed. No workflow was cancelled, stopped, rerun or dispatched.
- PR #339 remains OPEN/DRAFT/UNMERGED/HOLD and divergent from main. No merge/rebase/history rewrite or release.
- Detailed checkpoint: `docs/checkpoints/CHECKPOINT_133_2026-12-17.md`.


## Checkpoint 134 — 2026-12-17
- D-052: fixed remaining nested unbounded-width stretch in shared date/time and reminder groups.
- Source fix commit `1e2799587dd9e0ebb82c6ed4b258f3c64c09c46d`; reminder unbounded-width regression commit / tested branch tip `3d041a824dcaf8afd13833a060e010afb056d4dd`.
- Exact-SHA push/PR workflows and combined status returned no evidence; automated validation remains PENDING, not passed. No test runs were cancelled/stopped/rerun/dispatched.
- PR #339 remains OPEN/DRAFT/UNMERGED/HOLD. No merge/rebase/release.
- Detailed record: `docs/checkpoints/CHECKPOINT_134_2026-12-17.md`.
