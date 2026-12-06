# YadNegar — Defect Register
Last reconciled: 2026-12-06
This is the only canonical defect/blocker register. Keep one row per independently verifiable defect or release blocker. Link evidence and update status only after verification.

| ID | Severity | Area | Defect / gap | Current evidence / tracking | Status | Exit criteria |
|---|---|---|---|---|---|---|
| DEF-001 | P0 | Integration governance | More than one open PR and many active-looking branches; no single canonical development route yet | Live audit: 219 branch refs; after consolidation, exactly 3 open PRs (#339 official, #331/#335 staging); 12 legacy PRs closed but branch refs retained | OPEN / CONSOLIDATION BLOCKER | One canonical branch; one official PR to main; all other PRs closed or incorporated and closed; all noncanonical refs audited and safely deleted/archived |
| DEF-002 | P1 | CI | Android Build path filter previously omitted test-only changes | PR #331 head f26c84cca235b2255ed6745981bb943a71e691fd; prior exact-head CI and Android Build reported green | IMPLEMENTED / NEEDS CANONICAL INTEGRATION | Transfer workflow fix into canonical branch; rerun exact-head Quality and Android workflows |
| DEF-003 | P1 | Data integrity | Relationship validation and restore safeguards need canonical integration | PR #335 head e1faa814a7880fad31a69b4f8899213b25734572; prior Quality green, Android status not yet reconciled | IMPLEMENTED / NEEDS CANONICAL INTEGRATION | Integrate without losing legacy compatibility; run full tests, backup/restore tests and Android chain |
| DEF-004 | P1 | Home / Timeline UX | TimeJot-inspired Events/Timeline implementation not yet accepted on one stable canonical SHA | PR #332 head 2551efb10db6587fd563bfc638cc6bbfd4930b90; UI Evidence run #47652265885 success; CI #47652265829 and Android #47652265871 still in progress at last live read | PARTIAL / GATING | All exact-head workflows green; verify 3-tab navigation, global Timeline, date+query filter composition, inclusive date range, no-date subject behavior, bismillah marker |
| DEF-005 | P1 | Notifications | Reminder/medication reminder physical-device restart and restore acceptance incomplete | Issues #224 and prior reminder contracts; no fresh physical-device proof in this audit | OPEN / NOT VERIFIED | Device test scheduling, restart, permission denial, recurrence, restore reconciliation, duplicate prevention, durable history |
| DEF-006 | P1 | Android release | Production signing credentials not confirmed | Issue #185 open | BLOCKED / OWNER ACTION | Owner configures signing material in GitHub Secrets; no secrets pasted into chat |
| DEF-007 | P1 | Release governance | Required status checks not platform-enforced in main ruleset | Issue #19 open; repository ruleset/write capability must be rechecked | OPEN / PLATFORM GAP | Required checks enforced by ruleset, or documented verified alternative with explicit risk acceptance |
| DEF-008 | P2 | Calendar | Native Android calendar sync not verified | Issue #292 open; previous audit found no integration/manifest permissions | NEEDS OWNER DECISION / NOT IMPLEMENTED | Product scope decision, privacy/permission contract, sync direction, conflict/deletion behavior, then implementation and tests |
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
- DEF-014 | P1 | Branch hygiene | 217 non-main/non-canonical refs remain in the repository branch inventory; many are historical feature/automation branches, some may contain unique unmerged work. Open PR count is now 3, but branch cleanup is not complete. | BLOCKED pending ancestry/content audit and branch-delete-capable operation. Do not bulk-delete.
- DEF-015 | P1 | Consolidation | PR #331 and #335 are still open staging PRs into canonical-development. | OPEN; merge serially only after exact-base review and checks, then close. Neither may target main.
