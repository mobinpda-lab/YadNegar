# YadNegar Central Product Design System

Status: foundation implemented; app-wide migration is incremental and remains open.
Repository: `mobinpda-lab/YadNegar`
Scope: Full product only. The retired Simple variant is out of scope.

## Contract

Every cross-feature product standard has one canonical owner. Feature code must consume the central owner or Flutter's inherited `Theme.of(context)`; it must not create parallel local standards.

## Current canonical owners

| Concern | Canonical owner | Current status |
|---|---|---|
| Font family | `lib/theme/app_fonts.dart` / `AppFonts` | Vazirmatn only |
| Font weights | `AppFontWeights` in `app_fonts.dart` | 300, 400, 500, 600, 700 centralized |
| Brand and surface colors | `YadNegarBrandColors`, `YadNegarSurfaceColors` in `app_theme.dart` | Existing light/dark palette reused |
| Semantic colors | `YadNegarSemanticColors` ThemeExtension | Warning, danger, success and early-dose canary tokens |
| Subject-type identity colors | `YadNegarSubjectTypeColors` in `timeline_item_type_presentation.dart` | Single canonical owner for subject identity colors; `YadNegarTopicVisualConfig` is a presentation adapter only; must not be reused as status colors |
| Theme composition | `YadNegarTheme` | Light/dark ThemeData |
| Spacing, radii, touch targets, typography sizes, icon metrics and motion durations | `lib/theme/yadnegar_design_tokens.dart` | Initial shared token foundation |
| Shared item-card primitive | `YadNegarFloatingItemCard` | Uses central spacing and card radius |
| Date/time | `lib/core/presentation` and `lib/core/time` | Shared Jalali pickers, typed outcomes, date-range picker, formatter and temporal engine; event-scoped IANA zone is persisted and consumed by the existing reminder scheduler; Iran-only market expects device zone Asia/Tehran, so no user zone selector or zone label is required; consumer audit remains open |
| Clock injection | `DateTime Function()` parameters on shared date/time controls and application flows | Default to device clock but allow deterministic tests; date-range picker now follows the same contract |
| Calendar system | `CalendarSystemPreference` and `YadNegarCalendarRuntime` | Exactly two user-facing choices: Jalali (new-install default) and Gregorian. Legacy `system` values migrate to Jalali; device locale/calendar never changes the selected product calendar. |
| Calendar week start | `CalendarWeekStartPreference` and `CalendarWeekStartScope` | Existing persisted preference/scope; integration coverage remains open |

## Rules

1. A token must have one owner. Do not copy its literal into feature screens.
2. Theme-aware colors must come from ThemeData/ColorScheme or a typed ThemeExtension. Do not use page-local palettes for shared meanings.
3. Preserve semantic distinctions. Medication early-consumption canary yellow remains a dedicated semantic token, not a generic warning.
4. Keep product-specific data and behavior out of the visual token layer.
5. Keep user preferences (theme mode, week start, date-only reminder time, locale) in preference/domain services, not in immutable design tokens.
6. Keep date/time arithmetic in a domain-level time engine, separate from date/time formatting and picker widgets.
7. Shared components must preserve current accessibility, RTL, data, persistence, and feature-specific behavior.
8. Migrate incrementally: inventory consumers, change one concern, add regression tests, run exact-SHA checks, then remove obsolete duplicates.
9. Do not claim app-wide completion until source scans and tests demonstrate that all relevant consumers use the canonical owners.

## Generic Subject Checklist

The approved non-recurring checklist is owned by its tracked subject, not by a Timeline event.

- One root subject owns zero or more checklist rows with stable item IDs and explicit ordering.
- Checklist completion is stored as item state (`is_completed` / `completed_at`); checking an item does not create an activity, next action, reminder or recurrence occurrence and does not affect Home sorting.
- The generic checklist is available for ordinary subject types; medication subjects remain on their dedicated lifecycle and Daily Checklist has its own separate behavior.
- Rows live in `timeline_checklist_items` in the canonical SQLite database, with a foreign key to the subject and cascade on subject deletion. Archive/restore preserves rows.
- The same SQLite snapshot/restore path must preserve checklist rows. No checklist JSON store or parallel repository is allowed.
- D-057 recurrence executions remain separate: a recurring occurrence will own its own frozen checklist snapshot; it must not share mutable state with this non-recurring subject-level checklist.

Implementation status: source and migration are being introduced in the active checklist PR; exact-head CI, UI and backup/restore evidence are required before marking VERIFIED.

## Token categories

