<p align="center">
  <img src="assets/branding/kord-icon-v1.png" alt="KORD icon" width="128">
</p>

# KORD

KORD helps teams win more WoW Forever battlegrounds through better coordination. Send enemy counts, call for reinforcements, and mark areas **Clear** from the map without typing mid-fight.

## Version 1.0.3

Settings → Guide is a scrollable reference for all four battlegrounds, including how to send a private order by clicking a teammate on the map. In Warsong Gulch, the centered objective row highlights taken flags and shows available carrier details and quick calls.

Manual coordination now has an initial set of objectives on all four battlegrounds: five Arathi Basin bases, three Warsong Gulch callouts, eight Alterac towers and bunkers, seven graveyards, two mines, four bosses and captains, and four Darkspear bases plus the center flag.

Arathi Basin and Warsong Gulch use editable draft marker positions. Alterac and Darkspear markers use recognized client POIs; when coordinates are unavailable, objectives remain accessible through `/kord objectives` and the battlefield panel’s Bases section, without guessed map placement.

Target: client **1.60.1 (71309)**, interface `16001`. Automated model and simulated-client tests pass. Actual multiplayer transport, map layout, POI recognition and capture timing require in-game validation.

## Features

- Compact map markers and a nearby action panel, with dark surfaces and turquoise accents.
- Optional short enemy pulses, reinforcement rings and Clean confirmation effects; disable them in **Settings → Animations**.
- English interface, location names and `[KORD]` announcements on every client language.
- Click a map point, a Bases icon in the battlefield panel, or `/kord objectives` to report 1, 2, 3, 4, 5 or 10 enemies or requested reinforcements.
- **Set priority target** marks one objective in gold for 120 seconds. Everyone can set it; the latest accepted target replaces the previous one.
- **Defend this base** requests 1, 2, 3, 4, 5 or 10 defenders, independently of enemy counts and general help. Help and defense requests expire independently 60 seconds after the latest accepted request of the same kind at that base. Expiration removes the request without sending Clean.
- Target and defense share the same anti-spam quota and mute rules. Both players need this updated addon to see these new map signals.
- **Clean** resets the enemy report to zero; reinforcement requests remain independent.
- Ten announcements per player per rolling twenty seconds, including Clean. No queue.
- Enemy reports expire after 30 seconds by default (configurable to 60 or 120); the KORD icon indicates no recent enemy report; green `0` indicates a reported clear zone.
- Latest received report wins per objective and report category; counts are not added together.
- **Settings → Muted Players** persists local mute/unmute across sessions. Muted senders cannot update your map or trigger KORD notifications. This does not hide their ordinary game chat.
- Visual alerts enabled, sound disabled by default; battleground chat is enabled so teammates without KORD can read announcements.
- Local simulation has separate state and sends no network messages.

## Coordination and base status

- **On my way** responses are tracked once per player, per Help/Defend request. Use the same response control to withdraw. The HUD shows requested players and volunteers separately.
- The request's author can **Cancel request** immediately. Renewed requests reset volunteers; late replies to the old request are rejected. Expiry and mute also remove responses.
- **Incoming** and **Under attack** are manual tactical signals. **Flag carrier spotted** is available for Warsong Gulch and Darkspear Islands.
- **Settings → Map & capture options** controls marker size (24/32/40), Edit positions, a one-time 10-second capture warning and its optional sound. Drag map markers while editing, then lock them. Positions are saved per map; edits do not change objective IDs used in messages.
- Base emblems appear on the map and in the Bases section at the top of the battlefield panel. Full original color means controlled; half color / half grayscale means the displayed faction is capturing. A right-to-left sweep loops during capture: blue for Alliance, red for Horde. It respects Settings → Animations and indicates activity, not remaining time. Tooltips state the faction and whether it is ours or the enemy. KORD's logo means state unavailable/neutral, not friendly ownership. Clean only clears a manual enemy count.
- Enemy counts retain their square with a small faction badge. The Bases section can open a report panel with the world map closed.
- All participants should install this version to use volunteer responses and cancellations. Ten-announcement quotas apply to these actions too.

## Private player orders

Left-click a teammate's native world-map dot to open **Private orders**. If several players overlap, select the recipient. Choose an objective and **Move to**, **Attack** or **Defend**, review the English message, then click **Send whisper**. Access the same menu through `/kord orders` or **Settings → Players → Private player orders**.

**Include current intel** adds fresh manual enemy/attack reports and known faction/capture information. Turn it off for a simple instruction. Estimated times retain `~`; unknown times are stated explicitly. Example: `[KORD] Please defend Farm. Under attack. 4 enemies reported. Horde capturing in ~12s.`

Whispers require a current group member and the current supported battleground. They share the ten-announcement/20-second quota, are never queued, and require no KORD installation on the recipient. Simulation prints locally without sending. Native right-click behavior is preserved. Actual map hit detection, combat compatibility and whisper delivery still need client validation; `/kord orders` is the fallback if native dots are unavailable.

## Capture countdowns

