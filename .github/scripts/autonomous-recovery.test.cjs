'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { recover, MAX_ATTEMPTS } = require('./autonomous-recovery.cjs');

function harness({ latest = {}, event = {}, requestError, issues = [] } = {}) {
  const calls = { getRun: [], requests: [], comments: [], created: [], notices: [], infos: [], warnings: [] };
  const run = {
    id: 77,
    name: 'YadNegar Android Build',
    conclusion: 'failure',
    run_attempt: 1,
    head_sha: 'event-sha',
    html_url: 'https://example.test/event-run',
    ...event,
  };
  const latestRun = {
    id: run.id,
    name: run.name,
    status: 'completed',
    conclusion: 'failure',
    run_attempt: 1,
    head_sha: 'latest-sha',
    html_url: 'https://example.test/latest-run',
    ...latest,
  };
  const github = {
    rest: {
      actions: { getWorkflowRun: async (args) => { calls.getRun.push(args); return { data: latestRun }; } },
      issues: {
        listForRepo: async () => ({ data: issues }),
        createComment: async (args) => { calls.comments.push(args); },
        create: async (args) => { calls.created.push(args); return { data: { number: 901 } }; },
      },
    },
    request: async (...args) => {
      calls.requests.push(args);
      if (requestError) throw requestError;
      return {};
    },
    paginate: async (method, args) => method(args).then(result => result.data),
  };
  const core = {
    notice: (message) => calls.notices.push(message),
    info: (message) => calls.infos.push(message),
    warning: (message) => calls.warnings.push(message),
  };
  const context = {
    repo: { owner: 'mobinpda-lab', repo: 'YadNegar' },
    payload: { workflow_run: run },
    serverUrl: 'https://github.com',
  };
  return { calls, github, core, context };
}

test('retry budget remains bounded at three attempts', () => {
  assert.equal(MAX_ATTEMPTS, 3);
});

test('rejects a missing workflow_run payload', async () => {
  const h = harness();
  h.context.payload = {};
  await assert.rejects(recover(h), /payload is missing/);
  assert.equal(h.calls.requests.length, 0);
});

test('ignores workflows outside the allowlist', async () => {
  const h = harness({ event: { name: 'Untrusted workflow' } });
  assert.deepEqual(await recover(h), { action: 'ignored-workflow' });
  assert.equal(h.calls.getRun.length, 0);
});

test('does not retry while a newer attempt is active', async () => {
  const h = harness({ latest: { status: 'in_progress', run_attempt: 2 } });
  assert.deepEqual(await recover(h), { action: 'active-attempt', attempt: 2 });
  assert.equal(h.calls.requests.length, 0);
});

test('uses the latest conclusion instead of stale failed event data', async () => {
  const h = harness({ latest: { conclusion: 'success', run_attempt: 2 } });
  assert.deepEqual(await recover(h), { action: 'latest-attempt-not-failed' });
  assert.equal(h.calls.requests.length, 0);
});

test('requests one retry using latest attempt and run identity', async () => {
  const h = harness({ latest: { run_attempt: 2, head_sha: 'fresh-sha' } });
  assert.deepEqual(await recover(h), { action: 'retry-requested', attempt: 3 });
  assert.equal(h.calls.requests.length, 1);
  assert.deepEqual(h.calls.requests[0][1], {
    owner: 'mobinpda-lab', repo: 'YadNegar', run_id: 77,
  });
  assert.ok(h.calls.notices[0].includes('fresh-sha'));
});

for (const status of [403, 409]) {
  test(`treats ${status} already-running responses as idempotent no-ops`, async () => {
    const h = harness({
      requestError: Object.assign(new Error('This workflow is already running'), { status }),
    });
    assert.deepEqual(await recover(h), { action: 'retry-already-active' });
    assert.equal(h.calls.requests.length, 1);
  });
}

test('does not swallow unrelated permission or API errors', async () => {
  const h = harness({
    requestError: Object.assign(new Error('Resource not accessible by integration'), { status: 403 }),
  });
  await assert.rejects(recover(h), /Resource not accessible/);
});

test('updates an existing escalation instead of creating a duplicate', async () => {
  const h = harness({
    latest: { run_attempt: 3 },
    issues: [{ number: 42, body: '<!-- AUTONOMOUS-RECOVERY:YadNegar Android Build:latest-sha -->' }],
  });
  assert.deepEqual(await recover(h), { action: 'escalation-updated', issue: 42 });
  assert.equal(h.calls.comments.length, 1);
  assert.equal(h.calls.created.length, 0);
});

test('creates one escalation after the retry budget is exhausted', async () => {
  const h = harness({ latest: { run_attempt: 3 } });
  assert.deepEqual(await recover(h), { action: 'escalation-created', issue: 901 });
  assert.equal(h.calls.created.length, 1);
  assert.ok(h.calls.created[0].body.includes('Final conclusion: **failure**'));
});
