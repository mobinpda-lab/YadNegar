# YadNegar — Unified Acceptan| A-05 | Events Home UX | Minimal TimeJot-inspired list, search, capture, no-date subjects visible, Persian navigation and menu-based filters | PARTIAL — HISTORICAL CANDIDATE PASS | Previous PASS on `8c3fb60...` / Quality #849 and UI #305 is not current-head acceptance. Re-run Home-specific regression and full screen/state acceptance on the current can| A-06 | Global Timeline | Cross-subject chronological feed, newest first, parent subject context, tap opens owning history | PARTIAL — IMPLEMENTED, FULL ACCEPTANCE PENDING | Parent context and follow-up navigation are implemented with regression coverage. Quality run `47751318066` on `242719a...` was still running at checkpoint; inspect full test result before promotion| A-15 | Android build | Debug APK build and artifact verified for exact SHA | PASS ON `242719a...` | Android Build run `47751318040`: SUCCESS on exact SHA `242719a08f9ae5a88f5402b7c9ef272e8376c0cc`; Android build and artifact verification passed. Debug-key candidate only; not production-sign| A-17 | CI Quality | Analyze, full Flutter tests, dependency/security checks on exact SHA | RUNNING ON `242719a...` | Quality run `47751318066`: dependency/security scan and Analyze PASS; full Flutter Test still RUNNING at checkpoint. Do not mark PASS un| A-18 | UI Evidence | Screenshot/widget evidence for exact SHA | PASS ON `242719a...` | UI Evidence run `47751318054`: SUCCESS on| A-25 | Concurrent storage transactions | Concurrent reads/writes and multi-step updates from multiple repository instances sharing one file must not lose updates or history events | PASS ON `3a6ecaee54a629005d604ae6fa18aa97d28161ce` | Quality `47785032552` passed the full 264-test suite, including concurrent multi-instance writes and medication-history preservation. |
Version: 1.1 | Date: 2026-12-07
This is the only acceptance checklist. Every row must refer to one exact candidate SHA. Status options: NOT RUN, RUNNING, PASS, FAIL, BLOCKED, NOT APPLICABLE (with reason). No overall ACCEPTED status while any required row is not PASS.

