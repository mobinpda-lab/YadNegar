# YadNegar — Decision Log
Last reconciled: 2026-12-07
Owner: Mobin

This is the only authoritative decision register. New decisions are appended; do not rewrite history. A newer explicit Owner decision supersedes an older conflicting decision and must mark it SUPERSEDED.

| ID | Date | Decision | Status | Rationale / implementation rule |
|---|---|---|---|---|
| D-001 | 2026-12-06 | Product First | APPROVED | Deliver a usable YadNegar product; automation is a means, not the goal. |
| D-002 | 2026-12-06 | One canonical development path | APPROVED | One `canonical-development` branch and one official PR to `main`; no parallel development chains. Consolidation inputs are temporary only. |
| D-003 | 2026-12-06 | One canonical data core | APPROVED | Reuse TimelineItem / JsonFileTimelineRepository; no duplicate stores or engines. |
| D-004 | 2026-12-06 | TimeJot as UX reference | APPROVED | Adopt minimal Events list and chronological Timeline experience; do not copy branding/assets or remove YadNegar-specific features. |
| D-005 | 2026-12-06 | Permanent identity phrase | APPROVED / NON-REMOVABLE | «بسم الله الرحمن الرحیم» must remain visible on Home and be protected by a widget test. |
| D-006 | 2026-12-06 | Three bottom destinations | APPROVED | Events, Timeline, More. No separate Calendar bottom tab. |
| D-007 | 2026-12-06 | Calendar date filtering inside Timeline | APPROVED | Filter button beside search; Persian date-range picker; active range chip; combines with query; clearing date preserves query; end date inclusive. |
| D-008 | 2026-12-06 | No invented dates | APPROVED | Undated subjects remain visible/searchable; never infer nextActionAt or occurredAt from createdAt. Calendar events may be created only for explicitly eligible canonical items under the D-012 / Issue #292 contract; never infer event dates from createdAt. |
| D-009 | 2026-12-06 | History chronology | APPROVED | Follow-ups newest-first; elapsed-since and interval are derived; next-action countdown/count-up is informational. |
| D-010 | 2026-12-06 | Reminder distinct from Next Action | APPROVED | Next Action describes planned work; Reminder triggers notification. They must not be conflated or share a duplicate scheduler. |
| D-011 | 2026-12-06 | Photos and numeric variables | FUTURE / NEEDS PRODUCT DECISION | Not supported by confirmed canonical model; no text hacks or schema changes without separate approval. |
| D-012 | 2026-12-06 | Native Android calendar synchronization | APPROVED PRODUCT CONTRACT / IMPLEMENTATION BLOCKED | Issue #292 explicitly approves a user-selected Android Calendar Provider destination, one auto-sync toggle, stable canonical-item↔external-event mapping, idempotent create/update/delete, and shared behavior for manual actions. No parallel calendar store/engine. Implementation must first resolve which existing TimelineItem types qualify as a canonical “Task”; the current enum has note/event/call/idea/activity and no Task type. Do not silently sync every subject or follow-up. Permission/no-destination handling and real-device acceptance are mandatory. |
| D-013 | 2026-12-06 | One official acceptance matrix | APPROVED | All product, data, UX, Android, backup/restore, CI and release acceptance must be tracked in one matrix. |
| D-014 | 2026-12-06 | Exact-SHA evidence only | APPROVED | Evidence from an earlier SHA does not transfer after any commit changes the candidate. |
| D-015 | 2026-12-06 | No direct main / no parallel PRs | APPROVED | Product changes flow through canonical-development and the single official PR; all current open PRs are consolidation inputs or historical work, not parallel lanes. |
| D-016 | 2026-12-06 | Photos/variables future work, no premature implementation | APPROVED | Separate data and UX design is required before implementation. |
| D-017 | 2026-12-06 | Main merge is serial and gated | APPROVED | Current main, exact-head CI, Android/UI evidence as applicable, live mergeability and post-main proof are mandatory. |
| D-018 | 2026-12-06 | Serialize canonical storage transactions by file path | IMPLEMENTED / VERIFIED ON EXACT HEAD `344fae412d8ed1ae855edb0b99b238d619990003` — Quality `47771094934`, 260 tests PASS | All repository reads and mutations sharing the same JSON file path must execute serially, including separate repository instances, so concurrent read-modify-write calls cannot overwrite each other's updates. Keep one storage file and preserve validation/crash-safe writes. |
| D-019 | 2026-12-06 | Atomic mutation for medication consumption history | IMPLEMENTED / VERIFIED ON EXACT HEAD `344fae412d8ed1ae855edb0b99b238d619990003` — Quality `47771094934`, 260 tests PASS | Medication consumption must read the latest reminder, append the consumption record, update next due time and persist as one atomic repository transaction. No non-atomic fallback is allowed for this use case; preserve append-only history and actualTakenAt anchoring.

| D-020 | 2026-12-06 | Full-app TimeJot-inspired unified UI | APPROVED | Extend TimeJot from a Home-only visual reference to the complete YadNegar UI: every existing screen, form, list, overlay, filter, settings and system state must share one Persian RTL design language and reusable components. The screenshot supplied on 2026-12-06 is the follow-up-entry interaction reference. Preserve YadNegar capabilities, data contracts, D-006/D-007 navigation rules and all release/data safeguards. See `docs/product/TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md`. |

