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
