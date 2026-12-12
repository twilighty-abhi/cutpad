# CUTPAD

**A DIY Stream-Deck-style macropad for the Mac: six keys, a knob and a tiny OLED that change with the app you're in.**

<p align="center">
  <img src="docs/images/cutpad-render.png" alt="CUTPAD in its 3D-printed Pebble case: six dark keys, a black jog knob and an OLED showing the CODE profile" width="820">
</p>

CUTPAD is a Seeed XIAO RP2040 running CircuitPython, wired to six mechanical switches, an EC11 rotary encoder and a 128×64 OLED. **CutPad.app**, a native macOS menu-bar app, edits its profiles, switches them as you change apps, mirrors live state (mic, camera, volume) onto the screen, and controls Google Meet and Zoom calls through a small browser extension. AI agents can configure it too, through the `cutpad` CLI or its MCP server.

<p align="center">
  <img src="docs/images/editor-key.png" alt="The CutPad editor: profiles on the left, the pad in the middle, the action library on the right" width="820">
</p>

<p align="center">
  <img src="docs/images/pad-resolve-edit.png" alt="Pad showing the DaVinci Resolve EDIT profile" width="270">
  <img src="docs/images/pad-meet.png" alt="Pad showing a meeting profile with live mic state" width="270">
  <img src="docs/images/pad-agent.png" alt="Pad showing the AGENT profile for coding agents" width="270">
</p>

The images above are renders of the pad (its [3D-printed case](enclosure/README.md), rendered by `enclosure/render/render.sh`) and the app. Here is the real thing:

<p align="center">
  <img src="docs/images/build-top.jpg" alt="A finished CUTPAD from above: white printed case, white knob, six textured keycaps and the OLED showing the BROWSER profile at VOL 25%" width="270">
  <img src="docs/images/build-side.jpg" alt="The same CUTPAD from the side on a desk, showing the case tilting toward the user" width="270">
  <img src="docs/images/build-glow.jpg" alt="CUTPAD with the room lights off, glowing orange, the OLED showing VOL 93%" width="270">
</p>

> **Photos of your builds are very welcome**: open a pull request that adds one to `docs/images/` and links it here.

## Features

**The pad**
- 6 keys in a 3×2 grid, each with a label on the OLED, an optional "toast" when it fires, and an optional **hold + turn** scrub (hold a key, turn the knob: walk undo history, nudge clips, switch tabs).
- A knob with separate slow and fast-spin actions and a press action. **Hold the knob and turn** to pick any profile.
- Keys and the knob can have a **double-click** action (tap for UNDO, double-click for REDO), with an adjustable double-click speed.
- Keys can need a **double tap** (for LEAVE, QUIT and the like), show **live labels** (mic, camera, speaker mute, clock), and fire key chords, media keys, typed text, J/K/L shuttle, profile switches or multi-step macros.
- Profiles live on the pad, so it keeps working when the app isn't running. The NeoPixel shows each profile's colour.
- A boot animation, and **screen care** against OLED burn-in: the screen dims, runs a screensaver (snake, pong, game of life, matrix rain, fireworks and more, or cycle through them) and turns off when idle.
- **When your Mac sleeps or locks**, the pad shows an **About** screen: who made it, plus nerdy live facts about the device (RP2040 clock, CPU temperature, uptime, free RAM, key presses and knob clicks since boot). Any screensaver can be picked instead.
- **No disk on your Mac**: the pad hides its CIRCUITPY drive and gets profiles over USB serial, checked with a CRC, so there's no "Disk Not Ejected Properly" warning. `cutpad drive` shows the drive for firmware updates.

**CutPad.app (macOS 14+)**
- Stream-Deck-style editor: pick a key on a picture of the pad, edit it, and **drag actions from a searchable library** of about 280 presets (media, system, apps, websites, meetings, editing apps and more).
- Profiles follow the frontmost app (DaVinci Resolve, darktable, Figma, VS Code, Xcode, browsers and so on), with a fallback for everything else.
- **Only the profiles you use**: switch each profile on or off for the pad, and the knob picker lists just the profiles for the app in front plus your manual ones.
- **Apply to Pad**: edits collect on the Mac and go to the pad in one step when you click Apply to Pad (⌘S); automatic sending is optional. Import and export profiles as `.cutpad` files.
- **Live mirroring**: the volume knob shows the real output level, MIC/CAM keys show the real mute and camera state.
- Mac-side actions: open an app or URL, run a shell command, AppleScript or Shortcut, mute the mic, take a meeting screenshot.

