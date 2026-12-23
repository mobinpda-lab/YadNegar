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
