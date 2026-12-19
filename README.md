# ⚡ GIGAWATT — AI Datacenter Tycoon

**[gigawatt.ing](https://gigawatt.ing/)** · **[Player wiki](https://gigawatt.ing/wiki/)** · **[Community](https://github.com/blackmetaltech/gigawatt/discussions)**

**Build an AI datacenter from 2020 to 2028.** Buy real GPUs, NICs and switches, design your own server trays and racks, power and cool a hall, wire a fat-tree fabric into a supercomputer, and lease it to customers who want to **train** and **serve** frontier models — all while the price of electricity, the hardware roadmap and the odd backhoe conspire against you.

The front-end is a **Godot 4** game (Vulkan, forward+, a 1 unit = 1 m scale-model datacenter). Every rule — physics of power and cooling, fabric bisection, MFU, inference capacity, contracts, markets, incidents — runs in a deterministic TypeScript engine that Godot drives through a headless Node sidecar.

> **Alpha 7 (0.10.0).** Playable from 2020 to the end on Linux, Windows, macOS and Android, with mouse, controller or touch, but rough in places. Saves may not carry over between alphas. Tell us what broke or confused you in [issues](https://github.com/blackmetaltech/gigawatt/issues) or [discussions](https://github.com/blackmetaltech/gigawatt/discussions). Known gaps are listed in the [changelog](CHANGELOG.md).

![The hall](docs/screenshots/hall.png)

## What you actually do

| | |
|---|---|
| **Procure** | A guided build planner (platform → how many → who builds it → order) plus a full parts bin: **690+ real parts from 100+ vendors** (power, cooling, network, storage, memory, racks, accelerators) with specs, lead times and volume discounts, plus 88 ready-to-order system templates from 14 integrators. |
| **Design Lab** | A motherboard-level tray bench (CPU sockets, DIMM banks, GPU/NVSwitch, NICs, NVMe, PSUs) and a 42U rack elevation, with live validation and a 5-year cost / sizing advisor. |
| **Build** | Power & cooling gauges, transformers/UPS/CRAH/CDU/chillers, outage-protection tiers, internet circuits, and new halls. |
| **Warehouse** | Rack assembly, "order all missing", deploy, spares, in-transit orders and the ledger. |
| **Supercomputer** | Group racks into one machine; auto-design or hand-tune the fabric; see what it can train or serve (per-model tok/s, MFU, TTFT). Uncluster and re-cluster any time. |
| **Customers** | Market offers with live fit verdicts and "what you need to buy"; an **Easy Path** that orders, installs, deploys and assigns for you; serve straight from racks. |
| **Energy** | Power purchase agreements, the spot GPU market, offering idle capacity. |
| **Operations** | Staffing (the crew you need scales with racks, liquid cooling and fabric size; understaffing raises failures and slows repairs), loans and repayment, a **hardware lifecycle** table (age, obsolescence, residual value, sell old racks), and clearing warehouse stock. |
| **Roadmap** | Hardware keynotes (GTC, Computex, SC, OCP, AMD Advancing AI) fire on their real dates: a card explains the technology and what it changes in your hall. Announced parts can be **pre-ordered** at a launch premium and arrive after they ship; cancelling refunds 90%. |
| **Codex** | "Datacenter 101": every concept with a live *do I need this right now?* verdict, plus the accelerator timeline. |

The campaign runs Dec 2020 → Dec 2028. An **investor board** (Margaux Vance, Dev Okonkwo, Ilse Brandt) reviews your revenue every January from the second year on; three missed reviews in a row and you are fired (Learner mode only warns). Three months of negative cash is bankruptcy (Learner mode can't go bankrupt). Each January a **chapter card** sets the scene for the year, and now and then a **decision** with two honest answers lands on your desk. The story ends one of six ways (IPO, acquired by a hyperscaler, a steady independent, a fire sale, bankrupt, or fired), with an end screen that shows your revenue and cash over eight years, your best deal, your worst incident and how you compare with the rivals.

Saves are versioned and stored in your user data folder: three slots plus a monthly autosave, and quitting saves automatically. Continue on the title screen resumes exactly where you left off, including the tutorial.

Saves are written atomically with backups, and a damaged file is restored from its backup at start. **Settings ▸ Saves** exports all saves and settings to one `.bmsave` file, imports one (your current saves are snapshotted first), or goes back to an automatic snapshot. After an import, return to the title screen and Continue to load it.

The Overview opens with a **Needs you now** card, the one thing worth doing next. A fresh game shows Overview, Customers and Supply; Facility, Operations, the Design Lab, the Supercomputer builder and the Codex appear as you need them (Tycoon mode shows everything from the start).

**Sound.** Every button, purchase and alarm has its own synthesised cue (banknote rustle and a till bell for buying, coin cascade for selling, fanfares for missions and launches), and a catalog of six long, bass-heavy tracks (lo-fi hip-hop, dub techno, trip-hop, ambient, future garage, dark ambient) that follows the game: lo-fi on the title, a rotating mix while you build, a dark ambient track when something fails. The datacenter hum grows with the hall and gets brighter with liquid cooling. Music, effects and master volume, and a fixed music style, are in Settings. All audio is synthesised by `tools/audio/generate.py` (numpy, scipy, ffmpeg), so there are no samples and no licensing.

Three modes — **Learner** (tips everywhere), **Operator**, **Tycoon**. A short guided tutorial walks a first run from the first customer to the first revenue, then hands over to a seven-chapter **Learning path** (power and cooling, silicon, networks, customers, money, resilience) with cash-rewarded goals and live "do I need this now?" concepts.

## See it in action

New here? Short looping clips of the game (recorded by `scripts/gifs.sh`):

| The loop | Pick a rack |
|---|---|
| ![the drawers and the monthly loop](docs/gifs/tour-basics.gif) | ![the rack showroom](docs/gifs/tour-showroom.gif) |
| **Down to the cables** | **Make it yours** |
| ![from the hall to the rear of a rack](docs/gifs/tour-cables.gif) | ![floors, racks, walls and light](docs/gifs/tour-looks.gif) |

## Close-ups

| Tied and tagged rear cabling | The rear of a rack row |
|---|---|
| ![cabling](docs/screenshots/rack-cabling.png) | ![rear](docs/screenshots/rack-rear.png) |
| **The Supply showroom** | **Cables on** |
| ![showroom](docs/screenshots/showroom.png) | ![showroom with cables](docs/screenshots/showroom-cables.png) |

## Make it yours

The **Site** screen picks the floor (tile, white, black marble, oak parquet, walnut, steel plate, concrete, terrazzo, checker, green), the rack finish (black, white, brushed steel, graphite), the walls, the light and the accent colour, with a live preview; **seven UI themes** (Midnight, Graphite, Ember, High contrast, Paper, Sand, Mist) are in Settings. All cosmetic.

| White tile, white racks | Black marble, steel racks | Oak parquet, brick |
|---|---|---|
| ![white](docs/screenshots/site-white.png) | ![marble](docs/screenshots/site-marble.png) | ![parquet](docs/screenshots/site-parquet.png) |
| **The Site screen** | **Paper (light theme)** | **Ember (dark theme)** |
| ![site screen](docs/screenshots/site-screen.png) | ![paper](docs/screenshots/theme-paper.png) | ![ember](docs/screenshots/theme-ember.png) |

## Screenshots

| Thermal view | Supercomputer builder |
|---|---|
| ![thermal](docs/screenshots/thermal.png) | ![supercomputer](docs/screenshots/supercomputer.png) |
| **Procurement planner** | **Design Lab** |
| ![procure](docs/screenshots/procure.png) | ![design](docs/screenshots/design.png) |
| **Customers & contracts** | **Codex** |
| ![customers](docs/screenshots/customers.png) | ![codex](docs/screenshots/codex.png) |

## At campus scale

The same engine runs multi-hall campuses (the `stress-campus` scenario: eight halls, every rack type, hundreds of racks, a few hundred MW).

| Liquid-cooled hall (DLC) | Thermal view of the same hall |
|---|---|
| ![dlc](docs/screenshots/campus-dlc.png) | ![thermal](docs/screenshots/campus-thermal.png) |
| **Rear-door heat exchanger hall** | **Down the cold aisle** |
| ![rdhx](docs/screenshots/campus-rdhx.png) | ![aisle](docs/screenshots/campus-aisle.png) |

![Build screen with the machine ledger](docs/screenshots/build-ledger.png)

The Build screen shows floor space (bought in blocks, with a commissioning delay) and a machine ledger: every rack's serial, slot, status and what it is doing right now.

## Learn the game

The **[player wiki](https://gigawatt.ing/wiki/)** has a first-hour walkthrough, guides to power and cooling, racks, networking, contracts, money, energy and the hardware roadmap, a FAQ and a glossary. The source is `docs/wiki/*.md`; `node scripts/build-wiki.mjs` renders it into `site/wiki`. Questions, strategies and show-offs belong in [GitHub Discussions](https://github.com/blackmetaltech/gigawatt/discussions); bugs go in [Issues](https://github.com/blackmetaltech/gigawatt/issues).

## Download

Grab the archive for your OS from [Releases](https://github.com/blackmetaltech/gigawatt/releases), extract, and run. Node.js is bundled; nothing else to install.

| OS | File | Run |
|---|---|---|
| Windows (x64) | `GIGAWATT-<ver>-windows.zip` | `GIGAWATT\GIGAWATT.exe` (SmartScreen: *More info → Run anyway*) |
| Linux (x86_64) | `GIGAWATT-<ver>-linux.tar.gz` | `GIGAWATT/gigawatt.sh` (needs a Vulkan GPU/driver) |
| macOS, Apple Silicon | `GIGAWATT-<ver>-macos-arm64.zip` | `xattr -dr com.apple.quarantine GIGAWATT.app`, then open |
| macOS, Intel | `GIGAWATT-<ver>-macos-x64.zip` | same as above |
| Android (arm64, preview) | `GIGAWATT-<ver>-android.apk` | open the file on the phone and allow installs from your browser; plays in landscape |

Builds are unsigned (the Android APK is signed with a personal key, not a store key), hence the OS warnings. Releases are built by `.github/workflows/release.yml` on every `v*` tag (`scripts/package.sh` assembles the Godot export, the sidecar and a Node runtime).

## Run from source

Requirements: **Godot 4.x** (developed on 4.7), **Node 18+**, a Vulkan GPU recommended (an integrated GPU runs the Low preset comfortably).

```sh
cd godot
./run.sh            # launches with Vulkan Forward+ (see note below)
```

`run.sh` starts the project with Vulkan Forward+ and ignores a `VK_ICD_FILENAMES` that names a driver file which no longer exists (that mistake makes Vulkan fail and the game fall back to a reduced OpenGL mode). The packaged Linux launcher `gigawatt.sh` does the same and honours `GIGAWATT_GPU=dgpu|igpu` to pick a GPU.

**Graphics.** Five presets (Potato, Low, Balanced, High, Ultra) with an automatic first-run choice, a 3D render scale with FSR (the interface stays at native resolution), borderless or exclusive fullscreen, V-Sync and a frame-rate limit, and a text-size boost. Surfaces use CC0 metal, plate, plaster and floor textures (see `CREDITS.md`). `scripts/bench.sh` measures FPS, draw calls and video memory per GPU, preset and window size; results are in `docs/perf/bench.md`.

**Controls:** `1`–`8` open a drawer (Overview, Customers, Supply, Facility, Operations) or workshop (Design Lab, Supercomputer, Codex); press the same key again to close it · `Space` next month · the hall opens in top view with every rack labelled by hardware and customer: left-drag or `WASD` pan, right-drag orbit, wheel zoom, `Q/E` rotate, `V` top view, `L` labels, `T` thermal view · click a rack to inspect it · `Esc` menu · `Ctrl+Q` quit. Graphics Low/Balanced/High under Settings.

See [ARCHITECTURE.md](ARCHITECTURE.md) for how the engine is organised and where to add actions, queries and monthly systems.

## Playtesting

**Interaction graph.** [`docs/INTERACTIONS.md`](docs/INTERACTIONS.md) describes every player action (preconditions, side effects, feedback, the UI control that triggers it) and every entity lifecycle; `src/engine/interactions.ts` is the machine-readable version. `pnpm run test:interactions` checks the engine against it: a seeded random walk over all three modes verifies every action's result, atomicity, state transitions and side effects, and that every UI gate (verdicts, quotes, readiness) agrees with the action it enables. It runs in CI with the rest of the tests. **Any new action or UI control that calls `b.act(...)` must be added to `src/engine/interactions.ts`**; the test fails otherwise.

`PLAYTEST=1 ./node_modules/.bin/vitest run src/playtest` plays full 97-month campaigns with six scripted players (idle, random, operator, tycoon, cautious, spot-only), checks whole-state invariants every month, verifies determinism and save/load round-trips, and writes `docs/playtest/report.md`. `GW_SMOKE=1 GW_SMOKE_YEARS=8 godot --headless --path godot` soak-tests the UI: a scripted player runs year by year and every screen must still build.

## Train agents on it

The simulation core is deterministic and headless, so it doubles as an environment for agents (RL, LLM tool-use, scripted bots).
It has a Gymnasium-shaped API (`reset` / `step` / `legalActions` / state `hash`), a scenario library (including multi-hall stress
campuses with every rack type deployed), and a Python client.

```python
from gigawatt_env import GigawattEnv            # python/gigawatt_env.py
env = GigawattEnv()
obs, _ = env.reset(seed=1, scenario="lean")
obs, reward, done, truncated, info = env.step({"name": "nextMonth"})
```

Reward is net-worth change per month; the scripted operator is clearly ahead of both other reference agents (idle −$1.0M, random −$3.5M, scripted operator +$10.1M
over 30 months). Details, action list and limits: [`docs/AGENT_ENV.md`](docs/AGENT_ENV.md).

## Architecture

```
godot/                 Godot 4 front-end (GDScript)
  engine/bridge.gd     spawns the Node sidecar, JSON-lines over stdin/stdout
  sidecar/bridge.mjs   built TS engine (committed)
  world/hall_view.gd   realistic 3D hall: shader-drawn racks, raised floor, containment, cluster markers
  ui/                  every screen, Kit (widgets), tray/rack boards, topology view
src/                   the TypeScript engine (types, data catalog, sim, store)
src/bridge.ts          actions, read-only queries and the agent API exposed to Godot / Python
src/env/               agent environment: env, scenarios, reference agents, determinism + stress tests
python/                Gymnasium-style client
```

Rebuild the sidecar after changing the engine:

```sh
pnpm install
./node_modules/.bin/vite build -c vite.bridge.config.ts   # -> godot/sidecar/bridge.mjs
./node_modules/.bin/vitest run                            # engine tests
pnpm run check:sidecar                                    # committed sidecar == fresh build of src/ (fails if you forgot to rebuild)
pnpm run check                                            # typecheck + sidecar check + engine tests, the whole local gate
```

Tests run locally, before you push. GitHub Actions is used for release builds only (`release.yml`, tags and manual runs), not on every push or pull request; the same sidecar check runs there as a gate before a release is built.


## Data quality

The catalogue spans NVIDIA/AMD/Intel accelerators, 20+ switch and NIC vendors, the major power and cooling OEMs (Eaton, Schneider, Vertiv, Cat, Cummins, MTU, Trane, Carrier, Daikin, ...), storage (DDN, VAST, WEKA, Pure, NetApp, ...) and server integrators (Dell, Supermicro, HPE, Lenovo, Quanta, Wiwynn, ASUS, Cisco, ...). It is broad, not guaranteed SKU-complete: about 96 entries are tagged `unverified` (recalled from memory, not checked against a datasheet), and prices are typical street figures. Accelerator and CPU specs drive the performance model and are hand-checked; the rest are audited for units, ranges and physical plausibility. Corrections welcome.

## Status

Playable and balanced against scripted players (`docs/playtest/report.md`). Known gaps: part art, drag-and-drop in the Design Lab, layered adaptive music, and a human listening pass on the soundtrack (loudness and loop seams are measured, see `tools/audio/LISTENING.md`).
