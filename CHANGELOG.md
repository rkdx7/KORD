# Changelog

## 1.0.67

- Added an illustrated native ping keybinding setup in Settings → Pings and `/kord pings`. KORD checks that a key is free before saving it in the active WoW binding profile.
- When ping shortcuts are missing, KORD offers setup once during battleground preparation. The reminder closes when preparation ends.
- Extended Chat locked and disabled chat controls across the Nearby panel, Cries, Tactics and Alterac tower announcements.

## 1.0.66

- Temporarily disabled the Strategy menu and its team-chat sharing.

## 1.0.65

- Moved all six Warsong Gulch exit callouts to the field-side positions marked in the in-game reference screenshot. Strategy arrows use the same positions.

## 1.0.64

- Repositioned Warsong Gulch tunnel, ramp and graveyard markers using the full client map artwork. Strategy uses the same anchors and highlights each exact anchor with a dot.

## 1.0.63

- Removed the dropped-flag recovery button from the Warsong Gulch quick panel.
- Marked both factions' tunnels, ramps, and graveyards on the world map and on every Warsong Gulch Strategy plan.

## 1.0.62

- Mark both faction starts on all four Strategy maps. Darkspear Islands now opens from the northern island for Alliance and the southern island for Horde.
- Trace routes through Warsong tunnels and flank exits, Arathi roads, Alterac's valley objectives, and the Darkspear bridges. Strategy notes distinguish the primary route, support route and fallback.

## 1.0.61

- Clarified the dropped flag call in Warsong Gulch. Ask team to recover announces the drop in team chat. The header shows combat restrictions when applicable.

## 1.0.60

- Show the four native battleground maps in Strategy with color-coded arrows, sequenced objectives and Alliance and Horde views.
- Expanded all twelve plans with group assignments, execution steps and fallback instructions. The chat preview remains a short team call.

## 1.0.59

- Open **Strategy** from the Battlefield panel or type `/kord strategy` to browse four tactical maps with three plans per battleground. Arrows and numbered objectives show each suggested route.
- Preview a plan’s English explanation before sharing it with one click in the matching battleground. Simulation previews stay local.

## 1.0.58

- Warsong Gulch’s Nearby panel now offers Tunnel, Ramp and Graveyard exit reports for 20 seconds. The carrier can call for an escort or a healer. A dropped home flag offers a return call and a confirmed return briefly tells the carrier they can score.
- While both flags are carried, the Battlefield panel shows Escort and Return volunteers. Click to join, switch roles or withdraw. Counts reset when either flag drops.
- Flag calls show their combat lock before clicking and use the existing draggable panel.

## 1.0.57

- Added **Settings → KORD Players** to detect teammates using KORD and verify two-way addon communication in the current battleground.
- Added **I'm here** for help and defense requests. The panel distinguishes teammates on their way from those already on site.
- Objective tooltips show up to four signals from the last two minutes.
- Added **Balanced plan** and **Fast push** to the Nearby panel before each battleground starts.
- Arathi Basin estimates how many bases your team needs to hold to reach the score cap first.
- Added separate scale and opacity controls for the Battlefield panel, Nearby panel and Alterac tower display, with a local preview.
- Added a private match recap. Open the last recap of your current session with `/kord recap`.

## 1.0.56

- Show more learned class buff icons side by side after resurrection. Group versions take priority, with single-target versions where the group spell is unavailable. The row also supports Fear Ward, Thorns, mage magic modifiers, shaman buff totems, and Battle Shout.

## 1.0.55

- Preserve the 20-second buff window across battleground loading transitions. Detect resurrection from the player’s return to life even if the corresponding UI event is missed, and show the remaining window in `/kord status`.

## 1.0.54

- Show learned group buff spell icons for 20 seconds after resurrecting in a battleground. Click the spell icon to cast outside combat. Nearby ally aura checks are no longer required for casting.

## 1.0.53

