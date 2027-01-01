# YadNegar — Unified Four-Pattern Topic Detail View Standard

**Document ID:** YN-UI-FOUR-PATTERN-DETAIL-01  
**Version:** 1.0  
**Date:** 1405/10/05 (2026-12-26)  
**Product:** YadNegar Full  
**Status:** OWNER-APPROVED SUPPLEMENTARY DESIGN STANDARD  
**Authority:** Product-owner confirmation in the 2026-12-26 continuation  
**Canonical baseline:** `YN-UI-DETAIL-REDESIGN-1405-10-04` and its approved conceptual detail mockup

---

## 1. Purpose and authority

This document formalizes how four complementary interaction patterns are composed within the already-approved YadNegar topic-detail design:

1. **Single-Column Focus Detail View**
2. **Actionable Linear List**
3. **Contextual Quick Presets**
4. **Floating Action Pattern**

This is a **supplement** to the existing approved redesign, not a replacement or a fresh redesign brief. The approved mockup, existing information hierarchy, topic-type behavior, timeline semantics, visual identity and product decisions remain authoritative.

If this document appears to conflict with the approved detail redesign or a more recent owner-confirmed product decision, preserve the approved product behavior and reconcile the wording before implementation. Do not silently reinterpret domain behavior as a visual choice.

## 2. Non-negotiable preservation rules

- Full YadNegar only. Do not restore the Simple edition or its active code, UI, tests, workflows or release path.
- Preserve the approved conceptual topic-detail mockup and the existing design contract.
- SQLite is the sole durable source of truth and the only persistence, backup and restore format. No JSON import, export, migration, backup or restore path is part of the product.
- Preserve existing records, identifiers, migrations, reminder scheduling, Jalali date/time behavior and all supported features.
- Keep one canonical topic root and its child events in the shared Timeline.
- Every follow-up and every medication consumption remains an independent event with stable identity.
- Do not create synthetic history, duplicate events, rewrite timestamps or merge separate event cards.
- Medication planned time and actual consumption time remain distinct.
- The first actual medication consumption anchors the schedule; setup-only planned timestamps must not classify the first actual event as early or late.
- Keep edit/delete operations scoped to the selected event and preserve sibling events.
- Preserve the approved visual identity, central theme tokens, Vazirmatn typography, Persian RTL and Light/Dark support.

## 3. Pattern 1 — Single-Column Focus Detail View

The existing topic-detail page remains a vertically focused, single-column mobile experience.

The approved page composition remains the source of truth. Its existing sections and cards must not be deleted or reordered merely to make room for the four-pattern terminology.

Within that composition:

- Keep the approved topic identity/header surface.
- Keep the approved topic settings and actionable metadata surface.
- Keep the existing last-activity/status information where specified by the approved mockup.
- Keep the unified Timeline and its independent event cards.
- Keep the approved primary-action area and its safe-area behavior.
- Use vertical scrolling; avoid introducing a competing multi-column detail layout on phones.
- Omit unavailable optional rows rather than showing empty placeholders.

This pattern defines the page-level structure; it does not prescribe a new information architecture.

## 4. Pattern 2 — Actionable Linear List

Use independent, right-to-left actionable rows for metadata and settings that already belong to the approved detail design.

Examples include supported date/time fields, reminder, recurrence, note, category, tags, next action, medication dose/amount and other existing type-specific settings.

Requirements:

- RTL alignment; the row's leading icon is on the right.
- Clear label and current value where a value exists.
- At least 48×48 dp interactive target.
- Each row opens the editor or action appropriate to that field.
- Do not route a field-specific edit to the entire subject editor when a dedicated editor exists.
- Preserve explicit unset/clear, date-only and date+time semantics for independent date/time fields.
- Use the shared Jalali calendar and 24-hour time picker for custom date/time selection.
- Preserve the complete editor as a fallback for advanced settings.
- Loading, empty, selected, failure and retry states must be explicit where relevant.
- Tags retain multi-select behavior; do not turn them into a single-select preset.

## 5. Pattern 3 — Contextual Quick Presets

Quick presets reduce repetitive input without becoming a second settings system.

