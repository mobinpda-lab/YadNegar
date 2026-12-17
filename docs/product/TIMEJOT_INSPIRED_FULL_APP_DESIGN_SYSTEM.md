# YadNegar — Full-App TimeJot-Inspired UI System

Status: OWNER-APPROVED PRODUCT / UX DIRECTION
Date: 2026-12-06
Owner: Mobin
Repository: mobinpda-lab/YadNegar
Canonical branch: canonical-development
Official integration PR: #339
Reference: TimeJot (user-provided screenshot and https://timejot.app/)

## 1. Binding product decision

The entire YadNegar user interface—not only Home—must adopt one coherent visual and interaction language inspired by TimeJot. This applies to every existing product area and every state: Home / موضوعات, subject detail, follow-up history, add/edit follow-up, search, filters, Timeline, projects, categories, tags, reminders, next action, medication history, reports/export, backup/restore, settings, dialogs, sheets, empty/loading/error states, and navigation.

The goal is that the user experiences one product designed as a whole. Individual screens must not look as if they came from unrelated templates or separate apps.

TimeJot is the visual and interaction reference, not a source-code, brand, asset, or product-capability clone. YadNegar retains its Persian identity, canonical data model, and product-specific capabilities.

## 2. Scope and authority

This decision expands D-004 from a Home/Events + Timeline reference into a full-application UI system. D-006/D-007 remain authoritative for navigation and calendar filtering: exactly three bottom destinations—«موضوعات»، «خط زمانی»، «بیشتر»—with date filtering inside Timeline; do not add a separate Calendar bottom tab.

The screenshot supplied by the Owner on 2026-12-06 is a concrete interaction reference for adding a follow-up: a focused modal/sheet, parent subject context, clearly grouped date/time, a concise note field, optional image affordance only when supported by the approved data model, and clear cancel/save actions. Its visual hierarchy and simplicity should inform the equivalent YadNegar flow.

## 3. Shared visual language

- Calm, minimal, content-first screens; avoid dashboard-heavy layouts, oversized statistics, decorative cards, and unnecessary visual noise.
- Use a consistent Persian RTL layout, spacing scale, typography hierarchy, icon style, border/radius treatment, elevation, and control sizing across all features.
- Use one shared theme and reusable UI primitives. Do not create a separate design system per feature.
- Maintain consistent light and dark themes, readable contrast, touch targets, focus/pressed/disabled states, and accessible labels.
- Prefer compact list rows and restrained separators for records and history. Use cards only when grouping or hierarchy genuinely requires them.
- Use the same app-bar patterns, back behavior, action placement, dialog/sheet behavior, field styles, validation feedback, and save/cancel conventions throughout.
- Persian labels, Persian digits, Jalali dates and localized time are the default user-facing presentation. Any Gregorian representation required for data exchange must not leak into ordinary UI.
- Preserve the mandatory home identity phrase «بسم الله الرحمن الرحیم» and its existing regression test.
- Do not copy TimeJot logos, branded artwork, proprietary assets, or exact visual identity.

## 4. Screen-by-screen application of the system

### Home / موضوعات
- Keep the list-first, chronological, TimeJot-inspired subject experience.
- Each row prioritizes subject title, latest activity and its elapsed time; show next action separately when present.
- Search, quick add and filters remain discoverable without dominating the screen.
- Undated subjects remain visible and searchable; never invent dates.

### Subject detail
- Treat the subject as the context for its complete history.
- Use one consistent title/header, compact metadata, clear next-action/reminder distinction, and a readable chronological follow-up rail.
- Make the primary action to add a follow-up obvious and consistent with the screenshot reference.
- Avoid turning subject detail into a dashboard of unrelated cards.

### Add / edit follow-up
- Use a focused modal or sheet rather than a visually unrelated full-page form when the existing platform flow supports it.
- Show the owning subject clearly.
- Group date and time together in a consistent, localized control.
- Keep the note field prominent and uncluttered.
- Keep optional actions secondary; Save and Cancel must be clear and consistent.
- Preserve validation, edit semantics, history identity and repository contracts. UI changes must not create duplicate Entry records.

### Timeline
- Keep a clean cross-subject chronological feed.
- Reuse the same row, timestamp, note, subject-context and relative-time visual language as subject history.
- Date-range and text search controls must look and behave consistently with other filters.

### Search and filters
- Use one consistent search field, filter surface, active-filter indicator and clear/reset behavior.
- Filter controls must compose without silently discarding another active filter.
- Empty results must explain the state and offer a clear way to adjust filters.

### Projects, categories and tags
- Use the same compact list/detail/edit patterns as subjects.
- Make hierarchy and optional relationships understandable without introducing heavy administration dashboards.
- Preserve reference validation and existing data semantics.

### Reminders, next action and medication history
- Use consistent date/time, status, toggle, confirmation and history components.
- Keep Reminder distinct from Next Action in both wording and visual grouping.
- Medication consumption history must remain visible as historical records; UI must not imply a consumption event was saved before persistence succeeds.

### More, settings, backup/restore and export
- Use the same navigation, section headers, list rows, destructive-action confirmations, progress and result feedback.
- Make backup/restore consequences explicit and consistent; never weaken fail-closed validation.
- Reports, PDF, share and print should share the same typography, RTL and date conventions wherever applicable.

### System states and overlays
- Loading, empty, error, success, permission, confirmation, bottom sheet, dialog and snackbar states must use shared patterns.
- No feature may invent its own unrelated visual language for these states.

## 5. Component and implementation rules

- Audit the existing Flutter widget/theme/component inventory first; extend and consolidate existing primitives before adding new ones.
- Build or refine a shared set of app-level components for app bars, navigation, list rows, section headings, date/time display, text fields, buttons, chips, dialogs/sheets, empty states and feedback.
- Migrate existing screens incrementally onto these shared components; do not rebuild the app in parallel.
- Keep the canonical TimelineItem / FollowUp / JsonFileTimelineRepository data core. A UI redesign is not permission to add a parallel store, schema, scheduler, search engine or duplicate flow.
- No persistence/schema migration solely for visual consistency.
- Photos per follow-up and typed numeric variables remain future scope / decision-gated. Do not expose a working-looking affordance that cannot persist real data; a disabled or hidden future capability is preferable to a fake action.
- Preserve existing feature behavior and test coverage while updating widget/golden/accessibility tests to assert the unified design.
- Keep all work on canonical-development and the single official PR #339. No direct main changes and no parallel product PR.

## 6. Required audit and delivery sequence

1. Inventory every route/screen/dialog/form and map it to the shared design rules.
2. Capture current screenshots and identify inconsistencies by feature and component; distinguish real product defects from purely visual differences.
3. Audit the current theme, reusable widgets and navigation; identify duplicates before creating anything.
4. Define the shared tokens and components, with representative screenshots for light/dark and narrow/wide layouts.
5. Apply the system in coherent vertical slices: shell/navigation; subject list/detail/history; add/edit flows; search/filters; taxonomy/reminders/medication; More/settings/backup/export.
6. Add regression tests for RTL, Jalali/Persian formatting, accessibility, state feedback, no-date behavior and critical data flows.
7. Run formatter, analyze, full Flutter tests, UI Evidence and Android Build on the exact candidate SHA after each integration milestone.
8. Keep device acceptance, production signing, Owner acceptance and release gates separate from visual completion.

## 7. Acceptance criteria

- [ ] Every existing user-facing area is inventoried and mapped to this design system.
- [ ] All areas share consistent RTL, typography, spacing, colors, iconography, surfaces and control behavior.
- [ ] Home, subject detail, follow-up history and add/edit follow-up visibly form one coherent interaction journey.
- [ ] Search/filter, taxonomy, reminders, medication history and More/settings do not look like separate applications.
- [ ] Light and dark themes are consistent across all screens and overlays.
- [ ] Loading, empty, error, success, validation and confirmation states use shared patterns.
- [ ] No fake or non-persistent feature affordance is introduced.
- [ ] Existing data, reminders, history, backup/restore and export behavior remain intact.
- [ ] No parallel repository, schema, scheduler, search engine, branch or PR is introduced.
- [ ] Full Flutter tests, UI Evidence and Android Build pass on the same exact candidate SHA.
- [ ] Physical-device acceptance and release gates remain separately required.

## 8. Explicit non-goals

- Do not copy TimeJot branding or proprietary assets.
- Do not remove YadNegar capabilities to make screens superficially simpler.
- Do not introduce a separate Calendar bottom destination; D-006/D-007 remain in force.
- Do not add attachments or typed numeric variables until their product/data decisions are approved.
- Do not declare the UI complete based only on Home screenshots; all existing sections are in scope.


## 7. Binding typography law — D-021 (2026-12-07)
- **Vazirmatn is the only global and default YadNegar UI font.** This rule is binding and must not change unless the Owner gives an explicit direct order.
- Every screen, form, list, menu, navigation item, dialog, bottom sheet, snackbar, popup, validation message and empty/loading/error/success state must render with Vazirmatn.
- VazirHarf, IRANSansX, platform/device defaults and silent font fallbacks are not permitted as substitutes for the Flutter UI.
- The application Theme must not expose a caller-controlled font-family parameter. Font registration, Theme, and regression tests must all enforce the same family.
- The currently bundled weights are Regular 400, Medium 500, SemiBold 600 and Bold 700. Use the closest bundled weight; do not silently substitute another font.
- PDF/export must continue using the bundled Vazirmatn assets. The UI font law does not permit weakening PDF RTL/font embedding.
- See docs/DECISION_LOG.md D-021. A code change that violates D-021 is a release-blocking defect.


## Official reference-source audit
The source-grounded reference and current implementation findings are maintained in [TIMEJOT_SOURCE_REFERENCE_AUDIT.md](TIMEJOT_SOURCE_REFERENCE_AUDIT.md). Use it with this full-app system and D-020. It distinguishes official TimeJot public product evidence from unavailable app source code and records the current YadNegar screen-family gaps at an exact SHA.


## 9. Owner-supplied TimeJot reference pack — full-app visual contract (2026-12-07)

The Owner supplied a nine-screenshot TimeJot reference pack on 2026-12-07. This pack is now the primary visual reference for the whole YadNegar application, together with D-020. The requirement is **maximum practical similarity across every existing YadNegar area**, not a Home-only resemblance. Reproduce interaction patterns and visual hierarchy, not TimeJot branding, proprietary assets, English labels, or unsupported product semantics.

### 9.1 Visual language observed in the supplied screenshots
- Light, quiet surfaces; restrained grey/lavender backgrounds and selection fills; thin separators and subtle outlines; rounded search bars, fields, dialogs and list surfaces.
- Strong but compact hierarchy: clear screen title, concise section/date labels, readable content, and small secondary metadata.
- List-first presentation with generous breathing room and separators. Avoid wrapping every row in a heavy elevated card.
- Small, consistent icon buttons for search, sort, overflow and navigation; one clear floating add action where the screen needs it.
- Rounded, compact bottom navigation with a clear selected destination. Preserve YadNegar's approved three destinations (Events, Timeline, More); do not copy TimeJot's two-tab structure if it conflicts with D-006.
- Modal forms are focused and compact, with clear field grouping, simple segmented choices where appropriate, category chips, and visible Cancel/Save actions.
- Category/filter navigation is a dedicated, easy-to-scan panel with clear selected state and explicit archive modes.
- Detail/history screens use a prominent title and chronological entries grouped by date; each entry exposes its date/time and concise elapsed-time/context metadata without visual clutter.
- Search, sort and overflow actions are discoverable and short. Menus must not obscure the core content unnecessarily.

### 9.2 TimeJot screen patterns mapped to YadNegar
| Supplied reference pattern | YadNegar application target | Adaptation rule |
|---|---|---|
| Events list with search, sort, overflow and add FAB | Events / tracked-subject home | Preserve subject semantics, persistent identity phrase, Persian RTL and current data model. |
| Timeline tab with date-grouped entry rows | Timeline | Keep chronological history and approved date filtering; no Android Calendar synchronization. |
| Subject title with chronological history | Tracked subject detail | Make history the visual focus; keep next action and reminder distinct. |
| Compact Add Entry dialog | Follow-up create/edit flow | Use a focused modal/sheet with paired date/time controls, status and reminder sections; retain existing persistence behavior. |
| Add Event dialog with name, description, single/range date style, precision and categories | Only the corresponding supported YadNegar subject/event fields | Do not add unsupported fields, precision semantics or schema merely to imitate a screenshot. |
| Category panel with selection, edit, new category and archive modes | Category/tag management and list filters | Reuse current taxonomy and filter contracts; destructive actions require confirmation. |
| Sort menu (last entry, due date, name, creation) | Relevant Events/Timeline sort controls | Offer only sort keys that have valid canonical data; never invent due dates. |
| Settings/About/Help overflow | More/settings/help | Use the same menu, spacing, icon and surface language. |

### 9.3 Localization and product constraints
- All labels and interaction remain Persian-first, RTL, and use the binding Vazirmatn rule D-021. English text in the screenshots is not a localization requirement.
- Preserve YadNegar's approved Events / Timeline / More navigation and all current domain semantics. TimeJot's two-tab navigation, event schema, category/archive behavior or timing precision must not be copied where it conflicts with YadNegar decisions.
- Keep the existing shared YadNegar Theme and reusable components. Do not introduce a second theme, parallel component library, duplicate picker, new storage, schema or scheduler for visual imitation.
- Keep Arvin-style Persian Jalali date and 24-hour time pickers already approved by D-023; align their surrounding fields, dialogs and buttons with this TimeJot visual language.
- Preserve reminder vs next-action distinction, medication history truthfulness, data safety, search/filter semantics and D-024 calendar-sync deferral.

### 9.4 Required implementation order and visual proof
1. Establish a screenshot inventory for every current screen family and overlay; map each to the patterns above.
2. Compare the actual YadNegar screenshot against its corresponding TimeJot reference at the same viewport and theme. Record concrete differences before changing code.
3. Consolidate shared app bar, search/sort/overflow, list row, date-group header, detail history row, form field, segmented control, category chip, dialog/sheet, bottom navigation and FAB styling in the existing theme/components.
4. Migrate coherent screen families in this order: app shell/navigation; Events and Timeline lists; subject detail/history; follow-up create/edit; search/sort/filter and taxonomy; reminders/medication; More/settings/backup/export.
5. For each family capture and visually inspect screenshots; test Persian RTL, narrow viewport, keyboard/scroll behavior, empty/loading/error/confirmation states, and light/dark where supported.
6. Treat a passing golden test as evidence that the test rendered, not as visual acceptance by itself. A screenshot is visually accepted only after the actual artifact is opened and inspected.
7. Keep A-26 PARTIAL until every existing screen family has been reviewed and the complete UI acceptance checklist passes.

### 9.5 Current coverage checkpoint
- Existing shared theme: `YadNegarTheme` in `lib/theme/app_theme.dart`; extend it rather than creating another theme.
- Existing UI evidence includes Home and subject detail. A follow-up editor visual-evidence test was added on candidate `86fd949d9c8e1ff4e00a1f2b1f59cfd17b498a28`; its Quality and UI Evidence workflows passed, while Android Build was still running at this checkpoint.
- The follow-up editor test asserts paired Jalali date and time controls, status and reminder fields and generates `goldens/yadnegar_follow_up_editor.png`. This is coverage evidence only until the screenshot artifact is opened and visually reviewed.
- Subject edit, taxonomy/project management, More/settings and the remaining screen/overlay states still require inventory, capture and review.
- No full-app visual acceptance is claimed. A-26 remains PARTIAL.


## 10. Arvin REV7.1 visual-reference adoption — D-030 (2026-12-13)

The Owner approved Arvin REV7.1 and its corrective Colorful & Soft Pastel UI directive as an additional **visual-quality reference** for YadNegar Full. This supplements the existing TimeJot-inspired full-app system; it does not replace it.

### Adopt
- Clean white/light surfaces and restrained, soft pastel semantic tints to distinguish sections and item types.
- Clear, purposeful colored icons; color must communicate the content category/status rather than decorate indiscriminately.
- Readable, consistently rounded cards and controls, subtle outlines (approximately 0.8–1dp), restrained shadows, and no unintended surface tint or excessive glass/blur effects.
- Consistent Persian typography, RTL, readable hierarchy, sufficient contrast, stable layouts and responsive behavior.
- Minimum interactive touch target of 48×48dp and restrained motion (approximately 200–300ms where motion is useful).
- Shared tokens and reusable components rather than page-specific palettes.

### YadNegar-specific preservation rules
- Keep YadNegar's existing primary brand token (#4169A1) unless the Owner explicitly changes it; its presence already matches Arvin REV7.1's primary blue.
- Keep Vazirmatn as the only global UI font under D-021.
- Preserve YadNegar-specific semantic colors and statuses. Early medication consumption remains canary yellow; late/missed/outside accepted schedule remains red; on-plan remains neutral/green. Do not replace canary yellow with Arvin's orange P2 or Notebook orange.
- Do not invent a mapping for Arvin's five navigation icon colors, Eisenhower priorities, Notebook orange, or nine-color accent palette. Those semantics do not automatically exist in YadNegar.
- Preserve all current information architecture, names, item inventory, ordering and business behavior—especially the approved structures of «موضوعات» and «خط زمانی». This is a visual/interaction-quality reference, not permission to add, remove, reorder or rename product content.
- Do not import Arvin code, dependencies, data models, storage, workflows or product capabilities. No parallel theme, palette, repository or component system.

### Audit and implementation sequence
1. Audit YadNegarTheme, current semantic colors, shared widgets, screen-local colors, contrast and minimum touch sizes.
2. Define only the missing YadNegar semantic pastel tokens in the existing shared theme; map each token to a real YadNegar meaning and document light/dark values.
3. Apply tokens incrementally to existing components and screens without changing information structure or behavior.
4. Add light/dark, contrast, RTL, narrow-layout and touch-target regression coverage; capture UI Evidence on the exact candidate SHA.
5. Keep Simple app isolated and unchanged unless separately authorized.

### Initial source audit — candidate 9dd94c886067aafeab50a6f171bec727adfd6bc9
- lib/theme/app_theme.dart already fixes primary blue to #4169A1, uses Vazirmatn, transparent surface tints on key Material surfaces, 16dp cards and subtle outlines.
- lib/theme/app_fonts.dart and pubspec.yaml use the bundled Vazirmatn family with weights 400/500/600/700.
- The current shared theme sets several button minimum sizes to 44dp, below the newly adopted 48dp target; this is an audit/fix item, not silently considered compliant.
- No dedicated shared YadNegar semantic pastel palette was observed in the inspected theme file. The next implementation slice must first inventory existing local color usages and meanings before introducing tokens.
- Existing medication timing badge already uses canary yellow for early consumption and must remain the semantic authority for that state.

## 11. Medication status colors — owner clarification and shared tokens (2026-12-13)

The Owner clarified the semantic meaning of medication timing colors. This is a fixed status language, not decorative coloring:

- **Warning / canary yellow:** a dose was consumed more than 10 minutes before its planned time. Exactly 10 minutes early remains acceptable/green. Use a soft canary-yellow background, a restrained yellow-gold border, and a dark readable yellow-family foreground/icon in light mode.
- **Danger / red:** a dose was consumed more than 10 minutes after its planned time or is otherwise explicitly classified as a missed/unsafe schedule deviation by existing rules. Exactly 10 minutes late remains acceptable/green. Use a soft red background, subtle red border, and accessible red foreground/icon.
- **Success / green:** actual consumption is within the inclusive ±10-minute tolerance of the planned time. Use a soft green background, subtle green border, and accessible green foreground/icon.
- Unknown timing remains neutral; never infer a warning/success/danger state without the required planned timestamp.
- The green elapsed-time label for a follow-up is a separate elapsed-time convention and must not be changed or conflated with medication adherence status.

All three states must have the same component structure: compact rounded pill, pastel surface, thin semantic border, matching icon and readable label. Light and dark values belong to the existing shared YadNegarSemanticColors ThemeExtension in YadNegarTheme; no local per-widget palette or second design system is permitted. Preserve primary blue #4169A1, Vazirmatn, RTL, the TimeJot-inspired quiet visual hierarchy and the existing medication history layout.

Implementation acceptance: domain tests must assert exactly ±10 minutes = on-time, ±11 minutes = early/late, and missing planned time = unknown; widget tests must assert warning, danger and success label/icon/background mapping; theme tests must assert both light and dark semantic tokens. The tolerance changes only classification against scheduledAt; planned/actual/reminder timestamps, scheduling, persistence, history, subject information, and the Simple product remain unchanged.