Friendly assaults display a countdown beside the objective on the world map and in the movable KORD HUD. This uses client POI state, independently of manual KORD reports. Client-provided remaining time takes priority; otherwise a newly observed assault uses an estimated 61 seconds in Arathi Basin, 301 seconds in Alterac Valley or 60 seconds in Darkspear Islands, prefixed with `~`.

If KORD loads during an assault without timing data, it displays **Capturing** rather than inventing a start time. At timer expiry it displays **Confirming** until the game reports the final state. The HUD then shows **Secured** for four seconds before removing capture information; active requests at that base remain. The HUD displays both factions: Horde captures in red, Alliance captures in blue. The world-map capture labels still show friendly assaults. `/kord test` includes a simulated Farm capture.

Forever's POI interpretation still needs in-game validation. See [map research](docs/MAPS.md) for the technical source. Darkspear ownership is read from faction widgets and localized POIs. Alterac tracking is limited to recognized objectives. Warsong Gulch uses manual flag callouts, without a base-capture countdown.

## Battlefield HUD

Visible inside battlegrounds or during explicitly enabled simulation, a standalone dark KORD panel with the logo groups active requests by base, with remaining times for Help, Defend, Target and enemy reports. Capture bars show **Horde in red** and **Alliance in blue**, with the faction name and countdown. It works with the map closed and replaces the earlier minimap-only capture panel.

The Bases section is integrated above active requests and captures, with clickable faction icons. It collapses and hides with the panel; no separate base menu sits below the minimap.

Drag the header to move it. **− / +** collapses or expands it; position and collapsed state are saved. Use **...** for Settings, or `/kord hud` to hide/show the panel. Settings has a **Battlefield panel: ON/OFF** option, saved across sessions. OFF hides the panel even in simulation; ending simulation outside a battleground hides it automatically. Long lists scroll; `/kord test` previews both faction colors. Use `/kord test wsg`, `/kord test av` or `/kord test di` to preview another map; runtime POI coordinates may be unavailable outside its battleground.

## Install and try

Copy the `KORD` directory into your client's `Interface/AddOns/` directory. The resulting path must be `Interface/AddOns/KORD/KORD.toc`. Restart the client if the addon is newly installed, then enable KORD in the addon list.

| Command | Action |
| --- | --- |
| `/kord` | Open Settings |
| `/kord test` | Toggle local simulation and open Arathi Basin's map |
| `/kord orders` | Open private player orders |
| `/kord status` | Print client, map and communication diagnostics |
| `/kord mute Player-Realm` | Mute a sender locally |
| `/kord unmute Player-Realm` | Restore a sender's alerts |

Click the KORD minimap icon to open or close Settings. Hold the left mouse button and drag it around the minimap; its position is saved across sessions. `/kord` remains available.

Click an objective on the map to open the report panel. Simulation stops on entering the world; `/kord test` also turns it off. Live transmission is permitted only while inside the supported battleground matching the report's map.

## Development and validation

```sh
python3 scripts/run_tests.py
python3 scripts/package.py
```

Tests use Lua 5.1/LuaJIT (the Python runner can use the system LuaJIT shared library on Linux). They validate rate limits, protocol handling, expiry, mute, initialization and transport boundaries with mocked WoW APIs. The package command writes `dist/KORD-1.0.3.zip`.

- `KORD/`: installable addon, split into map data, model, UI and runtime/communication.
- `tests/`: logic and simulated-runtime tests.
- `docs/MAPS.md`: map identifiers, sources and unverified positions.
- `docs/TESTING.md`: in-game acceptance checklist.
- `AGENTS.md`: contributor guidelines.

Repository: [rkdx7/KORD](https://github.com/rkdx7/KORD). The logo and in-game icon are available in `assets/branding/`; `KORD/Media/Icon.tga` is bundled for the addon list and KORD window headers. CurseForge publishing, final naming availability and a license are still pending. No third-party addon code or game artwork is bundled.

## Live sharing

KORD broadcasts new manual reports to teammates in the same battleground group using its registered addon channel. Accepted reports immediately refresh the map, battlefield panel and open whisper preview, even when public chat announcements are disabled. Enemy counts, Clean, requests, Target and volunteer responses are shared; private orders stay private. Ownership and capture timing come from each client's native observations.

Use `/kord status` on both clients to inspect submitted, accepted received and failed message counts, the last sender and any reported client restriction. Submitted is not a delivery acknowledgment. Muted senders, duplicates, outsiders and reports for another map are rejected. Simulation sends nothing. There is no replay of earlier reports for players who join or reload later.

Actual client delivery must be tested with two updated KORD installations in the same BG. With **Battleground chat** enabled, a click in the Signal panel invokes an instance-chat macro outside combat. In combat KORD submits the announcement through the regular instance-chat API, which WoW can restrict. Addon synchronization is handled separately. **Cries** and **Tactics** submit a nearby yell on click. Use `/kord status` to see the last chat channel and whether the client call failed. A submitted call does not confirm delivery. [Blizzard's generated API documentation mirror](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/ChatInfoDocumentation.lua) documents the two APIs.
