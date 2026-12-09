# YadNegar — Canonical Governance & Architecture
Version: 1.1
Date: 2026-12-09
Owner: Product Owner (Mobin)
Status: ACTIVE GOVERNANCE BASELINE — implementation consolidation in progress

## 1. Single source of truth
This repository is the durable memory of YadNegar. Conversation memory is advisory only. Authority order:
1. Latest explicit Product Owner decision recorded in Decision Log.
2. This Canonical Governance & Architecture reference.
3. Decision Log and Defect Register.
4. Unified Acceptance Matrix and Release Pipeline.
5. Current State checkpoint with exact SHA and GitHub evidence.
6. Source code, schema, tests and workflows at the exact referenced commit.
7. Historical documents and old PR descriptions (context only; never override newer decisions).

Every continuation must read this file and `docs/CURRENT_STATE.md` first. Every material decision, defect, scope change, acceptance result, or blocker must be recorded here or in its designated register in the same change.

## 2. Required repository end state
- One development branch: `canonical-development`.
- One official integration PR: `canonical-development → main`.
- One architecture reference: this document.
- One Decision Log: `docs/DECISION_LOG.md`.
- One Defect Register: `docs/DEFECT_REGISTER.md`.
- One Release Pipeline: `docs/RELEASE_PIPELINE.md`.
- One Unified Acceptance Matrix: `docs/ACCEPTANCE_MATRIX.md`.
- One live continuation checkpoint: `docs/CURRENT_STATE.md`.
No parallel PR, alternate development branch, or independent delivery chain may remain an active route to product development. Temporary consolidation PRs are permitted only as migration inputs, must target `canonical-development`, and must be closed immediately after their changes are safely incorporated and verified. They are not independent product lanes.
No direct commits to `main`. All product changes flow through the one official PR after consolidation.
The separately installable YadNegar Simple app defined by D-026 is a second app target inside this same repository, not a second development lane or integration route.

## 3. Product identity and purpose
YadNegar is an independent Persian, RTL-first Android/Flutter application for tracking subjects, events and follow-ups over time. Its purpose is to keep the subject, its evolving history, latest status and next action together and searchable. It is inspired by TimeJot's clean Events/Timeline experience, but remains YadNegar in identity, terminology, behavior and capabilities.

Permanent home identity:
**«بسم الله الرحمن الرحیم» must never be removed, hidden, or omitted.** Every home redesign must retain it and retain a widget test asserting it.

## 4. Canonical product model
The canonical aggregate of the full YadNegar application is a tracked subject/root and its persistent follow-up history, implemented on the existing TimelineItem / JsonFileTimelineRepository foundation. Reuse the current model and repository; do not create a second Event store, Entry store, Task database, FollowUp store, Reminder scheduler, search index/service, calendar store, backup engine or report engine inside the full application without a separate approved architecture decision.

Concept mapping for the full application:
- TimeJot Event → YadNegar Tracked Subject / موضوع
- TimeJot Entry → YadNegar FollowUp / Timeline record
- Per-subject timeline → follow-up history of that subject
- Global Timeline → chronological projection of canonical follow-up records across subjects
- Time since latest entry → derived elapsed time
- Interval between entries → derived interval; never persist a duplicate calculated value
- Count-up / count-down → informational time relative to latest history or nextActionAt
- Next Action → planned next step; independent from Reminder
- Reminder → notification scheduling only; independent from nextActionAt

FollowUps remain attached to their owning subject. Preserve IDs, parent relationships, history ordering, statuses, occurredAt/createdAt semantics, medication history and backup compatibility. A follow-up must not become an independent subject or duplicate entry.

## 5. Storage and schema rules
- The full YadNegar application uses one canonical JSON timeline repository and one canonical persisted data core.
- Current model/schema references must be verified from source and migrations at the exact SHA before schema changes. The medication-history implementation introduced Schema v11; do not infer later schema versions from old documents.
- Backward compatibility is mandatory.
- No destructive migration, read-time rewrite, silent data loss, fabricated timestamps or inferred next actions.
- Safe-write and crash-recovery behavior must be preserved.
- Backup/Restore must validate before replacing destination data and fail closed for unsupported/invalid data.
- Any schema change requires migration tests, round-trip backup/restore tests, and an explicit Decision Log entry.
- YadNegar Simple is governed by its own narrow app-data boundary under D-026; it must not read, write, migrate or share the full app's local data.

## 6. Home and navigation contract — latest owner decision
Exactly three bottom destinations in the full YadNegar application:
1. **Events / موضوعات** — default landing page, minimal content-first subject list.
2. **Timeline / خط زمانی** — global cross-subject chronological feed.
3. **More / بیشتر** — tools, settings, taxonomy, backup/restore and secondary capabilities.

There is no standalone Calendar tab in the latest approved direction. Calendar-based filtering is retained as a capability inside Timeline, with the filter button immediately beside the search box. Reuse the existing Persian date-range picker. The active range is shown as a removable chip. Text search and date range compose; clearing the date range must not clear the query. The filter operates on canonical timelineAt timestamps and includes the selected end date. Do not remove date filtering.

