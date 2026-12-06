import { it } from 'vitest';
import { mulberry32 } from './sim/rng';
import { checkGoldenFile } from './goldenFile';

it('rng golden vectors are unchanged (regenerate with WRITE_GOLDEN=1)', () => {
  const out: Record<string, number[]> = {};
  for (const s of [0, 1, 42, 99999, 4294967295]) { const r = mulberry32(s); out[s] = Array.from({ length: 50 }, () => r()); }
  checkGoldenFile('godot/tests/rng_golden.json', JSON.stringify(out));
});
