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
| Subject-type identity colors | `YadNegarSubjectTypeColors` and `YadNegarTopicVisualConfig` in `timeline_item_type_presentation.dart` | One shared owner for category identity palettes; must not be reused as status colors |
| Theme composition | `YadNegarTheme` | Light/dark ThemeData |
| Spacing, radii, touch targets, typography sizes, icon metrics and motion durations | `lib/theme/yadnegar_design_tokens.dart` | Initial shared token foundation |
| Shared item-card primitive | `YadNegarFloatingItemCard` | Uses central spacing and card radius |
| Date/time | `lib/core/presentation` and `lib/core/time` | Shared Jalali pickers, typed outcomes, date-range picker, formatter and temporal engine; remaining consumer/timezone audit is open |
| Clock injection | `DateTime Function()` parameters on shared date/time controls and application flows | Default to device clock but allow deterministic tests; date-range picker now follows the same contract |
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
