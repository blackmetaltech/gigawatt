import { defineConfig } from 'vite';
// pnpm exec vite build -c tools/ios-qjs-spike/vite.config.ts  ->  tools/ios-qjs-spike/out/engine.qjs.js (ES2020 IIFE, no node: imports)
export default defineConfig({ logLevel: 'warn', build: { outDir: 'tools/ios-qjs-spike/out', emptyOutDir: true, target: 'es2020', minify: false, lib: { entry: 'tools/ios-qjs-spike/entry.ts', formats: ['iife'], name: 'GW', fileName: () => 'engine.qjs.js' } } });