- Show the ally buff button only when KORD can confirm that a nearby teammate is missing the player’s buff. When the raid token lacks data, a verified matching target can be checked instead.

## 1.0.52

- Keep **Buff target** available in the Nearby signal panel for learned class buffs when no ally can be suggested. Select a friendly teammate and click to cast within the spell’s normal range.

## 1.0.51

- Keep only the upper bronze trim and faction crests above the Alterac tower icons.

## 1.0.50

- Remove the wood fill from the Alterac tower frames so the battlefield is visible behind the icons and countdowns.

## 1.0.49

- Replace the Alterac tower borders with illustrated wood and bronze faction frames. The tower icons and countdowns remain live overlays.

## 1.0.48

- Frame Alliance and Horde towers in their faction colors and align their countdowns below the two icon groups.

## 1.0.47

- Show the nearby ally buff button during battleground preparation, recognize learned spell ranks by name in the spellbook, and report why the button is unavailable in `/kord status`.

## 1.0.46

- Add a Nearby signal button to cast a learned class buff on a teammate within 10 meters who is missing it. The button casts on click outside combat and supports Fortitude, Arcane Intellect, Mark of the Wild, and Blessing of Kings.

## 1.0.45

- Send post-respawn buff requests in local Say chat. Class-specific requests mention the nearby teammate by name.

## 1.0.44

- Show each faction’s Alterac countdown directly below the tower that will fall last. The countdown uses text only.

## 1.0.43

- Move the Alterac Valley tower icons to the top edge of the screen, above their faction countdowns.

## 1.0.42

- Show Alterac Valley’s eight towers and bunkers in an icon row at the top of the screen. Alliance is on the left and Horde is on the right, with each side ordered from midfield toward its base. Hover over an icon to see its name.

## 1.0.41

- Add a centered **Time until all towers fall** heading above the Alterac Valley countdowns while either faction’s timer is visible.

## 1.0.40

- Tailor post-respawn whispers to your class and active specialization. Casters can request missing Fortitude and Divine Spirit together. Arcane Intellect is offered to casters and hunters. Paladin requests favor Wisdom for casters, Might for physical damage, and Kings for tanks or unspecified roles.

## 1.0.39

- After respawning, request missing Fortitude, Arcane Intellect, Mark of the Wild, or Blessing of Kings from nearby teammates by private whisper. Each button picks the closest eligible teammate. The general team request is available when there are no eligible private requests.

## 1.0.38

- Add a **Request buffs** button to the Nearby signal panel for 20 seconds after resurrecting in a battleground. It sends a request to instance chat on click.

## 1.0.37

- Target Vanndar or Drek’Thar from the Nearby signal panel in Alterac Valley to see their health in WoW’s target frame. The button prepares outside combat and stays usable during combat once prepared.

## 1.0.36

- Add top-of-screen Alterac Valley countdowns for each faction’s last tower or bunker to fall. A faction’s countdown appears when all its structures are under assault or destroyed and the remaining deadlines are known. Alliance bunkers use blue and Horde towers use red.

## 1.0.35

- Add a **KORD: ON/OFF** button to the world map for each supported battleground. It uses the same saved preference as Settings and stays visible when KORD is off for that map.

## 1.0.34

- Show Alliance or Horde colors on Irondeep Mine and Coldtooth Mine in Alterac Valley when the game reports ownership.
- Draw battleground objective markers below native player markers on the world map.

## 1.0.33

- Show only **Hello team!** in the Nearby signal panel before a battleground starts. In Darkspear Islands, **Get the Flag** appears once the match starts and the flag is available.

## 1.0.32

- Remove KORD’s ten-announcement limit from chat actions and from outgoing and incoming battleground reports. Muted senders and duplicate report IDs are still filtered.

## 1.0.31

- Rejected chat-only actions, including greetings, war cries and whispers, no longer use up the ten-announcement allowance. An accepted objective report still counts once across local updates, sync and chat.
- When instance chat falls back to the API, `/kord status` retains both outcomes and includes the blocked function name when WoW provides it.

