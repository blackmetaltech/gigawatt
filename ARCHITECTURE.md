# GIGAWATT architecture

```
 Godot (godot/)  ──JSON lines──▶  sidecar (src/bridge.ts, stdio only)
 UI, 3D hall, input                  └─ src/engine/protocol.ts   handle(req) → res   (transport-agnostic)
                                          ├─ engine/actions/<domain>.ts   player actions (mutate a cloned GameState, commit if ok)
                                          ├─ engine/queries/<domain>.ts   read-only questions the UI asks
                                          ├─ engine/{state,pricing,selectors,persistence}.ts
                                          └─ sim/tick.ts → sim/systems/*  the monthly pipeline
 Rules: src/sim/*  (validate, network, perf, market, economy, power, events, failures, resilience, internet) — pure functions
 Data:  src/data/* (catalogs)   Types: src/types.ts   Agents/RL: src/env/*
```

## Where does a change go?

| I want to… | Touch |
|---|---|
| add a player action | new function in `engine/actions/<domain>.ts` (or a new domain file + one line in `actions/index.ts`). It is automatically exposed to Godot and the agent env. Then model it in `engine/interactions.ts` (preconditions, effects, lifecycle edges, UI bindings) and update `docs/INTERACTIONS.md`; `pnpm run test:interactions` fails until you do. The same applies to a new UI control that calls `b.act(...)`. |
| add a UI question | `engine/queries/<domain>.ts`; names are unique-checked at load. |
| add a **dynamic** (obsolescence, competitors, maintenance, staff…) | new `System` in `sim/systems/*`, inserted in `PIPELINE` in `sim/tick.ts`. Order matters: RNG draws are sequenced, so insert deliberately. |
| change a rule/number | the relevant pure module in `src/sim/*`. |
| add parts | `src/data/*`. |

## Rules of the road
- `src/sim/*` and `src/data/*` never import from `engine/` or the store. `engine/` may import `sim/`.
- Nothing in `src/` may import React, a DOM API or `localStorage` directly (persistence goes through `engine/persistence.ts`; headless entry points import `engine/headless-shim`).
- **Safety net:** `src/trajectory.golden.test.ts` replays full games (operator/random/idle agents + scenarios) and compares per-month state hashes. A refactor must keep it green untouched. Intentional rule changes: `WRITE_GOLDEN=1 vitest run src/trajectory.golden.test.ts`, and say so in the commit.
- Sidecar rebuild: `vite build -c vite.bridge.config.ts` → `godot/sidecar/bridge.mjs`.

## Testing layers
1. `vitest` unit/integration tests per rule module and per engine domain.
2. `trajectory.golden.test.ts`: bit-exact full games (regenerate with `WRITE_GOLDEN=1` only for intended rule changes).
   A test run never writes into the repository: the golden files (`godot/tests/*_golden.json`, the trajectory file) are compared with the committed copies; only `WRITE_GOLDEN=1` (exactly `1`) rewrites them, and a missing trajectory file fails instead of being created.
3. `src/playtest`: strategy personas + invariants + report (see README). New mechanics should be exercised by at least one persona.
4. `GW_SMOKE` (Godot, headless): every screen builds, optionally across years of autoplay. Runs in the release workflow.

Local gate before a push: `pnpm run check` (typecheck, `scripts/check-sidecar.sh` for the committed sidecar, vitest). Actions minutes are for release builds, so no workflow runs tests on push or pull request.
