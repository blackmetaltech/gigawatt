import { describe, it, expect } from 'vitest';
import { writeFileSync, readFileSync, existsSync, readdirSync } from 'node:fs';
import { useFileStorage } from './headless-shim';
import { writeSlot, readSlot, listSaves } from './persistence';
import { handle } from './protocol';

describe('file-backed saves', () => {
  it('a save survives a restart of the storage layer, and the newest save lists first', () => {
    expect(useFileStorage(`/tmp/gw-save-test-${Date.now()}`)).toBe(true);
    handle({ id: 1, fn: 'init' });
    const g = (handle({ id: 2, fn: 'act', name: 'newGame', args: [3, 'operator'] }) as any).game;
    expect(writeSlot('slot2', g)).toBe(true);
    const month = g.month;
    expect(readSlot('slot2').game?.month).toBe(month);
    expect(listSaves()[0].slot).toBe('slot2');
    writeSlot('auto', g);
    expect(listSaves()[0].slot).toBe('auto');             // most recently written first
  });

  it('the title-screen demo (autosave off) never writes the autosave; real play does', () => {
    expect(useFileStorage(`/tmp/gw-save-test-demo-${Date.now()}`)).toBe(true);
    handle({ id: 1, fn: 'init' });
    handle({ id: 2, fn: 'env', name: 'autosave', args: [false] });
    handle({ id: 3, fn: 'act', name: 'newGame', args: [7, 'operator'] });
    handle({ id: 4, fn: 'env', name: 'autoplay', args: ['operator', 6] });
    expect(listSaves().find((s) => s.slot === 'auto')).toBeUndefined();
    handle({ id: 5, fn: 'env', name: 'autosave', args: [true] });
    handle({ id: 6, fn: 'act', name: 'nextMonth' });
    expect(listSaves().find((s) => s.slot === 'auto')).toBeDefined();
  });
});

// Replaces godot/tests/test_save.gd (removed with the Godot-side simulation). Goes through the sidecar protocol, as the front end does.
describe('save and load round trip through the protocol', () => {
  const act = (name: string, ...args: unknown[]) => handle({ fn: 'act', name, args }) as any;
  const play = (months: number) => (handle({ fn: 'env', name: 'autoplay', args: ['operator', months] }) as any);

  it('save then load restores the state exactly, and both continue identically', () => {
    expect(useFileStorage(`/tmp/gw-save-roundtrip-${Date.now()}`)).toBe(true);
    handle({ fn: 'init' });
    act('newGame', 21, 'operator');
    expect(act('hireStaff', 2).ok).toBe(true);
    expect(act('takeLoan', 250_000).ok).toBe(true);
    expect(play(14).ok).toBe(true);                          // the operator agent buys, builds, signs: a non-trivial state
    const atSave = act('nextMonth').game; act('nextMonth');  // two more months by hand, then save at this point
    expect(atSave.month).toBeGreaterThan(14);
    expect(atSave.racks.length + atSave.orders.length + atSave.halls.length).toBeGreaterThan(0);   // not an empty game
    const saved = JSON.stringify(act('save', 'rt').game);
    expect(act('save', 'rt').ok).toBe(true);

    play(10); const original = JSON.stringify(act('nextMonth').game);   // keep playing the live game
    const loaded = act('load', 'rt');
    expect(loaded.ok).toBe(true);
    expect(JSON.stringify(loaded.game)).toBe(saved);        // load puts back exactly what was saved
    play(10); const resumed = JSON.stringify(act('nextMonth').game);
    expect(resumed).toBe(original);                         // and the future is the same as the original run's
    expect(original).not.toBe(saved);                       // the continuation did change something
  });
});

describe('atomic save files', () => {
  it('keeps the previous version as .bak1, leaves no temp file, and reads the backup when the file is damaged', () => {
    const dir = `/tmp/gw-atomic-${Date.now()}`;
    expect(useFileStorage(dir)).toBe(true);
    localStorage.setItem('k', JSON.stringify({ v: 1 }));
    expect(existsSync(`${dir}/k.json.bak1`)).toBe(false);
    localStorage.setItem('k', JSON.stringify({ v: 2 }));
    expect(JSON.parse(readFileSync(`${dir}/k.json.bak1`, 'utf8')).v).toBe(1);
    expect(readdirSync(dir).filter((n) => n.endsWith('.tmp'))).toEqual([]);
    writeFileSync(`${dir}/k.json`, '{"v":');                       // a torn write from an older version
    expect(JSON.parse(localStorage.getItem('k')!).v).toBe(1);      // falls back to the backup
    localStorage.removeItem('k');
    expect(localStorage.getItem('k')).toBeNull();                   // a removed save stays removed
  });
});
