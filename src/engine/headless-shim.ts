// Import this FIRST in headless entry points: gives the engine an in-memory localStorage.
// The Godot sidecar then calls useFileStorage(dir) so saves survive quitting the game.
import { mkdirSync, readFileSync, openSync, writeSync, fsyncSync, closeSync, copyFileSync, renameSync, unlinkSync, existsSync } from 'node:fs';
import { join } from 'node:path';

const mem = new Map<string, string>();
(globalThis as any).localStorage = { getItem: (k: string) => mem.get(k) ?? null, setItem: (k: string, v: string) => void mem.set(k, v), removeItem: (k: string) => void mem.delete(k) };

/** Write `data` to `f` so a crash or power cut leaves either the old file or the new one: temp file, fsync, the old file kept as
 *  `f.bak1` (the name the BLACKMETAL kit's healing looks for), rename over. */
export function atomicWrite(f: string, data: string): void {
  const tmp = f + '.tmp';
  const fd = openSync(tmp, 'w');
  try { writeSync(fd, data); fsyncSync(fd); } finally { closeSync(fd); }
  if (existsSync(f)) { try { copyFileSync(f, f + '.bak1'); } catch { /* a missing backup must not stop the save */ } }
  renameSync(tmp, f);
}

const readable = (f: string): string | null => {
  try { if (!existsSync(f)) return null; const t = readFileSync(f, 'utf8'); JSON.parse(t); return t; } catch { return null; }
};

/** Back localStorage with one file per key under `dir` (atomic write: temp file, fsync, one backup, rename; a damaged file reads as its backup). */
export function useFileStorage(dir: string): boolean {
  try { mkdirSync(dir, { recursive: true }); } catch { return false; }
  const file = (k: string) => join(dir, encodeURIComponent(k) + '.json');
  (globalThis as any).localStorage = {
    getItem: (k: string) => { const f = file(k); return readable(f) ?? readable(f + '.bak1'); },
    setItem: (k: string, v: string) => atomicWrite(file(k), v),
    removeItem: (k: string) => { for (const f of [file(k), file(k) + '.bak1']) { try { unlinkSync(f); } catch { /* already gone */ } } },
  };
  return true;
}
