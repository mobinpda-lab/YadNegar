# YadNegar — Stable Subject Identity & Independent Recurrence Executions

**Document ID:** YN-DOMAIN-RECURRENCE-OCCURRENCE-01  
**Version:** 1.0  
**Date:** 2026-12-29  
**Decision:** D-057 / Issue #2775 — APPROVED  
**Implementation status:** NOT IMPLEMENTED / NOT VERIFIED

## 1. Purpose

Define one canonical lifecycle for repeated work without cloning the subject that owns it. A subject remains the durable identity; every scheduled repetition is a separately identified execution linked to that subject.

This contract supplements (and does not replace) the Central Product Design System, Universal Event Timing System, four-pattern detail standard, recurrence UI and Grouped Action List standard.

## 2. Identity model

- A root subject has one stable, immutable subject ID for its lifetime.
- A recurrence rule belongs to that root subject. Editing the rule never changes the subject ID.
- A recurrence slot materializes as an occurrence with its own stable occurrence ID.
- An occurrence is not a new root subject. It must reference the root subject ID.
- A unique recurrence-slot key must make generation idempotent: uniqueness is based on the root subject ID plus the canonical scheduled slot identity (IANA zone, local calendar date, wall-clock time/precision and any required DST disambiguator). The recurrence/template version is stored as provenance, not included in the uniqueness key; editing a rule must not create a second occurrence for the same root and slot.
- Follow-up events are child events, not occurrences by default. One occurrence may contain multiple follow-ups/results/notes.

## 3. Occurrence-owned state

Each materialized occurrence independently owns or references:
- recurrence slot identity and recurrence/template version;
- planned date/time and explicit date-only precision;
- IANA timezone identity for planned wall-clock values;
- actual start/completion time;
- lifecycle status (for example pending, in progress, completed, missed, skipped, cancelled);
- a frozen checklist/template snapshot and independent per-item completion state;
- follow-up/result records and supplemental notes linked to that occurrence.

RecordedAt / event creation time remains distinct from Planned and Actual. Root-only Next Action and independent Reminder retain the existing Universal Event Timing semantics.

## 4. Independence and history

- Completing, skipping, cancelling or editing one occurrence never changes another occurrence.
- A completion is never inherited by the next occurrence.
- Once an occurrence is materialized, its snapshot and history remain stable, including when its planned slot is in the future.
- Recurrence/template edits affect only occurrences not yet materialized. Any future operation that intentionally changes an already-materialized occurrence requires a separate explicit user action and must preserve an audit/history trail.
- Disabling recurrence stops future materialization; it does not delete existing occurrences or their child history.
- Missed slots remain explicit and reviewable. Reconciliation never silently completes, resets, overwrites or discards missed occurrences.
- Root archive/delete and backup/restore must preserve the existing explicit cascade/archive semantics and must not leave orphaned occurrences.

## 5. Scope and compatibility

This contract applies to all recurring subject types: ordinary tasks/activities, recurring checklists, Daily Checklist, events/meetings and any future recurring subject type.

