# YadNegar — Defect Register
Last reconciled: 2026-12-06
This is the only canonical defect/blocker register. Keep one row per independently verifiable defect or release blocker. Link evidence and update status only after verification.

| ID | Severity | Area | Defect / gap | Current evidence / tracking | Status | Exit criteria |
|---|---|---|---|---|---|---|
| DEF-001 | P0 | Integration governance | More than one open PR and many active-looking branches; no single canonical development route yet | Live audit: 219 branch refs; exactly 1 open PR (#339 official); #331 incorporated and closed, #335 merged into canonical-development and closed; 12 legacy PRs closed but branch refs retained | PARTIAL / BRANCH CLEANUP BLOCKER | One canonical branch; one official PR to main; all other PRs closed or incorporated and closed; all noncanonical refs audited and safely deleted/archived |
| DEF-002 | P1 | CI | Android Build path filter previously omitted test-only changes | Fix from PR #331 is present in canonical-development; Android Build #491 completed on candidate SHA `8c3fb60ccabf3b62e798a08d044f80b37c57a605` | RESOLVED / VERIFIED ON CANDIDATE | Keep `test/**` covered by pull_request and push triggers; regression-check workflow changes. |
| DEF-003 | P1 | Data integrity | Relationship validation and restore safeguards need canonical integration | PR #335 changes are in canonical-development; Quality #849 passed full Flutter tests on candidate SHA `8c3fb60ccabf3b62e798a08d044f80b37c57a605` | RESOLVED / AUTOMATED VALIDATION PASSED | Preserve strict relationship validation and fail-closed restore; physical-device acceptance remains tracked separately. |
| DEF-004 | P1 | Home / Timeline UX | TimeJot-inspired Events/Timeline implementation not yet accepted on one stable canonical SHA | Home UI and screenshot evidence passed on candidate SHA `8c3fb60ccabf3b62e798a08d044f80b37c57a605`; global Timeline/date-filter edge acceptance remains incomplete in matrix A-06/A-07 | PARTIAL / GATING | Complete global Timeline interaction, date+query composition, inclusive end-date and accessibility acceptance; then obtain Owner acceptance. |
| DEF-005 | P1 | Notifications | Reminder/medication reminder physical-device restart and restore acceptance incomplete | Issues #224 and prior reminder contracts; no fresh physical-device proof in this audit | OPEN / NOT VERIFIED | Device test scheduling, restart, permission denial, recurrence, restore reconciliation, duplicate prevention, durable history |
| DEF-006 | P1 | Android release | Production signing credentials not confirmed | Issue #185 open | BLOCKED / OWNER ACTION | Owner configures signing material in GitHub Secrets; no secrets pasted into chat |
| DEF-007 | P1 | Release governance | Required status checks not platform-enforced in main ruleset | Issue #19 open; repository ruleset/write capability must be rechecked | OPEN / PLATFORM GAP | Required checks enforced by ruleset, or documented verified alternative with explicit risk acceptance |
| DEF-008 | P1 | Calendar | Owner-approved native Android calendar sync is not implemented; canonical Task eligibility is undefined | Issue #292 contains the approved destination, auto-sync toggle, idempotent create/update/delete, stable mapping and manual-action contract. Source `TimelineItemType` currently defines note/event/call/idea/activity; no Task type exists. | APPROVED SCOPE / BLOCKED ON CANONICAL TYPE MAPPING | Owner confirms which existing TimelineItem types are eligible; then implement one shared Calendar Provider adapter/mapping, permission and missing-destination states, duplicate prevention, edit/delete semantics, backup/restart behavior, automated tests and real-device acceptance. No parallel store/engine. |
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
- DEF-016 | P1 | Concurrent storage transactions | Public repository operations previously performed independent read-modify-write sequences without a shared per-file transaction queue. Concurrent writes from separate JsonFileTimelineRepository instances targeting the same file could interleave and overwrite one another. | Implemented on canonical-development: all public read and mutation operations now share a static per-absolute-file-path queue. Added `AtomicTimelineItemRepository.updateById`; medication consumption requires this capability so read-history/append/update-next-due/persist is one transaction. Regression tests cover 40 concurrent upserts across two repository instances and two concurrent medication consumption events preserving both history records. Source commits: `82bbc64937ef1b57d4881c00da4d2c5327c0299d`, `b2a8273ad006a8b5361aca5db4ed6f9398137b7f`, `c092374c8bd22949f18f8256e89318a778ee4ca0`, `9c8521a8310e623d4514acdc004b3d818eea2666`. | IMPLEMENTED / NOT VERIFIED BY EXECUTED TEST | Run full exact-head Flutter tests and verify both concurrent-write and medication-history tests; do not mark resolved until they pass.

- DEF-017 | P2 | Timeline date/time test expectations | Twelve existing widget tests still expected Gregorian dates/Latin digits after Timeline labels were correctly localized to Jalali/Persian digits. Updated the affected assertions without changing production behavior or removing tests; UI Evidence workflow now also runs for test-only PR changes. | IMPLEMENTED / AWAITING EXACT-HEAD TEST | Full Quality and UI Evidence must pass on one exact current SHA.


- DEF-018 | P1 | Timeline Jalali default picker contract | `TimelineHome` default callbacks used Flutter Gregorian date/date-range/time pickers for Timeline range filtering, quick-capture occurred-at and quick-capture reminders, despite D-007 requiring the shared Persian/Jalali picker. | FIX IMPLEMENTED on canonical-development in `6518f80faf579c04c9fd52da45bd972009506c67`: delegate to existing `pickPersianTimelineDateRange`, `pickPersianTimelineDateTime`, and `pickPersianFutureReminderDateTime`; injectable callbacks preserved; no parallel picker or storage changes. | OPEN — exact-head Quality/UI Evidence/Android validation and widget coverage of default picker paths required before RESOLVED.

- DEF-019 | P2 | Taxonomy dialog controller lifecycle | `TaxonomyManagementScreen._draftDialog` created a `TextEditingController` but did not dispose it when category/tag create/edit dialog closed, including cancel. | FIX IMPLEMENTED on canonical-development in `30f04ce680ba81eac72562006920c93ea2a07d7e`: await `showDialog` within `try/finally` and always dispose controller; persistence behavior unchanged. | RESOLVED / AUTOMATED VALIDATION PASSED — exact-source SHA `f0ed0ac7fa20abaf503992c4743b5a4845296ece`; Quality #917 / run `47719941728` SUCCESS, UI Evidence #371 / run `47719941829` SUCCESS, Android Build #557 / run `47719941755` SUCCESS (all jobs, including emulator storage recovery, release-readiness evidence and release-draft/rollback evidence). Physical-device and full-app D-020 acceptance remain separate gates.

- DEF-020 | P2 | Duplicate subject title in detail header | Subject Detail rendered the subject title in both the AppBar and the first line of the summary Card, repeating the primary information and adding unnecessary visual weight. | FIX IMPLEMENTED on canonical-development in `d7cf50c5cd9879f20c73db2bef9ba67cc951b363`: retain the title in the AppBar only; summary begins with description/metadata. Added a widget regression test asserting one title instance and preserving description. | OPEN — exact-head Quality/UI Evidence/Android validation required before RESOLVED.

## Exact-source validation update — 2026-12-07
- DEF-020 is RESOLVED for the narrow duplicate-title defect. Regression test and production UI correction are validated by all three green workflows on source/test SHA `f0ed0ac7fa20abaf503992c4743b5a4845296ece`; the current canonical HEAD `6fe6ed9094e585a34d1296ab08a37984c668caf7` adds documentation-only commits after that tested source.
- Quality #917 / `47719941728`: SUCCESS; Analyze and full Flutter Test passed.
- UI Evidence #371 / `47719941829`: SUCCESS.
- Android Build #557 / `47719941755`: SUCCESS across Android build, emulator startup/storage recovery, release-readiness, release-draft and approval/rollback evidence jobs.
- These results do not complete D-020/A-26 full-app UI acceptance and do not replace physical-device, production-signing, required-check enforcement or Owner acceptance gates.


- DEF-021 | P1 | Forward-compatible recovery / data loss | When the primary JSON file contained an unsupported newer schema and an older .bak existed, _readStorage() caught the unsupported-schema exception as a generic FormatException and silently replaced the newer primary with the older backup. This could discard user data written by a newer app version during a downgrade or interrupted upgrade. | Root fix committed on canonical-development: 6781e8330565ebc5664d1ae3b790533e437d7ae9 explicitly rethrows UnsupportedTimelineStorageSchemaException before the generic corruption-recovery branch; regression test committed at e10cc01441fe76c0304d7f18f606477a39bd8c8b verifies that both the unsupported primary bytes and older backup bytes remain unchanged. | FIX IMPLEMENTED / EXACT-HEAD TEST PENDING. Never downgrade or overwrite an unsupported schema; preserve both files and fail closed until a compatible app version is used.
