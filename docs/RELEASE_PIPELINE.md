# YadNegar — Canonical Release Pipeline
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
