# Simple LFG Forever

A lightweight, bidirectional Looking For Group (LFG) addon for **WoW Forever 1.60.1** (`Interface: 16001`).

Simple LFG Forever eliminates whisper spam when forming groups by exchanging structured addon-to-addon applications, calculating live GPS distance to dungeon entrances in meters, and providing clean multi-language filtering.

## Features

- **Whisper-Free Direct Applications (Addon-to-Addon)**
  - When both players use Simple LFG Forever, clicking **Apply** sends a structured addon message (`SLFGF1`) directly to the leader's **Applications** tab — no chat whisper is sent.
  - Non-addon players can still be contacted via 1-click Whisper templates or the chat edit box.
  - Optional **Anti-Whisper-Spam Catcher** while listed: collects LFG-like whispers into the Applications tab and optionally hides them from chat.
- **Live Dungeon Distance in Meters**
  - Calculates exact distance in meters (`1 yd = 0.9144 m`, toggleable) from player world coordinates to the target dungeon/raid entrance across 58 WoW Forever activities.
  - Falls back to approximate zone-center distance (`~`) for non-addon players.
- **Language Detection & Filtering**
  - Automatically reads each addon user's client language (`DE`, `EN`, `FR`, `ES`, `IT`, `PT`, `RU`) and displays country flag icons.
  - Supports filtering by All Languages, Only My Languages, or any combination of languages (client-side + `C_LFGList.Search` server filter).
- **Bidirectional Search & Clean UI**
  - **Find Groups** and **Find Players** tabs with tri-state class/role filters, level range, playstyle filter, distance filter, sorting, and 30-second auto-refresh.
  - **Applications** tab for incoming applicants, outgoing applications, and group offers.
  - **My Listing** tab for publishing Group or Solo listings (synced with both the Simple LFG mesh and Blizzard's native `C_LFGList`).
  - **For Devs** tab documenting the `SLFGF1` interoperability protocol.
  - Native Blizzard Group Finder side-tab integration, Minimap button, Addon Compartment support, and keybindings.

## Installation

1. Download or clone this repository into your WoW Forever AddOns directory:
   ```
   <WoW Forever>\Interface\AddOns\SimpleLFGForever\
   ```
2. Ensure the folder is named `SimpleLFGForever` and contains `SimpleLFGForever.toc` directly inside it.
3. Restart the game or type `/reload` in chat.

## Usage

- **Open / Toggle**: Type `/slfg` or `/simplelfg`, click the Minimap button, or use the side tab on Blizzard's Group Finder.
- **Keybindings**: Configurable under *Keybindings -> AddOns -> Simple LFG Forever* (Toggle window & Open Applications tab).

## Project Structure

```text
SimpleLFGForever/
├── SimpleLFGForever.toc      # Addon manifest (Interface: 16001)
├── Bindings.xml              # Keybinding definitions
├── Core/
│   ├── Utils.lua             # Secret-value guards, Forever surname helpers, C_Traits spec reader
│   ├── DB.lua                # Account & per-character SavedVariables defaults
│   ├── Coords.lua            # World-coordinate transforms & dungeon entrance distance
│   ├── Language.lua          # Locale mapping, language tags, C_LFGList language filter
│   └── Engine.lua            # Presence, applications, C_LFGList + mesh merge, whisper catcher
├── Data/
│   └── Dungeons.lua          # 58 WoW Forever dungeons/raids & 50 zones with coordinates
├── Locales/
│   └── Locales.lua           # enUS, deDE, esES/esMX, frFR/frCA localizations
├── Net/
│   └── Comm.lua              # SLFGF1 addon message transport, hidden faction channel, rate limiter
├── UI/
│   ├── Style.lua             # Shared Blizzard chrome widgets, action lock, context menu
│   ├── Window.lua            # Main frame, side tabs, welcome screen, footer stats
│   ├── TabBrowse.lua         # Find Groups & Find Players browser + filter drawer
│   ├── TabApplicants.lua     # Incoming applications & outgoing applications/offers
│   ├── TabListing.lua        # My Listing & Settings panel
│   ├── TabDevs.lua           # Developer interoperability tab
│   ├── Toast.lua             # New applicant / offer notification toast
│   └── Launchers.lua         # Slash commands, minimap button, compartment, Blizzard LFG side tab
├── Textures/                 # Addon icons, GPS pin, direct badge, and language flags
└── DOCS/
    └── PROTOCOL.md           # SLFGF1 addon-to-addon protocol specification
```

## Developer Interoperability

Other LFG addons can interoperate with Simple LFG Forever using the `SLFGF1` addon message protocol. See [DOCS/PROTOCOL.md](DOCS/PROTOCOL.md) for the full specification.

## Build & Release

- **CI Checks**: Every push and pull request runs `bash tools/check/all.sh` (Lua 5.1 syntax, `luacheck`, headless data/locale load check, LF line-ending check, and release ZIP validation).
- **CurseForge & GitHub Release**: Pushing a version tag (e.g. `git tag v1.0.0 && git push origin v1.0.0`) or running the **Release to CurseForge** workflow manually packages `SimpleLFGForever-<version>.zip` via `tools/release_curseforge.py` and publishes it to CurseForge (Project ID `1883982`) and GitHub Releases. Requires the `CURSEFORGE_TOKEN` repository secret.

## License

[MIT](LICENSE)
