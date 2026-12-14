// QuickJS has no Intl: a minimal en-US Number#toLocaleString (grouping, at most 3 decimals) is the only polyfill the engine needs.
if (typeof Intl === 'undefined') {
  (Number.prototype as any).toLocaleString = function (this: number) {
    const x = Number(this); if (!isFinite(x)) return String(x);
    const [i, f = ''] = Math.abs(x).toFixed(3).replace(/0+$/, '').split('.');
    return (x < 0 ? '-' : '') + i.replace(/\B(?=(\d{3})+(?!\d))/g, ',') + (f ? '.' + f : '');
  };
}
const mem = new Map<string, string>();
(globalThis as any).localStorage = { getItem: (k: string) => mem.get(k) ?? null, setItem: (k: string, v: string) => void mem.set(k, v), removeItem: (k: string) => void mem.delete(k) };
import { handle } from '../../src/engine/protocol';
(globalThis as any).gw_handle = (line: string): string => JSON.stringify(handle(JSON.parse(line)));
