// Helper for tests that keep generated data in the repository (godot/data, godot/tests/*_golden.json).
import { expect } from 'vitest';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';

/**
 * Compare generated content with the committed file. A normal test run never writes into the
 * repository: a stale file fails with instructions. WRITE_GOLDEN=1 rewrites the file instead;
 * review the diff, commit it and say so in the commit message.
 */
export function checkGoldenFile(file: string, generated: string): void {
  const stale = `${file} is stale: run with WRITE_GOLDEN=1, review the diff and commit it`;
  if (process.env.WRITE_GOLDEN) {
    writeFileSync(file, generated);
    expect(readFileSync(file, 'utf8'), stale).toBe(generated);
    return;
  }
  expect(existsSync(file), `${file} is missing: run with WRITE_GOLDEN=1 and commit it`).toBe(true);
  expect(generated, stale).toBe(readFileSync(file, 'utf8'));
}
