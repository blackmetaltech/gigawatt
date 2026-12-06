#!/usr/bin/env bash
# The game runs the committed godot/sidecar/bridge.mjs, so it must be a fresh build of src/.
# Local check (tests run locally; CI minutes are for release builds): fails if the committed file is stale.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd); cd "$root"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
./node_modules/.bin/vite build -c vite.bridge.config.ts --outDir "$tmp" --emptyOutDir >/dev/null
if cmp -s "$tmp/bridge.mjs" godot/sidecar/bridge.mjs; then
  echo "sidecar ok: godot/sidecar/bridge.mjs matches a fresh build of src/"
else
  echo "sidecar STALE: godot/sidecar/bridge.mjs differs from a fresh build; run 'pnpm run bridge' and commit the result" >&2
  exit 1
fi
