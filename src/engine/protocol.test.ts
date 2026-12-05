import { describe, it, expect } from 'vitest';
import { handle, ACTIONS } from './protocol';
import { QUERIES } from './queries';
import { PIPELINE } from '../sim/tick';
import { DOMAINS } from './actions';

describe('engine protocol', () => {
  it('exposes every domain action and no internals', () => {
    expect(ACTIONS).toContain('buyTemplate'); expect(ACTIONS).toContain('expandHall'); expect(ACTIONS).toContain('nextMonth');
    expect(ACTIONS).not.toContain('patchProject'); expect(ACTIONS).not.toContain('game');
    expect(Object.keys(DOMAINS).length).toBeGreaterThanOrEqual(9);
  });
  it('answers init/act/q/unknown', () => {
    expect(handle({ id: 1, fn: 'init' }).ok).toBe(true);
    handle({ fn: 'act', name: 'newGame', args: [5, 'operator'] });
    const r = handle({ id: 2, fn: 'act', name: 'nextMonth' }); expect(r.ok).toBe(true); expect((r.game as any).month).toBe(12);
    expect(handle({ fn: 'q', name: 'pnl' }).ok).toBe(true);
    expect(handle({ fn: 'q', name: 'nope' }).ok).toBe(false);
    expect(handle({ fn: 'act', name: 'patchProject' }).ok).toBe(false);
  });
  it('answers malformed requests with an error instead of throwing (one bad line must not kill the sidecar)', () => {
    for (const bad of [null, undefined, [], 'x', 5, true]) {
      expect(() => handle(bad as any)).not.toThrow();
      expect(handle(bad as any).ok).toBe(false);
      expect(handle(bad as any).error).toContain('bad request');
    }
    expect(handle(null as any).id).toBeUndefined();
    expect(handle({ id: 7 } as any).id).toBe(7);
    expect(handle({ fn: 5 } as any).error).toContain('bad request');
    // the engine keeps serving after the bad line
    expect(handle({ fn: 'ping' }).ok).toBe(true);
  });
  it('refuses args that are not an array instead of spreading them character by character', () => {
    handle({ fn: 'act', name: 'newGame', args: [5, 'operator'] });
    const r = handle({ fn: 'act', name: 'nextMonth', args: 'ab' as any });
    expect(r.ok).toBe(false); expect(r.error).toContain('bad request');
    expect((handle({ fn: 'q', name: 'pnl', args: 7 as any }) as any).ok).toBe(false);
    expect((handle({ fn: 'env', name: 'obs', args: {} as any }) as any).ok).toBe(false);
    expect(handle({ fn: 'act', name: 'nextMonth' }).ok).toBe(true);
  });
  it('has queries and a tick pipeline with unique system ids', () => {
    expect(Object.keys(QUERIES).length).toBeGreaterThan(40);
    const ids = PIPELINE.map((s) => s.id); expect(new Set(ids).size).toBe(ids.length);
  });
});
