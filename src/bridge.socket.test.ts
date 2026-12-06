// Exercises the real sidecar over its loopback socket (the mode Android and iOS use).
// Runs the committed godot/sidecar/bridge.mjs, which the sync check keeps equal to src/bridge.ts.
declare const setTimeout: (cb: (...a: any[]) => void, ms: number) => unknown;
import { describe, it, expect } from 'vitest';
import { spawn } from 'node:child_process';
import { createConnection, createServer } from 'node:net';

const freePort = () => new Promise<number>((res) => {
  const s = createServer(); s.listen(0, '127.0.0.1', () => { const p = (s.address() as any).port; s.close(() => res(p)); });
});
const connect = (port: number) => new Promise<any>((res, rej) => { const c = createConnection(port, '127.0.0.1'); c.once('connect', () => res(c)); c.once('error', rej); });
const ask = (c: any, req: object) => new Promise<any>((res, rej) => {
  let buf = '';
  c.on('data', (d: any) => { buf += d; if (buf.includes('\n')) res(JSON.parse(buf)); });
  c.once('error', rej); c.write(JSON.stringify(req) + '\n');
});

describe('sidecar socket mode', () => {
  it('survives a client that resets the connection and answers the next client', async () => {
    const port = await freePort();
    const child = spawn(process.execPath, ['godot/sidecar/bridge.mjs', '--port', String(port)], { stdio: ['ignore', 'ignore', 'pipe'] });
    let exited = false; child.on('exit', () => { exited = true; });
    try {
      for (let i = 0; i < 100 && !exited; i++) { // wait for "listening"
        try { (await connect(port)).destroy(); break; } catch { await new Promise((r) => setTimeout(r, 50)); }
      }
      const bad = await connect(port);
      bad.write(JSON.stringify({ fn: 'ping' }) + '\n');
      bad.resetAndDestroy();                       // RST while the server is answering
      await new Promise((r) => setTimeout(r, 300));
      expect(exited).toBe(false);
      const good = await connect(port);
      expect((await ask(good, { fn: 'ping' })).ok).toBe(true);
      good.destroy();
    } finally { child.kill(); }
  }, 20000);
});
