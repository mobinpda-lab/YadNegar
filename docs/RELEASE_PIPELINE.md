# YadNegar — Canonical Release Pipeline

> Latest execution checkpoint: [Checkpoint 122 — 2026-12-16](checkpoints/CHECKPOINT_122_2026-12-16.md). Candidate `fcbf2d77d9d7007a9a35cb378a641389ee63ab14` has exact-SHA CI/UI/Android terminal SUCCESS; 20 commits to the pre-final-checkpoint audited HEAD `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79` were documentation-only; subsequent checkpoint reconciliation commits are documentation-only as well. Main CI push succeeded (#48962603658) but orchestrator requires workflow_dispatch; exact-main Android proof is missing. Private debug beta and public production release are separate gates. PR #339 remains held.
Version: 1.0 | Date: 2026-12-06
This is the only release pipeline. No alternate release branch or independent controller may bypass it.

## Pipeline
`canonical-development`
→ one official PR to `main`
→ exact-head Quality Gate
→ exact-head UI Evidence (when UI changes)
→ exact-head Android Build
→ candidate artifact + checksum/provenance
→ emulator/recovery validation
→ physical-device acceptance
→ live PR/base/mergeability check
→ expected-head merge (one at a time)
→ post-main exact-SHA CI + Android proof
→ production signing (Owner-managed GitHub Secrets)
→ immutable GitHub Release + manifest
→ monitoring / rollback readiness

## Gate definitions
1. **Source gate:** canonical branch only; clean scope; no duplicate implementation; source SHA recorded.
2. **Quality gate:** formatter, analyzer, full Flutter tests, migration and backup/restore tests, dependency/security checks.
3. **UI gate:** relevant widget/integration tests and screenshot evidence, exact candidate SHA.
4. **Android gate:** debug/release-candidate build as defined by workflow, install/start smoke, storage and recovery tests, exact candidate SHA.
5. **Device gate:** real Android device verifies persistence, reminders/notifications after restart, restore, permissions, RTL, dates and critical flows. Emulator-only evidence cannot replace this.
6. **Integration gate:** PR base is current main, no behind commits, mergeability is live, all required checks are green, exact head locked with expected_head_sha.
7. **Post-main gate:** CI and Android validation on the exact new main SHA.
8. **Signing gate:** production signing configured by Owner in GitHub Secrets. Never place signing material in source, issue, PR, or chat.
9. **Release gate:** manifest contains version, application ID, source SHA, artifact checksum and byte size; immutable release assets are verified.
10. **Recovery gate:** monitoring, incident deduplication and rollback procedure have executable evidence.

## Fail-closed rules
- Any missing, stale, failed, skipped-required or running gate blocks promotion.
- A changed SHA restarts exact-head validation.
- Never silently substitute a debug-signed APK for a production-signed artifact.
- No release tag or GitHub Release before Owner/security authorization and all required gates.
- Do not state “released” until GitHub Release and asset provenance are verified.
- Keep merge serial; never merge two PRs simultaneously.

## Current blockers
- Production signing: Issue #185.
- Required status-check enforcement: Issue #19.
- Real-device reminder/restart/restore acceptance: Issues #224 and device gate.
- Release controller/production worker maturity and rollback evidence must be verified, not assumed.


## Exact candidate evidence — 2026-12-07
- Source/test SHA: `344fae412d8ed1ae855edb0b99b238d619990003`.
- Quality run `47771094934`: PASS — dependency/security scan, Analyze (no issues), full Flutter tests (260 passed).
- UI Evidence run `47771094927`: PASS.
- Android Build run `47771094980`: PASS — debug APK and release-mode candidate APK built and verified; release candidate artifact ID `16038317169`; APK SHA-256 `7f40bb7edc08604adfed0847f1cf9aa4f0dc0301805b262161582e93c5b4ea13`.
- Android emulator smoke/recovery job `146469984031`: startup and recovery passed; storage marker preserved; staging cleanup passed.
- The release-approval artifact is BLOCKED: `production_signing=blocked`, `blocker=debug-key-release-mode-not-production-signed`, `approval_state=blocked-production-signing`. Successful workflow/job completion means the gate packaged its evidence, not that it authorized production publication.
- No tag, GitHub Release, store publication, signing mutation or repository ref mutation occurred. Proposed version is `0.1.0+1` / tag `v0.1.0` only. No verified previous production release exists as rollback target.

## Remaining hard blockers
- Real-device acceptance for reminders/notifications, restart, restore, permissions, RTL and critical daily flows.
- Owner-managed production signing configuration in GitHub Secrets (Issue #185); never request secret values in chat.
- Main branch required-check/ruleset enforcement (Issue #19); platform API access was not available to verify or mutate rulesets in this run.
- Full ancestry/content audit and safe archival/deletion of 217 noncanonical branch refs. No branch-delete operation is exposed by the connected GitHub tools.
- Complete full-app UI acceptance and open product decisions, including calendar-eligible canonical type mapping.

## Exact candidate evidence — 2026-12-07 09:06 UTC
- Source/test SHA: 3a6ecaee54a629005d604ae6fa18aa97d28161ce.
- Quality 47785032552: PASS — 264 Flutter tests; Analyze clean; dependency/security scan PASS.
- UI Evidence 47785032380: PASS.
- Android Build 47785032512: PASS; debug APK and release-mode candidate built and verified.
- Emulator smoke/recovery 146516628865: PASS; startup, storage recovery and marker preservation verified.
- Release-readiness 146517663685, release-draft 146517737770, release-approval 146517806296: evidence packaging jobs completed. Approval content remains production_signing=blocked, blocker=debug-key-release-mode-not-production-signed, approval_state=blocked-production-signing.
- Release candidate artifact ID 16044022466; version 0.1.0+1; application ID com.mobinpda.lab.yadnegar; APK size 57,190,911 bytes; SHA-256 dafc9386cb786b4315bcd5ee298ffcc88ef868a8d778c9d4a04f9199e3413f9d.
- Proposed tag v0.1.0 is available but NOT created. No GitHub Release, store publication, signing mutation, or ref mutation. Rollback state remains pre-release/no mutation; no verified previous production artifact exists as rollback target.
- This exact candidate does not satisfy physical-device acceptance, production signing, ruleset enforcement, full-app UI acceptance or Owner approval.


## Live release gate — 2026-12-07 09:33 UTC
- Candidate source/test SHA: `911f6d2e41a6fad1d1e53e18fc62d7593eabae1d`.
- Quality #47790619107 PASS (264 tests, Analyze clean, dependency/security scan PASS); UI Evidence #47790619140 PASS.
- Android Build #47790619282 remains IN PROGRESS at debug APK build. No artifact or emulator-smoke result is yet accepted for this SHA.
- Main-protection ruleset is active for main but only enforces pull request, deletion block and non-fast-forward block; required CI status checks are not enforced (Issue #19).
- Production signing remains BLOCKED pending Owner-managed signing secrets (Issue #185). Never substitute debug signing or request secret material in chat.
- Physical-device acceptance, A-26 full-app UI acceptance, branch/ref retirement, Issue #292 Task-type mapping and explicit Owner acceptance remain outstanding.
- No merge, tag, GitHub Release, signing or publication performed. PR #339 remains Draft/open/unmerged.


## 2026-12-07 candidate update — 3c583ca8df676f1cb1c1bf731b5f5d2368967e09
- UI Evidence #47792099133 PASS.
- CI #47792099151 remains in progress (Analyze PASS; tests running).
- Android Build #47792099139 remains in progress at debug APK build.
- No release authorization. PR #339 remains Draft/open/unmerged. Physical device, production signing, full-app UI acceptance, branch retirement, required status-check enforcement and Owner acceptance remain gates.


## Regression correction checkpoint — 2026-12-07
- UI source candidate 3c583: UI Evidence PASS, Analyze PASS, 263 tests PASS / 1 FAIL due stable follow-up row key ancestor contract. No release approval.
- Corrective commit 08f1db5 restores the ancestor key; full suite and Android evidence must be rerun on corrected source.
- PR #339 remains Draft/open/unmerged. All device, signing, branch-retirement, required-check and Owner-acceptance gates remain.

## Exact candidate gate — 2026-12-07 09:51 UTC

- Source/test SHA: `08f1db5090cf9824b10009aac1ddab0cf2f9c097`.
- Quality `47792605260`: PASS (264 tests, Analyze clean, dependency/security scan PASS).
- UI Evidence `47792605354`: PASS.
- Android Build `47792605374`: PASS; debug APK artifact `16046983648`, release-mode candidate artifact `16047746867`; candidate APK SHA-256 `3791ce13425b265ae3f7d2e019037eee2800db0f79a4ad59e8b66b40575ca9ee`.
- Emulator smoke/recovery job `146542351342`: startup/recovery PASS; storage marker preserved; staging cleanup PASS.
- Approval artifact `16048905637`: `approval_state=blocked-production-signing`; `production_signing=blocked`; debug-key release-mode artifact is not production-signed; `mutation_performed=none`.
- This validates the tested source/test SHA only. The current branch HEAD `b66e7c4...` is a documentation-only child, confirmed by GitHub commit metadata. PR #339 remains Draft/open/unmerged. No tag or GitHub Release was created.
- Physical-device acceptance, production signing (Issue #185), required-check enforcement (Issue #19), full-app UI acceptance, safe branch retirement and Owner acceptance remain hard blockers.


## Exact candidate evidence update — 2026-12-16 — SHA `fcbf2d77d9d7007a9a35cb378a641389ee63ab14`

- CI #49812315620: SUCCESS; Full Flutter suite 443 tests passed; Simple Quality SUCCESS.
- UI Evidence #49812315693: SUCCESS.
- Android Build #49812315794:
  - android-build #153473164767 SUCCESS: Full/Simple Debug APKs, launcher metadata checks, both release candidates and candidate manifest.
  - simple-apk #153480805074 SUCCESS: standalone Simple candidate packaging.
  - android-smoke-recovery #153480805262 SUCCESS: Full startup/recovery, storage marker preserved, Simple install/launch, persistence and data isolation assertions passed.
  - release-readiness #153483846244 QUEUED at this update; do not mark entire Android workflow terminal until it completes.
- Artifacts: debug #17008120450; Full/Simple release candidates #17009150547; Simple candidate #17008535669; smoke result #17009352178; smoke evidence #17009566896. Checksums and exact sizes are recorded in Checkpoint 118.
- Candidate artifacts are not production-signed by this evidence. Physical-device, production signing (#185), ruleset required checks (#19), encrypted backup/restore, owner UX/accessibility, personal beta and DEF-014 remain gates. PR #339 stays Draft/open/held; no tag/release/publication.


## Live gate reconciliation — Checkpoint 122 — 2026-12-16

- Exact candidate CI/UI/Android evidence remains valid for application code because the 20 commits to current canonical HEAD are docs-only.
- Main CI push #48962603658 is green on exact main SHA, but the current orchestrator selector accepts workflow_dispatch only; exact-main Android Build is absent. An authorized dispatch is required.
- PR #339 is one commit behind main, draft, open and held. Branch protection reports disabled.
- Private personal beta: follow Issue #1448; debug APK is allowed, but physical-device, encrypted backup/restore, UX/accessibility and seven-day use acceptance remain required.
- Public production release: production signing #185, post-main exact-SHA proofs, governance #19, DEF-014, rollback and owner authorization remain hard gates.


Checkpoint 122 final audit correction: pre-final-checkpoint HEAD was `9f0fa9a7d90ea6787f527d832e3aec4e238a6a79`; all 20 commits since the exact application candidate are documentation-only. The final Checkpoint 122 commit is the canonical branch tip. Main remains one workflow-only commit ahead; do not merge until the base and exact-main gates are reconciled.