## 1.0.30

- Show a copyable instance-chat draft outside combat when WoW rejects both automatic send methods. **Open chat** is optional and preserves an already active chat entry. `/kord status` now reports the client's chat lockdown state.

## 1.0.29

- Shorten the two Frostwolf tower labels to **East Tower** and **West Tower** in Alterac Valley's Battlefield panel.

## 1.0.28

- Retry a blocked instance-chat macro once through the WoW chat API outside combat. The retry uses the same text and shares the original action's quota and addon synchronization.

## 1.0.27

- Add a **Joke** button to the pre-match Nearby signal panel. Hover to preview a WoW joke and click to send it to the team. The button picks a different joke after each send and follows the prefix and short callout settings.

## 1.0.26

- Give **Rally team!** seven playful WoW-themed pep talks, each with a shorter version for **Short PvP callouts**.

## 1.0.25

- Pick a rotating English greeting and pep talk for each battleground's preparation phase. Use **Hello team!** and **Rally team!** in the Nearby signal panel to preview and send either line. Greetings stay unprefixed, while pep talks follow the prefix and short callout settings.

## 1.0.24

- Add a **KORD: ON/OFF** switch in each battleground's Settings page. Turning a battleground off pauses its KORD panels, markers, and communications and restores Blizzard objective icons. All four battlegrounds are enabled by default.

## 1.0.23

- Add **Short PvP callouts** under **Settings → General**, off by default. Enable it for quick English phrasing in battleground announcements, flag calls, cries, private orders, and alerts. It works with either prefix setting.

## 1.0.22

- Add **Hide [KORD] prefix** under **Settings → General**. It is off by default. Enable it to remove the tag from chat messages, private order previews, alerts, and local logs. Addon synchronization continues to use its existing protocol.

## 1.0.21

- Add a notice at the top of **Settings → General** explaining that the WoW API blocks KORD chat messages during combat.

