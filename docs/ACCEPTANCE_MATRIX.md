# YadNegar — Unified Acceptan| A-05 | Events Home UX | Minimal TimeJot-inspired list, search, capture, no-date subjects visible, Persian navigation and menu-based filters | PARTIAL — HISTORICAL CANDIDATE PASS | Previous PASS on `8c3fb60...` / Quality #849 and UI #305 is not current-head acceptance. Re-run Home-specific regression and full screen/state acceptance on the current can| A-06 | Global Timeline | Cross-subject chronological feed, newest first, parent subject context, tap opens owning history | PARTIAL — IMPLEMENTED, FULL ACCEPTANCE PENDING | Parent context and follow-up navigation are implemented with regression coverage. Quality run `47751318066` on `242719a...` was still running at checkpoint; inspect full test result before promotion| A-15 | Android build | Debug APK build and artifact verified for exact SHA | PASS ON `242719a...` | Android Build run `47751318040`: SUCCESS on exact SHA `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`; Android build and artifact verification passed. Debug-key candidate only; not production-sign| A-17 | CI Quality | Analyze, full Flutter tests, dependency/security checks on exact SHA | RUNNING ON `242719a...` | Quality run `47751318066`: dependency/security scan and Analyze PASS; full Flutter Test still RUNNING at checkpoint. Do not mark PASS un| A-18 | UI Evidence | Screenshot/widget evidence for exact SHA | PASS ON `242719a...` | UI Evidence run `47751318054`: SUCCESS on| A-25 | Concurrent storage transactions | Concurrent reads/writes and multi-step updates from multiple repository instances sharing one file must not lose updates or history events | RUNNING ON `242719a...` | Regression tests are included in the current candidate; full Flutter Test is still running in Quality run `47751318066`. Mark PASS only after exact-head test completion. |
Version: 1.1 | Date: 2026-12-07
This is the only acceptance checklist. Every row must refer to one exact candidate SHA. Status options: NOT RUN, RUNNING, PASS, FAIL, BLOCKED, NOT APPLICABLE (with reason). No overall ACCEPTED status while any required row is not PASS.

