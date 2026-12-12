<p align="center">
  <img src="assets/branding/kord-icon-v1.png" alt="KORD icon" width="128">
</p>

# KORD

KORD helps your team communicate quickly, stay organized, and win more battlegrounds in **WoW Forever**. Click an objective on the world map or in the movable Battlefield panel to report what you see and tell teammates where help is needed.

KORD supports **Warsong Gulch, Arathi Basin, Alterac Valley, and Darkspear Islands** on **WoW Forever 1.60.1**. The interface, objective names, and announcements are in English.

## What you can do

- **Report enemies and call for backup.** Send an enemy count, request a specific number of defenders or reinforcements, or mark the area clear with **Clean**. Teammates can respond with **On my way**.
- **Set the next move.** Mark a priority target, tell the team to avoid an objective, or pick a spot to regroup. Send a private move, attack, or defend order by clicking a teammate on the map or opening `/kord orders`.
- **Act from the compact Nearby signal panel.** Report enemies as you approach an objective. Use faction-aware flag calls in Warsong Gulch and Darkspear Islands. While waiting for the match, greet the team using **Hello team!**.
- **Track objectives at a glance.** See faction ownership and capture countdowns above objective icons when timing data is available. The list below the icons stays focused on active signals. In Alterac Valley, announce tower and bunker destruction timers by faction.
- **Customize your interface.** Move or collapse the Battlefield panel, adjust map markers and alerts, mute individual KORD senders, and send nearby calls from **Cries** and **Tactics**.

Battleground chat announcements can reach teammates without KORD. Outside combat, clicking a chat action invokes the corresponding chat command. WoW blocks KORD from sending chat messages during combat. Sharing reports between KORD users depends on whether the client allows addon communication.

Open `/kord` for Settings and the in-game Guide, or `/kord test` for a local preview.

Current version **1.0.67** · [Changelog](CHANGELOG.md)

## Signal settings

- Optional short enemy pulses, reinforcement rings and Clean confirmation effects can be turned off in **Settings → General → Animations**.
- Messages and alerts use the `[KORD]` prefix by default. Turn on **Settings → General → Hide [KORD] prefix** to remove it. Pre-match greetings always go out without the prefix.
- Turn on **Settings → General → Short PvP callouts** for messages such as `Inc Farm`, `Farm: need 2 def`, and `Stop EFC!`. This setting also applies to whispers, quick calls, and capture alerts. Use it with either prefix setting.
- Click a map point, a Bases icon in the battlefield panel, or `/kord objectives` to report 1, 2, 3, 4, 5 or 10 enemies or requested reinforcements.
- **Set priority target** marks one objective in gold for 120 seconds. Everyone can set it; the latest accepted target replaces the previous one.
- **Defend this base** requests 1, 2, 3, 4, 5 or 10 defenders, independently of enemy counts and general help. Help and defense requests expire independently 60 seconds after the latest accepted request of the same kind at that base. Expiration removes the request without sending Clean.
- Target and defense respect the same mute rules. Both players need this updated addon to see these new map signals.
- **Clean** resets the enemy report to zero; reinforcement requests remain independent.
- Enemy reports expire after 30 seconds by default (configurable to 60 or 120); the KORD icon indicates no recent enemy report; green `0` indicates a reported clear zone.
- Latest received report wins per objective and report category; counts are not added together.
- **Settings → Muted Players** persists local mute/unmute across sessions. Muted senders cannot update your map or trigger KORD notifications. This does not hide their ordinary game chat.
- Visual alerts enabled, sound disabled by default; battleground chat is enabled so teammates without KORD can read announcements.
- Local simulation has separate state and sends no network messages.

## Coordination and base status

