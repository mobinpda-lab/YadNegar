# YadNegar Signature UI — Visual & UX Unification Without Product Logic Regression

- **Decision date:** 2026-12-31
- **Status:** OWNER-APPROVED / CANONICAL DESIGN DECISION
- **Official style name:** **YadNegar Signature UI**
- **Descriptor:** *Modern Material Design — Logic Preserving*
- **Product:** YadNegar Full
- **Visual reference:** the owner-approved conceptual detail mockup
- **Canonical owners:** `docs/architecture/CENTRAL_PRODUCT_DESIGN_SYSTEM.md`, `docs/product/YADNEGAR_FOUR_PATTERN_DETAIL_VIEW_STANDARD_FA.md`, and the relevant product behavior standards.

## 1. Owner decision

The owner approves the mockup's color palette and UI style and wants YadNegar to resemble it as closely as practical. This approval is for the visual language and interaction presentation. It does **not** approve changing the product's information architecture, section order, domain model, event lifecycle, sorting, persistence, or any prior product decision.

## 2. Visual language to adopt

Adopt, consistently across applicable YadNegar screens:
- the mockup's blue-led palette, using canonical brand tokens (`#4169A1`, `#7595B5`, `#D5A45C`) and existing semantic status tokens;
- bright, clean surfaces and white rounded cards;
- restrained soft shadows/elevation and clear surface hierarchy;
- compact, meaningful icons with consistent semantic colors;
- Vazirmatn typography, Persian RTL and existing light/dark theme support;
- focused single-column detail composition;
- independent, actionable setting rows with adequate touch targets;
- contextual quick presets and shared floating menus/surfaces;
- persistent, accessible primary actions where required by the approved page composition;
- consistent spacing, radii, icon metrics, motion and interaction feedback through the central design tokens.

Do not introduce a parallel palette, font, spacing scale, component family, theme, floating-menu system or local product behavior to imitate the image.

## 3. Governing invariant

**Visual & UX Unification Without Product Logic Regression.**

The mockup is the visual/interaction reference, not a replacement information architecture or product specification. Existing and newer owner-approved product decisions determine:
- which sections exist;
- their exact order and placement;
- which records belong to each section;
- what each action means and changes;
- which event timestamps participate in each calculation;
- how Home, detail, widgets and history are projected.

If the mockup's illustrative layout conflicts with a product decision, preserve the product decision and adapt the visual treatment. Never reorder, merge, omit, duplicate or reinterpret content solely to increase visual similarity.

## 4. Detail-page composition and semantic invariants

Preserve the latest approved detail composition and order. In particular:
1. The compact generic Reminder summary precedes the compact Next-action summary.
2. «خط زمانی فعالیت‌ها» and «خط زمانی اقدامات» are separate, independently collapsible lists, both collapsed by default.
3. Activity Timeline contains only real completed activities, newest first.
4. Next Actions contains pending, scheduled and overdue uncompleted actions. Passing a due time does not complete an action.
5. Cancelled actions are not completed activities.
6. Completing an existing planned action updates the same stable record, preserves Planned, records Actual/result and moves its projection without duplicate history.
7. Planned, Actual, Created/Recorded, Next Action and Reminder remain distinct semantic timestamps.
8. Medication consumption retains its dedicated lifecycle and is not converted into generic follow-up/activity behavior.
9. Existing reminder multiplicity/independence, recurrence, checklist, occurrence identity, date-only precision, Jalali calendar, IANA timezone and SQLite data/history rules remain authoritative.

The mockup's single illustrative Timeline card must not collapse Activity Timeline and Next Actions into one semantic list. The example program/scheduled record shown in the image must not be interpreted as a completed activity.

## 5. Home is a separate presentation context

The Home screen retains its own approved compact, time-oriented topic list and card contract. Do not copy the detail-page vertical composition to Home. Preserve the approved card content, nearest-future-action display selector and global nearest-absolute-time subject comparator. The icon/text layering, compact card geometry and Home ordering remain governed by their own product standards.

