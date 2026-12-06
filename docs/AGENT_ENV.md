# GIGAWATT agent environment

The engine (`src/`) is a deterministic, seeded simulation. `src/env/env.ts` wraps it as a Gymnasium-shaped environment,
exposed three ways: TypeScript (`import * as E from './src/env/env'`), JSON lines (the sidecar), and Python (`python/gigawatt_env.py`).

| call | returns |
|---|---|
| `reset({seed, scenario, mode})` | first observation |
| `step({name, args})` | `{obs, reward, done, truncated, info}` |
| `observe()` / `describe()` | structured state / compact text for LLM agents |
| `legalActions({full})` | actions that are *currently valid*, found by dry-running each candidate |
| `hash()` | FNV digest of the full state (determinism checks) |

**Actions** are the player's own store actions: all 45 player actions, the same list the `init` reply returns under `actions`
(`buy`, `buyTemplate`, `buildHall`, `installPower`, `installCooling`, `placeRack`, `createCluster`, `acceptContract`,
`assignContract`, `unassignContract`, `disbandCluster`, `takeLoan`, `signPower`, `buyUplink`, `setSpot…`, `startEasy` (the
automated build path), `nextMonth`, and the rest). Invalid actions return `info.ok=false` with the engine's teaching message.
`src/docs.test.ts` fails if this count drifts.

**Reward:** change in net worth ($M) on each `nextMonth`; −0.01 per rejected action; −10 and `done` if cash is negative for two
consecutive months. `truncated` at the scenario horizon.

**Scenarios** (`src/env/scenarios.ts`): `classic`, `lean` ($8M), `gold-rush-2025`, `supercomputer` (48 H200 racks online, not
yet clustered), `stress-all-racks`, `stress-campus` (multi-hall, every rack type, hundreds of racks). Scenarios run through public
store actions only, so they obey the same rules as a player.

**Determinism:** all randomness derives from `seed` and the month; `env.test.ts` replays an action script twice and compares a state hash after every month.

**Reference agents** (`src/env/agents.ts`) and what the reward says about them (30 months, mean over seeds 1 to 5,
$M net-worth change, measured on 2026-12-06 after halls and floor space began to count in net worth):

| agent | return |
|---|---|
| idle | −0.95 |
| random legal action | −3.53 |
| scripted easy-path operator | +10.05 |

These numbers move with every balance change; they are a snapshot, not a contract. What `agents.test.ts` asserts (60 months,
mean over seeds 11 to 15) is three things: idle ends below zero (standing still must lose money), the scripted operator beats
idle, and the scripted operator beats random. It does not order idle against random: in the table random does worse than idle,
and nothing fails if that changes.

## Python

```python
from gigawatt_env import GigawattEnv
env = GigawattEnv()                         # spawns `node godot/sidecar/bridge.mjs`
obs, _ = env.reset(seed=1, scenario="lean")
print(env.text())                           # feed this to an LLM
for a in env.legal_actions()[:5]: print(a["desc"])
obs, r, done, truncated, info = env.step({"name": "nextMonth"})
```

One process is one game; run several processes for parallel rollouts. Rebuild the sidecar after engine changes with
`./node_modules/.bin/vite build -c vite.bridge.config.ts`.

## Known limits

Observations are the full structured state (large for big campuses); there is no fixed-shape tensor encoding yet. Throughput is
bounded by Node + JSON per call. The catalogue is as complete as its sources: entries tagged `unverified` came from model recall
and should be checked against vendor datasheets before being treated as exact.
