# In-game alpha validation

No real-client checks have been completed yet. Record client version, addons enabled, observed result and any Lua error for each check.

## Load and UI

1. Install `KORD/`, restart WoW, enable the addon and run `/kord status`.
2. Confirm client 1.60.1 (71309), expected interface 16001 and registered communication.
3. Run `/kord`; check Settings, checkboxes, report lifetime and the scrollable Muted Players list.
4. Run `/kord test`. The Arathi Basin map should show five interactive points. Check placements against the map; they are provisional.
5. Click each point and try both count rows and Clean. No messages should appear to other players. The local chat should label each report SIMULATION.
6. Check resized and zoomed maps, with OpenMap enabled and disabled. Ensure native map clicks and controls still work. Check combat restrictions in game.
7. Close a panel with its close button or Escape. Change maps: stale objective panels must close.

## Counts, expiry and anti-spam

1. Submit an enemy report, then a reinforcement request. Verify both values are retained.
2. Press Clean: enemies become Clear, while the reinforcement request remains.
3. Attempt eleven announcements within twenty seconds. Only ten succeed; the eleventh displays a wait time. No delayed announcement should appear.
4. Wait for report expiry. The count is replaced by the KORD icon, never automatically by zero or Clear.
5. Change enemy report lifetime and submit a new enemy report. Confirm the new lifetime applies only to enemy reports. Help and defense requests expire after 60 seconds, targets after 120 seconds.

## Two-player battleground test

1. Both players install KORD, disable simulation and join the same Arathi Basin match.
2. Player A sends an enemy count. Player B should see one update, a visual alert, and the English chat announcement. There should be no echo loop.
3. Enable sound on B and verify it once. Disable visual alerts and verify map state still updates.
4. B mutes A using their full Player-Realm name. A's enemy, Clean and reinforcement reports must not update B's map or trigger KORD alerts. Previously visible reports from A are removed. Normal game chat is unaffected.
5. Reload B's UI: the mute must persist. Unmute A and verify a new report is accepted.
6. Test independent quotas for A and B, and two conflicting reports for the same point: last received value wins rather than summing counts.
7. Leave and rejoin: old match reports must disappear. A report for a different map or a non-group sender must not be accepted.

## Outstanding scope

- Validate communication and map APIs against the actual Forever client; mocks cannot establish compatibility.
- Verify exact objective positions and add the other three battlegrounds.
- Observe behavior when the game's own chat throttle rejects an announcement.
- Check pin scaling and overlapping native objective icons before expanding the UI.

## Refreshed UI and effects

- Confirm compact markers, legible counts and the nearby action panel at the edges of the screen and at different map zoom levels.
- Report enemies: one short red pulse. Request help: two turquoise rings. Clean: a green sweep and check. Effects end within 0.8 seconds and never repeat because of map refreshes.
- Disable Animations in Settings during an effect: it stops immediately. New reports still update counts without effects.
- Check the 0.14-second panel fade, hover and click feedback.
- Muted Players displays one Unmute button per row; verify long lists scroll.
- These visuals have not yet been verified in the real client.

## Priority target and defense

- Click a base and choose Set priority target: verify the gold TARGET label and English announcement. Set another base: only the new one remains the target. It expires after 120 seconds.
- Use Defend this base: verify the selected defender count in the chat and map. Enemy reports, general help and Clean must not erase the defense request.
- Test both actions from a muted teammate, after exhausting the ten-message quota and in local simulation.
- Both clients must run the updated build to display these new signals.

- Submit help and defense requests, refresh one after 40 seconds: the untouched request disappears at 60 seconds, the refreshed one at 100 seconds. Confirm no automatic Clean message and no change to enemy counts or target.

## Minimap launcher

- After reload, check the KORD icon at the top-left edge of the minimap. Click to open Settings, then click again to close it.
- Verify its English tooltip and visibility with your minimap addons enabled; check that it does not overlap another button.

- Drag the minimap icon around the full perimeter with the left mouse button. Releasing must not open Settings. Reload and verify the saved position, including with UI scaling enabled.

## Capture timers on both maps

- In Arathi Basin, observe a neutral/controlled base before your team assaults it. Confirm the countdown appears beside the objective and below the minimap even with the world map closed.
- Check the `~` estimate against the actual game capture; client-supplied time should take priority.
- Confirm opposing captures are excluded and a defense/recapture removes the old timer.
- Reload mid-capture: show Capturing if no remaining time is available, not a fresh 61 seconds.
- At zero, show Confirming until the game confirms the state; never automatically declare ownership.
- Leave the BG: the panel disappears. Use `/kord test` to preview a simulated Farm capture on both displays.

## Standalone battlefield HUD

- With the world map closed, check per-base Help, Defend and Target requests, counts and remaining times. Expired and muted reports must disappear.
- `/kord test` previews Alliance (blue) and Horde (red) countdowns above objective icons. Check that the list below contains only active signals. A capture without timing data should display `--:--` above its icon.
- Drag the header, collapse using minus, then reload. Position and collapsed state must persist; expanding must not move the header.
- Verify countdowns continue while collapsed, long lists scroll, and Settings plus `/kord hud` can hide/show the panel.
- Validate actual layout and capture timing in game; automated tests cover mocked behavior only.