**Meetings**
- During a Google Meet or Zoom web call the pad pins a meeting profile automatically.
- With the **CutPad Meeting Bridge** extension (Chromium browsers), MIC, CAM, HAND and LEAVE press the call's own buttons, even in a background tab, and the OLED shows the call's real state.

**AI agents**
- A local control API, the `cutpad` CLI and an MCP server (`cutpad mcp`) let Claude Code or any MCP client read and edit profiles safely, with validation and undo. See [AGENTS.md](AGENTS.md).

## How it works

```mermaid
flowchart LR
    subgraph Pad["CUTPAD (XIAO RP2040, CircuitPython)"]
        FW["firmware/code.py<br/>profiles.json"]
    end
    subgraph Mac["Mac"]
        APP["CutPad.app<br/>(menu bar + editor)"]
        EXT["Meeting Bridge extension<br/>(Meet / Zoom tab)"]
        CLI["cutpad CLI"]
        MCP["cutpad mcp<br/>(AI agents)"]
        APPS["Frontmost app<br/>(Resolve, VS Code, ...)"]
    end
    FW -- "USB HID: keys, media" --> APPS
    FW <-- "USB CDC data port:<br/>APP, PIN, LABEL, VALUE / RUN, EV" --> APP
    APP -- "sends profiles.json<br/>(USB serial)" --> FW
    EXT <-- "WebSocket 127.0.0.1:47613" --> APP
    CLI <-- "Unix socket (0600)" --> APP
    MCP <-- "Unix socket (0600)" --> APP
```

- Key chords, media keys and typed text go straight from the pad to the Mac as a USB keyboard, so they work with or without the app.
- The app talks to the pad over a second USB serial port: it sends the frontmost app, live labels and values; the pad sends back host actions (`RUN`) and raw key events.
- Profiles are edited in the app and sent to the pad over USB serial when you click Apply to Pad; the pad stores them in `profiles.json` and reloads. The pad hides its CIRCUITPY drive, so no disk appears on the Mac (`cutpad drive` shows it for firmware updates).

The protocol and the profile schema are specified in [spec/SPEC.md](spec/SPEC.md).

## Hardware

| Part | Notes |
|---|---|
| Seeed Studio XIAO RP2040 | Any USB-C cable with data |
| 6× MX-style mechanical switches + keycaps | Wired active-low to GND |
| EC11 rotary encoder with push switch + knob | |
| SSD1306 0.96" 128×64 I2C OLED | Address 0x3C |
| Hook-up wire, or the PCB | A 3D-printable case is in [`enclosure/`](enclosure/README.md), and a PCB that fits it is in [`hardware/pcb/`](hardware/pcb/README.md) |

Pinout, a colour-coded [wiring diagram](docs/images/wiring.png) and assembly tips: **[docs/hardware.md](docs/hardware.md)**.

## Quick start

