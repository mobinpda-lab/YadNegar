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
