# Battleground map research

Checked on 2026-12-06. Reuse the game's existing maps and overlay KORD controls; no replacement map artwork is needed for the planned interface.

## Discovered identifiers

| English map name | UI map ID | Instance/map ID | Area ID |
| --- | ---: | ---: | ---: |
| Warsong Gulch | 1460 | 489 | 3277 |
| Arathi Basin | 1461 | 529 | 3358 |
| Alterac Valley | 1459 | 30 | 2597 |
| Darkspear Islands | 2524 | 2997 | 16606 |

Evidence: the locally installed OpenMap file `Data/Forever/Battlegrounds.lua` and QuestieDB's `support/Forever/Zones/` mapping tables. OpenMap explicitly says its data was generated from **1.60.1.70959**, earlier than the user's **1.60.1.71309**. These are implementation candidates, not runtime-verified identifiers for the current build. Do not mix UI map IDs, instance IDs and area IDs.

## Objective names

Arathi Basin's five capture points are Farm, Mine, Blacksmith, Lumber Mill and Stables, as listed in [Blizzard's Arathi Basin introduction](https://worldofwarcraft.blizzard.com/en-gb/news/23320961/wow-classic-arathi-basin-now-available). This is a Classic reference; confirm the exact labels in Forever.

Local QuestieDB mappings identify Darkspear Islands subareas as:

| Area ID | English label |
| --- | --- |
| 16607 | Ruins |
| 16608 | Camp |
| 16609 | Shipwreck Cove |
| 16610 | Abandoned Tower |

[Blizzard's Darkspear Islands introduction](https://worldofwarcraft.blizzard.com/en-gb/news/24307308) describes four capture points and a central flag, with map illustrations. The local subarea names need confirmation against actual capture-point labels before being used as callouts.

[Blizzard's Warsong Gulch and Alterac Valley introduction](https://worldofwarcraft.blizzard.com/en-us/news/23237900) provides additional battleground context and illustrations. Exact KORD callout points for these maps remain to be selected and positioned.

## Validation before implementation

- Confirm map IDs and English names in the running target client.
- Record normalized objective coordinates from the actual maps; the Arathi Basin alpha now uses explicitly provisional positions in `KORD/Data.lua`; none are approved by in-game validation yet.
- Inspect map resizing and zoom behavior, plus interaction with OpenMap.
- Keep native map interactions working and validate behavior during combat.
- Reference the game's textures through supported APIs; do not redistribute extracted game artwork.

No third-party addon code or map textures have been copied into this repository.

## Capture timing research

[DBM-PvP's Forever-aware implementation](https://github.com/DeadlyBossMods/DBM-PvP/blob/master/DBM-PvP/PvPGeneral.lua) documents the Forever AreaPOI texture families and reports approximately 61 seconds for Arathi Basin captures. KORD's independent `Capture.lua` implementation reads the same public client APIs, uses supplied remaining time when available, and labels fallback estimates with `~`. Actual build 71309 testing remains pending. No third-party implementation was copied.

## 0.2 objective coverage and native ownership

- Arathi: existing five calibrated/draft positions. World-map editor saves local overrides.
- Warsong: three provisional callout positions (two flag rooms and midfield); no base-capture timer.
- Alterac: eight towers and bunkers and seven graveyards, including the Aid Station and Relief Hut. Live POI coordinates take priority. [WoW Forever map data](https://metabot.gg/en/wow-forever/zones/alterac-valley) supplies reference coordinates when the client has no POI. Personal marker positions override both. Verify the placement in the game client.
- Darkspear: POIs 8768, 8771, 8772 and 8773 identify Camp, Ruins, Abandoned Tower and Shipwreck Cove. Widget 7860 supplies faction state. This mapping and a 60-second capture duration are documented by [DBM-PvP's Darkspear module](https://github.com/DeadlyBossMods/DBM-PvP/blob/master/DBM-PvP/Battlegrounds/DarkspearIslands.lua). Read client coordinates and match widget tooltips to localized POI names.
- [DBM-PvP's general module](https://github.com/DeadlyBossMods/DBM-PvP/blob/master/DBM-PvP/PvPGeneral.lua) records an approximately 301-second Forever Alterac capture. Estimates are marked `~`.
- Existing client honor-faction icon paths are used; no Blizzard texture files are redistributed.

These implementations still require verification on build 71309. Never convert a timed estimate or a player's Clean message into ownership.

## Strategy map routes

KORD uses the client artwork and places its own waypoints along the routes described in the guides. Named objectives use the same positions as the interactive map. Unnamed bends are approximate map coordinates aligned to the illustrated lanes, roads, and bridges.

- [Warsong Gulch](https://wowforeverinfo.com/guides/warsong-gulch/#the-map) places Silverwing Hold at the north and Warsong Lumber Mill at the south. The plans show tunnel, ramp and graveyard options.
- [Arathi Basin](https://wowforeverinfo.com/guides/arathi-basin/#the-opening) starts Alliance at Trollbane Hall by Stables and Horde at Defiler's Den by Farm. The rotation to Mine follows the roads.
- [Alterac Valley](https://wowforeverinfo.com/guides/alterac-valley/#the-route) runs from Dun Baldar in the north for Alliance and Frostwolf Keep in the south for Horde. The routes distinguish forward towers, reinforcement graveyards and the final keep.
- [Darkspear Islands](https://wowforeverinfo.com/guides/darkspear-islands/#reading-the-map) starts Alliance in the north near Shipwreck Cove and Abandoned Tower, and Horde in the south near Camp and Ruins. The paths use the center and side crossings.

Check route bends and the visual spacing of objective labels in the target client.