- The live HUD must disappear outside battlegrounds, even collapsed. Explicit simulation may display it outside BG when Battlefield panel is ON. Verify it returns on BG entry without resetting position or collapse preference.

- After the client confirms control, the countdown above the icon disappears. Active defense and help requests stay visible until their own expiry.

- Outside a BG, start simulation: the HUD appears immediately when Battlefield panel is ON. Toggle OFF/ON in Settings and verify immediate visibility plus saved preference. Stop simulation: the HUD disappears outside BG. `/kord hud` must update the Settings label too.

## 0.2 coordination acceptance

1. With two updated clients, request Help and Defend separately. Respond On my way twice: only one volunteer per player counts. Withdraw and verify the count decreases.
2. Only the requester can cancel. Renew a request, then test a delayed response to its old token: reject it. Check expiry, mute and the shared ten-message quota.
3. Check Incoming, Under attack and flag callouts (only WSG/Darkspear). These are manual reports.
4. Check full-color faction emblems on controlled bases, half-color contested emblems and the explicit friendly/enemy tooltip. Check the overview below the minimap with the map closed. Enemy count squares and faction badges must coexist.
5. Edit a marker, lock it, reload; verify saved position and size. Test with OpenMap zoom and UI scaling.
6. Cross the ten-second capture threshold: one local warning, sound only if enabled, no repeated warning on POI updates.
7. On each BG, validate point names, positions and recognized ownership against the live map. Unresolved POIs must not show fabricated positions or faction ownership. AV coverage currently comprises ten objectives.
8. Check Settings and the expanded action panel at the minimum supported screen size; preview emblems at 24/32/40 pixels.

## Private player orders (0.2.1)

1. In a supported BG, left-click a teammate's world-map dot. Verify their identity and select a base, then Move to, Attack or Defend. For overlapping dots, require an explicit recipient choice. Native right-click must still work.
2. Check the preview and Send whisper with a consenting teammate. Only that player receives an English `[KORD]` message; no battleground broadcast or addon packet is sent. Check same-realm and cross-realm names, with and without KORD installed on the recipient.
3. Toggle Include current intel. Fresh enemy reports, Under attack and capture information should appear only when enabled. Expired reports disappear; unknown capture time must never become a fabricated countdown or ownership claim.
4. Mix whispers and public reports: only ten announcements per twenty seconds. Check offline/left-group recipients and game chat rejection; never retry automatically or redirect to a new player occupying the old raid slot.
5. Test `/kord orders`, the Settings entry, simulation (no real MP), leaving BG and closing with Escape. Check long player names, scroll lists, combat, UI scaling and OpenMap enabled/disabled.

Native map integration reference: [Blizzard GroupMembersDataProvider source mirror](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_SharedMapDataProviders/GroupMembersDataProvider.lua). Availability in the Forever build remains an in-game acceptance check.

## Integrated Bases menu

Verify the Bases icons appear above requests inside the movable battlefield panel, with no separate tray beneath the minimap. Click a base to open its actions. Collapse, hide and drag the panel: bases must follow it. Check all four maps, scrolling, simulation and leaving the BG.

## Pre-match greeting

Before each battleground opens, hover over **Hello team!** and **Rally team!** in the Nearby signal panel. Verify each button sends its previewed line, stays stable until the start, and picks a different line in the next match. Greetings always skip the prefix. Rally calls follow both message settings. Both buttons disappear when the match starts and respect the Nearby signal panel setting. [Blizzard PvP API documentation](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/PvpInfoDocumentation.lua)

Check that **Joke** previews the next joke, sends it on click, and picks a different one after the send. It shares the chat limit and disappears at match start.

## Capture emblem animation

During capture, check a repeating right-to-left sweep over the faction icon: Alliance blue, Horde red, confined to the icon. Check the map and HUD at each marker size. Controlled and unknown bases must not animate. Disable Animations to stop the sweep; enable it to resume. Repeated state refreshes must not restart the cycle. The countdown remains independent of this visual activity effect.

## Priority target effects

Set a target: verify the longer initial gold pulse and two repeating gold rings on the map, Bases grid and active HUD row. Change target or let it expire: only the current target animates. Disable Animations or edit marker positions: rings stop. Check that enemy counts remain legible and capture sweeps still run independently.

## Simulation capture completion

Start `/kord test`. At 45 seconds, the timer above Mine should show `--:--` until simulated confirmation one second later. On confirmation, the timer disappears, the icon becomes fully colored and the sweep stops. Stables and Farm follow the same sequence after their 61-second timers. Active requests remain visible below the icons. Live captures still require client confirmation.

## Immediate shared updates

With two updated clients in the same BG and simulation OFF, disable public chat announcements on A. Send enemies, Help, Defend and Target: B must update its map and HUD immediately, including with the map closed. Verify Clean, volunteer response and cancellation without echoes. `/kord status` on B must count accepted received reports and identify A. Mute A and verify immediate removal. A submitted packet is not proof of receipt; check client-blocked and failed diagnostics if nothing arrives.
