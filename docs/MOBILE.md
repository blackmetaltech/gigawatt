# Android and iOS

What is in the project, what works, and what is missing before a store build.

## Done
- **Layout.** `godot/game/layout.gd` picks the phone layout on Android and iOS (screens under 3.6 inches on the short side) and the handheld layout on tablets. The phone layout is landscape-only (`display/window/handheld/orientation=4`, sensor landscape; 6 would mean any orientation, iOS preset: landscape left and right). Touch input: one-finger pan and tap, two-finger pinch and orbit (`world/hall_view.gd`). Check any layout on a desktop with `GW_LAYOUT=phone` and a 2400x1080 window.
- **Engine transport.** `src/bridge.ts` serves the engine over a loopback socket with `--port N` (or `GW_ENGINE_PORT`), and `godot/engine/bridge.gd` connects to it when it cannot spawn a process (Android, iOS; port from the `gigawatt/engine_port` project setting, default 47820). Verified on desktop: start `node godot/sidecar/bridge.mjs <save dir> --port 47823`, then `GW_ENGINE_PORT=47823 godot --path godot`.
- **Export presets** for Android (arm64, Gradle build, package `ing.gigawatt.game`) and iOS (project export, same bundle id) in `godot/export_presets.cfg`; `sidecar/*` is included in the package.

## iOS: in-process engine options (investigated, spike run)
`tools/ios-qjs-spike` builds the engine (`src/engine/protocol.ts` `handle()`, no `node:` imports, in-memory `localStorage`) as one ES2020 script and runs it in QuickJS. Measured here (x86_64 Linux, native QuickJS 1.19.4 via pip, quickjs-emscripten 0.32 wasm, reference Node 22): the bundle loads (60 ms native), `init` 20-45 ms, a 24-month `autoplay` plus state hash returns responses **byte-identical to Node** (ping, init, reset, autoplay, hash, act, hash), autoplay takes about 1.1 s in QuickJS vs 0.4 s in Node. The only gap is `Intl`: QuickJS lacks it, so the entry adds a small en-US `Number#toLocaleString` polyfill (without it log text and the state hash differ by thousands separators). Not measured: an iOS device, JavaScriptCore, or the Godot side.
Plan: (1) a Godot iOS plugin (Swift or C++ GDExtension) that embeds either JavaScriptCore (system framework, no size cost, interpreter only on iOS) or QuickJS (small, deterministic, portable to Android too), loads `engine.qjs.js`, and exposes `handle(line) -> line`; (2) add a transport in `godot/engine/bridge.gd` that calls the plugin directly instead of the loopback socket (or keep the socket, served by the plugin); (3) storage: replace the `node:fs` `localStorage` with host callbacks that write through `BmSave` (atomic writes, `.bak1`), since the kit's snapshots and the Saves panel read those files; (4) build `engine.qjs.js` in the sidecar check next to `bridge.mjs`. Alternative: the nodejs-mobile iOS framework (same code path as Android, bigger binary, App Store review of embedded Node is usually fine); needs a Mac to build. Every `act` returns the whole ~39 KB state, so the plugin call should avoid re-encoding.

## Back and background
`BM.back_requested` closes the top dialog, then leaves the drawer, then opens the pause menu (never quits; on the title it quits). `BM.focus_lost` sets the speed to pause and writes the autosave; the clock stays paused when you return. Checked on a desktop by sending the Back notification with the Saves sheet over Settings: Back 1 closed only the sheet, Back 2 Settings, Back 3 opened the menu. Layouts checked at 844x390, 720x1280, 1080x2400 (BM_FORCE_MOBILE=phone) and 2560x1600 (tablet), Settings and the Saves sheet; `GW_SAVES=1` presses the Settings Saves button for a screenshot.

