> **Current authority notice (2026-12-06):** This document contains historical proposal sections that may conflict with later Owner decisions. The authoritative navigation is exactly three destinations — «موضوعات»، «خط زمانی»، «بیشتر» — and date filtering belongs inside Timeline; there is no separate Calendar bottom tab. Home filters belong in the three-line menu; the visible Home remains list-first. These rules are governed by `docs/CANONICAL_GOVERNANCE.md` and Decisions D-006/D-007 plus the 2026-12-06 Owner UX decision in `docs/DECISION_LOG.md`. Any earlier four-tab / standalone Calendar requirement below is **SUPERSEDED** and must not be implemented.

# YadNegar Home UI — TimeJot-inspired Product Direction

Status: PROPOSAL FOR IMPLEMENTATION
Date: 2026-12-06
Reference: https://timejot.app/
Repository: mobinpda-lab/YadNegar

## Product decision
The YadNegar home screen should closely follow the visual structure and interaction character of TimeJot: a calm, minimal, content-first list of tracked subjects, rather than a dashboard made of large summary cards. This is a visual and interaction reference, not a request to copy TimeJot branding or remove YadNegar capabilities.

## Existing implementation to preserve
The current home entry point is `lib/features/timeline/presentation/tracked_subject_home.dart`. It already loads tracked subjects and follow-ups, supports search, next-action buckets, taxonomy, projects, quick capture and subject details. The redesign must evolve this screen and reuse its existing application services and domain model. Do not introduce a second subject store, task database, or duplicate feature flow.

## Home-screen direction
1. Content-first subject list: subjects are the primary content; avoid oversized dashboard cards and decorative statistics.
2. Compact subject rows: title first, category/project marker where useful, concise latest-update context, and elapsed time since the latest timeline entry.
3. Strong chronology: make latest activity and its age easy to scan; preserve historical entries as first-class information.
4. Lightweight navigation: search and category/filter access should remain easy to reach without dominating the screen.
5. Fast capture: keep adding a subject and recording a new timeline entry to a short, predictable interaction.
6. Progressive disclosure: show only essential information in the list; keep follow-ups, full history, reminders and next-action details in the subject detail/edit flows.
7. No-date behavior: a subject without a next-action date remains visible and searchable. Do not invent a date from its creation timestamp and do not create a calendar event for it.
8. Preserve Persian RTL, current Persian date/time formatting, accessibility, light/dark theme behavior and existing data compatibility.

## Design constraints
- TimeJot is the visual/interaction reference; YadNegar remains its own product.
- Do not copy proprietary assets, logo, or exact branded artwork.
- Do not replace the home screen with a task-management dashboard.
- Do not remove YadNegar-specific follow-up, status, next-action or reminder capabilities.
- Do not change persistence schema as part of a visual-only redesign.
- Keep existing tested flows working; add or update widget tests for the revised home.

## Implementation sequence
1. Capture and document the current home behavior and widget-test coverage.
2. Compare the current screen against the TimeJot reference and identify the smallest set of UI changes.
3. Refactor the existing home screen in place, retaining its current services and data contracts.
4. Add focused widget tests for list hierarchy, no-date subjects, search/filter, empty/loading/error states and navigation.
5. Run formatting, analyze, full Flutter tests and Android Build on the exact PR head SHA.
6. Keep the work on this feature branch and submit a focused draft PR; never commit directly to main.

## Acceptance criteria
- The home reads visually as a minimal, chronological subject list, not a dashboard.
- Subjects without dates are not hidden, assigned invented dates, or automatically sent to the calendar.
- The latest timeline update is distinguishable from the next scheduled action.
- Search, filtering, quick capture, subject detail and existing follow-up flows continue to work.
- No parallel data store or duplicate feature is introduced.
- All CI evidence is tied to the exact PR head SHA.

## Timeline detail — living history
The subject detail is the primary history view, not merely a list of follow-up cards. Keep the existing canonical TimelineItem and FollowUp records; do not add a parallel Entry store or schema for this visual evolution.

- Render follow-ups newest-first on a clear vertical chronological rail.
- Show the latest-entry elapsed counter and the existing interval between consecutive entries.
- Show a count-up when the scheduled next-action time has passed and a countdown while it is in the future. This is informational; it must not change reminders or create calendar events.
- Keep event text, Persian date/time, waiting-for-response status, reminder details and medication-consumption history attached to their existing records.
- Subjects without a next-action date remain valid; never infer a next-action date from their creation timestamp.
- Photos and user-defined numeric variables are future scope because the current canonical model does not yet support them. Do not simulate these with unstructured text or add fields without a separate product/data decision.

