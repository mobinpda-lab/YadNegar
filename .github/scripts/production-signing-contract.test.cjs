'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');

const androidWorkflow = fs.readFileSync('.github/workflows/android-build.yml', 'utf8');
const signingWorkflow = fs.readFileSync('.github/workflows/production-signing.yml', 'utf8');

test('checkpoint-only changes trigger exact-SHA Android proof on push and pull request', () => {
  const count = androidWorkflow.split("'docs/checkpoints/**'").length - 1;
  assert.equal(count, 2, 'both push and pull_request path filters must include Checkpoint changes');
});

test('production signing keeps the exact-current-main SHA guard', () => {
  assert.ok(signingWorkflow.includes("if(sha!==main.data.commit.sha){core.setFailed('Signing proof is stale.');return;}"));
});

test('missing production signing secrets fail visibly instead of producing a green no-op job', () => {
  assert.ok(signingWorkflow.includes("if(!ready) core.setFailed('Production signing blocked: required signing secrets are missing.');"));
  assert.ok(!signingWorkflow.includes("if(!ready) core.notice("));
});

const betaReleaseWorkflow = fs.readFileSync('.github/workflows/test-beta-release.yml', 'utf8');
const androidSmokeScript = fs.readFileSync('.github/scripts/android-smoke-recovery.sh', 'utf8');

test('TEST-BETA release validates the current SQLite-only Android smoke contract', () => {
  const match = betaReleaseWorkflow.match(/for proof in ([^;]+); do/);
  assert.ok(match, 'release workflow must declare its required smoke evidence');
  const required = match[1].trim().split(/\s+/);
  const emitted = [
    'full_release_install=passed',
    'full_release_launch=passed',
    'full_release_recovery=passed',
    'startup=passed',
    'recovery=passed',
    'sqlite_integrity=passed',
    'foreign_key_check=passed',
    'sqlite_schema_version=12',
    'sqlite_tables=passed',
    'sqlite_subject_occurrences=passed',
    'no_json_storage_path=passed',
    'no_json_migration_metadata_table=passed',
  ];
  for (const proof of emitted) {
    assert.ok(required.includes(proof), `release gate must require ${proof}`);
    assert.ok(androidSmokeScript.includes(proof), `Android smoke must emit ${proof}`);
  }
  assert.ok(
    androidSmokeScript.includes('"timeline_checklist_items"') &&
    androidSmokeScript.includes('"timeline_subject_occurrences"'),
    'Android smoke must verify canonical SQLite checklist and occurrence relation tables',
  );
  assert.ok(!required.includes('storage_marker=preserved'));
  assert.ok(!required.includes('staging_cleanup=passed'));
});