Rules:

- Presets are contextual to the selected row, topic type and current persisted state.
- Only offer choices supported by the product's persisted domain model.
- Recurrence quick choices are limited to the currently supported persisted modes: none, daily and weekly. Do not expose UI-only monthly/yearly options as if they were persisted capabilities.
- Advanced recurrence and other advanced settings remain available in the full editor.
- Custom next-action and reminder choices route to the shared Jalali date picker and 24-hour time picker, not to an unrelated full-subject-edit screen.
- Preserve clear/unset, date-only and date+time behavior for each independent field.
- Quick choices never remove the manual/custom route.
- A preset must not mutate unrelated fields or stale time flags.
- Show a loading/error/retry path when the underlying taxonomy or data is unavailable.

For follow-up and medication actions, contextual controls must respect their distinct domain semantics. A normal follow-up is not a medication-consumption event. A medication consumption is not a generic follow-up.

## 6. Pattern 4 — Floating Action Pattern

Use the shared floating-menu/card system already established for YadNegar. Do not create a second floating-menu implementation for the detail page.

The shared behavior must remain consistent for placement/clamping, viewport constraints, stacking/route behavior, barrier dismissal, system Back handling, motion, theme, elevation and shape.

Requirements:

- Floating surfaces must not obscure essential content or block row touch targets.
- They must respect system insets, bottom navigation and the approved primary-action safe area.
- Dismissal by outside tap and system Back must work consistently.
- Narrow screens and short viewports must remain usable.
- Use one shared implementation and shared theme tokens.
- Do not show duplicate copies of the same primary action in both a permanent footer and a floating menu.
- A floating menu is a contextual access mechanism, not permission to move or replace the approved page sections.

The existing shared floating system is reused; this standard does not require an always-visible FAB if the approved layout and current implementation use another safe, consistent presentation.

## 7. Topic-type behavior

The page structure is shared, but actions and fields remain topic-type aware.

### 7.1 Ordinary topics

- The primary topic action follows the approved ordinary-topic behavior, including recording a follow-up where applicable.
- Follow-up events are independent Timeline records.
- Quick actions must not create duplicate topics or duplicate events.
- The event's description/result/next-action fields follow the existing product contract.

### 7.2 Medication topics

- The medication primary action is **«مصرف کردم»**.
- Do not offer ordinary follow-up as a medication-consumption action.
- Do not persist a normal follow-up as a medication-consumption event.
- Each consumption is an independent Timeline event/card.
- Preserve planned time, actual time, amount, unit and timing classification.
- Early consumption uses the dedicated canary-yellow semantic tokens; on-time uses the approved success/neutral treatment; late uses red.
- The first actual consumption is the schedule anchor and must not be labeled early/late based solely on a setup-only planned timestamp.
- Edit/delete of one consumption must not mutate sibling consumption events.
- Medication editing, consumption recording and ordinary follow-up are distinct domain operations; only expose operations allowed by the latest owner-approved detail-action contract.

## 8. Unified Timeline

The approved unified Timeline remains unchanged in concept and behavior:

- Follow-ups, medication consumptions and supported activity events appear in one chronological stream.
- Newest event appears first.
- Each event has its own independent card and stable identity.
- Each event's date/time and elapsed-time presentation follow the approved UI rules.
- Long-press on an event card exposes that event's supported edit/delete actions.
- Editing or deleting one event must not change another event.
- Do not nest later medication consumptions inside an earlier consumption card.
- Do not create parallel follow-up and medication-history timelines.

## 9. Visual and accessibility requirements

- Preserve YadNegar's approved blue identity and central Light/Dark theme tokens.
- Primary brand blue: `#4169A1`; secondary blue: `#7595B5`; accent gold: `#D5A45C`.
- Preserve the dedicated canary-yellow medication-early semantic tokens; do not replace them with generic mustard warning colors.
- Use Vazirmatn and the approved weight range.
- Persian RTL is mandatory.
- Minimum interactive target: 48×48 dp.
- Do not communicate status by color alone.
- Maintain appropriate text and graphic contrast in both themes.
- Keep icon family, row heights, spacing, card radii and floating surfaces visually consistent.
- Respect narrow-width and short-viewport constraints.