## Non-removable identity mark
«بسم الله الرحمن الرحیم» is a mandatory, permanent part of the home-screen identity. Keep it visible in every home-screen redesign and protect it with a widget test using `tracked-subject-bismillah`. It must not be removed during visual simplification or future refactoring.
## Events and Timeline — two primary destinations

The home navigation must make these two destinations explicit and equally understandable, following the reference screenshot:

### Events
- The default landing destination is a clean list of tracked subjects (Events in TimeJot terminology).
- Each row prioritizes the subject title and a compact time indicator. Show the latest-entry elapsed time when an entry exists; show the next-action date/countdown separately when one exists.
- Keep optional category/project labels subtle and secondary. Avoid large cards, excessive metadata, dashboard tiles, and decorative empty space.
- Search, sort, and filters remain accessible from the top app bar or a compact control surface. Sorting must support last activity, subject name, and creation date where the current data supports it.
- A subject with no follow-up and no next-action date remains visible. Do not substitute its creation date as an event occurrence or due date.
- The primary add action creates a subject. A subject-row quick action may add a follow-up only if it is discoverable and does not make accidental writes likely.

### Timeline
- The second primary destination is a unified chronological feed of existing follow-up/timeline records across subjects, newest first.
- Each row identifies its parent subject, the entry text, Persian date/time, and a compact relative-time or interval indicator where meaningful.
- Tapping an entry opens its owning subject at the corresponding history context; it must not create a second copy of the entry.
- Filters should include date range and searchable note/text content, reusing existing search/domain capabilities where possible.
- Keep subject-specific history in the subject detail as the focused timeline; the global Timeline tab is the cross-subject view.
- Preserve the mandatory «بسم الله الرحمن الرحیم» identity mark on the home experience; it must not be hidden or removed by tab navigation or visual simplification.

## TimeJot capability adaptation matrix

| TimeJot capability | YadNegar product behavior | Current implementation boundary |
| --- | --- | --- |
| Events list | Tracked subjects list | Existing canonical subject records |
| Per-event timeline | Subject follow-up history | Existing FollowUp / TimelineItem records |
| Global Timeline tab | Cross-subject chronological feed | Verify/reuse existing timeline view and repository query before implementing |
| Time since latest entry | Live elapsed-since-latest indicator | Existing formatter and timeline timestamps |
| Time between entries | Interval between consecutive follow-ups | Preserve/use existing interval logic; add focused tests |
| Count-up / count-down | Time since latest entry or until next action | Existing duration formatter and nextActionAt; never conflate reminder |
| Search by note/date | Search subjects and timeline entries, date-range filter | Audit current query support; do not duplicate search services |
| Event categories | Subject categories/projects/tags | Existing taxonomy and project model |
| Smart/adaptive reminders | Reminders tied to a subject or follow-up | Existing reminders stay independent; adaptive behavior requires separate design and acceptance |
| Photos on entries | Attachments associated with a follow-up | Not supported by confirmed current canonical model; future schema/product decision |
| Numeric variables | Typed per-subject measurements recorded per entry | Not supported by confirmed current canonical model; future schema/product decision |
| Dashboard charts | Trends derived from numeric history | Blocked until typed variables and aggregation rules are approved |
| Home-screen widgets | Quick glance and quick capture | Existing Android widget code requires real-device acceptance; do not duplicate |
| Automated actions | External automation creating a canonical follow-up | Future scope; requires explicit product and security review |

## UX acceptance checklist

- [ ] Bottom navigation exposes **Events** and **Timeline** as the two primary destinations.
- [ ] Events opens by default and visually follows the supplied TimeJot screenshot: simple toolbar, compact list rows, restrained separators, one clear add action.
- [ ] Timeline is a real cross-subject chronological feed, not merely a renamed Events list.
- [ ] The user can distinguish latest historical activity from the planned next action at a glance.
- [ ] Elapsed-since and between-entry durations are correct, Persian-localized, and testable with an injected clock.
- [ ] Search and date-range filters operate on actual subject/follow-up data.
- [ ] Tapping a Timeline entry opens the correct subject/history without duplicating data.
- [ ] Empty, loading, error, and no-date states remain clear and useful.
- [ ] «بسم الله الرحمن الرحیم» remains visible and its existing widget test continues to pass.
- [ ] Existing medication history, reminders, backup/restore, PDF export, taxonomy, projects, and quick-capture flows remain intact.
- [ ] No schema migration, duplicate store, or unsupported photo/variable simulation is introduced as part of the UI work.


