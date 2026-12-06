import { describe, it, expect } from 'vitest';
import { existsSync, unlinkSync, writeFileSync, readFileSync } from 'node:fs';
import { checkGoldenFile } from './goldenFile';

const FILE = 'node_modules/.golden-helper-test.json';
const cleanup = () => { if (existsSync(FILE)) unlinkSync(FILE); };

describe('checkGoldenFile', () => {
  const saved = process.env.WRITE_GOLDEN;
  const restore = () => { if (saved === undefined) delete (process.env as any).WRITE_GOLDEN; else process.env.WRITE_GOLDEN = saved; cleanup(); };

  it('writes only when WRITE_GOLDEN is exactly 1', () => {
    try {
      for (const off of ['0', 'false', '', 'no']) {
        cleanup(); process.env.WRITE_GOLDEN = off;
        expect(() => checkGoldenFile(FILE, 'x'), `WRITE_GOLDEN=${off}`).toThrow();
        expect(existsSync(FILE), `WRITE_GOLDEN=${off} must not write`).toBe(false);
      }
      process.env.WRITE_GOLDEN = '1';
      checkGoldenFile(FILE, 'x');
      expect(readFileSync(FILE, 'utf8')).toBe('x');
    } finally { restore(); }
  });
  it('fails on a stale file and passes on a matching one without writing', () => {
    try {
      delete (process.env as any).WRITE_GOLDEN; writeFileSync(FILE, 'old');
      expect(() => checkGoldenFile(FILE, 'new')).toThrow();
      expect(readFileSync(FILE, 'utf8')).toBe('old');
      checkGoldenFile(FILE, 'old');
    } finally { restore(); }
  });
});
