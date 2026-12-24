// Auto-fill (Design Lab): whatever chassis is on sale, the tray it lays out must pass the checks. It once put 700 W parts in a 6.5 kW feed.
import { describe, expect, it } from 'vitest';
const mem = new Map<string, string>();
(globalThis as any).localStorage = { getItem: (k: string) => mem.get(k) ?? null, setItem: (k: string, v: string) => void mem.set(k, v), removeItem: (k: string) => void mem.delete(k) };
import { getItem, ITEMS_BY_KIND } from '../data';
import { useGame } from '../store';
import type { Chassis } from '../types';
import { QUERIES } from './queries';

const q = QUERIES as Record<string, (...a: any[]) => any>;
const S = () => useGame.getState() as any;
const at = (year: number) => { S().newGame(1); useGame.setState({ game: { ...S().game, month: Math.round((year - 2020) * 12) } } as any); };

describe('autoFillTray', () => {
  it('fills every chassis on sale, every year, with a tray that validates and keeps running with one supply failed', () => {
    const bad: string[] = [];
    for (let year = 2021; year <= 2030; year++) {
      at(year);
      const offers = q.offersAll!();
      for (const c of ITEMS_BY_KIND('chassis') as Chassis[]) {
        if (!offers[c.id]?.available) continue;
        const unsold = c.slots.some((s) => (s.required ?? 0) > 0 && !q.slotOptions!(c.id, s.kind).some((o: any) => o.available));   // its accelerator is not on sale yet
        const r = q.autoFillTray!(c.id); const d = { id: 'd', name: 'd', chassisId: c.id, parts: r.parts };
        const errs = q.validateTray!(d).issues.filter((i: any) => i.severity === 'error').map((i: any) => i.code);
        expect(r.ok).toBe(errs.length === 0);
        if (unsold) { expect(r.ok).toBe(false); continue; }
        const psu = c.slots.some((s) => s.kind === 'psu') && !q.traySizing!(d).redundantOK;
        if (errs.length || psu) bad.push(`${year} ${c.id}: ${errs.join(',')}${psu ? ' supplies' : ''}`);
      }
    }
    expect(bad).toEqual([]);
  });
  it('the 6.5 kW HGX A100 board does not get parts above its feed', () => {
    at(2026); const r = q.autoFillTray!('nv-hgx-a100-8gy');
    const a = getItem(r.parts.find((p: any) => p.slot === 'accelerator').itemId) as any;
    expect(a.tdpW * 8).toBeLessThan(6500);
  });
  it('an unknown chassis gives nothing', () => { expect(q.autoFillTray!('nope')).toEqual({ parts: [], ok: false }); });
});
