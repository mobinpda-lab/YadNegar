# YadNegar Visual System — Owner Decision Record

- Decision date: 1405/10/01 (2026-12-21)
- Decision status: **APPROVED PRODUCT/UI CONTRACT**
- Implementation PR: [#1642](https://github.com/mobinpda-lab/YadNegar/pull/1642)
- Candidate SHA at decision capture: `c64be1e97cf522d04d98bc25acb93ad5eff53ef5`
- Scope: Flutter UI/UX visual refactor only; Persian RTL; Light + Dark themes.

This document is the durable product decision source for future conversations, AI agents, developers and PR reviews. Do not reinterpret these decisions from screenshots or conversation summaries when this document is available.

## 1. Product intent

Make YadNegar calm, professional, friendly, legible and suitable for long daily use. Preserve the existing blue brand identity. The subject-type icon tile at the uppermost left corner of each subject card is a distinctive YadNegar visual signature.

## 2. Hard boundary — visual-only

This work must not change:
- data models, persisted schema, identifiers or storage format;
- subject creation/editing semantics or subject-type IDs;
- follow-up creation, timeline/history semantics or event identity;
- Home sorting rules;
- medication consumption behavior, timing, reminders or notifications;
- existing user data, migration behavior or prior history;
- Simple-app code or behavior.

No duplicate follow-up/event, no synthetic history, no rewriting timestamps. If a visual component change risks behavior or data semantics, stop and isolate the change.

## 3. Brand palette

| Role | Light | Dark |
|---|---|---|
| Primary | #4169A1 | #91B5D0 |
| Secondary | #7595B5 | #9AB8D2 |
| Accent | #D5A45C | #D5B77E |
| Background | #F5F7FA | #1D2935 |
| Surface | #FFFFFF | #293847 |
| Surface variant | #EAF0F6 | #344656 |
| Text primary | #27364B | #E8EFF4 |
| Text secondary | #64748B | #B7C5CE |
| Outline | #DFE6ED | #405163 |
| Disabled | #EEF1F5 | #34414D |

Blue remains the brand color. Accent gold is limited to restrained non-semantic emphasis. Green and purple must not replace the primary brand color. Medication state colors remain independent of brand colors.

## 4. Semantic colors

Success: foreground #237A45, background #EAF6EE, border #B7DCC3.

General warning: foreground #665000, icon #8A6D00, background #FFF8D6, border #E6D36A.

Danger/error: foreground #B42318, background #FDECEC, border #E8B0AD.

Information uses brand blue with a very light blue background. Neutral uses theme-appropriate gray.

### Early medication — separate dedicated tokens

Early consumption must use a recognizable canary yellow, not the general mustard warning:
- Initial canary candidate: #FFEF00
- Icon: #8A7600
- Text: #514900
- Background: #FFFBD1
- Border: #E9D900

Provide dedicated Light and Dark tokens:
`earlyDoseForeground`, `earlyDoseIcon`, `earlyDoseBackground`, `earlyDoseBorder`.

Medication meaning is invariant across themes:
- Early: canary yellow.
- On-time: green or neutral.
- Late: red.
- Outside permitted window: red.

Validate contrast in actual UI; candidate HEX values are not permission to skip accessibility checks.

## 5. Central subject-type icon contract

Create/maintain one central mapping (e.g. `TopicVisualConfig`) keyed by the existing real subject type. It returns icon, icon foreground, icon background and optional label color. Never scatter type icons or HEX values across pages.

| Subject type | Icon concept / Material name | Icon color | Soft tile |
|---|---|---|---|
| Follow-up | assignment | #4169A1 | #EAF0F8 |
| Medication | medication | #568B87 | #E5F1EF |
| Note | sticky_note_2 | #6485A6 | #EAF0F5 |
| Reminder | notifications_active | #A77B35 | #F7F0E3 |
| Call | call | #527D9F | #EAF0F5 |
| Event/meeting | event | #4169A1 | #EAF0F8 |
| Idea | lightbulb | #7A8796 | #EDF0F3 |

Prefer the existing icon library and a consistent outline/rounded family (Material Symbols Rounded Outline or nearest existing equivalent). Do not add a dependency without a concrete need. The icon's type color never changes because the subject is overdue or has a danger state; status is a separate indicator.

## 6. Card icon signature and layout

Every subject card uses the same stable layout:
- icon tile is at the uppermost far-left corner of the card;
- information block is on the right;
- overflow/three-dot menu sits below the icon when space allows;
- title starts at the top of the right information column;
- follow-up/consumption information follows below the title.

Icon tile target: 56×56 logical pixels, radius 18, icon 30, medium stroke, 14–16 padding from card edge. Keep the icon's position and dimensions consistent across subject types and screen widths. The tile is softly tinted, never a loud saturated block. It must not collide with text or status labels.

Information is conditional on subject type and availability. Preferred order:
1. subject title;
2. type or primary status;
3. last follow-up / last consumption;
4. planned time;
5. actual time;
6. timing status;
7. elapsed time;
8. overflow actions.

Do not render irrelevant or empty rows merely to fill this order.

Card baseline: light surface white; outline #DFE6ED; radius 16; very subtle shadow; padding 14–16; title #27364B; secondary text #64748B. Dark theme must use dark surfaces, not white cards.

## 7. Home and shared navigation

- Header: brand blue, white text, menu on right, YadNegar title, backup icon on left, rounded corners, restrained effects.
- Search: white/light surface, dark-gray text, search icon, subtle border, mobile-appropriate height.
- Subject section title: navy text, blue count, no heavy filled background.
- Add action: primary blue, white plus, rounded corners, subtle shadow, adequate touch target.
- Preserve the current three bottom destinations: More, Timeline, Subjects. Use a consistent outline icon family; selected item uses blue icon and a soft light-blue background.
- Keep add action in its reserved safe area; it must not obscure cards or content at narrow widths.

## 8. General icon family

Use consistent outline/rounded equivalents for menu, search, add, more_vert, cloud_upload, timeline, calendar_month, medication, schedule, check_circle, warning, error, call, event and sticky_note_2. Avoid random mixing of filled, outline and unrelated visual families. Important icon-only controls require tooltip or semantic accessibility labels.

## 9. Dark theme and accessibility

All cards, type icon tiles, semantic badges, add action, bottom navigation, forms and timeline must adapt to dark surfaces. Color meanings must remain identical in Light and Dark.

Minimum contrast: 4.5:1 normal text; 3:1 large text. Important graphics need sufficient contrast. Never communicate state by color alone. Test small and large widths, Persian RTL, text overflow and rendering.

## 10. Implementation and evidence status at capture

PR #1642 is the implementation vehicle. Candidate SHA: `c64be1e97cf522d04d98bc25acb93ad5eff53ef5`.

Reported exact-SHA workflow results:
- CI run [50844916249](https://github.com/mobinpda-lab/YadNegar/actions/runs/50844916249): SUCCESS; Flutter Analyze clean; 491 tests reported successful.
- UI Evidence run [50844916055](https://github.com/mobinpda-lab/YadNegar/actions/runs/50844916055): SUCCESS; Light, Dark and 320px narrow Home captures generated.
- Android Build run [50844916069](https://github.com/mobinpda-lab/YadNegar/actions/runs/50844916069): IN PROGRESS at capture. Do not call Android build successful until this exact run completes successfully.
- Physical-device install and visual/behavioral acceptance: NOT YET VERIFIED at capture.
- Do not claim release-ready or merge solely from CI/UI evidence.

The CI/UI success applies only to the exact SHA above. New commits require fresh exact-head evidence.

## 11. Required closeout checklist

- [ ] Android Build succeeds on the final exact candidate SHA.
- [ ] Full-app APK is produced and artifact identity/SHA is verified.
- [ ] Install and inspect the real app on a physical Android device.
- [ ] Verify icon placement, card layout, narrow width, Persian RTL and both themes.
- [ ] Verify medication early/on-time/late colors without changing medication behavior.
- [ ] Verify create/edit/follow-up/timeline/medication flows and data persistence remain unchanged.
- [ ] Verify Simple app is unchanged.
- [ ] Capture and link physical-device evidence.
- [ ] Update the next numbered Checkpoint with exact SHA, workflow run IDs, artifacts, changed files, evidence and remaining blockers.
- [ ] Merge only after all required gates and product acceptance are satisfied.

## 12. Continuation rule

On every new conversation or AI handoff:
1. Read this document and `docs/AI_HANDOFF_CURRENT_FA.md` plus `docs/AI_CONTINUATION_STATE.md`.
2. Fresh-audit GitHub: main SHA, PR #1642 state/head/base, checks and artifacts. Historical status is not current status.
3. Continue from the first unresolved checklist item; do not redo completed work or widen visual scope.
4. Preserve the visual-only boundary and all existing product semantics.
5. Record new owner decisions in this file and update the AI handoff documents in the same PR/change lane.
6. Report in simple Persian with evidence; distinguish APPROVED, IMPLEMENTED and VERIFIED.