## 6. Sorting and projection protection

The global Home subject order remains the minimum absolute distance from device-now across all valid product-semantic timestamps, with the existing stable-ID tie-break. It is independent of:
- visual style, color, elevation or animation;
- vertical order of detail sections;
- order of cards/rows in a presentation widget tree;
- grouping into Activity Timeline and Next Actions;
- compact Home/detail summary selectors.

The Home card next-action selector and detail Reminder/Next-action selectors remain display projections, not alternative global subject sort algorithms. Their nearest eligible timestamp and all-exact-ties behavior must remain intact.

Required regression coverage is maintained in `docs/product/HOME_TOPIC_SORTING_STANDARD_FA.md` and `test/features/timeline/domain/tracked_subject_home_nearest_now_test.dart`, plus the relevant activity/action projection tests. It must prove that presentation input reordering does not change sort distance/order, overdue open Planned remains distinct from Actual, completed Actual remains an independent candidate, and Home/widget parity is preserved.

## 7. Change and verification contract

For each visual migration:
1. Identify the exact existing approved section order and relevant behavior contract before editing.
2. Reuse existing domain projections, selectors, models, repositories and shared UI primitives.
3. Change visual treatment without changing product semantics or persisted data.
4. Add/retain focused tests for sorting, projection membership, identity, timestamps and topic-specific exceptions.
5. Run relevant focused tests, full CI, UI Evidence and Android Build on the same exact candidate SHA.
6. Inspect the actual logs/artifacts and verify the post-merge tree; documentation or mockup similarity alone is not evidence of implementation.

Never weaken valid tests, remove existing capabilities, or claim APPROVED / IMPLEMENTED / VERIFIED interchangeably.

## 8. Authority and conflict resolution

This owner-approved standard supplements the existing Central Product Design System, Four-Pattern Detail View Standard, Home Topic Sorting Standard, Universal Event Timing System and all later owner-approved product decisions. It does not supersede them. For any conflict, the more recent explicit owner-approved product behavior governs; adjust the presentation to fit it.


## 9. Mockup mismatch audit and sorting non-regression gate

A mockup mismatch is a product defect when an applicable screen diverges from the approved reference in visual or interaction presentation without a documented product-semantic reason. Review the rendered screen against the reference at the same viewport and theme; inspect the actual widget tree, shared tokens and component ownership to identify the root cause. Record the affected screen/component, observed mismatch, expected reference behavior, semantic constraints and the source-level cause before changing code.

The visual comparison must cover, where applicable: information alignment and grouping, card/surface geometry, spacing, typography, colors and semantic status treatment, icon size/placement/layering, text wrapping/overflow, RTL direction, touch targets, menus, transitions and responsive behavior. Do not invent visual values from memory when the approved mockup or canonical token is available. Prefer the canonical design system and shared components; avoid one-off styling and duplicate component systems.

Every mockup-conformance change must preserve:
- the approved Home information architecture and card content contract;
- the global Home comparator: minimum absolute distance to device-now across every valid product-semantic timestamp, with deterministic stable-ID tie-break;
- the distinct Home card display-date selector (display projection) versus the global sorting distance (ordering key);
- the approved detail-section order and the separation of completed Activity Timeline from pending/overdue Next Actions;
- Planned, Actual, Recorded, Created, Next Action and Reminder semantics, occurrence identity, medication exceptions, date-only precision, Jalali/IANA timezone behavior and SQLite persistence.

**Mandatory Home sorting regression gate:** tests must prove (a) visual/presentation ordering or widget-tree reordering cannot change the domain comparator; (b) card display-date selection is not substituted for the global sort key; (c) changing color, theme, typography, icon placement, spacing or card layout does not change ordering; (d) overdue uncompleted Planned actions remain Planned and never become Actual; (e) completed Actual and Recorded/Created values retain their distinct candidate semantics; and (f) equal distances retain the stable-ID tie-break. A UI Evidence screenshot alone does not satisfy this gate.