Older docs that require four bottom tabs or a separate Calendar destination are superseded by Decision D-2026-12-06-02. Do not revive them.

## 7. TimeJot-inspired UX contract
- Minimal, calm, content-first Events list; avoid dashboard-first layouts and oversized summary cards.
- Subjects remain visible and searchable when they have no follow-ups or no next-action date.
- Never substitute createdAt for an event date or nextActionAt.
- Latest history and next planned action must be visually distinct.
- Subject detail is the focused history timeline; global Timeline is the cross-subject feed.
- Follow-up entries render newest-first with clear chronology.
- Persian RTL, Persian/Jalali date and time, accessibility, light/dark theme and existing data compatibility are preserved.
- Search/filter must query real canonical records, not display-only mock data.
- «بسم الله الرحمن الرحیم» remains visible across the home experience.

## 8. Scope boundaries
Confirmed current model does not provide per-entry photo attachments or typed user-defined numeric variables. These are future scope and require explicit product/data decisions, schema design, migration and acceptance before implementation. Do not simulate them with free text.
Issue #292 / همگام‌سازی تقویم اندروید در فاز فعلی DEFERRED است. هیچ همگام‌سازی خودکار یا دستی، درخواست مجوز تقویم، adapter، mapping، نوع Task یا تغییر مدل داده برای این قابلیت پیاده‌سازی نشود. متن و معیارهای Issue #292 فقط سابقه نیاز احتمالی فاز آینده‌اند و تا دستور صریح مالک محصول وارد محدوده توسعه نمی‌شوند. این تصمیم در D-024 ثبت شده است. Permission and missing-destination states plus real-device acceptance are required.
Android widget/notification behavior must not be declared accepted without real-device evidence.

## 9. Development and integration law
- PRODUCT FIRST; user-visible product outcomes outrank factory/automation work.
- Audit before coding; reuse before adding; no duplicate foundations.
- One canonical development branch and one official PR to main.
- Main is protected from direct writes.
- Tests must not be deleted, weakened, skipped, or made vacuous to obtain green.
- Every test/CI/Android/UI evidence must match the exact current candidate SHA.
- Integration is serialized. No parallel merges.
- Every consolidation must preserve source commits, tests, migrations and provenance.
- After main merge, run post-main validation on the exact new main SHA.
- No release claim without the release gates in `docs/RELEASE_PIPELINE.md`.

## 10. Status vocabulary
- VERIFIED: direct GitHub/source/test evidence at stated SHA.
- IMPLEMENTED: code exists; acceptance may still be pending.
- PARTIAL: some criteria pass, some remain.
- BLOCKED: explicit unresolved dependency or failed gate.
- NOT VERIFIED: evidence absent or stale.
- SUPERSEDED: historical instruction replaced by a later Owner decision.
- ACCEPTED: every required criterion in the unified matrix passes for one exact candidate SHA and Owner approval is recorded.

## 11. Mandatory continuation procedure
1. Read this file and `docs/CURRENT_STATE.md`.
2. Fresh-read main, canonical-development, open PRs, branch refs, issues, workflows and exact-SHA checks.
3. Reconcile all work against Decision Log, Defect Register and Acceptance Matrix.
4. Continue only on canonical-development.
5. Update the registers and checkpoint with every material change.
6. Keep exactly one official PR to main.
7. Do not report accepted/released unless the exact acceptance and release gates are satisfied.

## 12. YadNegar Simple — separate application target (D-026)
- Product name: **یادنگار نسخه ساده**.
- It is a second, separately installable Android application target inside this repository, not a mode or feature toggle inside the full app.
- Its entire product scope is Event + Entry, Jalali date, 24-hour time, per-Event chronological Entry history, simple search, and a minimal TimeJot-referenced UI. The detailed contract is `docs/product/YADNEGAR_SIMPLE_PRODUCT_BRIEF.md` and Issue #562.
- It must have a distinct Android applicationId, app label, app lifecycle, preferences and local data. Its local store is intentionally independent from the full app; no cross-app reads, writes, migrations or implicit imports.
- The separate store is a narrow explicit exception to the single-data-core rule for the full app. It does not authorize a second store, repository, scheduler, search engine or backup engine inside the full app.
- Keep implementation boundaries clear. Reuse only neutral utilities that do not couple the two apps' models, persistence, routing or runtime behavior.
- The full app's home identity, three-tab navigation, Issue #454 scope, existing TimelineItem/JsonFileTimelineRepository, data and user workflows must remain intact.
- Both app targets are developed through the one canonical-development branch and the one official PR #339. Do not create a parallel branch or PR for this variant.
- Acceptance requires both targets to build, the two apps to install side-by-side, isolated data to survive restart, exact-SHA tests and Android artifact verification, and visual review against TimeJot references.
- No merge, tag, release or publication without the existing governance gates and explicit Owner authorization.
