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