### 1. Flash the firmware
1. Install CircuitPython 10.x on the XIAO RP2040 (hold **BOOT** while plugging it in, then drop the UF2 onto the `RPI-RP2` drive).
2. Copy the libraries `adafruit_hid`, `adafruit_displayio_ssd1306`, `adafruit_display_text` and `neopixel` into `CIRCUITPY/lib`, and `firmware/screensaver.mpy`, `firmware/profile_loader.mpy` and `firmware/padfs.mpy` there too.
3. Copy `firmware/boot.py`, `firmware/code.py` and `firmware/profiles.json` to the root of `CIRCUITPY`, then unplug and replug the pad (`boot.py` only takes effect after a hard reset). From then on the CIRCUITPY drive stays hidden; see [docs/firmware.md](docs/firmware.md#the-hidden-circuitpy-drive) to show it for updates.

Details and troubleshooting: **[docs/firmware.md](docs/firmware.md)**.

### 2. Install CutPad.app
Needs macOS 14 or later and Xcode or the Command Line Tools.

```sh
git clone https://github.com/twilighty-abhi/cutpad.git
cd cutpad/app
./build_app.sh --install
```

This builds the app, installs it to `/Applications` (or `~/Applications`), links the `cutpad` CLI onto your PATH and launches it. CutPad lives in the menu bar; the **Setup** window checks the pad, the extension and permissions, with a button to fix each one. Prefer a disk image? Run `./build_app.sh --dmg` and drag CutPad from `app/build/CutPad-<version>.dmg` onto Applications, or download the DMG from a GitHub release or CI run when one is available (it isn't notarized, so right-click › **Open** it the first time). More options, signing and permissions: **[docs/app.md](docs/app.md)**.

<p align="center">
  <img src="docs/images/setup-window.png" alt="The Setup window" width="420">
  <img src="docs/images/menu-bar.png" alt="The menu bar menu" width="250">
</p>

### 3. Load the Meeting Bridge extension (optional, for Meet and Zoom web)
1. Open `chrome://extensions` (or your Chromium browser's extensions page; in Dia, `dia://extensions`).
2. Turn on **Developer mode**, click **Load unpacked** and choose the `extension/` folder (Setup › **Show Extension Folder** reveals the copy inside the app).
3. If your browser keeps extensions per profile, load it in every browser profile you take calls in.

See [extension/README.md](extension/README.md) for what it reads and its privacy guarantees.

### 4. CLI and MCP (optional)
```sh
cutpad status
cutpad profiles
claude mcp add cutpad -- cutpad mcp     # Claude Code; other MCP clients run `cutpad mcp` over stdio
```

## Using the pad

- **Knob:** turn for the profile's knob action (spin fast for the coarse version), tap for its press action, **hold + turn** to choose a profile and release to confirm.
- **Keys:** tap for the action shown on the OLED. If the screen shows a scrub name while you hold a key, **hold + turn** the knob for it. Keys marked confirm (like LEAVE) need a double tap. Keys with a double-click action fire it on two quick taps; a single tap on them fires a moment later.
- A `*` in the header means CutPad.app is connected. Without the app, profiles still work but don't switch automatically, and Mac-side actions show `NO APP`.

## Default profiles

Every profile is editable in CutPad.app. Profiles bound to an app are selected automatically when that app is in front.

| Profile | Selected for | Highlights |
|---|---|---|
| EDIT / FINE / COLOR | DaVinci Resolve | ripple trims, blade, markers, J/K/L shuttle, undo-history scrub; COLOR has nodes, stills, wipe. Picking one by hand jumps Resolve to the matching page. |
| IMOVIE | iMovie | split, trim to playhead, detach audio |
| DT CULL / DT EDIT | darktable | reject, star ratings, copy/paste edits, next/previous image |
| FIGMA | Figma | frame, text, group, component; knob zooms |
| CODE | VS Code, Zed | command palette, go to file, terminal, comment, search, definition; knob switches tabs, press saves |
| XCODE | Xcode | build, run, stop, test, open quickly, comment |
| AGENT | Terminal, Claude, T3 Code | YES (1), ALWAYS (2), STOP (Esc), MODE (⇧⇥), CONT (types "continue"), screenshot to clipboard; knob picks options, press = Enter |
| BROWSER | Chrome, Safari, Firefox, Arc, Dia, Brave, Edge | global play/pause (hold+turn switches tabs), close/reopen tab, back/forward, area screenshot; knob scrolls |
| MEET / ZOOM | pinned during a call | MIC (live mute state), camera, chat, screenshot, LEAVE (double tap); ZOOM adds HAND |
| LAUNCH | by hand (DESKTOP › APPS) | one key per app you launch often (edit to taste) |
| MEDIA | Music, Spotify, VLC, QuickTime, TV, Podcasts | prev/play/next, mute (lights when muted), stop (hold+turn = brightness), YouTube Music; knob = volume, press = play/pause |
| DESKTOP | everything else | previous/next track, mute, screenshot, Spaces; knob is volume |

Full key-by-key list: [docs/profiles.md](docs/profiles.md).

## Configuring

<p align="center">
  <img src="docs/images/editor-knob.png" alt="Editing the knob of a profile" width="720">
</p>

- **Editor:** open it from the menu bar (**Open CutPad…** or **Edit Current Profile…**). Profiles are on the left, the pad in the middle, the action library on the right. Click a key or the knob (or press it on the pad) to edit its label, action, hold + turn scrub, double-tap confirm and live label. **Test** runs the action on your Mac.
- **Library:** search about 280 actions, knob presets and profile templates. **Drag** one onto a key or the knob, or double-click to put it on the selected slot.
- **New profiles** start from a template (blank, copy of the current one, generic app, media, video editing, meeting and more) and can be bound to any installed app.
- **Apply to Pad:** changes are saved on the Mac as you edit; the toolbar's **Apply to Pad** button (⌘S) sends them to the pad. Turn on automatic sending in Settings › General if you prefer.
- **Share and back up:** export profiles as a `.cutpad` file and import them on another Mac.

Settings, meeting mode and permissions are covered in [docs/app.md](docs/app.md); the profile format in [docs/profiles.md](docs/profiles.md).

## For AI agents

Agents configure the pad through the running app, so every change validates, autosaves, syncs and can be undone.

```sh
claude mcp add cutpad -- cutpad mcp
cutpad key set desktop 3 --open-app Figma
cutpad knob set desktop --preset knob.volume
cutpad undo
```

[AGENTS.md](AGENTS.md) has the concepts, recipes, the full CLI reference and the MCP tool list. A Claude Code skill lives in [.claude/skills/cutpad/SKILL.md](.claude/skills/cutpad/SKILL.md).

## Repository layout

| Path | What |
|---|---|
| `firmware/` | CircuitPython firmware: `code.py`, `boot.py`, `profiles.json`, and the precompiled modules (`screensaver`, `profile_loader`, `padfs`) |
| `app/` | CutPad.app (SwiftUI, Swift Package). `build_app.sh` builds, tests, packages and installs; `packaging/` holds the DMG, icon and uninstall scripts |
| `cli/` | The `cutpad` CLI and MCP server (Swift, Foundation only) |
| `extension/` | CutPad Meeting Bridge, a Manifest V3 extension for Google Meet and Zoom web |
| `spec/` | `SPEC.md`, the contract between firmware, app, extension and CLI; `make_defaults.py` generates `profiles.default.json` |
| `docs/` | Hardware, firmware, app and profile guides, and images |
| `enclosure/` | The 3D-printed "Pebble" case (OpenSCAD source, STLs) and `render/`, the realistic product render |
| `backup/` | The original v1 "OLED Macro Station" firmware, kept for reference |
| `AGENTS.md` | Guide for AI agents and scripts |

## Development

```sh
# App: headless self-test, then a release build in app/build/CutPad.app
cd app && ./build_app.sh --test

# App: debug build and run from source
cd app && swift build && .build/debug/CutPad

# CLI on its own
cd cli && swift build && .build/debug/cutpad --help

# Extension tests (Node 22+, jsdom)
cd extension && npm install && npm test

# Regenerate spec/profiles.default.json and the minified firmware/profiles.json
python3 spec/make_defaults.py
```

`spec/SPEC.md` is the source of truth: change it first when a change crosses the firmware, app, extension or CLI boundary. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Troubleshooting

| Problem | Try |
|---|---|
| The app says the pad isn't connected | Make sure `boot.py` is on CIRCUITPY and you replugged the pad after copying it; the app needs the second (data) serial port. Use a data USB cable. If macOS asks "Allow accessory to connect?", click Allow. |
| I need the CIRCUITPY drive (firmware update) | `cutpad drive`, Settings › Device › Show CIRCUITPY Drive, or hold the knob while plugging the pad in. Replug to hide it again. |
| OLED stays blank | Check SDA = D4, SCL = D5, 3V3 and GND, and that the display is at address 0x3C. Open the serial console to see the error. |
| `PROFILE ERR` on the pad | `profiles.json` has a problem; the pad keeps working with what it could load. The app's Device pane shows the `ERR` lines. |
| Mac actions show `NO APP` | CutPad.app isn't running or isn't connected. |
| Meeting keys show `NEED EXT` | Load the Meeting Bridge extension in the browser you take the call in. After updating it, click reload on its card. |
| A permission prompt was denied | Turn it on in System Settings › Privacy & Security, then quit and reopen CutPad. To start over: `tccutil reset All com.cutpad.app`. |
| Permissions reset after every rebuild | The build was signed ad-hoc. See *Signing* in [docs/app.md](docs/app.md). |

For a log, quit CutPad and run `CUTPAD_DEBUG=1 /Applications/CutPad.app/Contents/MacOS/CutPad`. The app's Device pane shows the same serial log.

## Contributing, security and license

- Contributions are welcome: read [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md).
- Please report vulnerabilities privately, as described in [SECURITY.md](SECURITY.md).
- CUTPAD is licensed under the [GNU General Public License v3.0](LICENSE).

## Credits

- [CircuitPython](https://circuitpython.org) by Adafruit and its contributors.
- Adafruit's CircuitPython libraries: [adafruit_hid](https://github.com/adafruit/Adafruit_CircuitPython_HID), [adafruit_displayio_ssd1306](https://github.com/adafruit/Adafruit_CircuitPython_DisplayIO_SSD1306), [adafruit_display_text](https://github.com/adafruit/Adafruit_CircuitPython_Display_Text) and [neopixel](https://github.com/adafruit/Adafruit_CircuitPython_NeoPixel).
- [Seeed Studio](https://wiki.seeedstudio.com/XIAO-RP2040/) for the XIAO RP2040.
- Inspired by the Elgato Stream Deck. CUTPAD is not affiliated with Elgato, Blackmagic Design, Google, Zoom or Apple.