## Missing
- **An in-process Node.** Phones cannot spawn `node`. The engine is plain JavaScript, so the plan is [nodejs-mobile](https://github.com/nodejs-mobile/nodejs-mobile): an Android plugin (AAR, Godot plugin v2) and an iOS framework that start Node on a background thread with `sidecar/bridge.mjs <user data dir>/saves --port 47820` before the game connects. Not built or run here.
- **Signing and stores.** An Android keystore, Play Console listing, an Apple developer account, provisioning and TestFlight.
- **Testing on devices.** Nothing has run on a real phone or tablet; the phone layout has only been checked in desktop windows at 2400x1080.
- **Performance.** Mobile GPUs need the Potato or Low tier by default; the tier auto-detect has not been tuned for them.

## Android build (v0.10.0 alpha 7)
`scripts/build-android-native.sh` installs the Gradle template, fetches nodejs-mobile, builds the JNI shim (`godot/android/native/gwnode.cpp`) and copies the Java `NodeRunner` in; then `godot --headless --path godot --export-debug Android build/android/GIGAWATT-debug.apk` produces an APK (arm64-v8a; set `architectures/x86_64=true` for an emulator).
- **Verified on a Pixel 9a (Android, Mali-G715, Vulkan Mobile):** the APK installs, Node starts in-process (`engine listening on 127.0.0.1:47820`), the game connects, and the Home screen renders in landscape (activity orientation `USER_LANDSCAPE`) at 2424x1080.
- **Emulator:** the x86_64 emulator (SwiftShader graphics) crashes inside Godot's native library a few seconds after start; the phone does not, so treat that as an emulator problem.

## Touch and responsive layout (v0.8.1, refined in v0.9.0 to v0.10.0)
- **Touch is a first-class input**, like mouse+keyboard and gamepad: `game/touch_scroll.gd` scrolls any list by dragging from anywhere (cards and buttons included; a drag that starts on a button cancels the tap), scrollbars are hidden on touch, and buttons are at least 52 logical px tall.
- **Drawers resize.** Every drawer has a divider with a pill grip on its edge (`ui/drawer_grip.gd`): drag it to size the drawer (phones start at 30% of the width, the choice is saved), tap it to fold the drawer away. Works on every layout, not only phones.
- **Responsive text.** `game/wrap_guard.gd` wraps any label or button inside a scrolling screen that is wider than the screen's visible width; header rows flow onto several lines (`Kit.head_row`), and every touch screen sits in a `ScreenScroll` so nothing is cut off (it scrolls).
- `GW_AUDIT=1` prints controls that are squeezed to a sliver and stretched tall; `GW_LAYOUT=phone` with a 2424x1080 window previews the phone layout on a desktop.
- Halls have no walls at all (open plan); the Walls option was removed from the site picker.
- **Android Back** closes the top dialog, then leaves the drawer, then opens the pause menu; it never quits. The game autosaves when the app is paused. The camera has on-screen buttons (zoom, top, heat, tags) because touch has no wheel or hotkeys.
- **Safe area.** The interface sits inside the display's safe area (camera cut-outs, rounded corners) plus a small margin on phones (`GW_INSET="l,t,r,b"` previews it on a desktop).
- **Reflowing columns.** Multi-column screens (Design, Procure, Codex) stack when narrow (`Kit.cols_row` / `Kit.fit_split`); the Supercomputer builder on touch is one row of cards you swipe left and right, each card scrolling up and down.
- Scroll positions are restored the same frame after a screen rebuild (no jump to the top when you toggle a button); touch-scroll picks the innermost list that can still move that way and ignores lists covered by a pop-up.

## Releasing the APK
The release workflow does not build the APK (it needs the Android SDK, the NDK and a signing key); it is built and attached by hand:
1. `scripts/build-android-native.sh` (fetches nodejs-mobile, builds the JNI shim).
2. Set `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` and `_PASSWORD` to a keystore, then `godot --headless --path godot --export-release Android build/android/GIGAWATT-<ver>-android.apk`. v0.8.1 was signed with a certificate made from a personal RSA key (a temporary PKCS12 keystore, deleted afterwards); keep using the same key so updates install over earlier builds.
3. `gh release upload <tag> <apk>`, add its line to `SHA256SUMS.txt`, and the site picks the `.apk` up on its own.
