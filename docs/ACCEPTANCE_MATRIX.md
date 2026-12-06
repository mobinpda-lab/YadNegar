# YadNegar — Unified Acceptance Matrix
Version: 1.0 | Date: 2026-12-06
This is the only acceptance checklist. Every row must refer to one exact candidate SHA. Status options: NOT RUN, RUNNING, PASS, FAIL, BLOCKED, NOT APPLICABLE (with reason). No overall ACCEPTED status while any required row is not PASS.

| ID | Gate | Acceptance evidence required | Current status | Evidence / next action |
|---|---|---|---|---|
| A-01 | Canonical branch & PR | One `canonical-development` branch and one official PR to main; no parallel active PRs | PARTIAL | Exactly one open PR (#339) and one canonical branch. 217 non-main/non-canonical branch refs still require safe audit/cleanup; no mass deletion performed |
| A-02 | Architecture integrity | One TimelineItem/JsonFileTimelineRepository; no duplicate store/scheduler/search/calendar/backup engine | NOT RUN | Audit canonical branch source and dependency graph |
| A-03 | Data model & migrations | Backward reads, additive migrations, relationship integrity, no data loss | PASS ON CANDIDATE | Full Quality run #849 on exact candidate `8c3fb60ccabf3b62e798a08d044f80b37c57a605` passed Analyze, dependency vulnerability scan and the complete Flutter test suite; includes migration and repository/restore regression coverage. Physical-device acceptance remains separate. |
| A-04 | Backup / Restore | Validate before replacement, fail closed, preserve destination on unsupported/invalid input, recover safely | PASS ON CANDIDATE | Quality #849 passed on exact candidate `8c3fb60ccabf3b62e798a08d044f80b37c57a605`; encrypted restore, unsupported cipher and destination-preservation regression tests are included in the full test suite. Real-device restore acceptance remains separate. |
| A-05 | Events Home UX | Minimal TimeJot-inspired list, search, capture, no-date subjects visible, Persian navigation and menu-based filters | PASS ON CANDIDATE | Exact candidate `8c3fb60ccabf3b62e798a08d044f80b37c57a605`: Quality #849 and UI Evidence #305 succeeded; Home implementation and regression tests cover Persian navigation, menu-based filters, undated subjects and scroll-responsive bottom navigation. |
| A-06 | Global Timeline | Cross-subject chronological feed, newest first, parent subject context, tap opens owning history | NOT RUN | Confirm actual global Timeline implementation and interaction tests |
| A-07 | Date filtering | Filter button beside search, Persian date-range picker, inclusive end date, query preserved when date cleared | PARTIAL | PR #332; test filter query semantics and date boundaries on exact SHA |
| A-08 | Time semantics | Elapsed since latest entry, interval between entries, next-action countdown/count-up; no invented dates | PARTIAL | Subject detail code includes nextAction countdown; verify elapsed/interval and no-date tests |
| A-09 | Reminder independence | Reminder remains distinct from nextActionAt; no duplicate scheduler; persistence-before-schedule | PARTIAL | Audit scheduler flows and tests; physical Android validation still needed |
| A-10 | Medication history | Append-only history, actualTakenAt-based next due, preserve past records | PARTIAL | Schema v11/history merged in #302; verify reminder scheduler and restore behavior |
| A-11 | Persian / RTL / accessibility | Persian labels/digits/date/time, RTL layout, screen semantics, light/dark | NOT RUN | Run UI evidence and targeted accessibility checks |
| A-12 | Taxonomy / Projects | Category/tag/project references valid; no orphan references; preserve legacy data | PARTIAL | PR #335 validation; integrate and test restore |
| A-13 | Search | Search subjects and follow-up text; combine with date filter; no duplicate search engine | PARTIAL | Verify source and tests after integration |
| A-14 | PDF / export / share | Existing output path remains Persian/RTL and history-aware; regression | NOT RUN | Run existing PDF/export tests on canonical SHA |
| A-15 | Android build | Debug APK build and artifact verified for exact SHA | PASS ON CANDIDATE | Android Build #491 on exact candidate `8c3fb60ccabf3b62e798a08d044f80b37c57a605` built, verified and uploaded the Debug APK and release-mode candidate. Candidate is debug-key signed, not production-signed. |
| A-16 | Android device acceptance | Install/start, persistence, notification, restart, restore, permissions, widget behavior on real device | BLOCKED | Requires real-device evidence; Actions emulator alone is insufficient |
| A-17 | CI Quality | Analyze, full Flutter tests, dependency/security checks on exact SHA | PASS ON CANDIDATE | Quality #849 on exact candidate `8c3fb60ccabf3b62e798a08d044f80b37c57a605`: dependency vulnerability scan, Analyze and full Flutter Test all succeeded. |
| A-18 | UI Evidence | Screenshot/widget evidence for exact SHA | PASS ON CANDIDATE | UI Evidence #305 on exact candidate `8c3fb60ccabf3b62e798a08d044f80b37c57a605` rendered and uploaded screenshot evidence successfully. |
| A-19 | Ruleset / required checks | Main ruleset requires PR and required status checks; direct main push blocked | PARTIAL | Issue #19; verify current ruleset |
| A-20 | Release signing | Production-signed artifact with provenance, no debug-key fallback | BLOCKED | Issue #185; Owner-only secret configuration |
| A-21 | Release manifest & checksum | Source SHA, version, application ID, checksum, byte size and reproducible artifact provenance | NOT RUN | Complete after signing |
| A-22 | GitHub Release / rollback | Immutable release, assets verified, monitoring and rollback evidence | BLOCKED | No production release until all prior gates pass |
| A-23 | Post-main proof | CI + relevant Android checks on exact merged main SHA | NOT RUN | Mandatory after single official PR merge |
| A-24 | Owner acceptance | Product Owner explicitly accepts the candidate after all required gates pass | NOT RUN | Final approval recorded in PR/Decision Log |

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