- **On my way** and **I’m here** distinguish volunteers still traveling from those who have arrived. Each player counts once per request. Use **Withdraw** to cancel your response.
- The request's author can **Cancel request** immediately. Renewed requests reset volunteers; late replies to the old request are rejected. Expiry and mute also remove responses.
- **Incoming** and **Under attack** are manual tactical signals. **Flag carrier spotted** is available for Warsong Gulch and Darkspear Islands.
- **Settings → Map & capture options** controls marker size (24/32/40), Edit positions, a one-time 10-second capture warning and its optional sound. Drag map markers while editing, then lock them. Positions are saved per map; edits do not change objective IDs used in messages.
- Base emblems appear on the map and in the Bases section at the top of the battlefield panel. Full original color means controlled; half color / half grayscale means the displayed faction is capturing. A right-to-left sweep loops during capture: blue for Alliance, red for Horde. It respects Settings → Animations and indicates activity, not remaining time. Tooltips state the faction and whether it is ours or the enemy. KORD's logo means state unavailable/neutral, not friendly ownership. Clean only clears a manual enemy count.
- Enemy counts retain their square with a small faction badge. The Bases section can open a report panel with the world map closed.
- Hover over a map marker or Battlefield panel icon to see up to four signals received in the last two minutes.
- Before a battleground starts, choose **Balanced plan** or **Fast push** in the Nearby panel to share an opening with your team.
- In Arathi Basin, the estimate above the scoreboard shows how many bases your team needs to hold to reach the score cap first under steady base control.
- Open **Settings → KORD Players** to see detected teammates in the current match. **Two-way confirmed** means both clients received addon messages. Click **Refresh** to check again. WoW’s addon communication restrictions can prevent detection and verification.

## Private player orders

Left-click a teammate's native world-map dot to open **Private orders**. If several players overlap, select the recipient. Choose an objective and **Move to**, **Attack** or **Defend**, review the English message, then click **Send whisper**. Access the same menu through `/kord orders` or **Settings → Players → Private player orders**.

**Include current intel** adds fresh manual enemy/attack reports and known faction/capture information. Turn it off for a simple instruction. Estimated times retain `~`; unknown times are stated explicitly. Example: `[KORD] Please defend Farm. Under attack. 4 enemies reported. Horde capturing in ~12s.`

Whispers require a current group member and the current supported battleground. Recipients can read them without installing KORD. Simulation prints locally without sending. Native right-click behavior is preserved. Actual map hit detection, combat compatibility and whisper delivery still need client validation; `/kord orders` is the fallback if native dots are unavailable.

## Capture countdowns

Capture countdowns appear above the objective icons in the movable KORD HUD and beside objectives on the world map where available. This uses client POI state, independently of manual KORD reports. Client-provided remaining time takes priority. A newly observed assault otherwise uses an estimated 61 seconds in Arathi Basin, 301 seconds in Alterac Valley or 60 seconds in Darkspear Islands, prefixed with `~`.

The HUD shows `--:--` when the remaining time is unknown or the timer elapses before the game confirms the outcome. The countdown disappears when the capture ends. The HUD displays Horde captures in red and Alliance captures in blue. `/kord test` includes a simulated Farm capture.

Forever's POI interpretation still needs in-game validation. See [map research](docs/MAPS.md) for the technical source. Darkspear ownership is read from faction widgets and localized POIs. Alterac tracking is limited to recognized objectives. Warsong Gulch uses manual flag callouts, without a base-capture countdown.

## Battlefield HUD

Use **KORD: ON/OFF** in the top-right of a supported battleground map or under **Settings → Battlegrounds**. All four maps start enabled. Turning a map off restores Blizzard’s objective icons and pauses KORD panels, messages, sharing, and simulation for that map. The map button stays available so you can turn KORD back on.

The KORD panel works with the map closed inside battlegrounds or during simulation. Its list groups active signals by objective and shows the remaining time for Help, Defend, Target and enemy reports.

The Bases section sits above the signal list and has clickable objective icons. It collapses and hides with the panel.