## 10. Implementation and verification contract

Before any further implementation:

1. Read the approved detail redesign and inspect the actual approved mockup.
2. Audit current `main`, the current open detail/date-time PRs and their exact heads.
3. Inspect the existing shared floating primitives, detail widgets, Timeline and medication flows.
4. Map each requirement to existing code and tests.
5. Implement only a demonstrated gap; do not duplicate already-merged work.
6. Fix root causes with focused regression tests.
7. Run tests and UI/Android evidence on the same exact candidate SHA.
8. Inspect logs and artifacts; do not transfer evidence between SHAs.
9. Update the numbered Checkpoint and AI continuation state.
10. Keep physical-device and owner acceptance gates open until their evidence exists.

Never cancel active tests, weaken valid assertions, merge around required gates, or claim a feature is verified from documentation alone.

## 11. Status vocabulary

- **APPROVED:** owner has accepted the design/product rule.
- **IMPLEMENTED:** the corresponding code exists on the stated branch/SHA.
- **VERIFIED:** the exact stated SHA passed the relevant tests and evidence checks.
- **PENDING:** a stated implementation, test, physical-device or owner-acceptance requirement is incomplete.

The existing four-pattern implementation was recorded as implemented and exact-SHA verified in Checkpoint 224. This document formalizes and supplements that implementation; it is not evidence of a new code change.

## 12. Final design principle

**Preserve the approved YadNegar detail experience and compose the four patterns inside it. Evolve the existing design; do not restart it.**

The page remains one focused column, its information is exposed through actionable rows, contextual presets accelerate supported choices, and shared floating surfaces provide consistent quick access—while all topic-specific behavior, event identity, data and existing capabilities remain intact.


---

## 13. Owner-approved unified entry, activity/action lifecycle and compact detail summaries (2026-12-30)

This section supplements the approved detail baseline. It does not replace the shared Timeline/SQLite model or medication-specific lifecycle.

### 13.1 One shared entry flow

- The detail page exposes one primary ordinary-topic entry action: **«ثبت مورد جدید»**.
- Both horizontal swipe directions on an ordinary Home topic card open the exact same shared entry flow/form as the detail-page action. The selected root subject is preselected; the user must not select it again.
- Both swipe directions are capture gestures only: they must never dismiss, archive or delete the topic/card.
- The Home **«افزودن موضوع»** action remains a separate root-subject creation action and is not repurposed.
- Any legacy first-follow-up shortcut or duplicate entry path must be reconciled so it routes to the same shared flow or is removed; retain a discoverable accessible tap/menu alternative to swipe.
- Medication remains an explicit exception: Home swipe and detail primary consumption action preserve the dedicated **«مصرف کردم»** lifecycle. Generic completed-activity/next-action entry must not convert medication consumption into an ordinary activity.

### 13.2 Shared form structure

The shared form is opened from Home swipe and detail «ثبت مورد جدید». Its sequence is:

1. **Record intent:** choose exactly one of «فعالیت انجام‌شده» or «اقدام بعدی».
2. **Record type:** choose from one shared expandable/accordion/dropdown list. The same taxonomy is available for both intents; examples include پیگیری، تماس، جلسه، مراجعه، ارسال مدارک، دریافت مدارک، پرداخت، یادداشت و سایر موارد. Only types supported by the domain taxonomy may be exposed.
3. **Details:** show common fields (title, optional description) and intent/type-specific fields.
4. **Save:** one primary action, **«ثبت مورد»**.

The type answers *what kind of item is this?* The intent answers *is it already completed, or is it planned for the future?* Neither selection replaces the other.

- Completed activity: record actual occurrence/completion time and result; do not invent a planned time.
- Next action: record planned date/time; actual time remains null until completion. Independent reminder(s) are optional and do not define the action's planned time or lifecycle.
- When converting an existing planned action to completed, retain its stable record ID and original planned timestamp, then record actual completion time and result.
- Repeating the work after completion creates a new child record with a new ID under the same root subject.