Checklist policies are selected by recurrence state, not by cloning a topic:
- **Non-recurring ordinary subject:** retain the approved persistent subject-level checklist (#2706); all follow-ups on that subject see the same checklist state.
- **Recurring subject:** each materialized occurrence owns an independent checklist snapshot and completion state.
- **Daily Checklist:** one occurrence per topic per local calendar day. All same-day follow-ups share that day's occurrence state. At the next local date, create a new occurrence from the latest template. Template changes during the current day affect only occurrences materialized after the change, not the current or historical occurrence.
- **Medication Consumption:** retain independent dose-event identity and actual-consumption history. Do not fold medication dose events into generic checklist history or create duplicate dose records. If a scheduled dose slot needs occurrence identity, link it to the existing medication schedule/source and independent dose Timeline event.

This clarifies the prior distinction: a follow-up is not an execution boundary; recurrence slot is.

## 6. Canonical architecture constraints

- One root subject model, one recurrence/occurrence lifecycle and one canonical Timeline relationship model.
- SQLite remains the sole operational durable source of truth. Occurrence/checklist relations may be represented by normalized SQLite tables, but they must use the existing canonical repository/transaction boundary; they are not a second store.
- JSON is not a persistence, import, export, migration, backup or restore format. Persistent data and backups use SQLite database files only.
- Reuse the existing recurrence scheduler and reconciliation path; do not create a second scheduler or temporal engine.
- Reuse the Universal Event Timing System: Planned, Actual, Recorded/Created, Next Action and Reminder remain distinct.
- Reuse existing Jalali date/time selection, explicit date-only precision and per-item IANA timezone resolution. Daily boundaries are local calendar dates, never fixed 24-hour durations.
- Reuse the Central Product Design System, the four-pattern detail baseline and YadNegarGroupedActionList / State-Morphing Rows. No parallel detail architecture, picker, theme or action-row primitive.

## 7. Persistence and transaction requirements

The exact schema design must be finalized against the current SQLite v10 candidate before coding recurrence occurrences. Main is currently v9; the active checklist implementation adds v9→v10 `timeline_checklist_items` while retaining the same canonical SQLite store. This table is subject-level and non-recurring; it is not the occurrence table required by D-057. At minimum the recurrence schema must support:
- stable subject and occurrence IDs with foreign-key integrity;
- unique recurrence-slot identity and idempotent materialization;
- immutable occurrence template version/snapshot;
- occurrence-owned checklist item state;
- explicit links from follow-up events to the occurrence they belong to;
- atomic follow-up save + selected checklist completion + occurrence status update;
- atomic edits/deletes that reconcile only changes attributable to the selected follow-up;
- migration from SQLite v6 to v7 without rewriting historical timestamps or IDs;
- encrypted backup/restore round-trip and archive/delete/restore behavior.

No schema/table names are prescribed here; avoid duplicating existing Timeline relations.

## 8. Required regression matrix

1. Repeated generation of the same slot creates exactly one occurrence.
2. Same root subject ID remains unchanged across daily/weekly/monthly/yearly/custom repetitions.
3. Two occurrences can have different status, actual time, checklist completion and notes.
4. Completing occurrence N never completes occurrence N+1.
5. Multiple follow-ups within one occurrence remain linked to that occurrence and share its checklist state.
6. Editing the recurrence/template changes only not-yet-materialized future occurrences.
7. Past and already-materialized future snapshots survive restart and template edits.
8. Missed slots remain explicit after offline days and launch/resume reconciliation.
9. Daily boundaries, Tehran/IANA timezone, DST gaps/overlaps, timezone changes and clock changes are deterministic and idempotent.
10. Disable/re-enable recurrence does not delete or duplicate history.
11. SQLite v6-to-v7 migration; native SQLite and encrypted SQLite backup/restore round-trip; no orphan rows.
12. Concurrent reconciliation and repeated follow-up save/edit/delete remain atomic.
13. Medication consumption IDs, actual timestamps, scheduling and notifications remain independent.
14. No duplicate root subjects, reminders, notifications or unrelated Timeline events are created by occurrence materialization.
15. Home ordering remains unchanged: latest actual follow-up/consumption; otherwise planned follow-up; otherwise root subject planned timestamp.

## 9. Implementation sequence

1. Design the smallest normalized schema and domain contract on the existing SQLite/Timeline boundary.
2. Add backward-compatible SQLite migration and native SQLite backup/restore compatibility.
3. Add idempotent occurrence generation and reconciliation using stable slot keys.
4. Link follow-up creation/edit/delete atomically to occurrence identity and checklist changes.
5. Integrate the existing shared State-Morphing Rows and four-pattern detail views.
6. Add the full regression matrix before enabling the feature in production UI.
7. Run CI, UI Evidence and Android Build on the exact same source SHA; inspect logs/artifacts; merge only after clean exact-head checks; verify post-merge main and update checkpoint.

**Do not mark IMPLEMENTED or VERIFIED from this document or issue alone.**