## Superseded decisions
- Older documentation in `docs/product/TIMEJOT_INSPIRED_HOME_UI.md` specifies four tabs including an independently visible Calendar tab. This conflicts with the later explicit Owner instruction in this conversation. D-006/D-007 supersede that section.
- Older plans that permit multiple parallel product PRs/branches are superseded by D-002 and D-015. Parallel work is not a second integration route.
- Older flat-Timeline or Task-centric wording is historical where it conflicts with the current Tracked Subject → FollowUps product model.

## Open decisions (must not be guessed)
1. زمان و محدوده احتمالی همگام‌سازی تقویم در فاز آینده؛ فعلاً Issue #292 deferred است و هیچ mapping نوعی لازم نیست.
2. Whether/when photos per follow-up are required and their storage/backup/export limits.
3. Whether/when typed numeric variables per subject/entry are required, including units, validation and chart semantics.
4. Whether medication reminder end-to-end scheduling/restart/restore is accepted on physical Android devices (Issue #224 and Acceptance Matrix).
5. Whether Android production signing credentials are configured by the Owner in GitHub Secrets (Issue #185); never request secret values in chat.

| D-021 | 2026-12-07 | Vazirmatn is the only global/default UI font | APPROVED / BINDING / NON-CHANGEABLE WITHOUT EXPLICIT OWNER ORDER | Every Flutter UI surface must use the bundled Vazirmatn family. VazirHarf, IRANSansX, system/device fonts and silent fallbacks are prohibited. The Theme API must not accept a caller-selected font. Any change requires an explicit direct instruction from the Owner. Protect the rule with tests. |

| D-022 | 2026-12-07 | Reminder/alarm comparative audit and reuse boundary | APPROVED | Keep YadNegar's `TimelineItem` / `JsonFileTimelineRepository` and its single `TimelineReminderScheduler` as the only source of truth. Audit Arvin's AlarmManager, delivery-state, reboot and Persian time-picker patterns as references only; do not copy a second scheduler, store, or app-specific UI code. The current YadNegar Android scheduler uses `inexactAllowWhileIdle`; exact-alarm behavior, permission UX, notification sound/importance and reboot/restore delivery must be evaluated against Android policy and physical-device evidence before changing scheduling mode. Track acceptance under DEF-005 / A-09 / A-10 / A-16 and Issue #224. |
| D-023 | 2026-12-07 | Arvin-style Persian Jalali calendar and 24-hour clock UI in YadNegar | APPROVED | Adopt Arvin's Jalali calendar interaction model (selected-date summary, bounded month navigation, year dropdown, today/selected states) and universal 24-hour clock dial (hour/minute stages, inner 24-hour ring, Persian manual HH:mm entry, responsive dialog) as YadNegar's canonical date/time picker UX. Implement against YadNegar's own PersianDateTimeFormatter and Theme; preserve DateTime/TimeOfDay return contracts, TimelineItem, reminder engine, persistence and recurrence semantics. No Arvin package dependency or second date/time data model. Test on current UI flows and exact SHA before acceptance. |

| D-024 | 2026-12-07 | همگام‌سازی تقویم اندروید خارج از محدوده فاز فعلی است | APPROVED / DEFERRED TO FUTURE PHASE | به تصمیم صریح مالک محصول، در این فاز هیچ همگام‌سازی خودکار یا دستی با Android Calendar توسعه داده نمی‌شود؛ هیچ permission، adapter، mapping، نوع Task یا تغییر مدل داده برای تقویم ایجاد نشود. Issue #292 فقط به‌عنوان پیشنهاد/نیاز فاز آینده نگه داشته شود و تا بازگشایی صریح مالک، مسیری برای اجرا یا تصمیم‌گیری درباره eligibility نوع‌ها نیست. |

- هر متن قدیمی که Issue #292 را قرارداد مصوب برای اجرای فعلی یا درخواست mapping نوع Task معرفی کند، برای فاز فعلی SUPERSEDED است؛ D-024 مرجع معتبر است.


| D-025 | 2026-12-08 | Owner hard boundaries for current completion phase | APPROVED / BINDING | No subject/follow-up attachments or file/image/document picker for record attachments; no attachment storage or restore. Existing backup/import/export file selection remains only for the approved backup/export workflow. No Android Calendar sync. Do not add a new Single/Range date-picker mode or Minutes/Seconds precision selector; retain the existing Timeline date-range filter and current Persian 24-hour hour/minute picker. Never display “Iran Standard Time”. Do not create parallel database, repository, scheduler, search engine or backup system; do not make unnecessary schema changes/migrations. For new entry forms, initialize occurredAt from the injected current clock but keep it optional/clearable; editing legacy null occurredAt must keep it null. occurredAt and reminderAt are independent. General and medication reminders default reminderAt to current time; clearing reminderAt must cancel the prior notification and must not recreate it. Other entry types must not schedule reminders unless explicitly selected. Keep calendar and clock controls side-by-side. These constraints supersede older open questions and screenshot-derived proposals wherever they conflict. |

## Superseded by D-025
- The older open question “whether/when photos per follow-up are required” is closed as NOT IN CURRENT SCOPE; attachments and photo/document pickers are prohibited in this phase.
- Any TimeJot screenshot proposal for Single/Range date mode or Minutes/Seconds precision is not an implementation requirement. Existing Timeline date-range filtering remains supported; do not add a new picker-mode control.
