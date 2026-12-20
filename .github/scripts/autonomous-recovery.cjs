'use strict';

const RECOVERABLE_WORKFLOWS = new Set([
  'YadNegar CI',
  'YadNegar UI Evidence',
  'YadNegar Android Build',
]);

const MAX_ATTEMPTS = 3;

async function recover({ github, context, core }) {
  const { owner, repo } = context.repo;
  const eventRun = context.payload && context.payload.workflow_run;

  if (!eventRun || !eventRun.id) {
    throw new Error('workflow_run payload is missing');
  }

  if (!RECOVERABLE_WORKFLOWS.has(eventRun.name)) {
    core.warning(`run ${eventRun.id}: workflow ${eventRun.name} is not recoverable here`);
    return { action: 'ignored-workflow' };
  }

  // The event can be stale when a manual or automated retry has already started.
  const response = await github.rest.actions.getWorkflowRun({
    owner,
    repo,
    run_id: eventRun.id,
  });
  const latestRun = response.data;

  if (latestRun.status !== 'completed') {
    core.notice(
      `run ${eventRun.id}: latest attempt ${latestRun.run_attempt} is ${latestRun.status}; ` +
      'another attempt is active, so no duplicate retry is needed',
    );
    return { action: 'active-attempt', attempt: latestRun.run_attempt };
  }

  if (!['failure', 'timed_out'].includes(latestRun.conclusion)) {
    core.info(
      `run ${eventRun.id}: latest conclusion=${latestRun.conclusion}; no recovery action`,
    );
    return { action: 'latest-attempt-not-failed' };
  }

  const attempt = Number(latestRun.run_attempt || eventRun.run_attempt || 1);
  const sourceSha = latestRun.head_sha || eventRun.head_sha || 'unknown';
  const runUrl = latestRun.html_url ||
    eventRun.html_url ||
    `${context.serverUrl}/${owner}/${repo}/actions/runs/${eventRun.id}`;

  if (attempt < MAX_ATTEMPTS) {
    core.notice(
      `run ${eventRun.id}: ${eventRun.name} failed on ${sourceSha}; retrying failed jobs ` +
      `attempt ${attempt + 1}/${MAX_ATTEMPTS}`,
    );
    try {
      await github.request(
        'POST /repos/{owner}/{repo}/actions/runs/{run_id}/rerun-failed-jobs',
        { owner, repo, run_id: eventRun.id },
      );
      return { action: 'retry-requested', attempt: attempt + 1 };
    } catch (error) {
      const status = error.status || (error.response && error.response.status);
      const message = error.message ||
        (error.response && error.response.data && error.response.data.message) || '';
      if (
        (status === 403 || status === 409) &&
        /already running|in progress/i.test(message)
      ) {
        core.notice(
          `run ${eventRun.id}: GitHub reports an attempt is already active; ` +
          'duplicate retry request treated as an idempotent no-op',
        );
        return { action: 'retry-already-active' };
      }
      throw error;
    }
  }

  const marker = `AUTONOMOUS-RECOVERY:${eventRun.name}:${sourceSha}`;
  const title = `Recovery escalation: ${eventRun.name} @ ${sourceSha.slice(0, 12)}`;
  const body = [
    `<!-- ${marker} -->`,
    '## Autonomous Recovery Escalation',
    '',
    `- Workflow: **${eventRun.name}**`,
    `- Source SHA: \`${sourceSha}\``,
    `- Run: ${runUrl}`,
    `- Attempts exhausted: **${MAX_ATTEMPTS}**`,
    `- Final conclusion: **${latestRun.conclusion}**`,
    '',
    'The recovery controller stopped automatically after the bounded retry limit.',
    'No merge, release, or gate bypass was performed.',
    '',
    'Next action: classify root cause and create a scoped fix task/PR. For security,',
    'credential, destructive migration, or ambiguous product failures, keep this issue',
    'in human escalation until an explicit safe decision exists.',
  ].join('\\n');

  const existing = await github.paginate(github.rest.issues.listForRepo, {
    owner,
    repo,
    state: 'open',
    per_page: 100,
  });
  const issue = existing.find((item) =>
    !item.pull_request && typeof item.body === 'string' && item.body.includes(marker)
  );

  if (issue) {
    await github.rest.issues.createComment({
      owner,
      repo,
      issue_number: issue.number,
      body: [
        `Recovery re-confirmed for ${eventRun.name}.`,
        `Run: ${runUrl}`,
        `SHA: \`${sourceSha}\``,
        `Attempts exhausted: ${MAX_ATTEMPTS}`,
      ].join('\\n'),
    });
    core.notice(`#${issue.number}: existing escalation updated`);
    return { action: 'escalation-updated', issue: issue.number };
  }

  const created = await github.rest.issues.create({
    owner,
    repo,
    title,
    body,
    labels: ['orchestrator:manual'],
  });
  core.notice(`#${created.data.number}: recovery escalation created`);
  return { action: 'escalation-created', issue: created.data.number };
}

module.exports = { recover, MAX_ATTEMPTS };