- Brand: primary, secondary, accent.
- Surface: light/dark backgrounds, surfaces, outlines and text.
- Semantic: warning, danger, success, waiting, overdue and medication-specific states.
- Typography: one family, approved weights, named type scale.
- Layout: spacing scale, radii, elevation, shadows and control metrics.
- Interaction: icon sizes, motion durations/curves and minimum touch targets.
- Localization: RTL direction, Persian digit and Jalali formatting policies.
- Temporal: clock abstraction, timezone, week start, arithmetic presets, formatting and typed picker outcomes.

## Migration plan

1. Inventory duplicated literals and local ThemeData/Color definitions across `lib/`.
2. Complete date/time engine and replace direct wall-clock reads in relevant flows with an injectable clock. The shared date-range picker now accepts and propagates an injectable clock; verify every remaining direct read by its domain purpose before changing it.
3. Route all color/font/typography/spacing/radius/size/elevation/motion usage through tokens or ThemeData.
4. Consolidate repeated controls into shared components only where behavior is genuinely identical.
5. Add source-level guard tests for forbidden duplicate font families and key brand literals, plus widget tests for theme propagation.
6. Verify light/dark, RTL, accessibility, medication semantic colors, date/time and all existing feature flows.
7. Remove legacy duplicate definitions only after all consumers are migrated and tests prove parity.

## Non-goals

- No redesign or visual restyling is implied by centralizing tokens.
- No arbitrary runtime theme editor is introduced.
- No feature behavior, medication rules, database schema, persisted user data, or backup policy is changed by the token foundation.
- No blanket replacement of meaningful one-off values; exceptional values must be named and justified.

## Universal Event Timing System

The canonical event-time contract is implemented through the existing Timeline model and repository; it is not a parallel scheduler or a second temporal engine.

- Domain names: `TimelineItem.plannedAt` and `TimelineItem.actualAt` are the product-level names. Existing persisted fields remain compatible: ordinary child events use `scheduledAt` and `occurredAt`; medication consumption retains `scheduledAt` and `actualTakenAt` with its existing compatibility mirror.
- Precision: `scheduledAtHasTime` explicitly distinguishes date-only from date-and-time. Legacy SQLite rows migrate with precision=true so an old midnight value is never silently reinterpreted as date-only.
- Persistence: SQLite is the sole source of truth and the only backup/restore format. PR #3015 is merged; `main` is SQLite v9. The current checklist implementation candidate advances to v10 by adding `timeline_checklist_items` as a relation table in the same database; v9→v10 preserves existing subjects and adds stable checklist-item IDs, subject ownership, order, checked state and completion time. It does not add a parallel repository/database or represent checklist rows as Timeline events, reminders or recurrence occurrences. Backup snapshots include the relation table, and v1→v9 backup files are migrated before restore. The earlier migrations remain: v1→v2 adds date/time precision, v2→v3 adds nullable archive metadata, v3→v4 adds nullable `time_zone_id` without backfilling legacy rows, v4→v5 adds nullable `response_target`, v5→v6 adds nullable `next_follow_up_at` plus `next_follow_up_at_has_time`, v6→v7 removes the obsolete JSON-migration metadata table, v7→v8 adds persisted `entry_kind`, and v8→v9 adds independent `reminder_enabled`. No JSON operational store or backup/restore format remains. Any future JSON import/export interchange must be explicitly supported, non-authoritative and separate from SQLite backup/restore.
- Separation: `nextActionAt`, `reminderAt`, and `createdAt` remain distinct. A root subject's next action is not a child event's planned time. The current `TimelineItem` model has no persisted `updatedAt`; this capability does not invent one.
- Event timezone: `TimelineItem.timeZoneId` stores one IANA zone identity per Timeline item for its planned wall-clock values (`occurredAt` on a root subject, `nextActionAt`, `reminderAt`, and child `scheduledAt`). `Actual`/`Created` instants remain UTC. New records capture the device IANA zone; editing planned values refreshes it; title-only edits preserve it. Legacy null values are not guessed or bulk-populated.
- Scheduler: the existing reminder scheduler resolves one-off, date-only, daily and weekly reminders in the event zone. Legacy null-zone reminders keep device-local behavior and refresh the device zone before scheduling. Invalid event zones fail closed without mutating existing notifications.
- Verification: PR #2445 is merged as `b8ebebc9e7b2ae3753433cabccd142c17d8951e1`; its exact tested head `27de2ce599bb2b2d74af69c6fbf5fa2410ccab73` passed 653 Flutter tests, 7 Tehran and 7 Berlin timezone contract tests, Analyze, Formatter, UI Evidence, Android build and emulator install/launch/SQLite recovery. Because the supported market is Iran only, manual event-zone selection and a zone label are not product requirements. Shared temporal-context refresh on resume and native system-time broadcasts is implemented. DST acceptance and physical-device notification/recovery acceptance remain open.
- Policy: `EventTimingPolicy` classifies ordinary event timing (early, on-time, late, pending, overdue, unscheduled, unknown). It compares date-only values at calendar-day precision and does not change event lifecycle state. Medication retains its dedicated minute-level policy and first-consumption anchor rules.
- Presentation consumers: the shared follow-up editor, shared subject detail timeline, global Timeline, text export and PDF export reuse the same event-time contract. Home cards remain compact and continue to distinguish latest actual activity from the root subject's next action.
- Reuse: date/time selection continues to use the existing Jalali calendar, 24-hour time picker and shared date-time field group. No new picker, Timeline, Repository, reminder scheduler or notification engine is permitted for this capability.