Drag the header to move it. **− / +** collapses or expands it; position and collapsed state are saved. Use **...** for Settings, or `/kord hud` to hide/show the panel. Settings has a **Battlefield panel: ON/OFF** option, saved across sessions. OFF hides the panel even in simulation; ending simulation outside a battleground hides it automatically. Long lists scroll; `/kord test` previews both faction colors. Use `/kord test wsg`, `/kord test av` or `/kord test di` to preview another map; runtime POI coordinates may be unavailable outside its battleground.

**Settings → Display** has independent scale and opacity controls for the Battlefield panel, Nearby panel and Alterac tower display. **Preview panels** opens a local preview outside battlegrounds.

## Install and try

Copy the `KORD` directory into your client's `Interface/AddOns/` directory. The resulting path must be `Interface/AddOns/KORD/KORD.toc`. Restart the client if the addon is newly installed, then enable KORD in the addon list.

| Command | Action |
| --- | --- |
| `/kord` | Open Settings |
| `/kord test` | Toggle local simulation and open Arathi Basin's map |
| `/kord pings` | View or assign native WoW ping shortcuts |
| `/kord strategy` | Temporarily disabled |
| `/kord orders` | Open private player orders |
| `/kord recap` | Reopen the last battleground recap in this session |
| `/kord status` | Print client, map and communication diagnostics |
| `/kord mute Player-Realm` | Mute a sender locally |
| `/kord unmute Player-Realm` | Restore a sender's alerts |

Click the KORD minimap icon to open or close Settings. Hold the left mouse button and drag it around the minimap; its position is saved across sessions. `/kord` remains available.

Click an objective on the map to open the report panel. Simulation stops on entering the world; `/kord test` also turns it off. Live transmission is permitted only while inside the supported battleground matching the report's map.

## Development and validation

Target client **1.60.1 (71309)**, interface `16001`. Check [map research](docs/MAPS.md) for marker coverage and [in-game validation](docs/TESTING.md) for multiplayer delivery, POI recognition, and capture timing.

```sh
python3 scripts/run_tests.py
python3 scripts/package.py
```

Tests use Lua 5.1/LuaJIT (the Python runner can use the system LuaJIT shared library on Linux). They validate consecutive reports, protocol handling, expiry, mute, initialization and transport boundaries with mocked WoW APIs. The package command writes `dist/KORD-1.0.67.zip`.

- `KORD/`: installable addon, split into map data, model, UI and runtime/communication.
- `tests/`: logic and simulated-runtime tests.
- `docs/MAPS.md`: map identifiers, sources and unverified positions.
- `docs/TESTING.md`: in-game acceptance checklist.
- `AGENTS.md`: contributor guidelines.

Repository: [rkdx7/KORD](https://github.com/rkdx7/KORD). The logo and in-game icon are available in `assets/branding/`; `KORD/Media/Icon.tga` is bundled for the addon list and KORD window headers. CurseForge publishing, final naming availability and a license are still pending. No third-party addon code or game artwork is bundled.

## Live sharing

KORD broadcasts new manual reports to teammates in the same battleground group using its registered addon channel. Accepted reports immediately refresh the map, battlefield panel and open whisper preview, even when public chat announcements are disabled. Enemy counts, Clean, requests, Target and volunteer responses are shared; private orders stay private. Ownership and capture timing come from each client's native observations.

Use `/kord status` on both clients to inspect submitted, accepted received and failed message counts, the last sender and any reported client restriction. Submitted is not a delivery acknowledgment. Muted senders, duplicates, outsiders and reports for another map are rejected. Simulation sends nothing. There is no replay of earlier reports for players who join or reload later.

Outside combat, KORD tries the instance-chat macro first and retries once through the chat API if WoW reports a block. If both attempts fail, KORD shows the message in its own window. Click **Open chat**, then press Enter to send the draft yourself. If chat is already active, use **Select text** to copy the message. In combat, KORD shows a local error. `/kord status` shows the last attempt and whether the client reports chat lockdown. [WoW Forever chat API documentation](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ChatInfoDocumentation.lua)

Addon synchronization is handled separately. **Cries** and **Tactics** submit a nearby yell on click. Actual chat and synchronization delivery still require a test in a live battleground.