## Bottom navigation — preserve Calendar

TimeJot is a reference for the Events and Timeline experience, not a reason to remove existing YadNegar destinations. The bottom navigation must retain all four destinations:

1. **Events / موضوعات** — default landing page and tracked-subject list.
2. **Timeline / خط زمانی** — cross-subject chronological feed of existing follow-up records.
3. **Calendar / تقویم** — a first-class, independently accessible calendar destination; do not remove, hide, or merge it into Timeline.
4. **More / بیشتر** — remaining features and settings.

Events and Timeline are the two central destinations for the TimeJot-inspired experience, but Calendar remains a distinct core capability and must stay visible in the bottom navigation. Keep its existing behavior and tested flows intact while redesigning the other destinations. Do not silently repurpose Calendar as Timeline or remove calendar functionality during navigation simplification.

### Navigation acceptance
- [ ] Bottom navigation visibly includes Events, Timeline, Calendar, and More.
- [ ] Events is the default landing destination.
- [ ] Timeline is a distinct cross-subject chronological feed.
- [ ] Calendar remains independently reachable with its current functionality preserved.
- [ ] Widget tests cover all four destinations and confirm that selecting Timeline does not replace or hide Calendar.


## Current Calendar implementation boundary

Repository inspection of the current UI wiring found that the bottom-navigation destination labeled «تقویم» currently opens the existing tools hub (TimelineToolsHub), which exposes the legacy Timeline screen and its date-range filtering; it is not currently a dedicated month-grid calendar screen. Preserve this destination and all existing date-range functionality. Do not claim a standalone calendar view is implemented until a real calendar screen is added and tested. A dedicated calendar/agenda experience can be built as a separate enhancement using the canonical timeline repository; it must not replace Events or Timeline.


## Owner decision — date filtering replaces the separate Calendar destination

The product owner clarified that the required Calendar capability is filtering tasks/follow-ups by date, not a standalone calendar destination. Therefore the bottom navigation has exactly three destinations: **Events**, **Timeline**, and **More**. The former Calendar destination is removed from the bottom navigation; this does not remove date filtering or other tools.

The global Timeline screen owns date filtering. Put a compact filter icon button immediately beside the Timeline search field. Tapping it opens the existing Persian date-range picker. The selected range is shown as a compact removable chip, and the date filter combines with text search and type filters. It filters actual timeline records by their canonical `timelineAt` timestamp, inclusive of the selected end date, without changing stored data. Keep the existing clear action so the date range can be removed without clearing the search text.

The More destination continues to expose existing tools, taxonomy management, backup/restore and other secondary actions. Do not retain a redundant Calendar tab solely to access date filters. Acceptance requires a three-destination bottom bar, date-filter icon beside search, combined text+date filtering, clear-date behavior, Persian date selection, and preservation of the mandatory «بسم الله الرحمن الرحیم» mark.


## Owner decision — Persian navigation, menu-based filters and auto-hiding navigation (2026-12-06)

- All three bottom destinations use Persian labels: «موضوعات»، «خط زمانی»، «بیشتر».
- All home-list filters are accessed from the three-line menu, not displayed as filter chips/strips on the home surface. This includes next-action buckets, project, category and tag filters. The search field remains visible as a primary find action, not as a filter panel.
- The home list no longer shows dashboard statistics, next-action filter chips or the projects quick-filter strip. Keep the identity phrase, search, compact subject rows and quick-add action.
- Bottom navigation hides while the user scrolls the vertical content upward (content moves up) and reappears when the user scrolls back toward the top. Horizontal scrolling inside nested controls must not toggle it.
- Reuse the current TimelineItem, search, taxonomy, project and repository services. No parallel data store, schema change or TimeJot branding/assets.
- Acceptance: Persian labels, no filter controls on the home canvas, all filters reachable in the menu, project/category/tag/next-action filtering combines with search, and bottom navigation hides/shows on the appropriate scroll direction.