| ID | Gate | Acceptance evidence required | Current status | Evidence / next action |
|---|---|---|---|---|
| A-01 | Canonical branch & PR | One `canonical-development` branch and one official PR to main; no parallel active PRs | PARTIAL | Exactly one open PR (#339) and one canonical branch. 217 non-main/non-canonical branch refs still require safe audit/cleanup; no mass deletion performed |
| A-02 | Architecture integrity | One TimelineItem/JsonFileTimelineRepository; no duplicate store/scheduler/search/calendar/backup engine | PARTIAL | Source audit confirms one Schema v11 JSON data core. Per-file serialized transaction queue is implemented across repository instances; exact-head tests and broader dependency-graph acceptance remain pending |
| A-03 | Data model & migrations | Backward reads, additive migrations, relationship integrity, no data loss | NOT RUN ON CURRENT HEAD | Historical candidate evidence exists, but it does not apply to current canonical-development HEAD after the concurrent-transaction change. Run the full migration/repository suite on one exact current SHA |
| A-04 | Backup / Restore | Validate before replacement, fail closed, preserve destination on unsupported/invalid input, recover safely | NOT RUN ON CURRENT HEAD | Existing tests cover encrypted round-trip, invalid input, wrong password, tampered ciphertext, unsupported cipher, relationship integrity and crash recovery; current exact-head rerun is still required |
| A-05 | Events Home UX | Minimal TimeJot-inspired list, search, capture, no-date subjects visible, Persian navigation and menu-based filters | PARTIAL — HISTORICAL CANDIDATE PASS | Previous PASS on `8c3fb60...` / Quality #849 and UI #305 is not current-head acceptance. Re-run Home-specific regression and full screen/state acceptance on the current candidate. |
| A-06 | Global Timeline | Cross-subject chronological feed, newest first, parent subject context, tap opens owning history | PARTIAL — IMPLEMENTED, FULL ACCEPTANCE PENDING | Parent context and follow-up navigation are implemented with regression coverage. Quality run `47751318066` on `242719a...` was still running at checkpoint; inspect full test result before promotion. |
| A-07 | Date filtering | Filter button beside search, Persian date-range picker, inclusive end date, query preserved when date cleared | PARTIAL | PR #332; test filter query semantics and date boundaries on exact SHA |
| A-08 | Time semantics | Elapsed since latest entry, interval between entries, next-action countdown/count-up; no invented dates | PARTIAL | Subject detail code includes nextAction countdown; verify elapsed/interval and no-date tests |
| A-09 | Reminder independence | Reminder remains distinct from nextActionAt; no duplicate scheduler; persistence-before-schedule | PARTIAL | Audit scheduler flows and tests; physical Android validation still needed |
| A-10 | Medication history | Append-only history, actualTakenAt-based next due, preserve past records | PARTIAL | Schema v11/history merged in #302; verify reminder scheduler and restore behavior |
| A-11 | Persian / RTL / accessibility | Persian labels/digits/date/time, RTL layout, screen semantics, light/dark | NOT RUN | Run UI evidence and targeted accessibility checks |
| A-12 | Taxonomy / Projects | Category/tag/project references valid; no orphan references; preserve legacy data | PARTIAL | PR #335 validation; integrate and test restore |
| A-13 | Search | Search subjects and follow-up text; combine with date filter; no duplicate search engine | PARTIAL | Verify source and tests after integration |
| A-14 | PDF / export / share | Existing output path remains Persian/RTL and history-aware; regression | NOT RUN | Run existing PDF/export tests on canonical SHA |
| A-15 | Android build | Debug APK build and artifact verified for exact SHA | PASS ON `242719a...` | Android Build run `47751318040`: SUCCESS on exact SHA `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`; Android build and artifact verification passed. Debug-key candidate only; not production-signed. |
| A-16 | Android device acceptance | Install/start, persistence, notification, restart, restore, permissions, widget behavior on real device | BLOCKED | Requires real-device evidence; Actions emulator alone is insufficient |
| A-17 | CI Quality | Analyze, full Flutter tests, dependency/security checks on exact SHA | RUNNING ON `242719a...` | Quality run `47751318066`: dependency/security scan and Analyze PASS; full Flutter Test still RUNNING at checkpoint. Do not mark PASS until workflow completes successfully. |
| A-18 | UI Evidence | Screenshot/widget evidence for exact SHA | PASS ON `242719a...` | UI Evidence run `47751318054`: SUCCESS on exact SHA `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`. |
| A-19 | Ruleset / required checks | Main ruleset requires PR and required status checks; direct main push blocked | PARTIAL | Issue #19; verify current ruleset |
| A-20 | Release signing | Production-signed artifact with provenance, no debug-key fallback | BLOCKED | Issue #185; Owner-only secret configuration |
| A-21 | Release manifest & checksum | Source SHA, version, application ID, checksum, byte size and reproducible artifact provenance | NOT RUN | Complete after signing |
| A-22 | GitHub Release / rollback | Immutable release, assets verified, monitoring and rollback evidence | BLOCKED | No production release until all prior gates pass |
| A-23 | Post-main proof | CI + relevant Android checks on exact merged main SHA | NOT RUN | Mandatory after single official PR merge |
| A-24 | Owner acceptance | Product Owner explicitly accepts the candidate after all required gates pass | NOT RUN | Final approval recorded in PR/Decision Log |

| A-26 | Full-app unified TimeJot-inspired UI | Every user-facing screen, form, list, overlay and system state follows one shared Persian RTL/Jalali design system; light/dark, accessibility and existing behavior verified | PARTIAL — INITIAL IMPLEMENTATION, NOT ACCEPTED | Shared semantic light/dark theme is wired app-wide; Tools, Taxonomy, Projects and initial Home migration consume it. Subject Detail section/history typography and Follow-up editor reminder heading use shared text styles; editor medication controllers now have complete disposal. Follow-up editor remains full-page; Timeline, Home refinement, remaining overlays/states, cross-screen RTL/accessibility regression and exact-head CI/UI/Android evidence remain outstanding. Full visual acceptance not claimed. |

## Acceptance law
- Evidence is SHA-bound. A new commit invalidates previous exact-head acceptance evidence.
- A running workflow is not a pass.
- A green UI screenshot job does not replace functional, Android or device acceptance.
- Test count is not acceptance; assertions must remain meaningful.
- Release acceptance is distinct from product feature implementation.
- No row may be marked PASS based solely on a plan, a workflow YAML file, or an old report.


## Evidence freshness note — 2026-12-06
Quality, UI Evidence and Android Build passed on candidate SHA f3828bf496f234aa2a9ea93d10cd0ee80c4104bd. Android emulator smoke/recovery job 146103775039 was still running at the time of checkpoint. The subsequent governance-document commits advanced the branch, so these results are historical candidate evidence only; current PR #339 HEAD must receive fresh exact-SHA runs before any merge.


## TimeJot UX evidence checkpoint — 2026-12-06
The Home/navigation/filter changes passed on preceding candidate SHA `f311a42b8edb550497100f8c5574ce3c12da474c`: Quality run #848 (249 tests), UI Evidence #304, Android Build #490 (Debug APK and release-mode candidate artifact verification). This checkpoint commit advances the candidate; these results are historical for merge until the same checks pass on the new exact HEAD.

| A-25 | Concurrent storage transactions | Concurrent reads/writes and multi-step updates from multiple repository instances sharing one file must not lose updates or history events | RUNNING ON `242719a...` | Regression tests are included in the current candidate; full Flutter Test is still running in Quality run `47751318066`. Mark PASS only after exact-head test completion. |

## Current exact-head checkpoint — 2026-12-06
- Source candidate before checkpoint register updates: `d4a0fa58cf797b994e58873532e9457f3ea22318`.
- The current exact candidate has no completed CI/Android workflow runs recorded. UI Evidence #312 passed on the preceding SHA `b304360a8e4de5b23e9afd86b9b39a67c61c9a01`; Android Build #498 and Quality #856 on that preceding SHA were cancelled after later branch updates. Their results are not carried forward.
- No A-row is accepted merely because code or tests exist; exact-head execution remains mandatory.

## Persian Timeline expectation reconciliation — 2026-12-06
- Quality #866 on candidate `31b1ea6200d0f215799454c96803d38cd4fdf9d6`: Analyze PASS, dependency scan PASS, Flutter Test FAIL (240 passed, 12 failed).
- All 12 failures were stale widget assertions expecting Gregorian/Latin Timeline labels; the actual product output is Jalali/Persian. Updated the existing assertions in date context, edit, date filter clear, delete/undo, query clear and reminder status tests. No production behavior was reverted and no tests were removed.
- Added `test/**` to UI Evidence pull_request paths so test-only candidate changes also receive screenshot/compile evidence.
- These corrections require a new exact-head Quality, UI Evidence and Android Build cycle; no PASS is carried forward from the failing candidate.



## Latest UI candidate evidence — 2026-12-06
- Candidate HEAD: `7a480c0cfdb3bcd83c258852d83f93d9bf51e67c`.
- Quality #880 on predecessor `ce322373467e317f4d7e74eee2ff98cec5675336` failed at Analyze on invalid test access to `ThemeData.fontFamily`; the test was corrected on `80cb4e1a0c5d45f92b9a504c073a66d1c54a9ccc`.
- Home theme migration is included in latest candidate `7a480c0...`; no new exact-head workflows were observed at checkpoint. Previous UI Evidence success / Android Build in progress on `ce322...` are not transferable.
- A-26 remains PARTIAL. No PASS or merge readiness is inferred from this candidate until exact-head Quality, UI Evidence and Android Build complete successfully.




## Timeline Jalali picker default-path correction — 2026-12-07
- Candidate SHA: `6518f80faf579c04c9fd52da45bd972009506c67`.
- D-007 discrepancy found and corrected: Timeline's default date-range, quick-capture occurred-at and quick-capture reminder flows previously used Flutter Gregorian pickers; they now reuse the canonical Persian/Jalali picker functions in `timeline_persian_pickers.dart`.
- Injected picker callbacks are unchanged; no storage or date-filter semantics changed.
- A-07 remains PARTIAL / PENDING exact-head validation. Verify Jalali range selection, inclusive end-date, query+date composition, clear-date-preserves-query, and default quick-capture date/time flows.
- A-11 remains PARTIAL: Persian/Jalali behavior improved in Timeline defaults; full RTL/accessibility/light-dark/narrow-screen acceptance remains outstanding.
- Quality, UI Evidence and Android Build exact-head runs were not returned for this SHA. Do not mark PASS or carry forward predecessor evidence.
- PR #339 remains Draft/open/unmerged with hold; no release authorization.

## Taxonomy dialog lifecycle correction — 2026-12-07
- Candidate SHA: `30f04ce680ba81eac72562006920c93ea2a07d7e`.
- Category/tag draft dialog controller now disposes in `finally` on save, cancel and error paths.
- DEF-019 remains OPEN until exact-head Quality, UI Evidence and Android Build complete successfully.
- No persistence, taxonomy relationships, navigation or schema behavior changed. PR #339 remains Draft/open/unmerged; release is not authorized.

## Subject detail title hierarchy correction — 2026-12-07
- Source SHA: `d7cf50c5cd9879f20c73db2bef9ba67cc951b363`; regression-test SHA: `f0ed0ac7fa20abaf503992c4743b5a4845296ece`.
- Subject title is now rendered only in the AppBar; summary content begins with description and next-action/reminder context.
- Added regression coverage for one title instance and continued description visibility.
- D-020 / A-26 remains PARTIAL until exact-head Quality, UI Evidence and Android Build pass and the full screen-family migration is accepted. No merge/release authorization.

## Subject Detail duplicate-title correction — exact-source evidence (2026-12-07)
- Source/test SHA: `f0ed0ac7fa20abaf503992c4743b5a4845296ece`; canonical HEAD at workflow execution: `6fe6ed9094e585a34d1296ab08a37984c668caf7` (subsequent commits were documentation-only).
- Quality #917 / run `47719941728`: SUCCESS; Analyze and full Flutter Test completed.
- UI Evidence #371 / run `47719941829`: SUCCESS.
- Android Build #557 / run `47719941755`: SUCCESS; all Android build, artifact verification, emulator recovery and release evidence jobs passed.
- DEF-020 narrow defect is RESOLVED by automated evidence. A-26 remains PARTIAL / NOT ACCEPTED because the complete screen-family migration, accessibility, light/dark and physical-device UI acceptance are not complete. Emulator evidence is not physical-device acceptance.


## Current canonical checkpoint — 2026-12-07
- Canonical source/test SHA: `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`; main SHA: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`; official PR #339 remains Draft/open/unmerged.
- Exact-head UI Evidence #47751318054: PASS. Android Build #47751318040: PASS, including emulator smoke/recovery and release evidence jobs; artifact is debug-key signed and does not satisfy production signing or physical-device acceptance.
- Exact-head Quality #47751318066: RUNNING; Analyze and dependency/security checks passed; full Flutter tests had not completed at checkpoint.
- A-05 historical candidate PASS is no longer treated as current-head acceptance. A-06 and A-25 remain PARTIAL/RUNNING pending full test completion. A-15 and A-18 are PASS on the exact candidate SHA only. A-17 is RUNNING.
- No acceptance is inferred for migration/restore, physical-device UAT, production signing, release or Owner acceptance from these three workflows alone.
- The documentation reconciliation itself creates a new commit SHA; re-check the branch head and run list after commit. No merge or release is authorized by this checkpoint.


| A-27 | Native Android Calendar Provider sync | Only explicitly eligible canonical Task items sync to the user-selected destination; one auto-sync toggle; stable mapping; idempotent create/update/delete; manual actions share the same adapter; permission/no-destination handling; restart/restore and real-device proof | APPROVED SCOPE / BLOCKED ON TYPE MAPPING | Issue #292 is the approved contract. Current `TimelineItemType` is note/event/call/idea/activity and has no Task type. Owner mapping decision is required before implementation; do not infer eligibility or create a parallel Task/calendar store. |


| A-28 | Forward-schema preservation | If primary storage uses a schema newer than this app supports and an older backup exists, the app must fail closed without replacing, deleting or mutating either snapshot; compatible version must be able to reopen the preserved primary | RUNNING / EXACT-HEAD VALIDATION PENDING | Regression added in test/features/timeline/data/json_file_timeline_repository_test.dart; fix at 6781e8330565ebc5664d1ae3b790533e437d7ae9, test at e10cc01441fe76c0304d7f18f606477a39bd8c8b. Require exact-head Quality PASS and inspect persisted primary/backup preservation assertion. |

| A-28 extension | Staged forward-schema preservation | When primary is missing but .tmp contains a newer unsupported schema and .bak contains an older valid schema, recovery must fail closed and preserve the staged and backup files byte-for-byte | IMPLEMENTED / EXACT-HEAD TEST PENDING | Regression in test/features/timeline/data/json_file_timeline_repository_test.dart; source ceca5622d6138c12ae052078ad66293c0256e823, test 986eeb2dadd75366f9f5e32e402d169709ac3761. |


## Exact-head reconciliation — 2026-12-07 06:25 UTC
- Candidate SHA at execution: `9d00b5ab894871a097c4d0192126447cca2470a8`.
- A-17 Quality: FAIL. Run `47758571798`, job `146436643203`, attempt 3; 259 tests passed, one global Timeline follow-up navigation test timed out after 10 minutes. A retry of the failed job was requested; pending.
- A-18 UI Evidence: PASS on this SHA, run `47758571727`.
- A-15 Android Build: PASS on this SHA, run `47758571728`; emulator/build evidence only, not physical-device acceptance or production signing.
- A-03 migration and A-04 backup/restore remain NOT RUN / NOT ACCEPTED on this exact SHA. Forward-schema primary and staged-snapshot regression tests exist but are not accepted until exact-head Quality passes.
- A-01 remains PARTIAL: only PR #339 is open, but noncanonical branches still require provenance audit and safe retirement.
- Do not promote this candidate. Re-evaluate the rerun and create a new exact-head validation set after any source change.
