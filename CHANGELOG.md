# Simple LFG Forever v1.2.0

- **Interactive Fill Group (5) Suggestion Window**:
  - Replaced automatic blind inviting with a movable **Fill Group (5) – Suggestions** window opened after choosing your role (`Tank` / `Healer` / `DPS`).
  - Displays up to 4 recommended players with role icon, class icon, level, distance/proximity tier, and **Invite** / **Decline** buttons per player (plus **Invite All** and **Refresh**).
  - Clicking **Decline** (or when an invited player declines) immediately rotates in the next best alternative; accepted players still have their assigned roles set automatically via `UnitSetRole`.
- **Presence Whisper & Realm Suffix Fix**:
  - Fixed `"No player named '<Name> Forever' is currently playing"` chat spam by sending direct presence (`I`) and `ACK` addon whispers to the exact raw `CHAT_MSG_ADDON` sender, stripping `-Forever` realm suffixes cleanly in `SLFG.SplitRealm`, and suppressing transient offline notices from background presence handshakes.

# Simple LFG Forever v1.1.0

- **My Listing fixes & layout**:
  - Solo listings now properly sync selected roles (`TANK` / `HEALER` / `DAMAGER`) to Blizzard's `C_LFGListRoles.SetRoles` when publishing, and preserve the `ownListing` table reference in-place.
  - Removed the redundant dungeon dropdown above the dungeon checklist and laid out the dungeon checklist in two responsive columns.
- **Find Players — Recommended Filter**:
  - Added a **Recommended** checkbox (with detailed tooltip) that hides already-filled roles (1 Tank, 1 Healer, 3 DPS), filters out classes already present in your group, and progressively expands proximity tiers starting in the dungeon's own zone before moving to nearby zones.
- **Find Players — Auto-Fill (5)**:
  - Added an **Auto-Fill (5)** button with an optional **Min/Max level range**, role selector (**Tank / Healer / DPS**), and detailed tooltips.
  - Invites players without notes (avoiding special conditions), prioritizes open roles and closest zones, automatically invites alternatives on decline/errors or after 15s until the group reaches 5/5 (with a Stop toggle), and automatically assigns party roles (`UnitSetRole`) as players join.
- **Privacy**:
  - The Addon Network online tooltip now shows only the online player count instead of listing individual player names.

# Simple LFG Forever v1.0.0

- Whisper-free direct addon-to-addon applications (`SLFGF1` protocol) with live GPS distance in meters (`1 yd = 0.9144 m`) and zone-based fallback for non-addon players.
- Bidirectional **Find Groups** and **Find Players** browser with tri-state class/role filters, level range, playstyle filter, distance filter, sorting, and 30-second auto-refresh.
- Multi-language detection and filtering with client language flags (`DE`, `EN`, `FR`, `ES`, `IT`, `PT`, `RU`) and `C_LFGList` server filter integration.
- **Applications** tab for incoming applicants, outgoing applications, and group offers, plus optional Anti-Whisper-Spam catcher while listed.
- **My Listing** tab synced with both the Simple LFG mesh and Blizzard's native `C_LFGList`.
- Native Blizzard Group Finder side-tab integration, Minimap button, Addon Compartment support, keybindings, and **For Devs** protocol documentation tab.
- Explicit dungeon/activity selection on open (no automatic search of all dungeons) and animated radar/spinner search overlay.