If you are upgrading from 1.0.7, the entries from [1.0.8](#108) onward cover the Nearby signal panel, flag calls, faction-specific tower timer announcements, and the streamlined Battlefield panel.

## 1.0.20

- Add a **Hello team!** button to the Nearby signal panel during battleground preparation. The greeting goes to instance chat without the `[KORD]` prefix.

## 1.0.19

- Show only active coordination signals in the list below the objective icons across all battlegrounds. Capture countdowns stay above the icons.

## 1.0.18

- Show capture countdowns above the objective icons in the Arathi Basin and Darkspear Islands battlefield panels.
- Show the estimated Darkspear flag respawn above the center flag on the map and in the battlefield panel.

## 1.0.17

- Add Darkspear Islands quick flag calls. Get the Flag appears when the center flag is expected at mid. When a team carries it, the panel offers Protect for your carrier or Catch and Recover for the enemy carrier.
- Read the carrier's faction from the battleground widget and estimate respawn time after a drop or capture.

## 1.0.16

- Bring the Warsong Gulch quick flag panel above the main battlefield panel and show your faction.
- Match Catch and Recover to your team's stolen flag, and Protect to a teammate carrying the enemy flag.

## 1.0.15

- Show the Warsong Gulch quick panel while either flag is carried, with Catch, Protect and Recover calls for instance chat.
- Keep enemy-count and Clean controls available in that panel when you are near an objective.

## 1.0.14

- Move the Nearby signal panel toggle to Settings → General.

## 1.0.13

- Make the Nearby Signals panel smaller by putting the objective name and label on one line and tightening the buttons.

## 1.0.12

- Update the team introduction to invite players to search for KORD on CurseForge.

## 1.0.11

- Label the nearby reporting controls “Signal Enemies” below the objective name.

## 1.0.10

- Add Alliance and Horde buttons to the Alterac Valley panel to announce known bunker and tower destruction timers in instance chat.
- Preserve the tilde on estimated destruction timers and keep the preview local in simulation.

## 1.0.9

- Recognize nearby Alterac Valley objectives by their localized subzone or minimap label when player coordinates are unavailable.

## 1.0.8

- Show the addon version in the bottom-left corner of Settings.
- Add a compact, movable Nearby signals panel with enemy counts and Clean. The panel appears near a battleground objective and remembers its position.

## 1.0.7

- Show a local error when a KORD chat action is used in combat and skip the send attempt.
- Keep the chat input untouched when a Signal announcement is blocked.
- Continue to record battlefield signals locally and synchronize them when WoW permits addon messages.

## 1.0.6

- If WoW rejects an announcement from the Signal panel, KORD prepares it in instance chat. Press Enter to send it.
- Preserve any text already being typed in chat when a signal is blocked.

## 1.0.5

- Outside combat, **Send whisper** uses the client's localized whisper command. KORD still checks that the selected player is in the group before sending.
- Outside combat, **Introduce KORD to team** uses an instance chat macro. Calls linked to a flag carrier use a yell macro.
- Report detected macro blocks for whispers and yells in **Verbose logging** and `/kord status`.
- Detect failed addon message prefix registration so `/kord status` reports synchronization availability accurately.

WoW may still restrict chat in combat. Delivery in a live battleground remains to be verified.

## 1.0.4

- Outside combat, Signal buttons use a localized macro to announce objectives, enemy counts, and requests in the battleground instance chat.
- Outside combat, Cries and Tactics use localized yell macros and run on left-click. KORD messages remain in English.
- Add an optional **Settings → Debug → Verbose logging** toggle for chat restrictions, synchronization failures, and capture errors in local chat.
- Show the last chat channel and detected client rejections in `/kord status`.
- Submit explicit private orders through the current WoW chat API.

WoW can still restrict chat in combat. Delivery in a live battleground remains to be verified.

## 1.0.3

- Rework Settings → Guide into a scrollable reference with eight sections and no action buttons. Learn how to report enemies, coordinate objectives, read capture states and customize the addon.
- Add a step-by-step walk-through for sending a private order by left-clicking a teammate on the battleground map.
- Center the Warsong Gulch objectives in the battlefield panel and brighten the flag icons while they are carried.
- Show a Warsong Gulch carrier row with available player information and quick calls to request an escort, protect a friendly carrier or stop the enemy carrier.

## 1.0.2

- Warsong Gulch has faction-colored flag icons that pulse when taken or dropped, with a brief effect after a score is announced.
- Alterac Valley objective icons stay in fixed grid positions as control changes. Capture timers appear above contested objectives when the client provides sufficient timing data.
- Confirmed destroyed Alterac towers and bunkers receive a red cross on the map and in the battlefield panel.
- Shorten the Dun Baldar bunker labels and restore Alterac map markers for the conflicting legacy visibility settings.
- Improve how Darkspear Islands matches flag-independent base ownership to objective icons. Use `/kord bases` in the battleground to inspect client data.

## 1.0.1

- Center the Arathi Basin time estimate above the scoreboard and keep the ETA label separate.
- Make the battlefield panel easier to drag.
- Rank players by killing blows when scoreboard data is readable. Use `/kord ranks` to check availability.
- Draw the capture sweep inside each objective icon's silhouette.
- Hide matching Blizzard base icons by default. Change this in Settings → Debug.

## 1.0.0

- Coordinate on four WoW Forever battlegrounds with clickable objectives, location-specific icons and a movable battlefield panel.
- Share enemy counts, defense and reinforcement requests, attack priorities, and volunteer responses.
- Follow capture countdowns and see which faction controls an objective when the client provides that information.
- Send nearby calls from Cries and Tactics, or preview the interface locally with `/kord test`.
- Target client: WoW Forever 1.60.1, interface 16001. Automated tests cover the model and simulated UI. Live battleground synchronization still needs a documented two-player test.
