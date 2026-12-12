# YadNegar — Full-App TimeJot UI Implementation Audit
Date: 2026-12-06
Repository: mobinpda-lab/YadNegar
Audited ref: canonical-development
Audited SHA: 47c93f7e18a89b3ea3ca0422d7cd992e7b7924b6
Official integration PR: #339 (Draft; do not merge)
Decision: D-020
Acceptance gate: A-26

## Audit scope and method
Read the live canonical branch, the approved full-app design specification, the app shell, and the main presentation files for Home/Subjects, Subject Detail, Follow-up Editor, Timeline, Subject Editor, More/Tools, Taxonomy and Project management. This is a source-level consistency audit, not a visual acceptance test. Screenshots/device rendering are still required before acceptance.

## Verified baseline
- Exactly one open PR was returned by the repository open-PR search: #339, canonical-development → main.
- canonical-development HEAD: 47c93f7e18a89b3ea3ca0422d7cd992e7b7924b6.
- main HEAD: bc97f20525d56dfadd5bb17914b728c11d3fdc30.
- D-020 and `docs/product/TIMEJOT_INSPIRED_FULL_APP_DESIGN_SYSTEM.md` are present and owner-approved.
- Exact-HEAD workflows on 47c93f7e18a89b3ea3ca0422d7cd992e7b7924b6: CI #47688876353 SUCCESS; UI Evidence #47688876344 SUCCESS; Android Build #47688876395 SUCCESS. These prove build/test/evidence pipeline execution on this SHA, not full-app UX acceptance or physical-device acceptance.
- The canonical branch currently has one shared MaterialApp ThemeData declaration in `lib/main.dart`, but it defines only useMaterial3, fontFamily and dialog inset padding. There is no evident app-wide definition there for the complete color, typography, component, input, card, navigation, sheet and feedback system required by D-020.

## Screen-family inventory and source findings

| Screen family | Source | Current source evidence | Audit result |
|---|---|---|---|
| App shell / global theme | `lib/main.dart` | MaterialApp ThemeData has only a small subset of global configuration; global RTL Directionality exists | PARTIAL — central theme needs a full shared token/component contract |
| Subjects / Home | `tracked_subject_home.dart` | Local `_background`, `_primary`, `_muted`, `_surfaceTint`; hard-coded white navigation surface, custom NavigationBarTheme, local dialog/sheet colors and multiple local radii | PARTIAL — current list-first direction exists, but styling is locally owned |
| Subject Detail / history | `tracked_subject_detail.dart` | Card-based summary, separate text styles, follow-up timeline rail and FAB | PARTIAL — hierarchy is useful, but summary surface and history rows need shared primitives |
| Add/Edit Follow-up | `follow_up_editor_screen.dart` | Full-page Scaffold, subject context card, separate date/time outlined buttons, multiple Cards and locally declared field borders | PARTIAL — behavior exists; visual form grammar is not yet unified with the approved focused sheet/modal reference |
| Timeline | `timeline_screen.dart` | Uses app theme in some places, but local padding, Card/ListTile row construction and local empty/loading layouts remain | PARTIAL — align search/filter, feed rows, date labels and empty states with shared components |
| Edit Subject | `tracked_subject_edit_screen.dart` | Several Cards, local button and input construction | PARTIAL — form patterns need consolidation with Follow-up Editor |
| More / Tools | `timeline_tools_hub.dart` | Explicit white Scaffold/AppBar, white Cards, local ListTile layout | NOT MIGRATED — clear visual divergence from shared theme |
| Categories / Tags | `taxonomy_management_screen.dart` | Explicit white Scaffold/AppBar/Cards, local color/avatar and text styles | NOT MIGRATED — management list/dialog needs shared list, section, color and action patterns |
| Projects | `project_management_sheet.dart` | Explicit white sheet, custom containers/radii, custom dialog and button layout | NOT MIGRATED — sheet/dialog patterns are feature-local |

## Confirmed inconsistencies to remove
1. Hard-coded white surfaces in Tools, Taxonomy, Project sheet and parts of Home bypass a coherent light/dark theme.
2. Multiple local radius values (10, 16, 18, 20, 24) and independent padding rules exist without a shared token layer.
3. Home defines local colors and a NavigationBar theme; other screens use Theme.of(context) or explicit colors differently.
4. Subject Detail uses a summary Card and history Cards, while Timeline and taxonomy use different Card/ListTile compositions.
5. Subject Editor and Follow-up Editor repeat field, card, date/time and action patterns instead of sharing one form language.
6. Follow-up creation remains a full-page editor in source; D-020 specifies a focused modal/sheet where the existing navigation/platform flow permits it. Preserve edit/history semantics and avoid duplicate records.
7. Loading, empty, error, success and destructive-confirmation surfaces are not yet demonstrated to use shared patterns across all families.

