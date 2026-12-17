# YadNegar — Defect Register
Last reconciled: 2026-12-07
This is the only canonical defect/blocker register. Keep one row per independently verifiable defect or release blocker. Link evidence and update status only after verification.

| ID | Severity | Area | Defect / gap | Current evidence / tracking | Status | Exit criteria |
|---|---|---|---|---|---|---|
| DEF-001 | P0 | Integration governance | More than one open PR and many active-looking branches; no single canonical development route yet | Live audit: 219 branch refs; exactly 1 open PR (#339 official); #331 incorporated and closed, #335 merged into canonical-development and closed; 12 legacy PRs closed but branch refs retained | PARTIAL / BRANCH CLEANUP BLOCKER | One canonical branch; one official PR to main; all other PRs closed or incorporated and closed; all noncanonical refs audited and safely deleted/archived |
| DEF-002 | P1 | CI | Android Build path filter previously omitted test-only changes | Fix from PR #331 is present in canonical-development; Android Build #491 completed on candidate SHA `8c3fb60ccabf3b62e798a08d044f80b37c57a605` | RESOLVED / VERIFIED ON CANDIDATE | Keep `test/**` covered by pull_request and push triggers; regression-check workflow changes. |
| DEF-003 | P1 | Data integrity | Relationship validation and restore safeguards need canonical integration | PR #335 changes are in canonical-development; Quality #849 passed full Flutter tests on candidate SHA `8c3fb60ccabf3b62e798a08d044f80b37c57a605` | RESOLVED / AUTOMATED VALIDATION PASSED | Preserve strict relationship validation and fail-closed restore; physical-device acceptance remains tracked separately. |
| DEF-004 | P1 | Home / Timeline UX | TimeJot-inspired Events/Timeline implementation not yet accepted on one stable canonical SHA | Home UI and screenshot evidence passed on candidate SHA `8c3fb60ccabf3b62e798a08d044f80b37c57a605`; global Timeline/date-filter edge acceptance remains incomplete in matrix A-06/A-07 | PARTIAL / GATING | Complete global Timeline interaction, date+query composition, inclusive end-date and accessibility acceptance; then obtain Owner acceptance. |
| DEF-005 | P1 | Notifications / alarms | YadNegar uses one persisted Timeline reminder scheduler with `inexactAllowWhileIdle`; actual delivery and restart/restore remain unaccepted on real hardware. The previously identified cancel-before-reschedule failure-safety defect has been corrected in canonical source and covered by automated tests. | Exact source/test candidate `5ab04214de11008d26dc0d2045ca61dae8e0cf7d`; Quality `47843032621` PASS (270 tests); Issue #224. | PARTIAL — SOURCE SAFETY FIX VERIFIED; PHYSICAL DELIVERY OPEN | Keep one scheduler. Complete physical-device tests for notification delivery/timing, permission grant/denial, reboot/app update, recurrence, edit/cancel, restore reconciliation and medication history. Do not claim exact delivery: current mode remains `inexactAllowWhileIdle`. |
| DEF-006 | P1 | Android release | Production signing credentials not confirmed | Issue #185 open | BLOCKED / OWNER ACTION | Owner configures signing material in GitHub Secrets; no secrets pasted into chat |
| DEF-007 | P1 | Release governance | Required status checks not platform-enforced in main ruleset | Issue #19 open; repository ruleset/write capability must be rechecked | OPEN / PLATFORM GAP | Required checks enforced by ruleset, or documented verified alternative with explicit risk acceptance |
| DEF-008 | P2 | Calendar | همگام‌سازی با تقویم اندروید در فاز فعلی موردنیاز نیست و به آینده موکول شده است | تصمیم صریح مالک محصول در 2026-12-07؛ D-024 و Issue #292 | DEFERRED / OUT OF CURRENT SCOPE | فقط با دستور صریح مالک برای فاز آینده دوباره بازبینی شود؛ تا آن زمان هیچ کد، permission، mapping یا تغییر مدل داده ایجاد نشود. |

| DEF-009 | P2 | Attachments | Per-entry photos/attachments not supported in confirmed canonical model | TimeJot adaptation matrix | FUTURE SCOPE | Approved attachment model, storage limits, backup/export policy, migration and tests |
| DEF-010 | P2 | Measurements | Typed numeric variables and charts not supported in confirmed canonical model | TimeJot adaptation matrix | FUTURE SCOPE | Approved typed-variable schema, units, validation, history and aggregation semantics |
| DEF-011 | P1 | Delivery | No verified official production release in current audit | Release blockers #185/#19; release API not yet checked in this checkpoint | NOT VERIFIED | Production signed artifact, provenance, checksum, release manifest, GitHub Release and rollback monitoring evidence |
| DEF-012 | P1 | Product acceptance | Current canonical acceptance is fragmented across old documents/checklists | Many historical docs and stale continuation branches; unified matrix created in this consolidation | OPEN | All gates tracked only in `docs/ACCEPTANCE_MATRIX.md`; superseded checklists clearly marked historical |
| DEF-013 | P2 | Legacy governance | Open factory/automation/documentation PRs and old branches can be mistaken for product-development lanes | Open PRs #209–#283 group; many branches and stale documents | OPEN / CLASSIFY | Classify as incorporated, duplicate, historical, blocked or close-not-planned; do not delete before source/value audit |

## Register rules
- Defect IDs are stable and never reused.
- Do not close a defect because a PR was created or a workflow started.
- IMPLEMENTED is not ACCEPTED.
- Every status change must cite a commit SHA, workflow run, test/device evidence, or explicit Owner decision.
- No weakening or deletion of assertions to close defects.


## Additional governance blockers
- DEF-014 | P1 | Branch hygiene | 217 non-main/non-canonical refs remain in the repository branch inventory; many are historical feature/automation branches, some may contain unique unmerged work. Open PR count is now 1, but branch cleanup is not complete. | BLOCKED pending ancestry/content audit and branch-delete-capable operation. Do not bulk-delete.
- DEF-015 | P1 | Consolidation | PR #331 is incorporated in canonical-development; PR #335 merged into canonical-development only. | RESOLVED for PR consolidation; combined candidate checks must pass.


## Latest verified acceptance status (2026-12-06)
- DEF-004: UI implementation tests now pass on candidate SHA f3828bf496f234aa2a9ea93d10cd0ee80c4104bd; this evidence becomes stale after the checkpoint commit.
- DEF-003: relationship validation / Restore safeguards merged into canonical-development via PR #335, not yet Owner-accepted.
- DEF-002: test/** Android workflow path filter incorporated in canonical-development; exact SHA Android workflow validation is running.
- DEF-015: RESOLVED — both staging PRs closed; only official PR #339 remains open.
- DEF-014: OPEN — branch cleanup and provenance audit remain incomplete.
- DEF-005, DEF-006, DEF-007, DEF-008, DEF-011: remain open/blocked as described above; DEF-008 scope is approved but implementation is blocked on the canonical Task mapping.


## Data-integrity execution — concurrent repository access
- DEF-016 | P1 | Concurrent storage transactions | Public repository operations previously performed independent read-modify-write sequences without a shared per-file transaction queue. Concurrent writes from separate JsonFileTimelineRepository instances targeting the same file could interleave and overwrite one another. | Implemented on canonical-development: all public read and mutation operations share a static per-absolute-file-path queue. Regression tests cover 40 concurrent upserts across two repository instances and concurrent medication consumption preserving both history events. | RESOLVED / VERIFIED — exact-head Quality run `47771094934` on `344fae412d8ed1ae855edb0b99b238d619990003`; full suite 260 passed, including concurrent-write regression. |

- DEF-017 | P2 | Timeline date/time test expectations | Twelve existing widget tests expected Gregorian/Latin dates after Timeline labels were localized to Jalali/Persian digits. Assertions were corrected without changing production behavior or removing tests. | Exact-head Quality `47771094934` and UI Evidence `47771094927` passed on `344fae412d8ed1ae855edb0b99b238d619990003`; full suite 260 passed. | RESOLVED / VERIFIED ON EXACT HEAD |


- DEF-018 | P1 | Timeline Jalali default picker contract | `TimelineHome` default callbacks used Flutter Gregorian date/date-range/time pickers for Timeline range filtering, quick-capture occurred-at and quick-capture reminders, despite D-007 requiring the shared Persian/Jalali picker. | FIX IMPLEMENTED on canonical-development in `6518f80faf579c04c9fd52da45bd972009506c67`: delegate to existing `pickPersianTimelineDateRange`, `pickPersianTimelineDateTime`, and `pickPersianFutureReminderDateTime`; injectable callbacks preserved; no parallel picker or storage changes. | RESOLVED / VERIFIED on exact SHA 3a6ecaee54a629005d604ae6fa18aa97d28161ce: Quality 47785032552 passed 264 tests, UI Evidence 47785032380 passed, Android Build 47785032512 and emulator smoke/recovery 146516628865 passed.

- DEF-019 | P2 | Taxonomy dialog controller lifecycle | `TaxonomyManagementScreen._draftDialog` created a `TextEditingController` but did not dispose it when category/tag create/edit dialog closed, including cancel. | FIX IMPLEMENTED on canonical-development in `30f04ce680ba81eac72562006920c93ea2a07d7e`: await `showDialog` within `try/finally` and always dispose controller; persistence behavior unchanged. | RESOLVED / AUTOMATED VALIDATION PASSED — exact-source SHA `f0ed0ac7fa20abaf503992c4743b5a4845296ece`; Quality #917 / run `47719941728` SUCCESS, UI Evidence #371 / run `47719941829` SUCCESS, Android Build #557 / run `47719941755` SUCCESS (all jobs, including emulator storage recovery, release-readiness evidence and release-draft/rollback evidence). Physical-device and full-app D-020 acceptance remain separate gates.

- DEF-020 | P2 | Duplicate subject title in detail header | Subject Detail rendered the subject title in both the AppBar and summary Card. | The title remains only in the AppBar; summary begins with description/metadata. Exact-head Quality `47771094934`, UI Evidence `47771094927`, and Android Build `47771094980` all passed on `344fae412d8ed1ae855edb0b99b238d619990003`. | RESOLVED / VERIFIED ON EXACT HEAD |

## Exact-source validation update — 2026-12-07
- DEF-020 is RESOLVED for the narrow duplicate-title defect. Regression test and production UI correction are validated by all three green workflows on source/test SHA `f0ed0ac7fa20abaf503992c4743b5a4845296ece`; the current canonical HEAD `6fe6ed9094e585a34d1296ab08a37984c668caf7` adds documentation-only commits after that tested source.
- Quality #917 / `47719941728`: SUCCESS; Analyze and full Flutter Test passed.
- UI Evidence #371 / `47719941829`: SUCCESS.
- Android Build #557 / `47719941755`: SUCCESS across Android build, emulator startup/storage recovery, release-readiness, release-draft and approval/rollback evidence jobs.
- These results do not complete D-020/A-26 full-app UI acceptance and do not replace physical-device, production-signing, required-check enforcement or Owner acceptance gates.


- DEF-021 | P1 | Forward-compatible recovery / data loss | Unsupported newer primary or staged `.tmp` snapshots could previously be downgraded/replaced by an older backup during recovery. | Fixes preserve unsupported primary/staged snapshot and backup bytes and fail closed. Exact-head Quality run `47771094934` passed both primary and staged forward-schema preservation tests on `344fae412d8ed1ae855edb0b99b238d619990003`. | RESOLVED / VERIFIED ON EXACT HEAD |

- DEF-021 follow-up: the same downgrade path also existed when the primary file was missing and a staged .tmp snapshot used an unsupported newer schema: _recoverMissingPrimary() deleted the staged file as generic FormatException and promoted the older backup. Fixed in ceca5622d6138c12ae052078ad66293c0256e823 by explicitly rethrowing UnsupportedTimelineStorageSchemaException before deleting the staged file; regression test in 986eeb2dadd75366f9f5e32e402d169709ac3761 asserts primary remains absent and both staged and backup bytes remain unchanged. Exact-head test validation pending.


- DEF-022 | P1 | Global Timeline navigation / test harness timeout | File-backed subject/follow-up seeding was awaited directly inside `testWidgets` fake-async; real file I/O could not complete reliably. After moving seeding into `tester.runAsync`, the end-to-end path reached all seven diagnostic stages; the remaining failure was a broad title finder that counted the still-mounted underlying Timeline route as well as Subject Detail. | Test-only fixes: commit `3920dc0abab35ebacdb8648c59b18b9999ca9b13` wraps file-backed seed operations in `tester.runAsync`; commit `344fae412d8ed1ae855edb0b99b238d619990003` scopes the title assertion to unique key `tracked-subject-detail-title`. Quality run `47771094934` passed all 260 tests and logs stages 1–7 through the follow-up history row. No production code or timeout was weakened. | RESOLVED / VERIFIED ON EXACT HEAD |


- DEF-022 diagnostic follow-up — 2026-12-07: the instrumented run on SHA `b05e06f72d2dcdd94dfe8a4c771a3104092380b8` did **not** execute Flutter Test. Quality run `47766380323` failed earlier at Analyze because seven temporary `print` markers triggered `avoid_print`; Test was skipped. UI Evidence run `47766380393` passed. Android Build run `47766380365` passed, including emulator storage-recovery smoke and release evidence packaging. Replaced only those test diagnostic calls with Flutter `debugPrint` in commit `540c0c008fbe3a2e537439a3447783617210092e`; no production code, test assertions, or timeout thresholds changed. DEF-022 remains OPEN; await Quality on the corrected exact SHA and inspect stage markers if test executes.


## Exact-head closure checkpoint — 2026-12-07 07:34 UTC
- DEF-016 concurrent file transactions: RESOLVED; Quality run `47771094934` passed concurrent repository-instance writes and medication-history preservation.
- DEF-017 Jalali/Persian date test expectations: RESOLVED; exact-head Quality and UI Evidence passed.
- DEF-021 unsupported forward-schema primary and staged snapshot preservation: RESOLVED; both byte-preservation/fail-closed regressions passed on exact SHA `344fae412d8ed1ae855edb0b99b238d619990003`.
- DEF-022 Global Timeline vertical slice: RESOLVED; all seven diagnostic stages and full 260-test suite passed on the same SHA. Root cause was fake-async file seeding plus an ambiguous global finder, not a production Timeline data/navigation defect.
- DEF-018 Persian/Jalali default picker coverage remains OPEN pending explicit default-path widget acceptance. Product/device, release signing and governance blockers remain open.

## Branch inventory — provenance only, not deletion authorization
- Live inventory: 219 refs; 217 are non-main/non-canonical. Across 171 PRs, only #339 is open. Exact branch-head matches: 136 branches match merged PR heads, 33 match closed-unmerged PR heads, 48 have no exact PR-head match.
- These are provenance buckets only; they do not prove each branch full ancestry or that all unique content was preserved. Continue compare/content review before retirement. The connected GitHub tools currently expose no branch-delete operation; do not rewrite refs as a substitute for safe deletion.

## Android bottom navigation safe-area defect — 2026-12-07
- DEF-023 | P2 | Home / Android system navigation inset | Emulator screenshot showed the Home bottom NavigationBar labels behind the Android system navigation bar. Root cause: the Scaffold bottomNavigationBar subtree had its ordinary bottom padding removed; a standard SafeArea therefore saw zero inset.
- Production correction: 03a3cf9f7c08323c8b1145ce2b4604d11e5e7155 reserves 80 + viewPadding.bottom; 3a6ecaee54a629005d604ae6fa18aa97d28161ce sets SafeArea(maintainBottomViewPadding: true) so system viewPadding is respected.
- Regression test: 9963c934297d4630f02bc2bdd80fc78dd64a07c2 simulates a 24px bottom system inset and asserts the NavigationBar remains 80px tall and ends above the system region.
- Exact candidate 3a6ecaee54a629005d604ae6fa18aa97d28161ce: Quality 47785032552 PASS (264 tests); UI Evidence 47785032380 PASS; Android Build 47785032512 PASS; emulator startup/storage recovery 146516628865 PASS. Exact-run screenshot inspected; all three labels are fully visible above the Android system navigation bar.
- Status: RESOLVED / VERIFIED on exact candidate. Physical-device acceptance remains separate.

## Exact candidate closure — 2026-12-07 09:06 UTC
- Candidate SHA 3a6ecaee54a629005d604ae6fa18aa97d28161ce: Quality 264/264 PASS; UI Evidence PASS; Android Build PASS; emulator startup/recovery PASS.
- DEF-018 Persian/Jalali default picker coverage: RESOLVED.
- DEF-023 bottom-navigation system inset: RESOLVED.
- DEF-016/017/021/022 remain RESOLVED on the broader exact test suite.
- Release approval remains blocked by debug-key signing; physical-device acceptance, A-26 full UI acceptance, Issue #19 ruleset enforcement, Issue #292 calendar mapping and safe retirement of 217 noncanonical refs remain open.


## Live reconciliation — 2026-12-07 09:33 UTC
- Canonical HEAD: `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`; sole open PR: #339 (Draft, unmerged); total refs: 219, noncanonical refs: 217; total PRs: 171, open PRs: 1.
- Branch-head provenance: 136 exact matches to merged PR heads; 34 exact matches to closed-unmerged PR heads; 48 no exact PR-head match. This does not establish ancestry or preservation of unique content. Branch deletion/archive mutation is unavailable in the connected GitHub toolset; do not bulk-delete or claim archival.
- Latest exact-head gates: Quality #47790619107 PASS (264 tests; Analyze clean; dependency/security scan PASS); UI Evidence #47790619140 PASS; Android Build #47790619282 IN PROGRESS at debug APK build. Do not mark Android build complete until all jobs and artifacts are verified.
- DEF-001 / DEF-014 remain PARTIAL / BLOCKED: one official development route and one open PR are established, but 217 noncanonical refs remain and have not all received ancestry/content review or safe retirement.
- DEF-004 / A-26 remain PARTIAL: full-app TimeJot-style migration, light/dark, accessibility, narrow layouts and all screen-family evidence are not fully accepted.
- DEF-005 / A-16 remain OPEN / BLOCKED pending physical Android tests for reminders, medication consumption, restart, permission denial and restore.
- DEF-006 / Issue #185 remains BLOCKED pending Owner-managed production signing; debug-key artifacts are not production releases.
- DEF-007 / Issue #19 remains OPEN: active main-protection ruleset requires PRs and blocks deletion/non-fast-forward, but does not enforce required CI status checks; ruleset write is unavailable.
- DEF-008 / A-27 remains APPROVED SCOPE / BLOCKED: TimelineItemType has no Task type; owner mapping decision is required before calendar sync implementation.
- DEF-011 / A-20/A-22 remain NOT RELEASED / BLOCKED pending production signing, device acceptance, final manifest/approval and Owner acceptance.
- Data core audit: Schema v11 single TimelineItem/JsonFileTimelineRepository; root subjects + FollowUps, optional Project/Category/Tag links; no independent Task entity or parallel store. Relationship, concurrent-write and fail-closed recovery protections are present in source and covered by automated tests.


## 2026-12-07 candidate update — 3c583ca8df676f1cb1c1bf731b5f5d2368967e09
- DEF-004 / A-26: PARTIAL. The subject detail, follow-up editor and subject edit forms received one consistent lower-noise UI slice; UI Evidence #47792099133 PASS. This is not full-app acceptance.
- DEF-005 / A-16: BLOCKED pending physical-device acceptance.
- Exact-head CI #47792099151: Analyze PASS; Flutter Test still RUNNING. Do not claim test suite passed.
- Exact-head Android #47792099139: debug APK build RUNNING. No APK artifact verified yet.


## Regression root cause and correction — 2026-12-07
- DEF-004 / A-26 remains PARTIAL. The 3c583 UI slice removed Cards and converted history to compact rows. UI evidence passed; Analyze passed.
- CI failure: `tracked_subject_medication_consumption_test.dart:205` could not find a ListTile descendant under `follow-up-med-1` because the stable key was moved onto ListTile during wrapper removal.
- Fix committed `08f1db5090cf9824b10009aac1ddab0cf2f9c097`: keep the stable key on the parent Padding wrapper. This preserves existing test and interaction contract; full CI revalidation remains mandatory.

## Follow-up row-key regression — exact-head closure 2026-12-07

- DEF-022: RESOLVED / VERIFIED on source/test SHA `08f1db5090cf9824b10009aac1ddab0cf2f9c097`. Quality run `47792605260` passed the full 264-test suite; UI Evidence `47792605354` and Android Build `47792605374` also passed on the same SHA.
- Root cause was a widget test's stable row-key descendant contract. The key was restored to the Padding ancestor; no production persistence or medication-history logic was altered.
- Android emulator smoke/recovery passed on the same SHA. Physical-device acceptance remains separately blocked.
- DEF-004 / A-26 remains PARTIAL: full-app TimeJot-style acceptance across all screens, light/dark, accessibility and narrow layouts is not complete.
- DEF-005 / A-16 remains BLOCKED pending physical-device acceptance.
- DEF-006 / Issue #185 remains BLOCKED pending Owner-managed production signing.
- DEF-007 / Issue #19 remains OPEN pending required-check enforcement.
- DEF-014 remains BLOCKED pending safe provenance/content audit and retirement of noncanonical branch refs.
- DEF-008 / Issue #292 remains blocked pending canonical TimelineItem/Task eligibility decision; no auto-sync inferred.

## Shared UI consistency follow-up — 2026-12-07

- DEF-004 / A-26 remains PARTIAL. A further coherent slice on `d42656aedc6de57053e0bfdb274f80ddcded5405` removes the Timeline's per-row Card treatment and removes the Subject Home's feature-local NavigationBar theme override, returning both to the shared list and app-theme language.
- A targeted regression assertion protects the no-Card Timeline row contract while preserving the row key.
- Exact-head Quality `47797230731`, UI Evidence `47797230668` and Android Build `47797230669` were RUNNING when recorded. Do not mark the slice verified until all three finish successfully.


## Master continuation reconciliation — 2026-12-07

- Canonical remaining-work register: [YADNEGAR_MASTER_REMAINING_WORK.md](YADNEGAR_MASTER_REMAINING_WORK.md). Use it as the execution checklist; this Defect Register remains the defect/blocker authority.
- Latest exact candidate `11f6bdcb17b38132f882a2d25fae8e64b6cd229f`: Quality run `47802968041` PASS (264 tests); UI Evidence `47802967645` PASS; Android Build `47802967514` PASS; emulator smoke/recovery job `146577624626` PASS.
- Release approval evidence on this candidate explicitly blocks production signing (`debug-key-release-mode-not-production-signed`); no release mutation occurred.
- DEF-004 / A-26 remains PARTIAL. The actual UI Evidence screenshot shows empty-square glyphs for visible app icons; successful screenshot generation does not establish visual acceptance.

- DEF-024 | P1 | UI / icon rendering | Material/icon glyphs appear as empty square placeholders across Home (search, subject type, navigation, add) and Jalali calendar in the exact UI Evidence screenshots. Source uses Flutter `Icons.*` and `uses-material-design: true`; root cause is not yet isolated. | Issue #398; exact screenshot artifact `16051098249`, UI Evidence run `47802967645`, source/test SHA `11f6bdcb17b38132f882a2d25fae8e64b6cd229f`. | OPEN / BLOCKS A-26 | Reproduce on exact Android APK/emulator; inspect icon font asset packaging, Theme/IconTheme/font-family leakage and evidence renderer; fix root cause without violating D-021 Vazirmatn text font; add icon rendering regression and inspect fresh Android screenshots; run exact-head Quality/UI/Android gates. |

## Live blockers re-confirmed — 2026-12-07

- A-16 / Issue #224: real-device notification, medication reminder, restart, permission and backup/restore acceptance remains outstanding; emulator evidence is not a substitute.
- A-19 / Issue #19: main ruleset does not enforce required CI status checks; ruleset write capability unavailable in connected tools.
- A-20 / Issue #185: production signing remains blocked pending Owner-managed secret configuration.
- A-27 / Issue #292: approved calendar contract remains blocked until canonical Task eligibility is explicitly mapped by Owner.
- DEF-001 / DEF-014: 217 noncanonical refs remain; provenance buckets are not full ancestry/content audit. No bulk deletion; current connected tooling has no safe branch-delete operation.
- A-26: full-app TimeJot-inspired screen-family, light/dark, narrow-layout, accessibility and system-state acceptance remains PARTIAL.


## Owner scope decision — 2026-12-07
- DEF-008 / Issue #292: همگام‌سازی تقویم در فاز فعلی لازم نیست و DEFERRED است. این موضوع مانع ادامه توسعه یا پذیرش فاز فعلی نیست. هیچ تغییر فنی برای تقویم مجاز/لازم نیست مگر با تصمیم صریح بعدی مالک.


## Exact-head update — 2026-12-07 15:00 UTC
- Candidate `5ab04214de11008d26dc0d2045ca61dae8e0cf7d`: Quality 270 tests PASS (`47843032621`); UI Evidence PASS (`47843032619`); Android Build and emulator startup/storage recovery PASS (`47843032655`).
- DEF-005 is no longer an uncorrected source-ordering defect: desired reminders are scheduled before stale cleanup, and an existing reminder is not pre-cancelled before replacement. Physical notification delivery/restart/restore remains OPEN under Issue #224 / A-16.
- DEF-008 remains DEFERRED / OUT OF CURRENT SCOPE under D-024. Historical references to approved calendar scope or Task mapping do not apply to this phase.
- PR #339 remains OPEN / DRAFT / UNMERGED; production signing remains blocked by Issue #185; required checks remain a platform gap under Issue #19; full UI and physical-device acceptance remain outstanding.


## بازبینی وضعیت عیب‌ها و موانع — 2026-12-07

- Issue #398 (مربع‌های خالی آیکون Material) اکنون CLOSED است؛ از فهرست blockerهای باز خارج شود. بسته‌شدن آن A-26 را به‌تنهایی PASS نمی‌کند.
- A-26 / DEF-004 همچنان PARTIAL: کل رابط باید با مرجع ۹ تصویر TimeJot، همه خانواده صفحه‌ها و وضعیت‌ها، RTL، Light/Dark، اندازه باریک و دسترس‌پذیری بررسی شود. outline ضخیم مشکی FAB/quick-capture هنوز نیازمند ریشه‌یابی است؛ آن را بی‌بررسی با حذف focus indicator اصلاح نکنید.
- A-16 / Issue #224: پذیرش گوشی واقعی برای اعلان‌ها، یادآور دارو، permission، restart/reboot، recurrence، ویرایش/لغو، restore و جلوگیری از اعلان تکراری باز است.
- A-19 / Issue #19: required status checks در ruleset اصلی هنوز enforce نشده؛ اقدام مدیریتی لازم است.
- A-20 / Issue #185: production signing باز و وابسته به اقدام امن مالک است.
- Issue #292 / A-27: DEFERRED طبق D-024؛ نه defect باز فاز جاری است و نه مانع release فعلی.
- DEF-001/DEF-014: ممیزی کامل ancestry و محتوای یکتای branch refهای غیرcanonical انجام نشده است. عدد 217 ref غیرcanonical فقط snapshot قبلی است؛ حذف گروهی ممنوع.
- Exact-head جاری در زمان ثبت: Quality و UI Evidence موفق؛ Android Build در حال اجرا روی `45c2d06...`. نتیجه نهایی Android بعد از اتمام run ثبت شود.


## مشاهده تازه — FAB outline در سه صفحه

Artifact UI Evidence `16090360069` روی head `87b0dee71e6dcc6eb35a1e826bf5a3cbd8da882f` باز و بررسی شد. outline مشکی ضخیم در Home، Subject Detail و Timeline دیده می‌شود. منبع سه کنترل از FloatingActionButton استاندارد Flutter استفاده می‌کند؛ تم مشترک `YadNegarTheme` تنظیم `floatingActionButtonTheme` اختصاصی ندارد. این شواهد وجود مسئله بصری مشترک را تأیید می‌کنند، اما علت را مشخص نمی‌کنند. Focus/highlight mode، ThemeData defaults و تفاوت renderer باید جداگانه بررسی شوند. نشانه focus را کورکورانه حذف نکنید. A-26 همچنان PARTIAL.


## DEF-025 — dark outline on floating actions — 2026-12-08
- DEF-025 | P2 | UI / FloatingActionButton rendering | A thick dark outline is visibly rendered around Home and Subject Detail floating actions; similar appearance was previously observed on Timeline quick-capture. | Issue #453; UI Evidence run `48021002891`, artifact `16150490587`, exact SHA `fe80b11b502872a9a01be7a33d66d82537a949b5`. | OPEN / BLOCKS A-26 | Reproduce in a focused widget test and Android capture; inspect FAB shape/theme/state/renderer; identify the responsible layer before changing code; preserve keyboard/accessibility focus; add regression tests for circular and extended FABs; inspect fresh screenshots at matching viewport. Do not treat #398 icon-glyph closure as resolving this separate issue.

 
## Live defect disposition — 2026-12-08 21:50 Iran time
- DEF-025 / Issue #453: SOURCE FIX APPLIED; VISUAL CHECK PASS ON PREDECESSOR; exact-head automated validation pending. Flutter 3.35 FAB shadowColor was locally overridden on Home, Subject Detail and Timeline extended Quick Capture; focus/splash behavior remains. UI Evidence artifact 16196255893 on predecessor 4081abe5f2759f60ea7119adf4fb0c00afd08e26 was opened and the dark rim is absent in all three captures. Keep Issue #453/A-26 open until latest exact-head Quality, UI Evidence and Android Build complete.
- Medication reminder clear semantics: reminderAt null cancels/disables notification; scheduledAt is separate planned-dose/history metadata and must be preserved when only reminderAt is cleared; actualTakenAt remains the real consumption time. The integration test targets the child reminder field by key after a previous ambiguous text finder matched two widgets.
- Subject category form gap: category selection and inline category creation are now implemented in New Subject; category selection/edit is implemented in Subject Edit. Uses existing ManageTaxonomy and canonical TimelineItem storage. New widget tests added. Exact-head verification pending; category display on Home/Detail and full screen-family visual review remain open under A-26.
- Issue #451 resume reconciliation source and widget tests are present in canonical-development; physical permission round-trip and actual notification behavior remain open under A-16 / Issue #224.
- Latest source/test candidate SHA 4f748816f037dec2083a2a0ca4687f492bdc43c4; docs-only descendant currently advances the PR head. Exact-head Quality 48123739216, UI Evidence 48123739217 and Android Build 48123739273 were QUEUED at the last source/test checkpoint. A docs-only update does not validate the source/test candidate.
- Product status remains PARTIAL; A-26 PARTIAL; physical-device acceptance BLOCKED; production signing Issue #185 BLOCKED; required-check enforcement Issue #19 PARTIAL; PR #339 Draft/open/unmerged; no release.


## Live disposition refresh — 2026-12-08 22:00 Iran time
- Current canonical HEAD before this register refresh: `34d592c85f47d0f56cdd77bca1e081b81b183abb`; latest source/test candidate: `f7bc52f245ffcedd00d20bf2558fda5c91a0dfb0` (documentation-only descendants do not alter product source).
- DEF-025 / Issue #453: source fix applied on Home, Subject Detail and Timeline quick-capture; predecessor UI artifact `16196255893` inspected and the former dark rim is absent in those three captures. Keep PARTIAL until latest exact-head gates and broader light/dark + accessibility review.
- Entry-type test: 283 passed / 1 failed on predecessor `8fc735ca...`; failure was a wrong expected call count (3 legitimate schedule upserts for create, edit and Undo). Updated expected count and explanatory comment in `f7bc52f...`; exact-head validation is pending.
- Subject category selection and inline category creation are implemented for create/edit using existing ManageTaxonomy; widget tests added. Exact-head validation pending.
- Exact-head workflow run set on `4361f636...`: Quality `48124277675`, UI Evidence `48124277759`, Android Build `48124277620`; queued/in progress at last check. The branch has since received documentation-only checkpoint commits; fresh runs for the current docs head are required.
- PRODUCT remains PARTIAL; A-26 remains PARTIAL. Physical-device reminder acceptance, production signing (#185), required-check enforcement (#19), owner UX approval and explicit merge/release authorization remain open. PR #339 remains the only open PR, Draft and unmerged.


## Exact-head defect disposition — 2026-12-08 20:37 UTC
- DEF-025 / Issue #453 — CLOSED / VERIFIED on source/test SHA d2f319453083d1f011678523a1ac5c214123cfcf. UI Evidence 48155159318, artifact 16212476619, eight images reviewed; former dark FAB rim absent in Home, Subject Detail and Timeline. The narrow defect is resolved; A-26 remains PARTIAL.
- Category presentation gap — IMPLEMENTED, automated verification PASS on exact SHA d2f319...: category labels are now shown in Home and Subject Detail using existing ManageTaxonomy. Quality 48155159292: 287 passed / 0 failed.
- Recovery escalation Issue #521 — CLOSED / SUPERSEDED by exact-head Quality PASS; no tests removed or weakened.
- Issue #451 — SOURCE + AUTOMATED TESTS VERIFIED on d2f319...; keep OPEN for real-device notification permission and delivery acceptance.
- Android Build 48155159296 — RUNNING on d2f319... at this checkpoint; no exact-head APK/smoke pass claimed.
- Product remains PARTIAL. A-16 device acceptance, A-19 required-check enforcement, A-20 production signing and A-26 full UI acceptance remain open. PR #339 remains draft/open/unmerged.


## Exact-head regression update — 2026-12-08 21:04 UTC
- New regression commit `f11b039aeed1b4b40b2f186a284fb37a34a83183` adds a widget flow for editing a legacy child record with null `occurredAt` and a future `reminderAt`; it asserts the date/time remain blank, the reminder remains unchanged, and scheduler reconciliation schedules only the reminder.
- The same test file now covers clearing a general reminder, preserving `occurredAt`, cancelling the old schedule and preventing rescheduling after Undo.
- Quality run `48160266152` on exact SHA f11b039...: SUCCESS, Analyze clean, 288 passed / 0 failed. UI Evidence `48160266223`: SUCCESS; eight screenshots opened/reviewed. Android Build `48160266178` still running at this checkpoint.
- Issue #451 source and automated resume tests remain verified; physical-device permission/delivery validation remains open. Issue #224 remains open for physical-device medication reminder acceptance.
- No source evidence justifies closing the full UI acceptance gate A-26. Product remains PARTIAL.


## Live exact-head defect / blocker reconciliation — 2026-12-09 00:48 Iran time
- Exact current canonical HEAD at checkpoint start: `5bcb9135f9c8f33945d5d255b10263a6156e7f6e`; product source/test SHA `f11b039aeed1b4b40b2f186a284fb37a34a83183` is its source/test ancestor. The current head differs only by documentation changes.
- Quality `48161106503`: SUCCESS, Analyze clean, 288 passed / 0 failed. UI Evidence `48161106487`: SUCCESS (generation only). Android Build `48161106492`: SUCCESS including debug/release-candidate verification and emulator startup/storage recovery.
- Release approval evidence from job `147819629733` explicitly blocks production publication: `approval_state=blocked-production-signing`; `production_signing=blocked`; blocker `debug-key-release-mode-not-production-signed`. No release mutation occurred.
- DEF-005 / A-09 / A-10: source-side scheduler cancellation and reminder-history regressions are included in the 288-pass suite; real-device delivery, permission, reboot/restart and restore acceptance remain OPEN.
- DEF-006 / Issue #185: BLOCKED — production signing requires owner-managed credentials.
- DEF-007 / Issue #19: PARTIAL — platform-enforced required checks still require owner/admin verification.
- DEF-014: OPEN — noncanonical branch provenance audit and safe retirement remain incomplete; do not bulk-delete refs.
- A-26 / DEF-004: PARTIAL — generated UI evidence is not full TimeJot acceptance; remaining screen families, dark theme, narrow viewports, accessibility and empty/loading/error states remain.
- Product remains PARTIAL; PR #339 remains OPEN / DRAFT / UNMERGED. No merge, tag, release or main write.


## Source-level UI / persistence audit findings — 2026-12-09
- A-26 remains PARTIAL. Inspection of `lib/features/timeline/presentation/timeline_tools_hub.dart` at product source SHA `f11b039aeed1b4b40b2f186a284fb37a34a83183` shows the More hub currently exposes only two destinations: taxonomy management and legacy Timeline tools. This does not yet demonstrate the requested complete More/settings/help experience; inventory and consolidate the actual reachable backup/export/settings routes before designing new navigation.
- The seven-choice Add Entry widget test and the tracked-subject follow-up flow test use in-memory repositories. They validate choice/form/type semantics and edit behavior, but do not alone prove the entire UI-to-file-backed JSON persistence/reopen/global-Timeline path. Acceptance Matrix now records this as an explicit remaining verification requirement.
- No code was changed as part of this source audit; no source behavior is claimed fixed. Reuse existing TimelineItem, JsonFileTimelineRepository, TimelineToolsHub and current backup/export flows; do not create a second store or duplicate tools.


## 2026-12-09 continuation findings
- DEF-015 / A-26 clarification: the actual More bottom sheet in `tracked_subject_home.dart` already exposes Project management, plain backup, encrypted backup, encrypted restore and Tools. `TimelineToolsHub` itself contains Taxonomy and legacy Timeline destinations. Prior note about More not demonstrating backup routes is superseded; do not build duplicate backup/export UI.
- A dedicated Settings/preferences page is absent. `YadNegarApp` currently sets `themeMode: ThemeMode.system`; user-selectable theme preferences are not implemented. Keep this in A-26 and do not add a second preference store without a data/architecture decision.
- A-26 still open: dark-mode evidence, all screen families and states, narrow viewport behavior, semantics/accessibility, and complete interactive acceptance are not proven by the eight light-mode screenshots.
- File-backed Add Entry UI regression coverage was added in commit `9c5024617763b35833f186aa2b8634e877701d42`; quality Analyze passes, full tests pending. Do not close the gap until exact-head Quality completes successfully and confirms test totals.


## Final exact-source status — 2026-12-09 / SHA `1e854a9b8cfda3b29a703b05fee581b1fe1ea497`
- A-15: PASS — debug APK and release-mode candidate verified (Android run `48166386075`).
- Emulator startup/storage recovery: PASS — `147837458696`; marker preserved and staging files cleaned. This is not physical-device notification proof.
- A-17: PASS — 289 passed / 0 failed, Analyze clean (`48166385988`).
- A-18: PASS as eight light-mode screenshot artifacts (`48166386112`); full A-26 remains PARTIAL.
- Production release: BLOCKED — release approval artifact `16221465792` explicitly says `approval_state=blocked-production-signing`; debug-key candidate is not production-signed; no mutation performed.
- A-06: PARTIAL — widget UI contract and file-backed JSON persistence contract pass separately. Direct widget-to-production-file repository integration is still unproven; prior widget file-I/O attempt timed out during initial pump and was reverted.
- Remaining: A-16 physical-device notification/reboot/restore, A-19 required checks/branch protection owner verification, A-20 production signing, A-26 dark/narrow/accessibility/full screens and dedicated Settings/preferences, DEF-014 branch provenance audit, Owner UX acceptance.


## Live blocker reconciliation — 2026-12-09 / source-test SHA `6671172b701ac5a96110eb98fb4745d9b866ddcc`
- Quality is verified on this SHA: CI `48243092709`, Analyze PASS, 289 tests passed / 0 failed; dependency/security and credential checks passed.
- UI Evidence is verified on this SHA: run `48243092744`, artifact `16255242611`, 13 PNGs. Sampled current screenshots show consistent Vazirmatn/RTL and light/dark surfaces; the former heavy FAB rim is not visible in the sampled captures. Full A-26 is not closed.
- Android Build `48243092737` was still running at this reconciliation; no APK/emulator pass is claimed for this SHA.
- DEF-UI-SETTINGS / A-26: dedicated persistent user-selectable theme/settings remains absent; complete screen-family, empty/loading/error and accessibility acceptance remains open. Existing More sheet already provides project management, plain backup, encrypted backup/restore and Tools; do not duplicate these.
- DEF-ENTRY-INTEGRATION / A-06: production `main.dart` wires the same `JsonFileTimelineRepository` into the Add Entry UI use cases. Seven-choice widget coverage and seven-type JSON reconstruction coverage pass separately; direct widget-to-file-backed automated integration remains unproven. Do not weaken tests or create a second store.
- A-16 / Issue #224 and #451: scheduler reconciliation and automated lifecycle/reminder tests exist; physical-device permission, actual notification delivery, reboot/restart and restore acceptance remain owner-device tasks.
- A-19 / Issue #19: required status checks are not platform-enforced; owner/admin ruleset action required.
- A-20 / Issue #185: production signing remains blocked pending owner-managed signing credentials; no secret values should be placed in chat or repository.
- DEF-014: legacy noncanonical branch provenance/content audit remains incomplete; prior count of 217 noncanonical refs is a historical snapshot, not a current inventory. No bulk deletion.
- Product remains PARTIAL. PR #339 remains OPEN / DRAFT / UNMERGED; no merge, tag, release, publication or main write.


## Updated exact-head evidence — 2026-12-09 / PR head `8d36853a4778488ceb3d4dc92ae47f195c455cd2`
- CI `48243579280`: Analyze PASS, **289 tests passed / 0 failed**, credential guard and dependency scan PASS.
- Android `48243579243`: debug APK and release-mode candidate APK built; candidate artifact is 56.8 MB, SHA-256 `9a289162636ce68144018372028b8a179813ec001af2f7d721ddea0336eac76f`. It is debug-key signed; production signing remains BLOCKED (Issue #185).
- Emulator smoke/recovery job `148099697439`: startup and recovery PASS, storage marker preserved, staging cleanup PASS. Do not describe this as physical-device validation.
- Release readiness, release draft and release approval evidence jobs succeeded. Version `0.1.0+1` / tag `v0.1.0` are proposals only; no tag or release was created.
- UI evidence artifact `16255621607` was generated successfully. Its newest screenshots have not yet been visually reviewed; previous sampled review does not close A-26.
- Still open: A-06 direct widget-to-disk end-to-end test; A-16 physical-device notifications/storage; A-19 admin-required checks; A-20 production signing; A-26 complete screens/states/accessibility and persistent user theme/settings; DEF-014 noncanonical branch provenance audit.
- PR #339 remains OPEN / DRAFT / UNMERGED. No main write, merge, tag, release or publication.


## Live checkpoint — 2026-12-09 — live reconciliation on PR #339 head 67ce3c55a0f3f0dcb177a806490d2a25fa224a23

- Current PR head is `67ce3c55a0f3f0dcb177a806490d2a25fa224a23`. PR #339 is OPEN / DRAFT / UNMERGED; main SHA remains `bc97f20525d56dfadd5bb17914b728c11d3fdc30`.
- Theme preference is implemented app-wide with a Persian selector and tests; current exact-head full CI is still running, so do not mark it verified until run `48245332747` completes.
- Add-entry chooser regression and seven-type Add Entry coverage are present. The seven-type widget test uses an in-memory repository; direct widget-to-JSON-file integration remains open (A-06).
- UI Evidence `48245332741` succeeded; artifact `16256695214` contains 13 screenshots and has been visually sampled. It does not close full UI/accessibility acceptance (A-26).
- Android run `48245332820` completed all jobs successfully, including emulator startup/recovery, release-readiness, release-draft and release-approval evidence. Emulator job `148105153556` is CI-only, not a physical-device test.
- Release candidate is debug-key signed: APK SHA-256 `9f98b9c4c8891f2abfc06b313fd99c3d992e2f516c154f409cccf847ce48f764`; production signing blocked (A-20 / Issue #185). Approval evidence job `148106025053` reports `blocked-production-signing`; no tag, release or other mutation occurred.
- A-19 remains open because required checks are not platform-enforced and Ruleset write access is unavailable. A-16 physical-device notification/storage acceptance remains open. DEF-014 noncanonical branch provenance audit remains incomplete.
- Product status remains PARTIAL. No merge, tag, release, publication or main write.


## Live defect and blocker reconciliation — 2026-12-09 — `ab99330ef08690205fa28577a905da3374a67944`

### Resolved with exact evidence
- **DEF-ADD-ENTRY-SHEET-OVERFLOW:** FIXED. The seven-choice Add Entry bottom sheet now uses scroll-controlled bounded height and a scroll view. UI evidence at 412×915 and narrow 320×640 passed; exact-head UI run `48248595374`.
- **DEF-THEME-WIDGET-FAKE-ASYNC:** TEST-HARNESS FIXED. Theme preference file I/O now runs outside widget fake-async; exact-head CI `48248595317` is green.
- **DEF-ADD-ENTRY-JSON-PERSISTENCE:** VERIFIED at use-case/repository layer. Seven record types preserve type, parent, occurredAt/reminderAt semantics, medication metadata, and JSON persistence across fresh repository instances; edit/delete/restore included. This does not claim a single widget-to-file integration test; A-06 remains partial.

### Open / owner or broader acceptance gates
- **A-06:** PARTIAL — UI flow and JSON persistence verified separately; direct widget-to-file integration proof remains open.
- **A-16:** PARTIAL — CI emulator startup/recovery passed; physical device and real notification delivery/cancel/restart remain untested.
- **A-19 / Issue #19:** BLOCKED — required checks/branch rules require administrator action; canonical-development is unprotected.
- **A-20 / Issue #185:** BLOCKED — production signing configuration/secrets not supplied; candidate is debug-key signed.
- **A-26:** PARTIAL — 14 UI evidence tests and 15 screenshots; comprehensive settings, search/filter, backup/restore, error/empty/loading states, accessibility and owner UX review remain open.
- **DEF-014:** OPEN — noncanonical branch provenance/content audit remains separate.

### Exact-head evidence
- CI `48248595317`: 293 passed, 0 failed, 0 skipped; Analyze and security scans passed.
- UI `48248595374`: 14 tests passed, 15 screenshots; artifact `16258305465`.
- Android `48248595325`: all five jobs passed; release candidate built and emulator smoke/recovery passed.
- Candidate APK SHA-256: `5544094d9ae917a1887ba2f197531f1f937b88ce513a024432cf7e23368befeb`; debug-key signed, not production-signed.

No merge, tag, release, signing mutation, or public publication was performed.

## Live correction — 2026-12-09 — `385c6ea6f1371f7c5c58e47c0d2f3637001d466c`

- **DEF-ENTRY-INTEGRATION / A-06:** implementation advanced from separate UI and repository tests to a widget-level seven-choice Add Entry flow backed by `JsonFileTimelineRepository`. The test adapter uses `WidgetTester.runAsync` for file I/O. It verifies fresh-repository reads after save/edit, delete and undo restore. Exact-head CI `48252675193` was still running; keep status IMPLEMENTED / CI PENDING until it completes successfully.
- **DEF-UI-SETTINGS / A-26:** previous notes saying persistent theme selection was absent are superseded. `TimelineToolsHub` has a persisted system/light/dark selector backed by `ThemeModePreference`; unit/widget tests cover persistence and app-wide theme update. A broader Settings surface and complete screen/state/accessibility review remain PARTIAL.
- Latest UI Evidence `48252675224` succeeded with artifact `16259776911` (15 PNGs). Latest Android Build `48252675545` was still running at last read.
- Prior candidate `1e0d30a36b94abf01f7c3be1fd5b20a8ccbe9468`: CI 293 tests passed; Android build and emulator startup/storage-recovery passed. Production release approval explicitly blocked by debug-key signing.
- A-16 physical-device tests, A-19 required-check administration (Issue #19), A-20 production signing (Issue #185), A-26 full UX/accessibility and DEF-014 branch provenance remain open.

## Live correction — 2026-12-09 — `b6fbc19d00175b5d137f045e4fa8da68db6dec97`

- **DEF-ENTRY-INTEGRATION / A-06:** the attempted widget-to-production-file test was not reliable under Flutter fake-async. Exact runs `48252675193` and `48253161374` each reported 292 passed / 1 failed due to pumpAndSettle timeout in the experimental test. The experimental test code was reverted in `b6fbc19d00175b5d137f045e4fa8da68db6dec97` to the known-green UI widget harness. The separate JSON repository/use-case integration test remains intact for all seven semantic types and fresh repository reconstruction/edit/delete/restore. Production main.dart wiring uses the canonical JSON repository. Keep A-06 PARTIAL; do not claim a direct widget-to-file test.
- **DEF-UI-SETTINGS / A-26:** previous claim that persistent theme selection was absent is superseded. TimelineToolsHub has a persisted system/light/dark selector via ThemeModePreference with unit/widget tests. Broader settings and full screen/state/accessibility review remain PARTIAL.
- UI evidence `48253161408` PASS; artifact `16258379773`, 15 PNGs. Android `48252079511` PASS for build/candidate/emulator recovery on SHA `989d70e...`; release readiness blocks production signing, artifact `16259593207`.
- Exact-head CI for restored test baseline `48253799891` was queued at last read. Earlier known-good baseline run `48251111143`: 293 passed.
- A-16 device acceptance, A-19 required-check administration (Issue #19), A-20 production signing (Issue #185), A-26 full UX/accessibility and DEF-014 branch provenance remain open.