### 13.3 Two projections over one Timeline/SQLite store

The detail page has two distinct, independently collapsible lists, both collapsed by default:

- **«خط زمانی فعالیت‌ها»**: only real completed activities, newest first.
- **«خط زمانی اقدامات»**: pending, scheduled and overdue actions. An overdue uncompleted action remains here.

Tapping each list header independently expands/collapses that list. The expanded state of one list must not control the other. These are projections over the same canonical TimelineItem records and SQLite store; do not create a parallel action table/repository, recurrence engine or notification engine.

Lifecycle rules:
- Passing the planned time never completes an action and never moves it into Activity Timeline.
- An overdue uncompleted action remains in Next Actions and is not shown as a completed activity.
- A cancelled action is not a completed activity.
- Completing a planned action updates that same record (stable ID), preserves plannedAt, writes actualAt/occurredAt and result, and moves it from the Next Actions projection into Activity Timeline without duplicate history.
- A later repeat is a new independent child record.

### 13.4 Compact summary order on the detail page

Above the two collapsible history lists, show two compact summary groups in this order:

1. **Reminder summary**
2. **Next-action summary**, immediately after reminders.

For each group, select the globally nearest eligible timestamp across all record types, not one nearest item per type:
- Reminder summary: among active, enabled, non-medication generic reminders, find the nearest upcoming reminder time. Display every reminder whose canonical comparable time is exactly tied with that nearest time. Hide later reminders until they become nearest. After the selected time is reached/passed or the reminder is disabled/cancelled, recompute and show the next nearest eligible time.
- Next-action summary: among all open, non-cancelled, not-completed future actions, find the nearest planned time. Display every action exactly tied at that nearest time, regardless of type. Hide later actions from the compact summary. When the selected action is completed/cancelled or time passes, recompute. An overdue uncompleted action remains in the full Next Actions list but is not eligible for the future-action summary.
- A tie means equal after the canonical temporal resolver and shared precision rules; do not fabricate midnight for date-only values. Preserve event timezone semantics.
- Medication reminders remain excluded from the generic reminder selector and retain their dedicated display/scheduling lifecycle.

Examples:
- Reminder summary: «یادآور جلسه: شنبه ۴ دی، ۱۶:۰۰» and «یادآور تماس: شنبه ۴ دی، ۱۶:۰۰» when both are tied at the nearest reminder time.
- Next-action summary: «جلسه بعدی: شنبه ۴ دی، ۱۶:۰۰» and «تماس بعدی: شنبه ۴ دی، ۱۶:۰۰» when both are tied at the nearest action time.
- If a later payment action is scheduled for Sunday, it is not shown until it becomes the nearest eligible future action.

### 13.5 Reminder and action independence

- Reminder time is an alert time only; it is not a completed activity, an action, or a substitute for planned time.
- Changing/removing/disabling a reminder must not mutate the action's planned time, actual time, completion status or next-follow-up classification.
- Changing/completing/cancelling an action must not silently mutate unrelated reminders.
- The generic summary selector must never include medication reminder records.



### 13.6 تکمیل اقدام موجود با swipe

برای هر اقدام باز در «خط زمانی اقدامات»، کاربر می‌تواند با کشیدن ردیف به چپ یا راست، پنجره فشرده تأیید/ثبت نتیجه را باز کند. هر دو جهت یکسان‌اند و swipe به‌تنهایی هیچ تغییری در داده ایجاد نمی‌کند.

پنجره باید زمان واقعی انجام را با مقدار پیش‌فرض زمان فعلی دستگاه نشان دهد و امکان ویرایش آن و ثبت شرح/نتیجه را فراهم کند. فقط پس از تأیید صریح:
- همان TimelineItem موجود به‌روزرسانی شود؛ شناسه پایدار و plannedAt اصلی حفظ شوند.
- actualAt/occurredAt و نتیجه تکمیل ذخیره شوند.
- همان رکورد از فهرست اقدامات باز خارج و در خط زمانی فعالیت‌های انجام‌شده ظاهر شود.
- رکورد دوم یا سابقه تکراری ساخته نشود؛ عملیات idempotent باشد.