## Preserve — do not regress
- Three bottom destinations: «موضوعات»، «خط زمانی»، «بیشتر»; date filtering stays inside Timeline.
- Mandatory Home identity phrase «بسم الله الرحمن الرحیم».
- Undated subjects remain visible and searchable; never infer or fabricate dates.
- Canonical TimelineItem / FollowUp / JsonFileTimelineRepository data core; Schema v11. No second Entry store or schema migration for visual changes.
- Reminder remains distinct from Next Action; medication history remains durable and append-only.
- Existing project/category/tag reference rules, backup/restore, PDF/export/share and search behavior.
- Existing widget keys and regression tests must be preserved or intentionally updated with equivalent coverage.
- No fake attachment action. Follow-up photos and typed numeric variables remain decision-gated.

## Required implementation sequence
1. Define app-level design tokens and component themes in one shared presentation/theme layer: semantic colors, typography, spacing, radii, borders, elevations, input/button/card/list/navigation/dialog/sheet/snackbar themes. Support light and dark from the same semantic tokens.
2. Migrate app shell and navigation; remove Home-owned duplicate theme values where safe.
3. Migrate subject list, detail and history as one coherent journey.
4. Implement the focused Add Follow-up sheet/modal for create flow where supported; keep edit flow safe and preserve date/time selection and persistence contract.
5. Migrate Timeline search/filter/feed/empty/loading/error states.
6. Migrate Subject Editor, Projects, Taxonomy, More/Tools, backup/restore and export surfaces.
7. Add shared widget/golden/accessibility tests and capture screen-family screenshots in both themes and narrow layouts.
8. Run formatter, analyze, full Flutter tests, UI Evidence and Android Build on one exact candidate SHA after each coherent milestone. Physical-device acceptance remains separate.

## First implementation slice — acceptance
- One canonical theme/token source; no competing per-feature theme palettes.
- Tools, Taxonomy and Projects no longer hard-code white surfaces and use the shared semantic theme.
- Existing functional behavior, route keys and data contracts remain unchanged.
- Light/dark rendering and RTL screenshots are inspected; tests pass on the same exact SHA.

## Status
Source audit completed. Full-app implementation is PARTIAL and A-26 must not be marked PASS. The next code change should implement the shared theme/token foundation, then migrate screens vertically. No merge, release or direct main write is authorized by this audit.


## Live source re-audit — 2026-12-07
Audited source/test candidate: 3a6ecaee54a629005d604ae6fa18aa97d28161ce; D-020 / A-26 remains PARTIAL.
- A shared semantic theme now exists in lib/theme/app_theme.dart and is used by the app shell and the main Home, Subject Detail, Follow-up Editor, Timeline, Subject Editor, More/Tools, Taxonomy and Project surfaces.
- Current source no longer shows the former Home-owned local color palette; sampled Tools, Taxonomy and Project files no longer hard-code white surfaces. These findings supersede the 2026-12-06 source inventory above; retain it as historical evidence of the original defect.
- Follow-up creation now enters through showFollowUpEditorSheet, which hosts the canonical FollowUpEditorScreen in a focused scroll-controlled sheet. Date and time controls are grouped side-by-side. The editor remains the single validation/persistence path; no parallel record/store was introduced.
- Android emulator screenshot on exact candidate 3a6ecaee54a629005d604ae6fa18aa97d28161ce exposed a separate bottom-navigation inset defect. Root fix reserves 80 + viewPadding.bottom and uses SafeArea(maintainBottomViewPadding: true); regression test covers a 24px bottom inset. Exact Quality passed 264 tests, UI Evidence passed, Android Build and emulator smoke/recovery passed. The exact screenshot was inspected and all three labels are visible above the system navigation bar.
- Current UI Evidence workflow renders Home and Jalali calendar goldens; it does not yet capture every screen family, both themes, accessibility states or narrow/wide layouts.
- A-26 remains PARTIAL until full screen-family visual evidence, light/dark, accessibility, state overlays and physical-device UI acceptance are completed. Do not mark the full app visually accepted from the Home screenshot or emulator smoke alone.