The implementation contract and acceptance coverage are documented in `YADNEGAR_UNIVERSAL_EVENT_TIMING_SYSTEM.md`.

## Subject lifecycle and discoverability

- Archive is a root-subject state stored as `archivedAt`; child timeline records remain attached and are never copied or independently archived.
- Active Home and Android widget projections exclude archived roots. Global search still searches active and archived roots, their descriptions, taxonomy metadata and child follow-up text, regardless of Home filters.
- Archived search results are visibly identified and can be restored. Archived records remain available for detail/history inspection.
- Archiving cancels reminders for the root and its linked records. Restoring attempts to rebuild those schedules and reports partial notification synchronization failures.
- Completion and archive are separate lifecycle concepts. The future completion interaction must use a distinct persisted `completedAt` state: a checkmark, strikethrough title and placement after incomplete subjects, while remaining in Home and global search. Archive remains the separate action that removes a subject from active Home. Never overload `archivedAt` to represent completion.
- Both states must preserve the same Timeline identity, child history and SQLite source of truth; no parallel completion/archive table or secondary data store is permitted.




## Owner-approved YadNegar Signature UI — 2026-12-31

**Canonical style name:** **YadNegar Signature UI**  
**Descriptor:** *Modern Material Design — Logic Preserving*  
**Status:** OWNER-APPROVED PRODUCT/DESIGN DECISION

The approved conceptual mockup is the primary visual and interaction reference for the YadNegar product wherever its patterns are applicable. Adopt its visual language as closely as practical: the approved blue-led palette, bright surfaces, rounded white cards, restrained soft elevation, compact semantic icons, focused single-column composition, independent actionable rows, contextual floating menus/presets, and accessible primary actions. Reuse the canonical owners and tokens listed in this document; do not introduce a parallel palette, typography, spacing system, component family or theme.

**Non-negotiable invariant — Visual & UX Unification Without Product Logic Regression:** the mockup governs visual treatment and interaction presentation, not product information architecture, section order, domain semantics, persistence, lifecycle, or sorting. The current owner-approved product standards and the most recent explicit owner decisions remain authoritative for the exact order and placement of sections and records. Never reorder, merge, omit, duplicate, or reinterpret sections/records merely to imitate the mockup. When a visual element conflicts with a product rule, preserve the product rule and adapt the visual treatment.

Preserve, without regression:
- the approved detail-page section composition and ordering, including the separately defined reminder and next-action summaries and the independent, collapsible «خط زمانی فعالیت‌ها» and «خط زمانی اقدامات» projections;
- Activity Timeline contains only real completed activities; overdue uncompleted actions remain in Next Actions; cancelled actions are not completed activities;
- Planned, Actual, Created/Recorded, Next Action and Reminder remain distinct semantic times;
- the canonical Home subject comparator remains minimum absolute distance to device-now across all valid product-semantic time candidates, with its stable tie-break and shared Home/widget implementation;
- compact Home/detail display selectors, their exact-tie behavior, and their exclusions remain independent of the global subject-ordering comparator;
- topic-type-specific lifecycles, medication exceptions, recurrence/occurrence identity, checklists, reminder independence, Jalali/timezone precision, SQLite identity/history and all previously approved product decisions.

Every visual migration must reuse existing domain projections and canonical selectors. Presentation order, widget tree order, card grouping, animation, color, elevation, or menu placement must never become a new sort key or mutate persisted data. Add/retain regression tests proving both the global sort contract and the semantic separation of activity/action projections. A visual redesign is not complete until the same-SHA tests and relevant UI evidence pass.
