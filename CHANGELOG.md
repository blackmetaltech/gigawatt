# Changelog

All notable changes to GIGAWATT. Format follows [Keep a Changelog](https://keepachangelog.com/); versions follow [SemVer](https://semver.org/).

## [Unreleased]

### Changed (3D)
- **The hall stands on a campus.** Round it are a yard with chillers whose fans turn, standby generators and transformers, a power line, sister halls, a ring road under lamps, trees and mountains. The number of machines in the yard follows what the hall owns.
- Cooling units, coolant distribution units, switchgear and transformers are modelled machines. Colour-coded mains run along the plant wall and drop to the units below them.
- Brighter rooms: pale walls over a painted dado, a line of light under the roof edge, thin blue light lines along the cold aisles. Each of the four light choices has its own sky (evening, morning, sunset, night).
- Technicians are modelled people. Status and cluster markings on the racks are thinner.

### Fixed
- **Auto-fill picks parts that work together.** It used to take the newest part for every socket, even accelerators far above the chassis's power feed. It now fills a tray that passes the checks, with supplies that still carry it when one fails.

## [0.10.0] - 2026-12-19 (alpha 7)

Adds the BLACKMETAL kit and an Android port. The Android build is a preview-quality port: debug-signed, sideload only, arm64-v8a only, tested by the owner on one phone.

Everything below under Added, Changed, Removed and Fixed that was listed as Unreleased is part of this release, including: BLACKMETAL kit saves with export/import, launch options and a splash screen; the mobile port (safe area, Back and focus handling, touch rework); a new app icon; and an iOS engine spike (not shipped).

### Changed (interface)
- **A quieter interface.** The owner's verdict on the old one: too much clutter, too high a cognitive load. Every theme except High contrast is now drawn flat: cards have no frames or shadows, plain buttons are faint outlines, tabs are text with an underline, the dock has no frames and each tab has a drawn icon. Colour is kept for meaning (net per month is green or red; the other top-bar figures are white). High contrast keeps its heavy edges on purpose.
- **Screens are lists of rows that open.** Customers, Overview, Operations and Facility show one line per item (a name, one dim line, one figure, one status) and open on a click or tap. An open offer shows the monthly money, one plain sentence and one button; the requirement tables and build options are behind "Show the numbers". Customers lists the five best offers first. No offer opens by itself any more.
- **Overview leads with one next step** and one button, then next month's cash as one number.
- **Supply:** the explanations, the long platform text and the parts list are each behind a click; the hall check is one green line unless something is wrong.
- **Top bar:** revenue and burn are no longer on it (both are on the Overview's Next month card).
- Design Lab and Supercomputer: tip boxes folded away, parts are one line each with the specs in the tooltip. Their layout is otherwise unchanged and still dense.
- Tables cut a cell at two lines; the full text is in the tooltip.

Checked for this part: the screen smoke test (10 screens), the engine suite (428 tests), and screenshots of every screen at 1080p plus one each of the phone, Steam Deck and High contrast layouts, all on the software renderer. Not checked: a played session by hand, a real GPU, Windows, macOS, Android, controller navigation of the new rows.

### Added
- **Safer saves, and a way to move them.** The BLACKMETAL kit (`godot/addons/blackmetal`) is now part of the game: Settings has a **Saves** button to export every save to one `.bmsave` file, import it on another computer, or go back to an automatic snapshot. Saves and `settings.cfg` are written to a temp file, flushed, backed up (`.bak1`..) and renamed into place, a damaged file is restored from its backup at start, and a launch screen shows the studio banner. Graphics values passed by the BLACKMETAL launcher (`--bm-*`) are now only the default on a first run: once you change a graphics option in the game, your choice wins.

- **Mobile port groundwork.** Android Back and the app going to the background now go through the kit (`BM.back_requested`, `BM.focus_lost`): Back no longer acts twice when the Saves sheet is open (it closes the sheet first), and leaving the app stops the clock and writes the autosave before the kit's pause snapshot. An iOS engine spike (`tools/ios-qjs-spike`) shows the engine bundle runs in QuickJS with identical results; see docs/MOBILE.md.

### Changed
- **Website overhaul.** New home page: a calmer graphite-and-amber look, the hall in the hero, and the features told as six illustrated steps. The wiki is restyled to match.
- **Net worth counts the halls and floor space you paid for.** A hall you build is carried at what it cost (shell plus every rack slot), and floor space you buy counts from the day you order it. Before, building a hall or buying floor lowered net worth by the full price for the rest of the game, although net worth is the score, four missions and the agent reward. Property you were given is not an asset: the hall every game starts with, and halls a scenario hands over, count 0, so a new game has the same net worth and the same board baseline and yearly revenue targets as before. Property is carried at cost, not written down like plant (0.6) and stock (0.8): equipment ages out, land and buildings are not written down in this model. Net worth ratings are easier to reach with the same play when you build halls; whether the rating thresholds should move is an open question.
- Saves: save version 3 records what each hall cost (`paidUSD`). Saves from before are upgraded on load: halls after the first are counted at shell plus slots, the starting hall only for floor added to it. The board baseline in the save does not change, so **the score and rating of an old run with purchased halls rise after loading** and are not comparable with scores from before this version. The golden trajectories were regenerated for this (the save version is part of the hashed state, and one scenario buys a hall).

### Removed
- Three Godot test scripts (`tests/test_sim.gd`, `test_market.gd`, `test_save.gd`) and five orphaned `.uid` files. The scripts tested the Godot-side simulation that was replaced by the TypeScript engine sidecar on 2026-11-01 and have failed to parse since.
- Added an engine-side save/load round-trip test (`src/engine/savefile.test.ts`) in place of `test_save.gd`: save, load, state equal, and both runs continue identically.
- Customers: a training contract's card says how it pays. "At full size" suggested the job had a fixed size; the engine pays for every GPU in the assigned clusters. The card now gives the monthly figure at the minimum, the price of each extra GPU assigned, and the total over the term at the minimum. The collapsed row says "at N GPUs" too, so the minimum-size figure is not read as the pay.
- A local check that the committed `godot/sidecar/bridge.mjs` is a fresh build of `src/` (`pnpm run check:sidecar`, and `pnpm run check` for typecheck, sidecar and tests). The release workflow runs the same check as a gate before it builds a release; no workflow runs tests on push or pull request.

### Fixed
- The engine no longer dies on a malformed request line (`null`, a bare string, a non-array `args`): it answers with a `bad request` error and keeps serving.
- A client that resets the loopback socket (Android and iOS mode) no longer ends the engine; that connection is dropped and the next client is served.
- Tests no longer rewrite tracked files on a normal `vitest run`: golden files (`godot/tests/*_golden.json`, the trajectory file) are compared with the committed copies and fail on drift; only `WRITE_GOLDEN=1` rewrites them (one variable for all; `WRITE_GOLDEN=0` no longer counts as on). A missing trajectory golden file now fails instead of passing silently.
- Removed `godot/data/*.json` (catalog, vendors, templates, systems) and the test that regenerated them: nothing in Godot, the scripts, the docs or the agent environment read them; the game gets its catalogue through the engine.
- README and `docs/AGENT_ENV.md` match the engine again: 88 system templates from 14 integrators (was 71 from 12), the `supercomputer` scenario and all 45 actions are documented, and the reference-agent returns are re-measured (the random agent loses money over 30 months). A test keeps the template count, the scenario list and the action count honest.
- The site picker fits narrow windows and phones; Start and Back are always reachable.
- Closing Save or Load without acting returns to the pause menu.
- The tutorial's "let time pass" step says what it is waiting for and when it arrives.
- Design Lab: socket labels no longer sit on the parts; the phone rack view has a frame.
- Energy: racks serving a customer are marked and cannot be offered on spot by mistake.
- Operations explains what a spare operator costs.
- Codex: one way to browse, consistent names.
- Long cluster names wrap in checkboxes; phone Supply tabs and sub-tabs look like two levels.
- Phone: the "MW" unit no longer wraps, the order confirmation is visible, money chips keep clear of the camera buttons, the Clients cards keep clear of the scroll cue.
- The rack tooltip goes away when the pointer leaves a rack or labels are toggled.
- Sliders save once on release; a lost touch release can no longer freeze screen refreshes; engine query failures no longer crash the shell.

## [0.9.5] - 2026-11-21 (alpha 6)

Fourth review round: engine code, front-end code, a desktop play-through and a phone/handheld play-through.

### Added
- **RTX cards.** GeForce RTX 3090, 4090 and 5090 and the workstation RTX A6000 and RTX 6000 Ada join the L40S and RTX PRO 6000 in the parts bin. Two ready-made budget platforms (six RTX 3090s or six RTX 4090s per 4U server) can be ordered from the guided planner. Consumer cards deliver less than their spec sheet in a packed server, hold only small models and cannot serve training contracts.
- **Month close.** When a month ends, one line at the top of the hall shows its revenue, costs and change in cash, plus the month's quiet headline.

### Fixed
- The clock no longer runs behind a confirm dialog.
- Saving over a slot that holds a different game asks first, and a failed save says so instead of "Saved".
- Changing the rack model or chassis in the Design Lab asks before clearing what you placed.
- Easy Path could buy a transformer or cooling unit and never install it when the hall already had one of the same model; the project then failed after ten months.
- Decommissioning a rack that is serving a customer says so; the rack card closes once the rack is gone.
- Loading a game after seeing an ending no longer hides that game's own ending.
- Phone: an open offer in Clients no longer runs off the right edge.
- Light themes: the Accessibility switches were unreadable.
- BUY stays disabled when cash covers the parts but not the spares ticked with them.
- "Show me where" on Build scrolls to the plant panel again.
- Arrow keys and WASD no longer move the camera behind a dialog; reduced motion now also stills the tutorial ring and the overload beacon; mute is remembered.
- The event log could grow past its cap after a decision card.
- Wording: no more "rack(s)" and "1 racks"; the Easy Path confirm explains why its monthly figure can be higher than the offer card's.

### Changed (balance)
- **The power bill is real.** Electricity is charged on what every online rack draws (CPUs, memory, drives and fans included), in a cluster or not. It used to count only accelerators and network gear (about 28% light), and racks outside a cluster, including ones sold on the spot market, ran for free. Expect a higher power line.
- **N+1 needs a spare.** A second utility feed still improves every outage outcome, but no longer counts as N+1 on its own: that takes a redundant generator or UPS.
- Inference reference prices no longer depend on which offer was priced first in a half-year, so a loaded game prices the same as one played straight through.

### Added (more)
- **Deliveries land.** A shipping crate drops onto the slot when a rack arrives.
- A legend for the HEAT view.

### Fixed (more)
- Text fields (cluster, hall and design names, search boxes) are readable on every theme, and typing replaces the suggested name.
- Codex: accelerator cards were missing their memory / bandwidth / power line.
- Controller LB/RB no longer open drawers that are still locked.
- Toasts no longer climb over the top bar when a wide drawer leaves little hall.
- Long accelerator names no longer push the Ops lifecycle table sideways.
- The title blurb is readable over the demo hall.

### Website
- Home page copy rewritten in plainer language; the wiki's hardware page lists the budget cards; new social preview image.

## [0.9.4] - 2026-11-21 (alpha 5)

- **The hall is alive.** Technicians in hi-vis walk the hot aisles and work at the racks that need them (down first, then installs and burn-in). A rack that arrives, comes online or fails gets a pulse of light in that state's colour, with a sound for online and failure.
- **Money you can see move.** Top-bar figures count from the old value to the new one, and cash and revenue drop a small +/- chip showing the change after every purchase, sale and month-end.
- **Much lighter hall.** Rack parts are drawn in batches (one draw per kind of part instead of up to 19 objects per rack): about 45% fewer draw calls in a full 200-rack hall. The hall is no longer rebuilt after every click, only when something in it actually changed, and rack labels are only created when you look closely.

## [0.9.3] - 2026-11-20 (alpha 4)

Third review round: five reviewers (real Pixel 9a, desktop 720p to 4K, handheld/tablet/odd windows, graphics, website), then fixes in five lanes.

### Changed
- **The hall is a building now.** Walls (the Site screen's wall options work again), columns, a ceiling with beams and sprinkler pipes, hung lamp housings and ladder trays, glass cold-aisle containment with frames, and darkness beyond the walls instead of a grey void. Racks are black instead of blue, the floor no longer blows out to white, cables no longer glow. New tonemapping and a colour grade; the four light moods are clearly different.
- **Status reads at a glance.** Idle racks get a thin amber rim instead of a full orange lid, down racks a red one; HEAT view uses a real blue-to-red ramp and hides everything else; cluster tags never overlap; rack labels turn to face the camera; smoke is soft puffs, not grey spheres.
- **Camera.** It no longer snaps back to the hall centre every month or on HEAT/TAGS. Zoom goes toward the cursor or pinch, the view cannot drift outside the hall or into the cable trays, TOP is a flat view fitted to the hall, and the hall re-centres in the free area when a drawer opens.
- **Speed control** is a clear ⏸ / 1x / 2x / 3x on every layout.
- **Clients:** one primary action per offer; "Sign now" turns quiet with a warning and a confirm when nothing you can buy would serve the contract; offers open one at a time with the money line and action on top; collapsed rows show model, $/mo and months.
- **Design Lab:** finger-sized rack rows, labels that never overlap, board and part picker side by side on phones with no surprise scrolling, and the boards work with arrow keys / D-pad.
- **Website:** see the site commit (lightbox, gallery arrows, video clips instead of 5 MB of animated images, wiki restyled to match, hero capped).

### Fixed
- **Touch scrolling has momentum** and never loses distance on fast flicks; a tap on a gliding list only stops it. Scroll areas reach their end, with a scroll cue.
- **Keynote "Got it" ignored taps** (hidden toasts were catching them). Esc, Android Back and controller B now close every card with its safe choice. Old story cards no longer queue up after a fast-forward or a load; "Skip all" when several are waiting.
- **Every dialog fits every screen and text size** (pause menu, Settings, Load, chapter/decision/keynote cards, end screen); the top bar always keeps Pause, speed, Next and Menu; UI size is capped to what the screen can hold.
- **The on-screen keyboard no longer covers the text field** you are typing in.
- **Light themes** (Paper, Sand, Mist) pass a contrast check everywhere; no more white-on-white.
- Tutorial card and toasts never cover controls; Tycoon has no tutorial; tablets get a readable layout; confirm dialogs are real modals; double presses on spend buttons count once; tables fit narrow drawers; Home no longer shows "Runway: 2748 months" or "Customers (0)" with a signed contract; Cluster topology fits; Codex entries open in place; many empty states.
- Draw calls in a 168-rack hall roughly halved (1017 to 467 on Ultra).

### Known gaps
- Not measured on a real Steam Deck; phone checks covered the title, Home, Clients, Warehouse and the hall view only. Controller use of the new confirm dialog and Design Lab boards was tested with a keyboard, not a pad.
- Rack furniture is still one mesh per part (no instancing yet).

## [0.9.2] - 2026-11-19 (alpha 3)

### Fixed
- **Scrolling on touch:** a drag that started on a button (collapsible headers, offer rows) also pressed it on release. Now the press is cancelled for certain. While a finger scrolls, UI sounds, screen rebuilds and auto-scroll hold off, and hover sounds are off on touch screens.
- **"I click Serve and nothing happens":** every refused action now shows its reason in a toast wherever you are scrolled to (it used to appear only at the top of the drawer). "Ready" verdicts now only pick a cluster that is actually free, so SIGN & START SERVING no longer signs and then fails to assign.
- **Easy Path and ordering are now consistent.** Easy Path is atomic: if it fails nothing stays signed. Quotes show the exact amount that is charged (spares and discounts included). EASY PATH, Just order, ORDER, PLACE RACK, ASSIGN & GO LIVE and Repay are enabled only when the action will succeed, with the reason shown when they are off. The confirm dialogs say plainly that Easy Path signs the contract and ordering racks does not.
- Easy-path projects no longer advance twice a month from the UI; clusters can't be built from racks that aren't online; bad numbers (NaN, negatives, fractions) are refused instead of corrupting the game; a story decision can no longer fire your last operator.

### Added
- **Interaction graph and conformance test** (`docs/INTERACTIONS.md`, `src/engine/interactions.ts`, `npm run test:interactions`, part of CI): lifecycles for contracts, racks, orders, clusters, Easy Path and more, every action with its preconditions, effects and the UI control that triggers it. A seeded random walk checks the engine against it after every action. Adding an action or `b.act` call without updating the graph fails the build.

### Known gaps
- Easy Path on an already-signed contract does not use the contract's real deadline when called directly (the UI button is gated correctly); pinned as a known issue in the interaction test.

## [0.9.1] - 2026-11-19 (alpha 2)

Phone and website pass, from feedback on the first alpha: too much text, too cramped, taps landing on the wrong thing.

### Changed
- **Phone layout, every screen:** long tips and explanatory paragraphs are hidden or tucked into collapsed "More" sections; one short line per item by default. Buttons are stacked at full width with real gaps, checkboxes and dropdowns have tap-sized rows, money-spending buttons sit apart from harmless ones, and validation messages are one line. Covers Clients, Home, Ops, Energy, Supply (Plan, Parts, Roadmap), Warehouse, Codex, Design Lab (tray and rack benches), Cluster and Build, plus chapter and decision cards.
- **Design Lab on a phone:** tapping a part in the rack bench adds it at the selected U (or the best free spot); no arm-then-click step.
- **Title screen on a phone:** shorter mode descriptions, everything fits without scrolling; no Quit button on Android.
- **Collapsible headers on a phone** are flat rows instead of boxes inside boxes.
- **Website:** a new game-style home page (full-screen hall footage, HUD strip, sideways screenshot gallery with a lightbox, screenshot panels, console-style Heat Lab). On phones it is about a third shorter, with less text and touch-safe scrolling. Fixed the hero on 2K, ultrawide and 4K screens.

### Known gaps
- Only partly verified on a real phone: Cluster, Warehouse, Codex, Energy, Settings and Learner mode were checked in desktop phone emulation, not by touch. Design Lab boards are still not controller or keyboard operable.
- The rest of the 0.9.0 list stands (light-theme contrast, ultrawide dead space, manually built APK, iOS untouched).

## [0.9.0] - 2026-11-09 (alpha)

First alpha for friends. A full critique pass (six testers on desktop at nine resolutions, a Pixel 9a, a virtual Steam Deck controller, a random-button tester and a code review; see `docs/CRITIQUE-0.8.md`) drove this release.

### Fixed
- **The title screen no longer overwrites your autosave.** Its background demo used to play 22 months and save over the "auto" slot, so Continue loaded the demo. The demo now runs with autosave off (regression test in `src/engine/savefile.test.ts`).
- **Controller:** A now presses the focused control and B closes dropdowns (the project had no input map, so A did nothing). Focus no longer escapes the site picker, the Load dialog or Easy Path confirmations; the Supply cards, checkboxes, dropdowns and sliders can be reached and changed with the D-pad; the tutorial card's "Got it" takes focus. Sliders apply a moment after the last step instead of only on mouse release.
- **Android:** Back no longer quits. It closes the top dialog, leaves the drawer, then opens the pause menu. The game autosaves when the app is paused. The pause menu has no "Save & quit game", and Settings has no Window mode or V-Sync on phones. The desktop-style "Vulkan could not start" warning is gone (phones run Vulkan Mobile).
- **Dialogs:** Space and the other hotkeys do nothing behind a chapter card, keynote, decision, pause menu or Settings; Esc closes the top dialog (never stacks the pause menu, never quits from the title or site picker); F1 toggles Settings.
- **Short screens (Steam Deck 1280x800, 720p and 768p laptops):** the title uses the two-column layout so Settings and Quit are reachable; the pause menu is a panel in two columns; Settings tabs wrap and Close sits in the header; the Codex parts list is no longer blank; the top bar drops its least important stats instead of pushing NEXT and MENU off-screen.
- **The rack tooltip** disappears when the pointer leaves the 3D hall; it no longer follows the mouse over drawers and dialogs.
- **Toasts** stack bottom-left above the dock (at most three, bad news stays longer, hidden behind dialogs, never over a drawer header). The tutorial card moved bottom-left too and hides on the full-screen workshops.
- Build: the placement panel is compact; clicking an occupied rack inspects it instead of buying another; the text no longer promises to place into the clicked slot.
- Typing a hall name no longer pans the camera; releasing the mouse over a drawer no longer leaves the camera dragging; taps in a drawer's gaps and on full-screen pages no longer reach the hidden hall.
- Phone: energy and Home drawers no longer clip text at the right edge; the site picker's buttons sit inside the safe area; tapping a Design Lab socket scrolls to the part picker.
- "100%% bought" typo on Energy.

### Added
- **Camera buttons for touch:** zoom +/−, top view, heat view and rack labels.
- **Learner glossary** ("WORDS": SLA, tok/s, Mtok, TTFT, TP, ramp window, PUE, InfiniBand/RoCE) at the top of Customers, Supply and Supercomputer.
- **Confirmations** on Easy Path (cost and payback), Let go, Sell all and Uncluster; ordering and Easy Path report the result as a toast.
- **"N racks are down"** in the Overview's Needs card, with when they are back and what shortens it (regression test in `src/engine/needs.test.ts`).
- Settings > Controls lists the missing keys and a Touch section; tutorial text follows the input device (mouse, touch, controller) and the phone's dock names.
- The website says "Alpha" and links to issues and discussions.

### Known gaps (alpha)
- The Design Lab boards (tray and rack) cannot be operated with a controller or the keyboard alone.
- Keyboard-only play is limited to hotkeys; Tab navigation only exists in controller mode.
- Light themes (Paper, Sand, Mist) have weak contrast in places.
- UI does not scale with ultrawide screens beyond the height-based scale.
- Android APK is built by hand (not in CI) and cannot be made 16 KB page-aligned (a nodejs-mobile limit); iOS is untouched.

## [0.8.1] - 2026-11-08

### Added
- **Android build (preview).** A signed arm64 APK (`GIGAWATT-v0.8.1-android.apk`, on the release and the site) runs the engine inside the app (nodejs-mobile) and plays on a real phone (checked on a Pixel 9a). Not a store build; see docs/MOBILE.md.
- **Touch as a first-class input.** Drag-scroll from anywhere (cards and buttons included, no scrollbars), buttons at least 52 px tall, and one scroller per screen that keeps its position when a card is pressed.
- **Resizable drawers on every layout.** A divider with a pill grip on each drawer's edge: drag to size the drawer (30% on phones by default, remembered), tap to fold it away.
- **Safe area.** On phones the interface keeps clear of camera cut-outs and rounded corners.
- **Responsive screens.** Text and buttons wrap to the drawer's width; header rows flow onto several lines; Design, Procure and Codex columns stack when narrow; the Supercomputer builder is a row of cards you swipe left and right.
- A landscape two-column title screen and a two-column pause menu for phones.

### Changed
- **No hall walls.** Halls are always open plan; the Walls option is gone from the site picker.
- Phones are now truly locked to landscape (v0.8.0 used the wrong orientation value).
- Cluster and per-rack cables stay visible at every zoom level (only their detail drops with distance).
- The Next button in the top bar is wide and labelled on phones and handhelds.
- Two-finger orbit is slower (half speed).

### Fixed
- The screen no longer jumps to the top and back when you select a card in Procure and other screens.
- Header hints no longer wrap one word per line in narrow drawers.

## [0.8.0] - 2026-11-08

### Added
- **Networking is part of the game loop.** Scale-out links now flap and die: optics most, AOC less, DACs almost never, more often on bigger fabrics and with a short-staffed crew. A down link cuts the cluster's scale-out bandwidth (a collective is only as fast as its slowest rail) until it is replaced: next month from spares on the shelf, after a 3-month RMA without. Keep spare cables and optics in the Warehouse. The engine has its own random stream for this, so existing contract and failure draws are unchanged.
- **Network health on screen.** A NETWORK box in the top bar (bandwidth left, links down, or uplink saturation; click to open the Supercomputer screen), a Network card on the Overview (per-cluster fabric, GB/s per GPU, oversubscription, links down, internet uplink use), "links down" and "uplink nearly full" entries in Needs you now, a warning on the Supercomputer screen, and faulted clusters' overhead runs and billboards turn red in the hall.
- **Device layouts.** The shell now has three layouts, picked automatically and forceable in Settings ▸ Display: desktop (monitors, laptops, consoles), handheld (Steam Deck, 7-8 inch tablets, small laptop windows: compact top bar, bigger dock, wider drawers) and phone (a slim top bar, a dock rail down the left edge, full-screen drawers, 2x scaling). Phones and tablets are locked to landscape. Touch: one finger pans and taps, two fingers pinch to zoom and orbit.
- **Mobile groundwork.** The engine can serve its protocol over a loopback socket (`bridge.mjs --port N`, or `GW_ENGINE_PORT`), the game connects to it when no process can be spawned, and Android and iOS export presets are in the project. Store builds still need an in-process Node host: see docs/MOBILE.md.
- Orange cable clips along the overhead cluster runs.

### Changed
- **Procure showroom** rebuilt: dark studio with a glossy floor and turntable, 4x MSAA and ambient occlusion where the tier allows, smoked-glass door and side panels without the washed-out highlights, rack rails with U markings, rack ears and handles, drive bays, blanking panels over empty units, an accent stripe on every chassis.
- The top bar no longer clips at 1280x800 (Menu was cut off on the Steam Deck).
- Screenshots and guide clips are rendered at 3840x2160 and 2560x1440 and downscaled with Lanczos before compression.

## [0.7.0] - 2026-11-08

### Added
- **Customer logos.** Every customer and rival gets a logo drawn from its name (badge shape, colour, mark and a monogram); no two share a colour and mark. They show on contract cards, the Overview, the rack inspector, the end screen's best deal and, up close, on rack tops in the hall.
- **Rack showroom.** The Supply drawer's platform picker is a turntable: pick a platform from a one-row strip and the rack on the turntable changes, with the front door and a cabling view as toggles, a card with the key numbers and a "can your hall take it" lamp, and silhouettes for platforms that have not shipped.
- **Tied and tagged cabling.** Rack rears show one cable per network port to the top-of-rack switch, run in vertical cable managers with ties and tags and modelled plugs, plus an NVLink spine on rack-scale systems; levels of detail by distance and preset.
- **Site screen.** Before a new game (and from Menu ▸ Change look) choose the floor (grey tile, white tile, black marble, oak parquet, dark walnut, steel plate, concrete, terrazzo, checker, anti-static green), the rack finish (black, white, brushed steel, graphite), the walls, the lighting and the accent colour, with a live 3D preview. Cosmetic only; saved with the game.
- **UI themes.** Four dark (Midnight, Graphite, Ember, High contrast) and three light (Paper, Sand, Mist), switchable live in Settings ▸ Display.
- **Guide clips.** Scripted looping clips (the loop, the showroom, the cabling, the looks, the themes) in the README, the wiki's "See it in action" page and the website, recorded by `scripts/gifs.sh`; `scripts/shots.sh` retakes the screenshots, now with close-ups.
- Wiki pages "See it in action" and "Make it yours".
- **Money line in the top bar.** Cash, revenue, burn and net per month, net worth, debt (only when you have a loan) and reputation sit in the top bar with tooltips; the bottom cards on the Overview are gone.

### Changed
- **Graphics card and auto settings.** Auto picks the best GPU Vulkan offers (the discrete one when present) and Ultra for high-end cards (RTX 3080/4070/5070 and up, RX 7800 XT/9070 and up), High for other discrete cards, Low for integrated. If a stale `VK_ICD_FILENAMES` pushes the game onto OpenGL, it restarts itself on the right GPU. Settings ▸ Graphics has a Graphics card choice (Auto, Discrete, Integrated) on Linux.
- Website scales up on 4K and high-density screens and uses the animated clip as its hero.
- The Site screen is shown for the first new game only; later games reuse the last look (Menu ▸ Change look edits it).
- The title screen warns when the game fell back to OpenGL on the integrated GPU (a stale `VK_ICD_FILENAMES` does this) and says how to fix it.
- **Font.** Chakra Petch (OFL) replaces Fira Code in the game, website and wiki: narrower and sharper at small sizes.
- **Start-up sound** is a soft low swell instead of a bright chime, about 6 dB quieter with almost nothing above 2 kHz.
- Website restyled: darker stat strip with coloured numbers, new Watch and Make-it-yours sections.
- README, website and wiki screenshots retaken with the textured hall.

## [0.6.0] - 2026-11-08

### Added
- **Graphics presets** (Potato, Low, Balanced, High, Ultra) with a first-run auto-detect (integrated GPUs and the Steam Deck start on Low), a 3D render scale with FSR so the interface stays sharp on weak GPUs at 4K, and a frame-rate limit. The game idles at a low frame rate while paused and in the background.
- **Settings in five tabs** (Display, Graphics, Audio, Accessibility, Controls): window mode, V-Sync, UI size (Auto by default), text-size boost, visible on/off switches, and a "Copy diagnostics" button.
- **Textured hall.** CC0 metal, plate, aluminium, plaster, rubber and floor textures replace the flat ceramic look; rack faces get depth and three detail levels; the hall has walls (the ones between you and the hall hide themselves) and the plant sits inside them.
- **Early renewals.** A happy customer puts the renewal offer on the board four months before the contract ends, so revenue does not fall off a cliff on the last day.
- A **title-screen backdrop** (a lit hall with racks), a splash image and an app icon.
- Smooth slide and fade transitions for drawers, workshops and modals (instant fades with reduced motion).
- Cluster billboards when zoomed out; per-rack labels appear when you are close, or when a rack is idle or down.
- `scripts/bench.sh`, a GPU benchmark (FPS, draw calls, video memory) with results in `docs/perf/bench.md`; the player wiki has a Performance and settings page; a bug-report template that asks for diagnostics; `CREDITS.md`.

### Changed
- Linux launcher ignores a stale `VK_ICD_FILENAMES` (which made Vulkan fail and the game fall back to OpenGL), starts on Vulkan and honours `GIGAWATT_GPU=dgpu|igpu`.
- Text is never smaller than 13 px at 1080p, and screens under 1080p scale the interface to native size instead of shrinking it.
- Late-start scenarios (the gold rush) get their first board review after one year, so doing nothing no longer wins. In Operator mode a company that is clearly growing passes a review it would otherwise miss; strike messages name next year's target.
- Mesh, material and picking work in the hall is shared and cached; the open screen refreshes at most a few times a second while the game auto-advances.
- Overview: counts are pluralised, Easy Path steps are pills, and the decision card fits its text. The Supercomputer screen shows BF16 for GPUs without FP8.

### Fixed
- "Unlocked: Customers" and "Unlocked: Supply" toasts at the start of every new game.
- Supercomputer topology text was unreadable in small windows.

## [0.5.0] - 2026-11-07

### Added
- **Investor board.** Margaux Vance, Dev Okonkwo and Ilse Brandt review your revenue each January from the second year on. Three missed reviews in a row and you are fired (Learner mode only warns).
- **Story.** A chapter card every January, 14 two-way decisions that lapse after three months, three rivals with their own headlines, and 19 customers who say something when they renew or walk.
- **Six endings** (IPO, acquired, steady independent, fire sale, bankrupt, fired) and a new end screen: revenue and cash charts, best deal, worst incident, rival comparison and a copyable summary.
- **Needs you now** card on the Overview: the single most urgent thing, with a button (customer about to walk, revenue cliff, understaffed, idle GPUs, board strike, pending decision).
- **Contract cards lead with the money:** monthly revenue, total value and profit after power; offers sort by profit.
- **Progressive unlocks:** a fresh Learner or Operator game shows Overview, Customers and Supply; the rest appear as they are needed.
- **Player wiki** at gigawatt.ing/wiki: 14 pages with screenshots, search, a FAQ and a glossary (source in `docs/wiki`, `node scripts/build-wiki.mjs`). GitHub Discussions for the community.
- Incident handbook in the Codex (the lesson behind each incident and dated event).
- The datacenter hum follows the hall: louder and brighter as it fills, pumps with liquid cooling, a dip on power-down.
- Playtest tooling: installed vs clustered GPUs and utilisation columns, anomaly rules, planner and builder personas, every persona on every scenario; `src/economy.balance.test.ts` pins the intended economy.

### Changed
- **Economy rebalanced.** Inference is priced off what a GPU-hour earns (bounded by real API prices); the spot market saturates and pays less for older generations; the top-of-generation price no longer climbs through 2027; understaffing costs availability; customers allow longer ramp windows while GPUs are scarce and grant one extension to a build that is visibly under way; ratings and scoring recalibrated.
- Easy Path orders missing power and cooling itself, alerts within a month when it is stuck, and gives up after 10 months instead of 16.
- HUD reduced to mode, speed, Next month and Menu; Overview sections collapse; rack labels show earning, idle, spot, burn-in or down, and idle racks get an amber plate.
- Incident log lines are short; the lessons moved to the Codex.
- Music: six tracks (the arcade chiptune is gone), encoded at a higher bitrate with a 3 second tail fade; loudness measured in `tools/audio/LISTENING.md`.

### Fixed
- Signed contracts could sit unassigned for a year because the Easy Path never ordered the plant a rear-door or liquid hall needed.
- Unit prices ($/GPU-hour, $/Mtok) were rounded to whole dollars on contract cards.

## [0.4.0] - 2026-11-07

### Added
- **Sound.** 33 synthesised effect cues (UI, banknote and coin money sounds, events and alarms), three audio buses (Music, SFX, Ambience), and volume and music-style controls in Settings.
- **Music.** Seven long, bass-heavy tracks (lo-fi hip-hop, dub techno, trip-hop, ambient, future garage, synthwave, dark ambient) chosen by a mood director: lo-fi on the title, a rotating mix while building, dark ambient during crises.
- **Persistent saves.** Saves are written to disk by the engine sidecar. The title screen has Continue, quitting saves, and the tutorial resumes where you left off.
- **Tutorial and hardware keynotes** with pre-orders at a launch premium.
- **Project website** with OS-aware downloads and a heat-lab calculator.
- `tools/audio/` generator for all sounds and songs (numpy, scipy, ffmpeg).

### Changed
- Design Lab motherboard redrawn with real-world part proportions.
- Rack tops stay dark so labels read; cluster colour and thermal state are shown as rails and dots.
- The supercomputer default fabric picks parts that speak the chosen technology.

## [0.3.0]

- Order cancel and reduce, top view with panning, drawer-based UI, gamepad and Steam Deck support.

## [0.2.0]

- Rivals and contract renewals, vendor frameworks, maintenance and burn-in policy, next-month preview.
- Economy rebalanced from scripted playtests; playtest harness and soak tests.
- Kinder rating tiers and MoE scale-up domains matching shipping racks.

## [0.1.1]

- Game over screen, save slots, Operations screen, long-form objectives, era events and disasters.
- Ending and score, bankruptcy, hardware lifecycle and resale, staffing, loan repayment.
- Machine ledger, expandable floor, deploy and cluster fixes.
