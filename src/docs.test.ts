// The player-facing and agent-facing docs must not drift from what the engine serves.
import { readFileSync } from 'node:fs';
import { it, expect } from 'vitest';
import { TEMPLATES } from './data/templates';
import { SCENARIOS } from './env/scenarios';
import { ACTIONS } from './engine/protocol';

const README = readFileSync('README.md', 'utf8');
const AGENT_ENV = readFileSync('docs/AGENT_ENV.md', 'utf8');

it('README states how many system templates and integrators the engine serves', () => {
  const integrators = new Set(TEMPLATES.map((t) => t.integrator)).size;
  const claim = README.match(/(\d+) ready-to-order system templates from (\d+) integrators/);
  expect(claim, 'README no longer states the template count in the form this test reads').not.toBeNull();
  expect(Number(claim![1])).toBe(TEMPLATES.length);
  expect(Number(claim![2])).toBe(integrators);
});

it('AGENT_ENV.md lists every scenario and the number of actions', () => {
  for (const s of SCENARIOS) expect(AGENT_ENV, `scenario ${s.id} is not documented`).toContain('`' + s.id + '`');
  const claim = AGENT_ENV.match(/(\d+) player actions/);
  expect(claim, 'AGENT_ENV.md no longer states the number of actions').not.toBeNull();
  expect(Number(claim![1])).toBe(ACTIONS.length);
});