For each correction, attach before/after UI Evidence at the same viewport/theme where possible, focused regression results, full CI and Android Build results for the exact candidate SHA. Inspect artifacts rather than relying on workflow status alone. If no reproducible source-level mismatch or exact-SHA evidence exists, report it as unverified rather than claiming it fixed.


## 10. Shared «ثبت مورد جدید» form — optional next action after completed activity (2027-01-01)

This section records the owner's approved interaction refinement for the shared entry form. It supplements (and does not replace) the existing shared-entry lifecycle decision in Issue #2956 and the canonical detail/entry standards.

### Visual and interaction contract
- Apply **YadNegar Signature UI** to the shared «ثبت مورد جدید» form: blue-led header, clean bright rounded surfaces, compact aligned fields, semantic icons/status treatments, shared contextual menus and date/time controls, and an accessible primary action.
- Mockups are visual/interaction inspiration only. The governing invariant remains **Visual & UX Unification Without Product Logic Regression**. They do not authorize changing approved field order, product information architecture, domain semantics, topic-specific behavior, persistence or sorting.
- The «اقدام بعدی» subsection is optional and collapsed by default. Reveal it through an explicit «+ افزودن اقدام بعدی» action; do not reserve empty space when unused.
- When expanded, allow the user to enter the next-action title and its planned date/time. An independent optional reminder may be configured for that next action.
- Keep the visual treatment consistent with the supplied YadNegar Signature UI references, but use existing canonical components, tokens, Jalali picker and 24-hour time picker. Do not create a parallel form or picker system.

### Completed-activity intent
- A completed activity records an actual event and belongs in «خط زمانی فعالیت‌ها» only after successful save.
- Remove «نیاز به یادآور دارد» from the completed-activity intent. A reminder is not a property of an already completed activity.
- If a next action is needed, it is a separate pending child action, not text embedded in the completed activity.
- Remove «وضعیت پیگیری» from the next-action subsection of this shared entry form. A newly scheduled next action is pending by lifecycle; it must not ask the user to select a follow-up status here.
- The optional next action's reminder remains independent from its planned timestamp and from the completed activity's Actual timestamp.

### Save and projection contract
- With no next action supplied, save only the completed activity.
- When a next action is supplied, save the completed activity and the pending next action through one user-facing submit operation and one atomic persistence boundary. If either write fails, do not leave a partial pair; preserve entered values and report the failure for retry.
- The completed activity and next action must have distinct stable record identities and retain their own semantic timestamps and lifecycle.
- After success, project the completed event into «خط زمانی فعالیت‌ها» and the pending action into «اقدامات بعدی». Do not create a duplicate Timeline, duplicate history, synthetic follow-up, or parallel repository/database.
- Preserve medication's dedicated consumption lifecycle and every topic-type-specific exception. Do not route medication consumption through this generic completed-activity/next-action pairing unless its existing approved medication contract explicitly allows it.

### Required acceptance coverage
- Optional section is collapsed by default; adding it reveals only its own fields; leaving it unused creates no action or reminder.
- Completed-activity UI has no «نیاز به یادآور دارد» control; next-action UI has no «وضعیت پیگیری» control.
- Completed activity alone persists once and appears only in Activity Timeline.
- Completed activity plus next action persists both independent records once, with distinct IDs; each appears only in its correct projection.
- The next action remains pending/overdue in Next Actions until actually completed; elapsed planned time never turns it into an activity.
- Optional reminder belongs to the next action, remains independently editable, and never substitutes for Planned or Actual.
- Injected-clock tests prove Actual defaults to device-now and planned next-action time remains independently selectable.
- Atomic-save failure tests prove no half-saved pair and safe retry without duplicates.
- Medication, recurrence, checklist, Jalali/date-only, IANA timezone, SQLite identity/history and existing topic-type exception tests remain green.
- Run focused tests, full CI, UI Evidence and Android Build on the exact same candidate SHA. Do not claim IMPLEMENTED or VERIFIED based on documentation or a mockup alone.