بستن پنجره یا انتخاب لغو، اقدام را بدون تغییر باقی می‌گذارد. اقدام overdue تا زمان تأیید واقعی در فهرست اقدامات باقی می‌ماند؛ overdue به معنی completed نیست. لغو اقدام نیز فعالیت انجام‌شده محسوب نمی‌شود. چرخه اختصاصی مصرف دارو از این مسیر عمومی مستثنا است.

پس از تکمیل یا لغو نزدیک‌ترین اقدام، خلاصه اقدام جزئیات و کارت Home باید از روی موارد واجد شرایط باقی‌مانده دوباره محاسبه شوند و نزدیک‌ترین زمان آینده و همه tieهای دقیق آن را نشان دهند. این تغییر فقط projection نمایشی است و نباید مرتب‌سازی کلی موضوعات Home را تغییر دهد.

تست‌های اجباری: هر دو جهت swipe، عدم تغییر قبل از تأیید، لغو پنجره، حفظ ID و plannedAt، ذخیره actualAt و نتیجه، یکتایی و idempotency، ماندن overdue در اقدامات، عدم ورود cancelled به فعالیت‌ها، آشکارشدن اقدام بعدی و tieها، استقلال reminder، عدم تغییر رفتار دارو، SQLite reopen/backup/restore و parity صفحه Home/ویجت.


## 14. Owner-approved YadNegar Signature UI — visual authority without IA regression (2026-12-31)

The official style name is **YadNegar Signature UI** (*Modern Material Design — Logic Preserving*). The approved conceptual mockup is the primary visual/interaction reference: adopt its blue-led color treatment, bright rounded cards, restrained soft shadows, compact semantic icons, independent actionable rows, contextual floating menus/presets and accessible primary actions as closely as practical, using the central Design System tokens.

This is a visual/interaction standard, not permission to change the information architecture. The exact section order, content placement, Timeline projections, action lifecycle, sorting rules and all newer owner-approved decisions remain authoritative. In particular:
- preserve the approved detail summary order: generic Reminder summary, then Next-action summary;
- preserve the two separate, independently collapsible lists: «خط زمانی فعالیت‌ها» (completed real activities only) and «خط زمانی اقدامات» (pending/scheduled/overdue open actions);
- overdue open actions never move into Activity Timeline; cancellation is not completion;
- Planned, Actual, Created/Recorded, Next Action and Reminder remain semantically distinct;
- do not reorder or merge these sections to match the illustrative vertical arrangement in the mockup;
- retain medication's dedicated consumption lifecycle and all other topic-specific behavior.

Any conflict is resolved in favor of the current owner-approved product contract; adapt the visual skin, not the product behavior. The Home list has its own approved compact, time-oriented design and must not be copied from the detail mockup.


## 10. Later owner-approved detail composition — checklist and temporal summaries (2027-01-02)

This later decision supersedes any earlier statement in this supplement that the detail sections must retain the former order.

The canonical detail order is: (1) topic identity/header; (2) topic information group with checklist embedded; (3) Activity Timeline containing completed real activities only; (4) compact Next Action summary; (5) compact Next Reminder summary; (6) separate Next Actions timeline.

Remove the standalone reminder-list section from the detail page without deleting reminder data or disabling scheduling, notification delivery, recurrence or supported editing. Next Action and Next Reminder are separate projections; each selects its own nearest eligible future item relative to the same injected device clock and preserves all exact ties. Next Action excludes overdue/completed/terminal items from its compact summary; overdue open items remain in Next Actions. Next Reminder excludes disabled, archived, invalid and medication-lifecycle reminders and uses the scheduler next-occurrence preview. Medication topics continue using their dedicated lifecycle.

The heading «اقدام بعدی» / «یادآور بعدی» is larger than its value text. Value and Jalali date/time must fit on one responsive RTL line without wrapping or overflow. Date-only precision remains explicit. Add focused domain projection tests for nearest selection, exact ties, input-order independence and exclusions, plus widget tests for exact section order, embedded checklist, removed standalone reminder list and narrow-width overflow. Preserve SQLite data and all existing event semantics.
