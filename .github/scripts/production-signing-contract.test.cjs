'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');

const androidWorkflow = fs.readFileSync('.github/workflows/android-build.yml', 'utf8');
const signingWorkflow = fs.readFileSync('.github/workflows/production-signing.yml', 'utf8');

test('checkpoint-only changes trigger exact-SHA Android proof on push and pull request', () => {
  const matches = androidWorkflow.match(/'docs\\/checkpoints\\/\\*\\*'/g) || [];
  assert.equal(matches.length, 2, 'both push and pull_request path filters must include Checkpoint changes');
});

test('production signing keeps the exact-current-main SHA guard', () => {
  assert.match(signingWorkflow, /if\\(sha!==main\\.data\\.commit\\.sha\\)\\{core\\.setFailed\\('Signing proof is stale\\.'\\);return;\\}/);
});

test('missing production signing secrets fail visibly instead of producing a green no-op job', () => {
  assert.match(signingWorkflow, /if\\(!ready\\)\\s*core\\.setFailed\\('Production signing blocked: required signing secrets are missing\\.'\\);/);
  assert.doesNotMatch(signingWorkflow, /if\\(!ready\\)\\s*core\\.notice\\(/);
});