| ID | Gate | Acceptance evidence required | Current status | Evidence / next action |
|---|---|---|---|---|
| A-01 | Canonical branch & PR | One `canonical-development` branch and one official PR to main; no parallel active PRs | PARTIAL | Live inventory: 219 branch refs total (`main` + `canonical-development` + 217 noncanonical); 171 PRs total, exactly one open (#339). Exact branch-head provenance: 136 refs match merged PR heads, 33 match closed-unmerged PR heads, 48 have no exact PR-head match. This is not a full ancestry/content audit. Safe retirement remains pending; connected GitHub tools expose no branch-delete operation. |
| A-02 | Architecture integrity | One TimelineItem/JsonFileTimelineRepository; no duplicate store/scheduler/search/calendar/backup engine | PARTIAL | Source audit confirms one Schema v11 JSON data core. Per-file serialized transaction queue is implemented across repository instances; exact-head tests and broader dependency-graph acceptance remain pending |
| A-03 | Data model & migrations | Backward reads, additive migrations, relationship integrity, no data loss | PASS ON `3a6ecaee54a629005d604ae6fa18aa97d28161ce` | Exact-head Quality `47785032552`: 264 tests passed, including schema compatibility, relationship validation, medication/taxonomy migration, concurrent writes and forward-schema preservation. |
| A-04 | Backup / Restore | Validate before replacement, fail closed, preserve destination on unsupported/invalid input, recover safely | PASS ON `3a6ecaee54a629005d604ae6fa18aa97d28161ce` | Exact-head Quality `47785032552` passed encrypted round-trip, wrong-password/tamper/unsupported-envelope rejection, destination preservation and recovery regressions. Emulator smoke/recovery `146516628865` passed; physical-device acceptance remains separate. |
| A-05 | Events Home UX | Minimal TimeJot-inspired list, search, capture, no-date subjects visible, Persian navigation and menu-based filters | PARTIAL — HISTORICAL CANDIDATE PASS | Previous PASS on `8c3fb60...` / Quality #849 and UI #305 is not current-head acceptance. Re-run Home-specific regression and full screen/state acceptance on the current candidate. |
| A-06 | Global Timeline | Cross-subject chronological feed, newest first, parent subject context, tap opens owning history | AUTOMATED VERTICAL SLICE PASS / PRODUCT ACCEPTANCE PARTIAL | Quality run `47771094934` on SHA `344fae412d8ed1ae855edb0b99b238d619990003`: all seven diagnostic stages completed, including global row, navigation to subject detail and history row; full suite 260 passed. Broader screen/accessibility acceptance remains in A-26. |
| A-07 | Date filtering | Filter button beside search, Persian date-range picker, inclusive end date, query preserved when date cleared | PASS ON `3a6ecaee54a629005d604ae6fa18aa97d28161ce` | Quality `47785032552` passed query/date composition and inclusive-boundary tests plus default-path widget tests for Timeline range, Quick Capture occurred-at date/time and reminder date. |
| A-08 | Time semantics | Elapsed since latest entry, interval between entries, next-action countdown/count-up; no invented dates | PARTIAL | Subject detail code includes nextAction countdown; verify elapsed/interval and no-date tests |
| A-09 | Reminder independence and scheduling | One Timeline-backed scheduler; independent from nextActionAt; persistence-before-schedule; failure-safe reconciliation; deterministic cancel/reschedule; explicit decision on inexact vs exact delivery | PARTIAL — FAILURE-SAFETY FIX VERIFIED; DEVICE DELIVERY OPEN | On exact candidate `5ab04214de11008d26dc0d2045ca61dae8e0cf7d`, Quality `47843032621` passed 270 tests. Reconcile now schedules desired requests before stale/duplicate cleanup and does not pre-cancel an existing request before replacement. Delivery remains inexact (`inexactAllowWhileIdle`); physical notification, permission, reboot/restart and restore acceptance remain open under A-16 / Issue #224. |
| A-10 | Medication history and reminder delivery | Append-only history; actualTakenAt-based next due; one active reminder; preserve past records; next reminder reliably delivered after consumption/restart/restore | PARTIAL | Schema v11 and atomic consumption history remain in the canonical store. Exact candidate `5ab04214...` passed 270 tests, including scheduler failure-safety coverage; real-device delivery, permission, restart/reboot and restore acceptance remain open under Issue #224 / A-16. |
| A-11 | Persian / RTL / accessibility | Persian labels/digits/date/time, RTL layout, screen semantics, light/dark | NOT RUN | Run UI evidence and targeted accessibility checks |
| A-12 | Taxonomy / Projects | Category/tag/project references valid; no orphan references; preserve legacy data | PARTIAL | PR #335 validation; integrate and test restore |
| A-13 | Search | Search subjects and follow-up text; combine with date filter; no duplicate search engine | PARTIAL | Verify source and tests after integration |
| A-14 | PDF / export / share | Existing output path remains Persian/RTL and history-aware; regression | NOT RUN | Run existing PDF/export tests on canonical SHA |
| A-15 | Android build | Debug APK build and artifact verified for exact SHA | PASS ON `5ab04214de11008d26dc0d2045ca61dae8e0cf7d` | Android Build `47843032655` SUCCESS; debug APK artifact `16069433644` and release-mode candidate artifact `16071475569` produced and verified. Candidate is debug-key signed, not production-signed. Emulator startup/storage-recovery job passed; physical-device acceptance remains separate. |
| A-16 | Android device acceptance | Install/start, persistence, notification, restart, restore, permissions, widget behavior on real device | BLOCKED | Requires real-device evidence; Actions emulator alone is insufficient |
| A-17 | CI Quality | Analyze, full Flutter tests, dependency/security checks on exact SHA | PASS ON `5ab04214de11008d26dc0d2045ca61dae8e0cf7d` | Quality `47843032621`: dependency/security scan PASS, Analyze clean, full Flutter suite PASS (270 tests). |
| A-18 | UI Evidence | Screenshot/widget evidence for exact SHA | PASS ON `5ab04214de11008d26dc0d2045ca61dae8e0cf7d` | UI Evidence `47843032619`: SUCCESS on exact candidate SHA. Evidence generation is not full-app visual/accessibility acceptance; A-26 remains PARTIAL. |
| A-19 | Ruleset / required checks | Main ruleset requires PR and required status checks; direct main push blocked | PARTIAL | Issue #19; verify current ruleset |
| A-20 | Release signing | Production-signed artifact with provenance, no debug-key fallback | BLOCKED | Issue #185; Owner-only secret configuration |
| A-21 | Release manifest & checksum | Source SHA, version, application ID, checksum, byte size and reproducible artifact provenance | PASS ON CANDIDATE SHA `3a6ecaee54a629005d604ae6fa18aa97d28161ce` | Manifest records version `0.1.0+1`, application ID `com.mobinpda.lab.yadnegar`, 57,190,911 bytes and SHA-256 `dafc9386cb786b4315bcd5ee298ffcc88ef868a8d778c9d4a04f9199e3413f9d`. Candidate remains debug-key signed; no publication. |
| A-22 | GitHub Release / rollback | Immutable release, assets verified, monitoring and rollback evidence | BLOCKED | No production release until all prior gates pass |
| A-23 | Post-main proof | CI + relevant Android checks on exact merged main SHA | NOT RUN | Mandatory after single official PR merge |
| A-24 | Owner acceptance | Product Owner explicitly accepts the candidate after all required gates pass | NOT RUN | Final approval recorded in PR/Decision Log |

| A-26 | Full-app unified TimeJot-inspired UI | Every user-facing screen, form, list, overlay and system state follows one shared Persian RTL/Jalali design system; light/dark, accessibility and existing behavior verified | PARTIAL — SOURCE MIGRATION ADVANCED, FULL ACCEPTANCE NOT CLAIMED | Shared semantic theme now drives Home, Subject Detail, Follow-up Editor, Timeline, Subject Editor, More/Tools, Taxonomy and Projects; sampled screens no longer contain the former hard-coded white/local Home palette. Follow-up creation uses the focused sheet and grouped side-by-side date/time controls. UI Evidence currently captures Home and Jalali calendar only; dark/light, accessibility and all screen-family screenshots plus physical-device UX remain outstanding. |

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

| A-25 | Concurrent storage transactions | Concurrent reads/writes and multi-step updates from multiple repository instances sharing one file must not lose updates or history events | PASS ON `344fae412d8ed1ae855edb0b99b238d619990003` | Quality run `47771094934` passed regression `serializes concurrent writes across repository instances without lost updates`; medication consumption concurrency/history tests also passed. |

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


| A-27 | Android Calendar synchronization | No Android Calendar integration is required in the current phase | DEFERRED — NOT A CURRENT ACCEPTANCE GATE | Owner decision D-024: Issue #292 is future-scope only. Do not implement permissions, adapters, mapping, Task entities, storage or sync behavior in this phase. |


| A-28 | Forward-schema preservation | If primary storage uses a schema newer than this app supports and an older backup exists, the app must fail closed without replacing, deleting or mutating either snapshot; compatible version must be able to reopen the preserved primary | PASS ON `344fae412d8ed1ae855edb0b99b238d619990003` | Exact-head Quality run `47771094934` passed both `preserves unsupported newer primary and older backup without downgrade` and staged `.tmp` forward-schema preservation regression. |

| A-28 extension | Staged forward-schema preservation | When primary is missing but .tmp contains a newer unsupported schema and .bak contains an older valid schema, recovery must fail closed and preserve the staged and backup files byte-for-byte | PASS ON `344fae412d8ed1ae855edb0b99b238d619990003` | Exact-head Quality run `47771094934` passed `preserves unsupported newer staged snapshot and older backup without downgrade`. |


## Exact-head reconciliation — 2026-12-07 06:25 UTC
- Candidate SHA at execution: `9d00b5ab894871a097c4d0192126447cca2470a8`.
- A-17 Quality: FAIL. Run `47758571798`, job `146436643203`, attempt 3; 259 tests passed, one global Timeline follow-up navigation test timed out after 10 minutes. A retry of the failed job was requested; pending.
- A-18 UI Evidence: PASS on this SHA, run `47758571727`.
- A-15 Android Build: PASS on this SHA, run `47758571728`; emulator/build evidence only, not physical-device acceptance or production signing.
- A-03 migration and A-04 backup/restore remain NOT RUN / NOT ACCEPTED on this exact SHA. Forward-schema primary and staged-snapshot regression tests exist but are not accepted until exact-head Quality passes.
- A-01 remains PARTIAL: only PR #339 is open, but noncanonical branches still require provenance audit and safe retirement.
- Do not promote this candidate. Re-evaluate the rerun and create a new exact-head validation set after any source change.


## Exact-head acceptance checkpoint — 2026-12-07 07:34 UTC
- Tested source/test SHA: `344fae412d8ed1ae855edb0b99b238d619990003`; main SHA: `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Quality `47771094934`: PASS; dependency/security scan PASS, Analyze PASS (no issues), 260 Flutter tests PASS. All seven global Timeline navigation diagnostic stages reached the history row.
- UI Evidence `47771094927`: PASS.
- Android Build `47771094980`: PASS; debug APK, release-mode candidate, artifact verification, emulator startup/storage recovery, release-readiness/draft/approval evidence jobs all completed successfully. Approval artifact explicitly says production signing BLOCKED because the release-mode candidate uses the debug key.
- Android smoke/recovery job `146469984031`: startup PASS, recovery PASS, storage marker preserved, staging cleanup PASS.
- A-16 remains BLOCKED pending physical-device acceptance. A-19 remains PARTIAL pending ruleset/required-check enforcement. A-20 and A-22 remain BLOCKED pending production signing and rollback/publication prerequisites. A-26 remains PARTIAL. A-01 remains PARTIAL pending ancestry/content review and safe retirement of 217 noncanonical refs.
- Evidence applies to the tested SHA above. Any new commit requires fresh exact-head validation before merge.

## Exact-head acceptance checkpoint — 2026-12-07 09:06 UTC
- Candidate SHA: 3a6ecaee54a629005d604ae6fa18aa97d28161ce.
- Quality 47785032552: PASS — 264 tests, Analyze clean, dependency/security scan PASS.
- UI Evidence 47785032380: PASS.
- Android Build 47785032512: PASS; emulator smoke/recovery job 146516628865: PASS.
- Release-readiness 146517663685, release-draft 146517737770, release-approval 146517806296: all evidence jobs completed; approval artifact explicitly blocks production signing because the release-mode APK uses the debug key.
- The emulator screenshot confirms the three Home navigation labels now remain above the Android system navigation region. This is automated/emulator evidence, not physical-device acceptance.

| A-33 | Home bottom navigation system inset | On Android devices with a nonzero bottom system navigation inset, all three NavigationBar icons and labels remain fully visible above the system area; hide/show on scroll remains intact | PASS ON 3a6ecaee54a629005d604ae6fa18aa97d28161ce | Widget regression test simulates a 24px viewPadding; exact-head Quality passed 264 tests. Android emulator smoke/recovery 146516628865 passed and the screenshot was visually inspected; all three labels are unobstructed. Physical-device acceptance remains separate. |


## Exact-head acceptance update — 2026-12-07 09:33 UTC
Candidate source/test SHA: `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d` (docs-only descendants must continue to identify this source/test SHA explicitly).
- A-01: PARTIAL — one official branch/PR route; 217 noncanonical refs remain. 136 branch heads match merged PR heads, 34 match closed-unmerged PR heads, 48 have no exact PR-head match; ancestry/content audit and safe retirement are incomplete.
- A-02: PASS FOR SOURCE AUDIT / BROADER ACCEPTANCE PARTIAL — one Schema v11 TimelineItem/JsonFileTimelineRepository data core; root subjects and FollowUps share TimelineItem; Projects/Categories/Tags are in the same storage envelope; no separate Task entity or parallel store. Relationship checks and serialized file transactions are present.
- A-05: PARTIAL — Home UI has existing functional and widget coverage; complete current-head screen/state and Owner acceptance remain open.
- A-15: RUNNING — Android Build #47790619282 on exact SHA `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`; debug APK build is in progress. No artifact pass yet.
- A-17: PASS — Quality #47790619107 on exact SHA `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`; Analyze clean, dependency/security scan PASS, 264 Flutter tests PASS.
- A-18: PASS — UI Evidence #47790619140 on exact SHA `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`.
- A-16: BLOCKED — real physical-device acceptance is not supplied by emulator/widget evidence.
- A-19: PARTIAL — active main-protection ruleset requires PR and blocks deletion/non-fast-forward, but does not require CI status checks (Issue #19).
- A-20/A-22: BLOCKED — production signing is not configured/verified (Issue #185); no release is authorized.
- A-26: PARTIAL — recent compact-list improvements are not full-app acceptance; dark/light, accessibility, narrow-screen and all screen-family evidence remain.
- A-27: BLOCKED ON TYPE MAPPING — Issue #292 is approved, but current TimelineItemType has no Task type; no inferred calendar eligibility.
- No overall ACCEPTED status; PR #339 remains Draft/open/unmerged.


## Candidate 2026-12-07 — 3c583ca8df676f1cb1c1bf731b5f5d2368967e09
- Subject → follow-up UI vertical slice: source and widget regression updated. UI Evidence #47792099133 PASS (artifact uploaded).
- CI #47792099151: RUNNING; Analyze PASS, Flutter Test RUNNING. Do not mark A-17 PASS until complete.
- Android #47792099139: RUNNING at debug APK build. Do not mark A-15 PASS until debug and release-candidate artifact verification complete.
- No persistence/schema change. Full application A-26 remains PARTIAL; physical device and release gates remain separate.


## Follow-up UI candidate correction — 2026-12-07
- Candidate `3c583ca...`: UI Evidence PASS; Analyze PASS; Flutter tests 263 PASS / 1 FAIL. Failure is the existing descendant finder contract for `follow-up-<id>` at medication-consumption test line 205.
- Correction `08f1db5...`: restored the stable key to the ancestor Padding around ListTile. Revalidation on corrected source is required; A-17 is NOT PASS for this slice until full suite passes.
- Android #47792099139 on 3c583 remains in progress and does not validate corrected source.

## Exact-head acceptance update — corrected follow-up candidate 2026-12-07

Candidate source/test SHA: `08f1db5090cf9824b10009aac1ddab0cf2f9c097`. Current docs-only branch HEAD: `b66e7c4c26fd989095d6f31bd9d780d058350812` (parented directly on the tested source SHA; no source/test changes).
- A-17 CI Quality: PASS — run `47792605260`; dependency/security scan PASS, Analyze clean, 264 Flutter tests passed.
- A-18 UI Evidence: PASS — run `47792605354`.
- A-15 Android Build: PASS — run `47792605374`; debug APK and release-mode candidate APK artifacts uploaded; candidate SHA-256 `3791ce13425b265ae3f7d2e019037eee2800db0f79a4ad59e8b66b40575ca9ee`.
- Android emulator smoke/recovery: PASS — job `146542351342`; startup/recovery passed, storage marker preserved, cleanup passed.
- A-16 physical-device acceptance: BLOCKED / NOT EVIDENCED. Emulator is not a physical device.
- A-20 production signing: BLOCKED — approval artifact `16048905637` states debug-key signing and `approval_state=blocked-production-signing`.
- A-26 full-app UI acceptance: PARTIAL; this one follow-up UI slice and screenshot evidence do not establish every screen family, theme, accessibility and narrow-screen state.
- A-01 branch hygiene: PARTIAL; one canonical branch and one official PR are established, but noncanonical refs still require ancestry/content audit and safe retirement.
- No overall ACCEPTED status; PR #339 remains Draft/open/unmerged and no release is authorized.

## Shared UI convergence candidate — 2026-12-07

Candidate source/test SHA: `d42656aedc6de57053e0bfdb274f80ddcded5405`.
- A-06 Global Timeline: targeted UI convergence change removes per-row Cards and uses restrained dividers; row identity/navigation regression assertion added. Full exact-head validation pending.
- A-17 Quality: RUNNING — `47797230731`.
- A-18 UI Evidence: RUNNING — `47797230668`.
- A-15 Android Build: RUNNING — `47797230669`.
- The preceding candidate `08f1db5...` remains validated but cannot be used to mark this new candidate's gates PASS.


## Latest exact-head evidence reconciliation — 2026-12-07 10:58 UTC

Candidate source/test SHA: `11f6bdcb17b38132f882a2d25fae8e64b6cd229f`.

- A-17 Quality: PASS — run `47802968041`; Analyze and dependency/security checks passed; 264 Flutter tests passed.
- A-18 UI Evidence: workflow PASS — run `47802967645`, artifact `16051098249`. **This is evidence generation only, not full visual acceptance.** Screenshot review found empty-square icon glyphs on Home and calendar; tracked by Issue #398 / DEF-024.
- A-15 Android Build: PASS — run `47802967514`; Debug APK artifact `16051378232`; release-candidate artifact `16051408837`.
- Emulator smoke/recovery: PASS — job `146577624626`. This is emulator-only, not A-16 physical-device acceptance.
- Release approval: BLOCKED — job `146578939062` explicitly reports `production_signing=blocked`, `approval_state=blocked-production-signing`, debug-key candidate not production-signed, `mutation_performed=none`.
- A-26 full-app unified UI: PARTIAL / NOT ACCEPTED. The screenshot defect in Issue #398 must be fixed; evidence coverage for every screen family, Light/Dark, RTL, narrow layouts, accessibility and system states is still incomplete.
- A-16: BLOCKED pending physical Android device acceptance, including reminder/medication notifications, restart, permissions, widget and backup/restore.
- A-19: PARTIAL — Issue #19 required status checks are not enforced by the current main ruleset.
- A-20: BLOCKED — Issue #185 production signing remains Owner action.
- A-22/A-23/A-24: BLOCKED or NOT RUN — no release, no post-main proof, no final Owner acceptance.
- A-27: APPROVED SCOPE / BLOCKED — Issue #292 awaits explicit canonical Task type eligibility mapping.
- A-01/DEF-014: PARTIAL/BLOCKED — 217 noncanonical refs still require ancestry/content review and safe retirement.
- A-03/A-04: current full Quality suite passed on this candidate; migration, relationship, backup/restore and fail-closed regression coverage is included in the 264-test suite. Device-level restore acceptance remains under A-16.

Continuation checklist: [YADNEGAR_MASTER_REMAINING_WORK.md](YADNEGAR_MASTER_REMAINING_WORK.md). Do not treat any RUNNING, historical, emulator-only or workflow-artifact result as a substitute for the gate explicitly described above.


## Reminder / alarm comparative audit — 2026-12-07
- YadNegar source uses one `TimelineReminderScheduler` / `AndroidLocalTimelineReminderScheduler`, persisted `TimelineItem.reminderAt`, stable payload identity and pending-notification reconciliation. Android uses `zonedSchedule` with `inexactAllowWhileIdle`; startup reconciliation is invoked from `main.dart`, and the manifest includes the plugin's scheduled-notification boot receiver plus `RECEIVE_BOOT_COMPLETED`.
- Arvin source uses a single `AndroidFollowUpReminderScheduler` / `android_alarm_manager_plus` one-shot exact wakeup alarm, stable alarm ID, `rescheduleOnReboot: true`, a background runner and persisted delivery identities. Current Arvin manifest enables the reboot receiver and declares exact-alarm and notification permissions. Its own implementation is not proof of YadNegar behavior.
- A-09/A-10 remain PARTIAL and A-16 remains BLOCKED until physical-device tests cover grant/denial, scheduled delivery and lateness, cancellation/edit, daily/weekly recurrence, reboot, app update, timezone change, restore reconciliation and duplicate prevention. See `docs/product/ARVIN_YADNEGAR_REMINDER_COMPARATIVE_AUDIT.md`.


## A-28 — Canonical Persian date/time picker UX
- Required behavior: Arvin-style Jalali month navigation with year selector, selected/today indication, valid date bounds, Persian digits and RTL; Arvin-style 24-hour clock dial with hour/minute stages, 24-hour inner ring, Persian manual HH:mm input, validation, cancel/save, and short-screen/landscape resilience.
- Integration: all existing YadNegar date/time entry points continue to use `showYadNegarPersianDatePicker` / `showYadNegarPersianTimePicker`; returned DateTime/TimeOfDay values feed existing YadNegar models without schema or scheduler changes.
- Source/test candidate: `74e4685c59c0920dbc4d39e881cbb26d896de473` (Arvin-style date and time picker implementation plus focused Jalali date and 24-hour clock widget tests).
- Current status: PARTIAL — QUALITY + UI EVIDENCE PASS ON `28744f1676c608e76730ea79b62545ddfe8c444b`; Android Build `47820858053` is still RUNNING at checkpoint. Quality `47820857869` passed Analyze and all 266 Flutter tests, including the new picker tests. UI Evidence `47820857910` passed; artifact `16059673111` includes the new date and time picker screenshots, visually reviewed. Reconcile Android Build before marking full candidate acceptance; physical-device acceptance is separate under A-16.


## Scope exclusion — 2026-12-07
- Native Android Calendar synchronization (Issue #292) is DEFERRED by explicit Owner decision D-024. It is not a required acceptance gate for the current phase. Do not implement calendar permissions, adapters, type mapping, Task entities, persistence or sync behavior in this phase.


## Exact-head update — 2026-12-07 15:00 UTC
- Current candidate: `5ab04214de11008d26dc0d2045ca61dae8e0cf7d`; Quality `47843032621` PASS (270 tests), UI Evidence `47843032619` PASS, Android Build `47843032655` PASS including emulator startup/storage recovery.
- A-15/A-17/A-18 are PASS on this exact SHA. A-16 remains BLOCKED pending physical device. A-26 remains PARTIAL pending full-app visual, accessibility, light/dark and narrow-layout acceptance. A-20 production signing remains BLOCKED (Issue #185); A-19 required-check enforcement remains PARTIAL (Issue #19); A-01 branch retirement remains PARTIAL.
- A-09 failure-safe scheduler ordering is now verified by exact-head automated tests; actual notification delivery remains unaccepted on physical Android. A-27 / Issue #292 is DEFERRED by D-024 and is not a current gate.
- PR #339 remains Draft/open/unmerged. No merge or release.


## A-26 — Full-app TimeJot visual acceptance: owner reference pack update (2026-12-07)

The Owner supplied nine TimeJot screenshots and explicitly confirmed that maximum practical visual similarity is required across **all** existing YadNegar sections, not only Home. The binding detailed contract is `docs/product/TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md` section 9 and D-020.

Required screen-family evidence:
- [ ] Events/home: search, sort, overflow, list rows, add action, selected bottom navigation.
- [ ] Timeline: date-grouped chronology, date filtering, row metadata and empty/loading/error states.
- [ ] Subject detail: title hierarchy, history chronology, next action and reminder separation, add/edit actions.
- [ ] Follow-up create/edit: compact modal/sheet, paired Jalali date/time controls, status, reminder and medication-specific states where supported.
- [ ] Search, sort, category/tag filters and archive modes.
- [ ] Project/category/tag management, including create/edit/delete and in-use protections.
- [ ] Reminders and medication history, including truthful pending/saved/error states.
- [ ] More/settings/help, backup/restore, export/PDF and their confirmation/progress/result states.
- [ ] All relevant dialogs, sheets, menus, popups, snackbars, keyboard/scroll behavior and destructive confirmations.
- [ ] Light/dark where supported, RTL, narrow viewport, accessibility and system states.

Evidence rule: generated golden/UI artifacts are not visually accepted until opened and inspected. Compare each YadNegar capture to the corresponding supplied TimeJot pattern at a comparable viewport. Do not copy TimeJot branding, English labels, unsupported fields, its two-tab navigation or incompatible data semantics. Preserve YadNegar's Events/Timeline/More navigation, Vazirmatn D-021, Arvin-derived Jalali/24-hour picker D-023, existing shared theme and canonical data core. No new schema/storage/scheduler/theme or Android Calendar sync; D-024 remains authoritative.

Latest follow-up editor evidence candidate: `86fd949d9c8e1ff4e00a1f2b1f59cfd17b498a28`; Quality and UI Evidence passed; Android Build was still running at checkpoint. Its golden asserts paired date/time controls, status and reminder fields, but artifact visual inspection is still required. Subject edit, taxonomy/project, More/settings and remaining states are not yet fully evidenced.

**A-26 status: PARTIAL / NOT ACCEPTED.** Passing workflows or a subset of screenshots do not close this full-app gate.


## A-26 live evidence update — follow-up editor candidate (2026-12-07 17:33 UTC)

- Candidate SHA: `12a26f7cdac3e86aaea76b6abe980b273d4bd7da` on canonical-development.
- UI Evidence run `47879590990`: SUCCESS. Artifact `16085554071` downloaded and visually inspected. Follow-up editor screenshot confirms a compact centered dialog, adjacent Jalali date/time controls, reminder kind, status, reminder time, recurrence and Cancel/Save in the captured state.
- Home, subject detail and Timeline captures from the same artifact were also opened for initial visual audit. These are inspection samples, not acceptance of those complete screen families or their states.
- Quality `47879591004` and Android Build `47879590985` were IN_PROGRESS at the time of this checkpoint; poll exact-head outcomes before asserting candidate-wide validation.
- [ ] Remaining A-26 families and states listed above remain open, including subject edit, search/sort/filter, taxonomy/projects, medication history, More/settings/backup/export, dialogs, narrow layouts, accessibility and dark mode where supported.

**A-26 remains PARTIAL / NOT ACCEPTED.** A passing UI Evidence run and one reviewed dialog do not satisfy full-app visual acceptance.


## A-26 live evidence checkpoint — 2026-12-07 17:36 UTC

- Exact PR #339 head reviewed: `a8585b2eef22b5d9dbe43aeb4ff35c977d20b5e7`.
- UI Evidence `47880380545`: SUCCESS; artifact `16088285724` downloaded and opened. Follow-up editor capture visually reviewed: compact centered dialog, adjacent Jalali date/time, reminder kind/status/time, recurrence and Cancel/Save remain visible. Home and subject-detail captures also received an initial visual review; neither complete screen family is accepted by this sample.
- Initial detail-screen observations: chronology and latest-follow-up context are visible; vertical density and add-action focus/outline appearance need a focused review. No accessibility, dark-mode or narrow-layout claims are made.
- Quality `47880380466`: IN_PROGRESS (Analyze passed; Test still running). Android Build `47880380482`: IN_PROGRESS (debug APK build still running). These are not pass results yet.

**A-26 remains PARTIAL / NOT ACCEPTED.** Full screen-family, state, accessibility and responsive acceptance remains open.


## بازبینی زنده پذیرش — 2026-12-07

- PR #339 head دقیق: `45c2d06b620c1c2853484bd19185c143f399178f`.
- Quality run `47883785455`: SUCCESS.
- UI Evidence run `47883785390`: SUCCESS.
- Android Build run `47883785533`: IN_PROGRESS؛ job `146855257644` در مرحله Build debug APK متوقف/در حال اجرا است. تا اتمام تمام jobهای Android، A-15/A-17/A-18 را روی این head PASS نکنید.
- A-26: PARTIAL / NOT ACCEPTED؛ موفقیت UI Evidence فقط تولید شواهد است، نه پذیرش بصری تمام صفحه‌ها و وضعیت‌ها. بازبینی واقعی تصاویر جدید، screen familyهای باقیمانده، دسترس‌پذیری، Light/Dark و اندازه باریک لازم است.
- A-16: BLOCKED تا پذیرش گوشی واقعی.
- A-19: PARTIAL / BLOCKED تا enforce شدن required checks در ruleset (Issue #19).
- A-20: BLOCKED تا تنظیم امضای production توسط مالک (Issue #185).
- A-27 / Issue #292: DEFERRED / OUT OF CURRENT PHASE طبق D-024؛ این مورد gate فاز فعلی نیست و mapping تقویم نباید توسعه یابد.
- Issue #398 بسته شده است؛ این بسته‌شدن به معنی تکمیل A-26 نیست.
- PR #339 همچنان OPEN / DRAFT / UNMERGED؛ هیچ ادغام یا انتشار مجاز نیست.


## بازبینی تصویری artifact — head 87b0dee (2026-12-07)

- UI Evidence run `47884823802`، artifact `16090360069`؛ ۸ PNG واقعی استخراج و بازبینی شدند.
- Home: جست‌وجو، فهرست موضوعات و bottom navigation سه‌گانه دیده می‌شوند؛ FAB دارای outline مشکی ضخیم است.
- Subject Detail: شرح، اقدام بعدی، یادآور، آخرین پیگیری و timeline history دیده می‌شوند؛ FAB همین outline را دارد.
- Timeline: آیتم‌ها و «ثبت سریع» دیده می‌شوند؛ دکمه ثبت سریع همان outline را دارد.
- Follow-up editor: Dialog جمع‌وجور، کنترل تاریخ/ساعت کنار هم، نوع و وضعیت یادآور، زمان و تکرار و دکمه‌های لغو/ذخیره دیده می‌شوند.
- Jalali calendar و 24-hour time picker در artifact حاضرند و خوانا هستند.
- این تصاویر نمونه‌اند؛ پوشش همه صفحه‌ها/حالت‌ها، responsive، دسترس‌پذیری و Light/Dark انجام نشده است. A-26 همچنان PARTIAL / NOT ACCEPTED.
- Quality روی همین head SUCCESS؛ Android Build هنوز در حال اجرا هنگام ثبت این بازبینی بود.

 
## Exact-head continuation — 2026-12-08 21:50 Iran time
- Candidate source/test SHA: 4f748816f037dec2083a2a0ca4687f492bdc43c4 on canonical-development; only PR #339 remains open/draft/unmerged.
- Quality run 48123130786 on predecessor f9c12534c024b2e6e3b8b91cdbe867e575493dc3 failed 283 passed / 1 failed because the test's text finder matched both parent and child reminder values. The assertion was corrected to use the child field key; latest exact-head Quality is queued.
- UI Evidence run 48123130733 on predecessor f9c1 passed; artifact 16196255893 was opened and visually reviewed (8 PNGs). Dark FAB rim is absent on Home, Subject Detail and Timeline. This does not close full-app A-26.
- Android Build run 48123130713 on predecessor f9c1 was queued. Latest exact-head runs: Quality 48123739216 QUEUED, UI Evidence 48123739217 QUEUED, Android Build 48123739273 QUEUED.
- Add Entry medication reminder clearing now verifies the correct child field by stable key. reminderAt remains the notification switch and cancellation target; scheduledAt is retained as planned-dose/history metadata; actualTakenAt remains separate.
- New Subject and Subject Edit forms now include category selection; New Subject also supports inline category creation. Reuses ManageTaxonomy and canonical TimelineItem persistence. New tests cover inline category creation and category edit. These changes are not accepted until the queued exact-head workflows pass.
- App-resume reminder reconciliation and lifecycle tests are present; real notification permission/resume/device verification remains under A-16 / Issue #224.
- A-26 remains PARTIAL / NOT ACCEPTED: subject create/edit, category display, taxonomy/projects, More/settings, backup/restore, PDF/export, remaining overlays/states, narrow viewport, accessibility and dark mode still need evidence and review.
- A-16 BLOCKED pending physical device; A-19 PARTIAL pending Required Checks enforcement; A-20 BLOCKED pending production signing; A-01 PARTIAL pending fresh provenance review of noncanonical refs.
- A-27 / Issue #292 remains DEFERRED by D-024 and is not a current gate. No attachment feature or Android Calendar sync is authorized.
- PR #339 remains OPEN / DRAFT / UNMERGED. No merge, tag or release.


## Exact-head refresh — 2026-12-08 20:37 UTC
Product source/test SHA: d2f319453083d1f011678523a1ac5c214123cfcf.

| Gate | Current status | Exact evidence / next action |
|---|---|---|
| A-01 Canonical branch and PR | PARTIAL | One open official PR #339; canonical branch is 451 commits ahead of main and 0 behind. 217 noncanonical branch refs remain to be provenance-audited/retired; no bulk deletion. |
| A-02 Architecture integrity | PARTIAL | Single TimelineItem/TimelineRepository and existing taxonomy/scheduler paths retained. Continue dependency-graph review; no parallel store introduced by category UI. |
| A-05 Home / subject UX | PARTIAL | Category now shown in subject Home card; Quality 48155159292 passed 287 tests; UI Evidence is sampled only. Full screen-family acceptance remains open. |
| A-12 Taxonomy / Projects | PARTIAL | Category create/edit/display uses ManageTaxonomy; Home and Detail display tests included in 287-pass suite. Tag/project full interaction and orphan/restore checks remain in wider acceptance. |
| A-15 Android build | RUNNING | Android Build 48155159296 on exact SHA d2f319...; await APK, emulator smoke/recovery and readiness chain. Previous SHA pass is not transferable. |
| A-16 Physical device | BLOCKED | Real-device notification permission revoke/restore, delivery, reboot, recurrence and restore checks required. |
| A-17 Quality | PASS | 48155159292 exact SHA: Analyze clean, 287 passed / 0 failed, dependency/security scan success. |
| A-18 UI Evidence | PASS — SAMPLE ONLY | 48155159318 exact SHA; eight screenshots reviewed. Full dark-theme, accessibility, narrow-screen and remaining-screen coverage still required. |
| A-19 Required checks | PARTIAL | Issue #19; owner/admin ruleset configuration and verification required. |
| A-20 Production signing | BLOCKED | Issue #185; secure owner-managed signing secrets required. |
| A-26 Unified TimeJot UI | PARTIAL | Category UI and FAB outline correction verified on exact SHA; eight light-theme screenshots are insufficient for full-app acceptance. |

No merge, tag, release or main write is authorized by this checkpoint.


## Exact-head acceptance refresh — 2026-12-08 21:04 UTC
Product source/test SHA: `f11b039aeed1b4b40b2f186a284fb37a34a83183`.

| Gate | Status | Evidence / remaining work |
|---|---|---|
| A-15 Android build | RUNNING | Android Build `48160266178` on exact SHA f11b039...; debug and release-candidate build plus emulator startup/recovery chain still running. |
| A-16 Physical device | BLOCKED | Physical notification permission revoke/restore, delivery, reboot, recurrence and restore checks. |
| A-17 Quality | PASS | Quality `48160266152`: Analyze clean; 288 passed / 0 failed; dependency/security scan success. |
| A-18 UI Evidence | PASS — SAMPLE ONLY | UI Evidence `48160266223`; artifact `16213978547`; eight images opened and reviewed, light theme only. |
| A-19 Required checks | PARTIAL | Issue #19; owner/admin ruleset configuration and read-back required. |
| A-20 Production signing | BLOCKED | Issue #185; secure owner-managed signing credentials required. |
| A-26 Unified TimeJot UI | PARTIAL | Eight sampled screens reviewed; remaining screen families, dark theme, narrow viewports, accessibility and states remain. |
| A-27 Android Calendar sync | DEFERRED / OUT OF SCOPE | D-024 and D-025; no calendar permission, adapter or synchronization. |

Earlier A-15/A-17/A-18 results for prior SHAs are historical and are not transferred to this exact candidate.


## Live exact-head acceptance refresh — 2026-12-09 00:48 Iran time
Current canonical HEAD at the start of this documentation refresh: `5bcb9135f9c8f33945d5d255b10263a6156e7f6e`. Product source/test SHA: `f11b039aeed1b4b40b2f186a284fb37a34a83183`; current head is a docs-only descendant. Exact-head workflow evidence is bound to the current documentation HEAD below.

| Gate | Status | Exact evidence / remaining work |
|---|---|---|
| A-15 Android build | PASS — candidate only | Android Build `48161106492` SUCCESS on exact HEAD; debug and release-candidate APK verification passed; emulator startup/storage-recovery proof passed. Candidate is not production-signed. |
| A-16 Physical device | BLOCKED | Physical Android permission grant/denial, notification delivery, restart/reboot, cancellation, recurrence and restore acceptance still require a real device. |
| A-17 Quality | PASS | Quality `48161106503` SUCCESS on exact HEAD; Analyze clean; job log confirms 288 passed / 0 failed; dependency/security scan passed. |
| A-18 UI Evidence | PASS — GENERATION ONLY | UI Evidence `48161106487` SUCCESS on exact HEAD. Generated screenshots do not complete the full screen-family, responsive, dark-theme or accessibility review. |
| A-19 Required checks | PARTIAL | Issue #19; owner/admin ruleset enforcement and live read-back remain required. |
| A-20 Production signing | BLOCKED | Android release-approval job emitted `approval_state=blocked-production-signing` and `debug-key-release-mode-not-production-signed`; Issue #185 requires owner-managed signing credentials. |
| A-26 Unified TimeJot UI | PARTIAL / NOT ACCEPTED | Seven-choice entry flow and shared design work are implemented, but full-app screen/state coverage, dark theme, narrow layouts and accessibility remain outstanding. |
| A-27 Android Calendar sync | DEFERRED / OUT OF SCOPE | D-024/D-025 remain binding; no calendar permission, adapter or synchronization. |

Product status remains PARTIAL. No merge, tag, release or direct main write is authorized by this checkpoint.


## Source-level acceptance gap confirmed during 2026-12-09 continuation audit
- `test/features/timeline/presentation/tracked_subject_add_entry_types_test.dart` covers all seven Add Entry choices, matching editor reopening, type/reminder-kind preservation, clearing/cancellation, and delete/undo. Its test repository is in-memory; it does not itself prove the complete UI flow against the file-backed JSON repository across app restart or prove every child record's global Timeline presentation.
- `test/features/timeline/presentation/tracked_subject_follow_up_flow_test.dart` also uses an in-memory repository. Its chooser → Follow-up form → save/display/edit assertions are useful UI-flow evidence, not restart-persistence evidence.
- Therefore, do not close the end-to-end persistence/display acceptance solely from these widget tests. Add an integrated file-backed UI/repository test (or equivalent deterministic application-level test) that saves representative records of all seven semantic choices, reconstructs the repository/application, and verifies type, parent link, occurredAt/reminderAt, timeline rendering, edit and delete/undo. Reuse the existing JSON repository; do not create a second store.


## 2026-12-09 exact-source execution update
| Gate | Status | Evidence |
|---|---|---|
| A-06 / Add Entry file-backed UI flow | RUNNING — NOT YET PASS | Commit `9c5024617763b35833f186aa2b8634e877701d42`; seven-choice widget test switched from memory fake to production JSON file repository. It reopens fresh repository instances to verify persisted type and parent relation, edit/clear/cancel, delete/undo and legacy-null date behavior. Quality run `48164722776` Analyze PASS; full tests pending at checkpoint. |
| A-18 UI evidence | PASS — EVIDENCE GENERATED / VISUAL SAMPLE REVIEWED | UI run `48164722786`, artifact `16220072646`, eight PNGs on exact source/test SHA. Home, Subject Detail, Timeline, editor, Jalali date/time/date-range pickers and latest-follow-up card reviewed. Light mode only; full A-26 remains PARTIAL. |
| A-15 Android build | RUNNING | Android Build run `48164722736` on exact source/test SHA; await APK verification and emulator recovery jobs. |
| A-26 Unified UI / Settings | PARTIAL | Source inventory correction: More bottom sheet already includes project management, plain backup, encrypted backup, encrypted restore and tools. TimelineToolsHub includes taxonomy and legacy Timeline. No dedicated general Settings/preferences screen exists; ThemeMode is hardcoded to system. Do not duplicate existing backup/export. Dark theme, narrow layouts, accessibility and full screen-family behavior remain open. |



## 2026-12-09 exact-source acceptance update — `1e854a9b8cfda3b29a703b05fee581b1fe1ea497`
| Gate | Status | Evidence |
|---|---|---|
| A-06 semantic entry UI + persistence | PARTIAL — SEPARATE CONTRACTS PASS | Existing seven-choice widget test remains deterministic/in-memory. New JSON repository test covers all seven semantic record types through AddTimelineFollowUp, fresh repository reconstruction, type/parent/time semantics, medication schedule, call edit, general reminder clear and delete. Quality `48166385988`: Analyze PASS, 289/289 tests PASS. Direct widget-to-file-backed integration remains unproven: the attempted widget file-I/O approach timed out during initial pump and was reverted without weakening assertions. |
| A-15 Android build | RUNNING | Android Build `48166386075` on exact SHA; debug APK build step still in progress. No build success claimed yet. |
| A-17 Quality | PASS | Quality `48166385988`: Analyze clean; 289 passed / 0 failed; dependency/security scan passed. |
| A-18 UI Evidence | PASS — GENERATION + SAMPLE REVIEW | UI Evidence `48166386112`, artifact `16219289800`, eight PNGs on exact SHA. Light-mode sample reviewed; A-26 remains partial. |
| A-26 TimeJot unified UI/settings | PARTIAL | More sheet already has projects, plain/encrypted backup, encrypted restore and Tools; no duplicate flows. No dedicated general Settings/preferences page; system-only ThemeMode. Dark theme, narrow viewports, accessibility and full screen-family acceptance remain open. |



## Final 2026-12-09 exact-source gate results — `1e854a9b8cfda3b29a703b05fee581b1fe1ea497`
| Gate | Status | Exact evidence |
|---|---|---|
| A-15 Android build | PASS — CANDIDATE ONLY | Run `48166386075`; debug APK `16220238630` and release-mode candidate `16221610811` built and verified. |
| Android emulator startup/recovery | PASS — EMULATOR ONLY | Job `147837458696`, artifact `16221671107`; startup, recovery, storage marker and staging cleanup passed. Physical-device testing remains separate. |
| A-17 Quality | PASS | Run `48166385988`; Analyze clean; 289 passed / 0 failed; dependency/security scan passed. |
| A-18 UI Evidence | PASS — LIGHT-MODE SAMPLE | Run `48166386112`, artifact `16219289800`, eight screenshots. Dark mode, narrow viewports and full screen-family accessibility remain unverified. |
| Release readiness | PASS — PRODUCTION BLOCKED | Artifact `16219519245` confirms candidate and smoke/recovery verified, but production signing blocked. |
| Release approval | BLOCKED — NO MUTATION | Artifact `16221465792`: `approval_state=blocked-production-signing`; debug-key release candidate not production-signed; no tag or release mutation. |
| A-06 semantic entry | PARTIAL | 289 tests green; widget type-selection test and JSON persistence test pass separately. Direct UI-widget-to-file-backed repository integration remains unproven after the real-I/O widget attempt timed out and was reverted. |
| A-16 physical device | BLOCKED | Real device notification permissions/delivery/reboot/restore acceptance remains owner/device-dependent. |
| A-20 production signing | BLOCKED | Owner-managed production signing credentials/configuration required; never request secrets in chat. |
| A-26 unified UI/settings | PARTIAL | Eight light-mode screenshots reviewed; dedicated Settings/preferences absent; dark theme, narrow viewports, accessibility and all screen families still open. |



## Latest exact-head acceptance reconciliation — `573ad6192274fd05ba68437607c300324d29b13a`
| Gate | Status | Evidence / remaining proof |
|---|---|---|
| A-06 seven semantic entry flows | PARTIAL | CI `48168794834`: 289 passed / 0 failed. Seven-choice widget test uses `_MemoryTimelineRepository`; JSON repository/migration/recovery tests are separate. Direct widget-to-production-JSON integration is still unproven. |
| A-15 Android build | PASS — CANDIDATE ONLY | Build run `48168794798`; debug APK artifact `16221612704`; release-mode candidate artifact `16222520754`. Candidate is not production-signed. |
| Android emulator startup/recovery | PASS — EMULATOR ONLY | Job `147844996420`, artifact `16220957707`. Physical-device notification/reboot acceptance remains open. |
| A-17 Quality | PASS | Run `48168794834`, job `147840810660`: Analyze PASS, 289 passed / 0 failed, dependency scan PASS, credential leakage guard PASS. |
| A-18 UI evidence | PASS — SAMPLED REVIEW | Run `48168794828`, artifact `16220444650`, 13 PNGs including dark/light, narrow Home, More sheet, Timeline and editor/date/time controls. Screenshots sampled and visually reviewed; not full accessibility or every screen acceptance. |
| A-20 production signing | BLOCKED | Exact-source approval artifact `16221278989`: debug-key release candidate; production signing blocked; no mutation. Owner-managed production signing configuration required. |
| A-26 unified TimeJot UI/settings | PARTIAL | Dark/light and narrow screenshot coverage now exists. Dedicated Settings/preferences is still absent; complete screen-family review, accessibility and owner UX acceptance remain open. |
| PR / release governance | HOLD | PR #339 open, draft, unmerged, `orchestrator:hold`; no tag/release/main mutation. |

### Evidence correction
The seven-choice widget test remains in-memory; do not describe it as an end-to-end JSON persistence test. The production JSON repository tests independently cover reopen, schema v1–v11 migration, recovery and referential integrity. These two green test families do not yet replace a direct UI-to-file-backed integration test.


## Live exact-head acceptance — 2026-12-09
| Gate | Status | Exact evidence / remaining gap |
|---|---|---|
| Canonical branch and sole PR | PASS WITH GOVERNANCE HOLD | `f3884877ae5fe7f533263a944e8f1f31da62ae2a`; PR #339 open/draft/unmerged; main untouched. Canonical branch itself is not protected. |
| CI quality | PASS | Run `48180594205`, job `147882185795`; Analyze PASS; 289 passed, 0 failed; dependency/security checks passed. |
| Android build | PASS — CANDIDATE ONLY | Run `48180594252`, job `147882185546`; debug and release-mode candidate APKs built and verified. Not production-signed. |
| Emulator smoke / recovery | PASS — EMULATOR ONLY | Job `147885535904`; no physical-device inference. |
| UI evidence capture | PASS — CAPTURE ONLY | Run `48180594226`, job `147882185349`, artifact `16226850976`, 13 screenshots. Full screen/state/accessibility acceptance remains partial. |
| Add-entry follow-up flow | PASS — IN-MEMORY UI TEST | Target test now covers chooser → follow-up → form → save/display/edit; repository is in-memory. |
| File persistence and schema | PASS — REPOSITORY TEST SUITE | Separate JSON repository tests cover reopen, schema v1–v11 migration, recovery and relationships. Direct UI-to-file-backed widget integration remains partial. |
| Settings / theme preference | PARTIAL | Tools hub has taxonomy and legacy tools; no persistent user theme preference is evidenced. |
| Production signing / release | BLOCKED | Approval artifact `16228176054`: debug-key release candidate, production signing blocked; no mutation performed. |
| Physical device / notifications | NOT RUN / OWNER DEVICE NEEDED | Emulator does not substitute for device acceptance. |
| Branch protection / required checks | NEEDS OWNER ADMIN | Integration returned 403 for branch-protection details; canonical branch currently reports unprotected. |
| Owner UX acceptance / merge | NEEDS OWNER APPROVAL | PR #339 remains draft/open/unmerged; no tag or release. |

**Exact SHA:** `f3884877ae5fe7f533263a944e8f1f31da62ae2a`. Test count is bound to this exact PR head; do not carry forward to later commits without fresh runs.


## Exact-head CI/build/UI closure — 2026-12-09
| Gate | Status | Exact evidence |
|---|---|---|
| CI | PASS | SHA `9d7777e4726e95e5a8cea4d6022f4fd24ab60405`; run `48182125808`, job `147887596122`; Analyze PASS; 289 tests passed, 0 failed. |
| Android Build | PASS — CANDIDATE ONLY | Run `48182126017`, job `147887596492`; debug and release-candidate APKs verified. |
| Emulator smoke/recovery | PASS — EMULATOR ONLY | Job `147892435421`. |
| UI evidence | PASS — CAPTURE ONLY | Run `48182126338`, job `147887597508`; artifact `16227626426`, 13 screenshots. |
| Production signing | BLOCKED | Approval artifact `16228411432`; debug-key release candidate, no production signing. |
| Persistent settings/theme | PARTIAL | No persistent user theme selector evidenced. |
| UI-to-disk integration | PARTIAL | UI test uses memory repository; JSON persistence tests are separate. |
| Device UX/notifications | NEEDS OWNER DEVICE | Emulator is not physical-device acceptance. |

TimeJot reference principles were reviewed from https://timejot.app/ and https://timejot.app/changelog/: minimal UI, light/dark themes, timeline/search/reminders/categories, visible filter chips and concise bottom sheets. These principles do not override YadNegar's scope restrictions.

## 2026-12-09 source/schema reconciliation
The current application source at `9d7777e4726e95e5a8cea4d6022f4fd24ab60405` declares `JsonFileTimelineRepository.schemaVersion = 12` and `generalReminderSchemaVersion = 12`. Historical rows referring to Schema v11 are historical checkpoints; they must not be interpreted as the current schema. Medication-history support was introduced at v11; general-reminder persistence advanced the canonical repository to v12. No schema migration or data-model change was made by this reconciliation.
Direct Add Entry widget-to-production-JSON integration remains PARTIAL: the seven-choice UI contract and JSON persistence/reopen/migration contract are separately tested, not yet proven as one integrated UI-to-disk flow.


## Exact candidate acceptance — 2026-12-09 / source-test SHA `6671172b701ac5a96110eb98fb4745d9b866ddcc`
| Gate | Status | Exact evidence / remaining proof |
|---|---|---|
| Quality / Flutter tests | PASS | CI `48243092709`, job `148094754056`; Analyze PASS; **289 passed / 0 failed**; credential guard and dependency/security scan succeeded. |
| UI evidence | PASS — CAPTURE + SAMPLED REVIEW | UI run `48243092744`, job `148094753720`, artifact `16255242611`; 13 PNGs. Light/dark Home, narrow Home, Detail, editor, More, Timeline and date/time pickers sampled. Full A-26 remains PARTIAL. |
| Android debug/release-candidate build | RUNNING AT CHECKPOINT | Android run `48243092737`; no APK pass claimed yet for this SHA. |
| Add Entry semantic UI | PASS — IN-MEMORY WIDGET CONTRACT | Seven choices, correct forms/semantic type, save, reopen editor, reminder clearing/cancellation and delete/undo are covered. |
| File persistence / schema | PASS — JSON REPOSITORY CONTRACT | All seven semantic types are written through `AddTimelineFollowUp`, reopened through a reconstructed `JsonFileTimelineRepository`, and type/parent/time/reminder semantics verified; edit, clear and delete covered. Schema v12. |
| UI-to-file-backed end-to-end widget test | PARTIAL | Production `main.dart` injects the single canonical JSON repository into UI use cases, but widget tests use memory repository; a direct widget-to-disk integration test is not yet proven. |
| TimeJot unified UI / Settings / accessibility | PARTIAL | 13 screenshot artifacts reviewed, including dark and narrow layouts. Persistent user-selectable theme/settings, all screen families, empty/loading/error states and full accessibility remain open. |
| Physical Android device / notifications | NEEDS OWNER DEVICE | Emulator evidence is not physical-device acceptance. |
| Required checks / branch rules | NEEDS OWNER ADMIN | Issue #19; connected integration cannot write/read all admin-level ruleset settings. |
| Production signing / release | BLOCKED | Issue #185; release candidate uses debug signing. No tag/release mutation. |
| Owner UX acceptance / merge | NEEDS OWNER APPROVAL | PR #339 remains Draft/open/unmerged; no merge, tag or publication. |

Schema clarification: current `JsonFileTimelineRepository.schemaVersion = 12`; historical “v11 current” entries are superseded. v11 introduced medication history; v12 added general-reminder persistence. This checkpoint made no schema migration.


## Exact candidate CI + Android evidence — 2026-12-09 / PR head `8d36853a4778488ceb3d4dc92ae47f195c455cd2`
| Gate | Result | Evidence |
|---|---|---|
| Flutter Analyze + tests | PASS | CI `48243579280`, job `148096394827`; Analyze PASS; **289 passed / 0 failed**; credential and dependency checks passed. |
| UI capture | PASS — ARTIFACT GENERATED | `48243579220`, artifact `16255621607` (399,940 bytes). New artifact visual review remains pending; earlier 13-image sample is historical. |
| Android debug APK | PASS | Android run `48243579243`, job `148096394626`; artifact `16256036567`. |
| Android release-mode candidate APK | PASS — NOT PRODUCTION SIGNED | Artifact `16255772467`; 56.8 MB; SHA-256 `9a289162636ce68144018372028b8a179813ec001af2f7d721ddea0336eac76f`. Uses debug key; production signing blocked. |
| Emulator startup/recovery/storage smoke | PASS — CI EMULATOR ONLY | Job `148099697439`: startup/recovery passed; storage marker preserved; staging cleanup passed. Physical device not tested. |
| Release readiness evidence | PASS | Job `148100480388`. |
| Release draft / approval evidence | PASS — PROPOSAL ONLY | Jobs `148100568134` / `148100674264`; proposed version `0.1.0+1`, proposed tag `v0.1.0`; no tag or release created. |
| Owner production signing | BLOCKED | Release log explicitly states debug-key candidate / production signing blocked; Issue #185. |
| Merge / publication | NOT AUTHORIZED | PR #339 open, Draft, unmerged; no merge/tag/release/publication. |

These checks are exact-head evidence for the candidate above. A successful release-mode build is not production signing, device acceptance or release authorization.


## Exact-head checkpoint — 2026-12-09 — live reconciliation on PR #339 head 67ce3c55a0f3f0dcb177a806490d2a25fa224a23

| Gate | Exact-head result | Evidence / remaining work |
|---|---|---|
| Add-entry Follow-up route | IMPLEMENTED; current full-suite verification pending | Updated regression verifies chooser → Follow-up → editor → save/display/edit. |
| Add Entry type coverage | IMPLEMENTED; current full-suite verification pending | Separate widget test covers note, follow-up, general reminder, medication reminder, call, event and idea; memory repository only. |
| Persistent theme preference | IMPLEMENTED; current full-suite verification pending | App-wide light/dark/system preference, separate settings file, visible Persian selector; no schema migration. |
| Flutter Analyze | PASS | CI `48245332747`, exact source SHA `67ce3c55a0f3f0dcb177a806490d2a25fa224a23`. |
| Flutter full tests | RUNNING | CI `48245332747`; no count or PASS claim until completion. |
| UI Evidence | PASS — ARTIFACT GENERATED AND VISUALLY SAMPLED | Run `48245332741`, artifact `16256695214`, 13 images. Full all-page/state/accessibility acceptance remains PARTIAL. |
| Android build | PASS | Run `48245332820`; debug APK and release-mode candidate verified. |
| Emulator smoke/recovery | PASS — CI EMULATOR ONLY | Job `148105153556`; physical device remains NOT RUN. |
| Release readiness / draft / approval evidence | PASS — EVIDENCE ONLY | Jobs `148105923898`, `148105975737`, `148106025053`; release approval explicitly blocked by production signing. No tag or release mutation. |
| Production signing | BLOCKED | Debug-key candidate only; Issue #185. |
| Main required checks | BLOCKED / OWNER ADMIN | Issue #19; no platform-level enforcement claimed. |
| Direct widget-to-file-backed integration | NOT PASS | Widget flow and JSON persistence tests are separate; A-06 remains open. |
| Physical-device notifications/storage | NOT RUN | Owner/device gate A-16. |
| Final UX acceptance | NOT ACCEPTED | Sampled 13 screenshots; comprehensive screen/state/accessibility review remains open. |
| Merge / release / publication | NOT AUTHORIZED | PR #339 remains OPEN / DRAFT / UNMERGED; no tag, release or main write. |


## Exact-head acceptance checkpoint — 2026-12-09 — `ab99330ef08690205fa28577a905da3374a67944`

| Area | Current status | Exact evidence / remaining condition |
|---|---|---|
| Flutter analysis and unit/widget suite | PASS | CI `48248595317`: 293 passed, 0 failed, 0 skipped; Analyze, credential scan, dependency scan passed. |
| UI evidence | PASS for captured surfaces | UI run `48248595374`: 14 tests, 15 screenshots, artifact `16258305465`; full screen/state/accessibility review remains PARTIAL (A-26). |
| Add Entry chooser | PASS for captured flow | Seven choices captured; 320×640 scroll/overflow check passed after bottom-sheet constraint fix. |
| New subject form | PASS for captured surface | TimeJot-inspired form screenshot and field-presence assertions included in UI evidence. |
| JSON persistence | PASS at use-case/repository layer | Seven types; fresh repository reopen; edit; delete; restore. UI widget flow remains a separate test, so direct widget-to-file end-to-end A-06 remains PARTIAL. |
| Android debug build | PASS | Android run `48248595325`, job `148113108286`. |
| Android release-mode candidate | PASS — not production-signed | 56,864,455 bytes; SHA-256 `5544094d9ae917a1887ba2f197531f1f937b88ce513a024432cf7e23368befeb`; debug signing configuration. |
| Emulator startup/storage recovery | PASS — CI emulator only | Job `148117140391`: startup, recovery, storage marker preservation, staging cleanup passed. Physical device remains NOT RUN (A-16). |
| Release readiness / draft / approval evidence | PASS — evidence only | Jobs `148117913874`, `148118003395`, `148118104130`; production signing explicitly blocked. No tag/release mutation. |
| Production signing | BLOCKED | Owner signing configuration required; Issue #185. |
| Required checks / branch protection | BLOCKED / OWNER ADMIN | Issue #19; main protected, canonical-development unprotected, required-check enforcement not established. |
| Full UI/accessibility acceptance | PARTIAL | 15 screenshot assets; Settings/search/filter/backup-restore/empty-error/loading/accessibility and owner acceptance remain open. |
| Merge / release / publication | NOT AUTHORIZED / BLOCKED | PR #339 OPEN / DRAFT / UNMERGED; no tag, release, main write, or public publication. |

**Overall product status: PARTIAL.** Build success and green automated evidence do not close physical-device, signing, governance, and complete UX acceptance gates.


## Live exact-head checkpoint — 2026-12-09 — PR #339 head `14d55153ca66b80b3cc4c6ce9c98a145913e7717`

| Gate | Exact-head result | Evidence / remaining proof |
|---|---|---|
| Flutter Analyze + full test step | PASS | CI `48250334548`; all quality job steps succeeded, including Analyze and Test. Test count is not exposed by the retrieved run metadata; no count is claimed. |
| Credential / dependency checks | PASS | CI `48250334548`; credential leakage guard and locked-dependency vulnerability scan succeeded. |
| UI Evidence | PASS — ARTIFACT GENERATED | Run `48250334513`; artifact `16258900440`, 459,079 bytes. Full visual review and A-26 acceptance remain PARTIAL. |
| Android build / APK evidence | IN PROGRESS AT LAST READ | Run `48250334571`; toolchain and dependency setup passed, APK build and later steps had not completed. |
| Add Entry seven-choice UI flow | IMPLEMENTED; CI PASS | Widget flow covers note, follow-up, general reminder, medication reminder, call, event and idea, including save/edit and reminder clearing/cancellation. |
| JSON persistence for seven semantic types | PASS AT USE-CASE/REPOSITORY LEVEL | `tracked_subject_add_entry_file_integration_test.dart` writes all seven through `JsonFileTimelineRepository`, reconstructs repository, verifies type/parent/time/reminder, edit, delete and restore. |
| Widget-to-production-file integration | PARTIAL | UI widget tests use an in-memory repository; the JSON integration test is separate. A single widget-to-file-backed end-to-end proof is still absent. |
| Theme preference | IMPLEMENTED; CI PASS | Light/dark/system preference persists separately from timeline data; no timeline schema migration. |
| Physical-device storage/notifications | NEEDS OWNER DEVICE | No physical-device delivery/cancel/restart acceptance evidenced. |
| Required checks / branch protection | NEEDS OWNER ADMIN | `canonical-development` remains unprotected; Issue #19. |
| Production signing | BLOCKED | Owner-managed production signing required; Issue #185. Prior candidate uses debug signing. |
| Full UI/accessibility acceptance | PARTIAL | New UI evidence artifact generated; complete screen/state/accessibility review and owner acceptance remain open. |
| Merge / release / publication | BLOCKED / NOT AUTHORIZED | PR #339 OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no main write, merge, tag or release. |

Source/test parent SHA: `ab99330ef08690205fa28577a905da3374a67944`. PR docs-only head: `14d55153ca66b80b3cc4c6ce9c98a145913e7717`. The Android workflow was still in progress at the last read; refresh its status before making any build claim.


## TimeJot reference review — official sources and observed UI — 2026-12-09

Reviewed the official product page, official changelog and publicly available Android screenshots. This is a UX reference review, not a requirement to copy TimeJot's feature set.

- Official product page: https://timejot.app/
- Official changelog: https://timejot.app/changelog/
- Official Android download page: https://timejot.app/download/
- Public UI screenshot reference: https://pbs.twimg.com/media/GMT-t5HW0AAW5Bv.jpg (timeline cards and bottom navigation); https://pbs.twimg.com/media/GX-tyDzXQAAXw0q.jpg (event editing modal); https://pbs.twimg.com/media/GX-tyFSW4AAz4rE.jpg (time picker).
- Official product description emphasizes a minimal interface, light/dark themes, timeline entries with relative elapsed time, date-range/note search, reminders, categories and quick home-screen entry. The changelog confirms timeline filter chips, concise bottom sheets, entry counts, and predictive-back behavior in recent releases.
- UI observations to adapt: compact event cards with strong title/date hierarchy; elapsed-time context adjacent to entries; one obvious primary add action; quick access to timeline/search/filter; short edit surfaces; bottom sheets with clear drag handle and bounded scrolling; consistent dark/light behavior.
- Do NOT import TimeJot features that the owner explicitly excluded: attachments/photos and their picker/storage, Android calendar synchronization, single/range date mode, seconds precision, or any parallel data engine. Numeric variables, charts, widgets and automation are not automatically in YadNegar scope; they require separate product approval.
- These references inform the A-26 review checklist; they do not prove YadNegar's UX acceptance. YadNegar still requires visual/behavioral inspection across every named screen, responsive sizes, empty/loading/error states, and accessibility.


## Live exact-head checkpoint — 2026-12-09 — `e4171615c30e337d8d33386b648ac74daa4ef021`

| Gate | Exact result | Evidence / qualification |
|---|---|---|
| Flutter Analyze | PASS | Run `48251676113`, Analyze step succeeded. |
| Flutter full test suite | IN PROGRESS | Same run; Test step still running at checkpoint. The prior 293-pass result belongs to SHA `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468`, not this head. |
| A-06 widget-to-JSON persistence | IMPLEMENTED; CI PENDING | Functional test commit `8e174f5ae25f38f5251c796e30e6d798a67ffdbb`; widget flow uses `JsonFileTimelineRepository`, and fresh repository instances verify save/edit/delete/restore. Latest descendant `e4171615c30e337d8d33386b648ac74daa4ef021` is formatting-only. |
| Seven semantic types in JSON | IMPLEMENTED; PRIOR CI PASS | Separate repository integration test verifies seven types, type/parent/reminder semantics, reconstruction, edit/delete/restore. Re-run is in progress on latest head. |
| UI evidence | PASS — GENERATED AND VISUALLY REVIEWED | Run `48251676126`; artifact `16259371253`, 459,079 bytes. Fifteen screens include light/dark, 320px narrow home, detail, chooser, editor, More sheet and Jalali pickers. Full A-26 acceptance remains partial. |
| Android build | IN PROGRESS | Run `48251676086`; toolchain/dependency setup passed, debug APK build still running. |
| Date/time controls | PASS IN CAPTURED FORMS | Calendar and clock controls remain adjacent in editor screenshots. Full behavior tests remain governed by CI. |
| Attachments restriction | PASS IN SOURCE SPOT-CHECK | File picker is used only for JSON/YDB backup restoration; no subject attachment picker/storage found in inspected app composition. |
| Physical-device storage/notifications | NOT RUN | Owner device required. |
| Required checks / branch protection | BLOCKED — OWNER ADMIN | Issue #19; canonical-development remains unprotected. |
| Production signing | BLOCKED | Owner-managed signing configuration required; Issue #185. |
| Full UX/accessibility acceptance | PARTIAL | Focused screenshots reviewed; all listed screens, states, accessibility and owner acceptance not yet closed. |
| Merge / release / publication | BLOCKED / NOT AUTHORIZED | PR #339 OPEN / DRAFT / UNMERGED with `orchestrator:hold`; no main write, tag or release. |

## Exact source checkpoint — 2026-12-09 — `385c6ea6f1371f7c5c58e47c0d2f3637001d466c`

| Gate | Result at last live read | Evidence |
|---|---|---|
| Flutter Analyze | PASS | CI `48252675193`. |
| Full Flutter tests | IN PROGRESS | CI `48252675193`; no current test count claimed. |
| A-06 widget-to-file integration | IMPLEMENTED; CI PENDING | Seven-choice UI test uses production JSON repository through a test adapter; fresh repository reads verify save/edit/delete/restore. |
| UI Evidence | PASS | Run `48252675224`; artifact `16259776911`, 15 PNGs. |
| Android build | IN PROGRESS | Run `48252675545`; toolchain/dependencies passed, debug APK build running. |
| Theme setting | IMPLEMENTED | Persistent system/light/dark preference and widget/unit tests exist. Broader Settings acceptance remains partial. |
| Required checks | BLOCKED | Ruleset `20952887` protects main only and has no required-status-check rule; Issue #19 open. |
| Production signing | BLOCKED | Issue #185 open; prior candidate debug-key signed. |
| Device acceptance | NOT RUN | Physical storage and real notification delivery/cancel/restart need owner device. |
| Full UI/accessibility | PARTIAL | 15 screenshot evidence files; complete screen/state/accessibility and owner acceptance remain open. |
| Merge/release | BLOCKED | PR #339 open/draft/unmerged with hold; no publication. |

## Current acceptance checkpoint — 2026-12-09 — `b6fbc19d00175b5d137f045e4fa8da68db6dec97`

| Gate | Result | Evidence / qualification |
|---|---|---|
| Known-good Flutter test baseline | PASS on prior code/test-equivalent SHA | Run `48251111143`, 293 tests passed on `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468`. Fresh exact-head run `48253799891` was queued. |
| Experimental widget-to-file test | NOT ACCEPTED | Runs `48252675193` and `48253161374`: 292 pass / 1 fail due pumpAndSettle timeout. Experiment reverted; no test weakened or removed from the original baseline. |
| UI Add Entry flow | PASS at widget layer | Known-good seven-choice widget test restored to its previous in-memory test harness. |
| Seven-type JSON persistence | PASS at repository/use-case layer | Separate integration test remains; production `main.dart` uses same canonical JSON repository. Direct widget-to-file test remains PARTIAL. |
| UI Evidence | PASS | Run `48253161408`; artifact `16258379773`, 15 PNGs. |
| Android build / emulator recovery | PASS on source SHA `989d70e...` | Debug and release-mode candidate verified; emulator startup/storage recovery passed. |
| Production signing | BLOCKED | Readiness artifact `16259593207`; debug-key signed candidate; Issue #185 open. |
| Theme setting | IMPLEMENTED | Persistent system/light/dark selector and tests exist. Broader settings acceptance partial. |
| Required checks | BLOCKED | Main ruleset only, no required checks; Issue #19 open. |
| Physical-device acceptance | NOT RUN | Owner device required for real notifications/storage/reboot. |
| Full UX/accessibility | PARTIAL | 15 screenshot artifacts; complete screen/state/accessibility and owner acceptance remain open. |
| Merge/release | BLOCKED | PR #339 open/draft/unmerged with hold; no publication. |


## Exact-head refresh — 2026-12-09 — `226117732e4554cdc731c7fb4db922ea1cda114d`

| Gate | Exact result | Evidence / qualification |
|---|---|---|
| Canonical branch / sole PR | PASS for route shape; cleanup PARTIAL | Current head `226117732e4554cdc731c7fb4db922ea1cda114d`; only open PR #339 → main, OPEN / DRAFT / UNMERGED, `orchestrator:hold`; main remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`. |
| Taxonomy UI behavior | IMPLEMENTED; exact-head CI PENDING | Widget tests cover category/tag create, edit, delete, empty title, in-use category protection and load-failure retry. |
| Project UI behavior | IMPLEMENTED; exact-head CI PENDING | Widget tests cover project create/edit/delete and refusal to delete a project containing tracked subjects. |
| Taxonomy / project edit-dialog lifecycle | FIX IMPLEMENTED | Text input now uses form initial values and local change state; no controller is disposed while its exit transition is active. |
| Flutter Analyze / full test suite | RUNNING ON CURRENT SHA | Current CI `48256678821`; parent SHA `e4351e619e2461a918227968874c5fa181933b14` passed Analyze and 299 tests in `48256248882`. Do not promote parent count to current SHA until exact run completes. |
| UI Evidence | PASS | Run `48256678865` on current SHA; 17 tests passed; artifact `16261261663`, 528,015 bytes. |
| Android Build | RUNNING | Run `48256678745` on current SHA; no build or APK pass claimed yet. |
| A-06 widget-to-file | PARTIAL | Seven-type UI flow and JSON repository integration remain separately tested; no direct single widget-to-production-file proof claimed. |
| A-16 / A-19 / A-20 / A-26 / DEF-014 | OPEN / PARTIAL / OWNER GATES | Physical-device acceptance, required-check administration, production signing, complete UX/accessibility acceptance, and noncanonical branch provenance audit remain open. |
| Merge / release | BLOCKED / NOT AUTHORIZED | PR #339 remains draft and held; no main write, merge, tag, or release. |

Historical failed candidate `4f8e245b641d96476f53aa4e00cfd5538f26fc07` recorded 294 passed / 5 failed because dialog text controllers were disposed before the route transition completed. This was fixed; `bb7fe8454d6a66ce49c048048b45649c803a1474` and `e4351e619e2461a918227968874c5fa181933b14` each passed 299 tests. Keep those failures in history and do not treat them as current-head results.


## Live evidence refresh — 2026-12-09 — `28613d49b41249a6a3bcbfbaa2259ff3c1673d29`

| Gate | Status | Evidence |
|---|---|---|
| Canonical branch / PR | PASS for route shape; release blocked | HEAD `28613d49b41249a6a3bcbfbaa2259ff3c1673d29`; only open PR #339 → main, OPEN / DRAFT / UNMERGED, `orchestrator:hold`; 542 ahead / 0 behind. |
| Taxonomy and project UI | IMPLEMENTED; exact-head CI pending | CRUD, in-use deletion protection, blank title and retry tests; dialog lifecycle and edit prefill fixed. |
| UI Evidence | PASS | Run `48257128257`; 17 tests passed; artifact `16261371883`, 528,015 bytes. |
| Direct Add Entry UI → JSON | PENDING | New widget integration test writes all seven entry types to the actual JSON file and reopens it; exact-head CI run `48257128351` still running. |
| Analyze / full suite | RUNNING | Exact-head run `48257128351`; parent SHA `226117732e4554cdc731c7fb4db922ea1cda114d` passed Analyze and 299 tests in `48256678821`. |
| Android Build | RUNNING | Exact-head run `48257128543`; no APK result claimed. |
| A-16 / A-19 / A-20 / A-26 / DEF-014 | OPEN / OWNER GATES | Physical device, notification acceptance, Required Checks, production signing, complete UX/accessibility acceptance and branch provenance audit remain open. |
| Merge / release | BLOCKED / NOT AUTHORIZED | No main write, merge, tag or public release. |

A-06 is still PARTIAL until the newly added direct widget-to-file test passes on this exact SHA. Keep parent SHA results distinct from exact-head evidence.

 
## Exact-head refresh — 2026-12-09 — source/test SHA `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`
| Gate | Status | Exact evidence / next action |
|---|---|---|
| Canonical route / PR #339 | PASS for route shape; merge/release BLOCKED | #339 OPEN / DRAFT / UNMERGED / `orchestrator:hold`; canonical-development → main; no main write. |
| Flutter Analyze / security | PASS | CI `48257645820`: credential guard, dependency scan and Analyze completed successfully. |
| Full Flutter tests / A-06 | RUNNING / PENDING | CI `48257645820` still at Test; no current-head count. Direct Add Entry widget→JSON test is included and must pass on this SHA. |
| UI Evidence | PASS | Run `48257645803`; artifact `16261277755`, 528,015 bytes; 17 screenshot files visually sampled. |
| Android APK build | PASS — build job only | Run `48257645796`; debug and release-mode candidate artifacts uploaded. Emulator startup/storage recovery job still running at this checkpoint. |
| Release candidate | VERIFIED CANDIDATE ONLY | Version 0.1.0+1; APK SHA-256 `3b5726041468fbd96bae3ddccf7cbda04f9250b833ece8a05de406a29f16bc96`; 56,848,155 bytes; debug-key signed, not production-signed. |
| A-16 physical-device / real notifications | NOT RUN | Owner device test required. |
| A-19 required checks | BLOCKED | Admin/ruleset action required. |
| A-20 production signing | BLOCKED | Issue #185; production secrets/signing required. |
| A-26 full UX/accessibility | PARTIAL | Screenshot evidence is not full-screen, state, accessibility or owner acceptance. |
| DEF-014 branch provenance | OPEN | Noncanonical branch audit remains separate. |
| Merge / tag / release | BLOCKED / NOT AUTHORIZED | Preserve PR draft and hold; no merge, tag, release or publication. |

 
## Android evidence update — 2026-12-09 — exact source/test SHA `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`
| Gate | Updated status | Evidence |
|---|---|---|
| APK build / artifact verification | PASS | Android run `48257645796`; build job successful; candidate artifact `16261907895`. |
| Emulator startup / storage recovery | PASS — CI emulator only | Android run `48257645796`, job `android-smoke-recovery` completed successfully. Does not close physical-device A-16. |
| Release readiness evidence | PASS — candidate readiness only | Android run `48257645796`, release-readiness job successful. Candidate is still debug-key signed; production signing blocked. |
| Release draft / approval evidence | RUNNING at last read | Remaining workflow jobs not yet complete; no tag, GitHub Release or publication. |
| Full Flutter tests | RUNNING | CI run `48257645820` remains at Test; no current-head count. |

 
## Final Android workflow result — 2026-12-09 — source/test SHA `d24b01ee3d9e29583ef1ceeec3bad518c2c71912`
| Gate | Final status | Evidence |
|---|---|---|
| Android Build workflow | PASS | Run `48257645796`, conclusion SUCCESS. |
| APK build / artifact verification | PASS | Debug and release-mode candidate artifacts uploaded. |
| Emulator startup / storage recovery | PASS — CI emulator only | Job `android-smoke-recovery` SUCCESS. Physical-device acceptance remains NOT RUN. |
| Release readiness / draft / approval evidence | PASS — evidence only | Jobs `release-readiness`, `release-draft`, `release-approval` SUCCESS. No tag/release/publication. |
| Production signing | BLOCKED | Candidate APK is debug-key signed; Issue #185 remains open. |
| Full Flutter tests | RUNNING | CI `48257645820` still at Test; do not claim current-head test count. |


## YadNegar Simple acceptance addendum — D-026 / Issue #562

The following acceptance gate applies only to the separately installable **یادنگار نسخه ساده** app target. It does not replace or reduce any acceptance requirement for the full YadNegar application.

| ID | Gate | Acceptance evidence required | Current status | Evidence / next action |
|---|---|---|---|---|
| YS-00 | YadNegar Simple overall acceptance summary | Separate applicationId/app label; isolated local data/preferences; Event + Entry CRUD; Jalali date and 24-hour time; chronological per-Event history; blank Entry defaults to «پیگیری»; save closes the editor immediately; swipe either direction on an Event row opens quick Entry; no timezone label; simple search; TimeJot-referenced UI; side-by-side install with full YadNegar; exact-SHA tests, Android build and APK verification | PARTIAL — CURRENT HEAD QUALITY FAIL (335 PASS / 1 FAIL) | Source/test SHA `ebc57a9e95b31acd94110fafe093c512730ed5a8`: CI FAIL 335/1 (run `48678051420`); UI Evidence SUCCESS (`48678051259`); Android Build SUCCESS (`48678051258`) with emulator side-by-side/data-isolation/recovery proof. Physical-device and full UX acceptance remain pending. |

A-27 is not PASS until the full YadNegar app and YadNegar Simple both build and install side-by-side, their local data remains isolated across restart, all Event/Entry acceptance tests pass, and UI evidence is reviewed on the exact candidate SHA.


## YadNegar Simple — live exact-head reconciliation — 2026-12-11

Simple acceptance uses the non-colliding identifier **YS-01**. Existing A-27 remains the deferred Android Calendar synchronization gate under D-024; it is not the Simple app gate.

| Gate | Current status on source SHA `ebc57a9e95b31acd94110fafe093c512730ed5a8` | Evidence / next action |
|---|---|---|
| YS-01 scope, separate app ID and data boundary | IMPLEMENTED / EMULATOR VERIFIED | App IDs `com.mobinpda.lab.yadnegar` and `com.mobinpda.lab.yadnegar.simple`; Android smoke/recovery run `48678051258` verifies side-by-side install and Simple data isolation. Physical device remains NOT RUN. |
| YS-02 Event/Entry CRUD and persistence | AUTOMATED / EMULATOR PASS | Android smoke/recovery job passed; widget/repository tests mostly pass on exact head. Physical-device cold restart remains NOT RUN. |
| YS-03 Jalali date/time, edit and history order | PARTIAL — CI FAIL | One widget assertion fails because the same Jalali date text appears twice (history content and edit form); scope the finder to the edit form without weakening date/time validation. |
| YS-04 Home elapsed-time label | IMPLEMENTED / TESTED | Persian digits; Jalali year/month/day breakdown; no «گذشته»; no count; below date/time. |
| YS-05 Per-Entry elapsed-time in detail | IMPLEMENTED / TESTED | Each Entry uses its own timestamp and shared elapsed-time logic. |
| YS-06 History sort control | IMPLEMENTED / UI EVIDENCE PASS; QUALITY BLOCKED | Sort icon beside History search; newest-first default and oldest-first option. Re-run full CI after fixing YS-03. |
| YS-07 Backup export/import | AUTOMATED WIDGET COVERAGE; HANDS-ON PENDING | Export/restore boundaries covered; invalid restore must preserve existing Event data. Complete actual device export/import acceptance. |
| YS-08 UI/UX and accessibility | PARTIAL | UI Evidence run `48678051259` SUCCESS; complete TimeJot comparison, all states, narrow screens, light/dark and accessibility review plus Owner acceptance remain open. |
| YS-09 production artifact | CANDIDATE VERIFIED / RELEASE BLOCKED | Android Build run `48678051258` SUCCESS; Simple APK SHA-256 `104ab451cd8edf54ae0d16e98682062fa7f64bcf81ec676d0d11b23a19dbd824`; debug-key signed, not production-signed. Issue #185. |

Exact-head workflows: Quality `48678051420` FAIL (335 passed / 1 failed); UI Evidence `48678051259` SUCCESS; Android Build `48678051258` SUCCESS. Do not mark YS-01 ACCEPTED or product RELEASED while any required row is partial/blocked.

Repository governance blockers remain Issue #19 (Required Checks administration), Issue #185 (production signing), and DEF-014 (noncanonical branch provenance audit). PR #339 remains OPEN / DRAFT / UNMERGED / `orchestrator:hold`; no merge, tag or publication.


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


| A-29 | سه روش برنامه مصرف دارو (D-053 / Issue #1460) | فرم ایجاد و ویرایش هر سه روش را انتخاب/ذخیره/بازیابی کند؛ dailyTimes با ساعت‌های دقیق قابل‌تنظیم و بدون shift؛ fixed-from-first با anchor اولین actualTakenAt ثابت؛ floating با anchor آخرین actualTakenAt؛ زمان ایجاد یادآور هرگز anchor نباشد؛ planned/actual/reminder و history مستقل بمانند؛ restart/backup/restore و اعلان با یک Timeline/repository/scheduler canonical | IMPLEMENTED — EXACT-SHA AUTOMATED PASS ON fcbf2d77; DEVICE/OWNER ACCEPTANCE PENDING | Exact source/test SHA `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`: CI #49812315620 SUCCESS (443 Full tests + Simple Quality), UI Evidence #49812315693 SUCCESS, Android Build #49812315794 SUCCESS (all six jobs). D-053 three modes, first-real-consumption anchor, floating re-anchor, editable daily clock times, legacy compatibility, planned/actual/reminder separation and edit-preservation regressions are covered by the exact candidate. Real-device notification/restart and hands-on backup/restore remain open. |


| A-30 | مقدار مصرف دارو: واحدهای آماده و سفارشی | مقدار عددی و واحد جدا باشند؛ پنج واحد آماده و ورود دستی واحد دلخواه پشتیبانی شود؛ مقدار و واحد در فرم ویرایش، جزئیات، سوابق، restart و backup/restore پایدار بمانند | IMPLEMENTED — AUTOMATED BOUNDARY/PERSISTENCE TESTS PASS ON 99f6833; DEVICE ACCEPTANCE PENDING | CI 49635481601 passed 429 Full tests and 38 Simple tests, including medication amount/unit validation, persistence and encrypted backup/restore coverage. Explicit child-reminder edits now validate before repository upsert; null, non-finite, zero/negative amount and empty unit are rejected without replacing the stored record. |


| A-31 | ساخت خودکار اولین نوبت با نخستین «مصرف کردم» (D-047) | در موضوع دارویی بدون رکورد فرزند، نخستین کلیک پنجره «ثبت مصرف دارو» را باز کند؛ لغو بدون تغییر؛ تأیید یک رکورد مصرف‌شده بسازد؛ Home و Detail یکسان؛ تاریخچه نخست scheduledAt برابر موعد صریح موضوع یا null در نبود آن و actualTakenAt زمان واقعی؛ موعد بعدی طبق الگوی دارو؛ جلوگیری از duplicate و حفظ fail-closed برای رکوردهای مبهم | IMPLEMENTED — EXACT-SHA AUTOMATED PASS ON 99f6833; DEVICE ACCEPTANCE PENDING | CI 49635481601, UI 49635481640 and Android 49635481608 all passed on the same SHA. Cancel/confirm, first actual consumption, schedule preservation and fail-closed handling have automated coverage; physical notification/restart/backup-restore acceptance remains open. |


| A-32 | یکپارچگی انتخاب روش دارو در Create/Edit | مسیر «موضوع جدید ← یادآور دارو» حفظ شود؛ روش برنامه‌ریزی در همان فرم ایجاد و فرم ویرایش یکسان و قابل‌بازیابی باشد؛ dailyTimes و دو نوع interval فیلدهای لازم و validation درست داشته باشند؛ هیچ کنترل یا فرم موازی ساخته نشود | IMPLEMENTED — EXACT-SHA AUTOMATED PASS ON 99f6833; DEVICE ACCEPTANCE PENDING | سه روش در فرم‌های موجود Create/Edit پیاده شده‌اند؛ CI 49635481601 (429 Full + 38 Simple)، UI 49635481640 و Android 49635481608 همگی روی همین SHA موفق‌اند. مسیر Home حفظ شده و فرم/مدل/scheduler موازی اضافه نشده است. |


| A-34 | نام فارسی میانبر اندروید | نام Full در لانچر «یادنگار» و نام Simple «یادنگار نسخه ساده» باشد؛ applicationIdها مستقل بمانند؛ نام واقعی APK در Debug و Release بررسی شود | PASS — EXACT-SHA APK METADATA CHECK ON 99f6833 | Android Build 49635481608: بررسی metadata هر دو Debug APK و Release candidate برای نام فارسی Full/Simple و applicationIdها موفق شد. نصب/به‌روزرسانی روی گوشی واقعی همچنان بخشی از A-16 است. |


| A-35 | D-052 — shared subject/follow-up date-time editor | Full subject and follow-up editors use the same RTL-friendly date/time component; paired controls only when width is bounded and >=340dp; narrow/unbounded constraints fall back safely to vertical layout; no infinite width/height, overflow or sheet-layout exception; planned medication time, actual consumption and reminder remain semantically separate; Light/Dark, narrow/wide and create/edit states are covered | PARTIAL — RESPONSIVE DATE/TIME LAYOUT AUTOMATED PASS ON df3808f; REMAINING FORM/GROUPING + DEVICE ACCEPTANCE OPEN | Shared component `timeline_editor_fields.dart` is used by Follow-up Editor and Subject Edit. Root constraint failure from b1da77e was corrected in df3808f. CI 49644024557, UI Evidence 49644024492 and Android Build 49644024510 all SUCCESS on exact source SHA df3808f. Broader form hierarchy/planned-time/reminder grouping and physical-device/owner acceptance remain open. |
| A-36 | Owner-approved P1–P4 priority model (Issue #1457) | Persist priority on root subject; default P3 for new subjects and safe P3 fallback/migration for legacy missing values; edit/display/filter via existing canonical model/repository; preserve backup/restore; keep priority independent of follow-up status, waiting_for_response, type, medication adherence and completion; use semantic theme tokens and approved colors; text label accompanies color; Full only, Simple isolated | IMPLEMENTED — EXACT-SHA AUTOMATED VALIDATION PASSED; DEVICE/OWNER ACCEPTANCE PARTIAL | Implementation lineage `665e27b2c6359da1f364305f23b01e556f63339a` is an ancestor of the exact validated candidate `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` (31 commits ahead, zero behind). CI #49812315620 SUCCESS (443 Full tests + Simple Quality), UI #49812315693 SUCCESS and Android #49812315794 SUCCESS (all six jobs) on the candidate. Root-only P1–P4, P3 default/legacy fallback, schema v16 persistence/backup path, create/edit/QuickCapture, Home filter/shared badge/detail and Light/Dark semantic colors remain in the candidate. Simple remains untouched. Device/owner, focused RTL/narrow-width and practical backup/restore acceptance remain open; Issue #1457 stays PARTIAL. |

## Checkpoint 84 — 2026-12-15 — exact-SHA validation and D-052 scope reconciliation

- Source/test SHA: 99f68333b29e1e1daeee7f22cea06c619cafba25; documentation HEAD before this update: 5419f083a7315191453ea8e2500ec34211f3ddd5.
- CI 49635481601: SUCCESS — 429 Full tests + 38 Simple tests; analysis, dependency scan and credential guard passed.
- UI Evidence 49635481640: SUCCESS.
- Android Build 49635481608: SUCCESS — all six jobs passed. Full launcher «یادنگار» and Simple launcher «یادنگار نسخه ساده» were verified in Debug and Release candidate APK metadata.
- Emulator smoke/recovery, side-by-side installation and Simple data-isolation assertions passed. They do not replace physical-device acceptance.
- Release approval job explicitly reports production_signing=blocked, approval_state=blocked-production-signing and release_status=candidate-ready-production-release-blocked; no tag/release mutation occurred.
- A-29 duplicate corrected: Home bottom-navigation inset is now A-33; A-29 remains D-053. A-30…A-32 statuses reconciled; A-34 added for launcher labels.
- D-052 clarification from owner-approved Issue #1401: each actual consumption must be a separate chronological, editable event at the same level as ordinary follow-ups. Current source renders each MedicationConsumptionRecord as its own keyed card, sorts it with follow-ups by occurrence time, and edits by stable record.id; it preserves sibling events and active reminder fields through the existing Timeline record path. Do not expand this into a new independent persisted TimelineItem or second repository unless the owner explicitly approves that data-model change. Remaining D-052 work is the shared subject/follow-up editor redesign, responsive paired date/time controls, and coherent planned-time/reminder grouping.
- PR #339 remains OPEN / DRAFT / UNMERGED / orchestrator:hold. Physical-device acceptance, real notification/cancel/restart, practical encrypted backup/restore, full UX/accessibility and owner acceptance remain open. Issue #19 and DEF-014 remain open; production signing is mandatory before public release.


## Live status reconciliation — Checkpoint 122 — 2026-12-16

The latest Full candidate is `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`: CI #49812315620 SUCCESS (443 Full tests + Simple Quality), UI Evidence #49812315693 SUCCESS, Android Build #49812315794 SUCCESS (all six jobs terminal). A-29 / D-053 and A-36 / P1–P4 automated validation are evidenced on this SHA; device/owner and practical backup/restore acceptance remain partial. Historical YS-03/YS-06 failures above refer to older Simple candidates and must not be read as the latest Full candidate's status. Simple-specific acceptance still requires its own current exact-SHA evidence and physical acceptance; Full evidence does not substitute for Simple acceptance. Pre-final-checkpoint audited HEAD `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79` was a docs-only descendant; subsequent checkpoint reconciliation commits are also docs-only. See Checkpoint 122 for exact-main, device, private-beta and public-release gates.


Checkpoint 122 final audit correction: pre-final-checkpoint canonical HEAD `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79` is 20 commits ahead of tested app SHA `fcbf2d77...`, with docs-only changes. No app/test/workflow/dependency files changed in that range.
