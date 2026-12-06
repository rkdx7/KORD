local _, K = ...
K.version = "0.2.1-alpha"
K.prefix = "KORD1"
K.maps = {
    [1461] = { name = "Arathi Basin", instance = 529, points = {
        -- Provisional normalized positions: validate against client 71309.
        { id = "stables", name = "Stables", x = 0.385, y = 0.284 },
        { id = "mine", name = "Mine", x = 0.59, y = 0.30 },
        { id = "blacksmith", name = "Blacksmith", x = 0.46, y = 0.45 },
        { id = "lumbermill", name = "Lumber Mill", x = 0.40, y = 0.57 },
        { id = "farm", name = "Farm", x = 0.60, y = 0.60 },
    } },
    [1460] = { name = "Warsong Gulch", instance = 489, flags = true, points = {
        -- Provisional callout positions; editable locally in Settings.
        {id="allianceflag", name="Alliance Flag Room", x=0.50, y=0.15},
        {id="midfield", name="Midfield", x=0.50, y=0.50},
        {id="hordeflag", name="Horde Flag Room", x=0.50, y=0.85},
    } },
    [1459] = { name = "Alterac Valley", instance = 30, captureDuration = 301, points = {
        -- Coordinates come from live POIs, not guessed map positions.
        {id="stormpike",name="Stormpike Graveyard",previewX=0.42,previewY=0.24,area=3303},
        {id="stonehearth",name="Stonehearth Graveyard",previewX=0.53,previewY=0.42,area=3302},
        {id="snowfall",name="Snowfall Graveyard",previewX=0.49,previewY=0.59,area=3301},
        {id="iceblood",name="Iceblood Graveyard",previewX=0.51,previewY=0.65,area=3300},
        {id="frostwolf",name="Frostwolf Graveyard",previewX=0.51,previewY=0.8,area=3297},
        {id="icewing",name="Icewing Bunker",area=3304,tower="Alliance",fallbackX=0.495,fallbackY=0.38},
        {id="stonebunker",name="Stonehearth Bunker",area=3305,tower="Alliance",fallbackX=0.48,fallbackY=0.46},
        {id="towerpoint",name="Tower Point",area=2962,tower="Horde",fallbackX=0.5,fallbackY=0.75},
        {id="northbunker",name="Dun Baldar North Bunker",tower="Alliance",fallbackX=0.42,fallbackY=0.14},
        {id="southbunker",name="Dun Baldar South Bunker",tower="Alliance",fallbackX=0.466,fallbackY=0.17},
        {id="icebloodtower",name="Iceblood Tower",tower="Horde",fallbackX=0.5,fallbackY=0.69},
        {id="eastfrostwolf",name="East Frostwolf Tower",tower="Horde",fallbackX=0.5,fallbackY=0.85},
        {id="westfrostwolf",name="West Frostwolf Tower",tower="Horde",fallbackX=0.47,fallbackY=0.85},
        {id="vanndar",name="Vanndar Stormpike",short="Vanndar",boss=true,x=0.430,y=0.127},
        {id="drekthar",name="Drek'Thar",short="Drek'Thar",boss=true,x=0.492,y=0.867},
        {id="irondeep",name="Irondeep Mine",previewX=0.49,previewY=0.18,area=2957, noCaptureTimer=true},
        {id="coldtooth",name="Coldtooth Mine",previewX=0.42,previewY=0.8,area=2963, noCaptureTimer=true},
    } },
    [2524] = { name = "Darkspear Islands", instance = 2997, flags = true, captureDuration = 60, points = {
        {id="camp",name="Camp",poi=8768,fallbackX=0.59,fallbackY=0.635},
        {id="ruins",name="Ruins",poi=8771,fallbackX=0.38,fallbackY=0.637},
        {id="tower",name="Abandoned Tower",poi=8772,fallbackX=0.59,fallbackY=0.454},
        {id="cove",name="Shipwreck Cove",poi=8773,fallbackX=0.38,fallbackY=0.435},
        {id="centerflag",name="Center Flag",short="Flag",flagMarker=true,x=0.514,y=0.525},
    } },
}
K.text = {
    tank="[KORD] %s: need a tank.",
    heal="[KORD] %s: need a healer.",
    rally = "[KORD] %s: regroup before attack.",
    avoid = "[KORD] %s: do not attack.",
    enemies = "[KORD] %s: %d enemies",
    help = "[KORD] %s: need %d players",
    clean = "[KORD] %s: clear",
    target = "[KORD] Target: %s - move here!",
    defend = "[KORD] %s: need %d players to defend",
    incoming = "[KORD] %s: incoming enemies",
    attack = "[KORD] %s: under attack",
    flag = "[KORD] %s: flag carrier spotted",
    onwayhelp = "[KORD] %s: on my way to help",
    onwaydefend = "[KORD] %s: on my way to defend",
    leavehelp = "[KORD] %s: no longer on my way to help",
    leavedefend = "[KORD] %s: no longer on my way to defend",
    cancelhelp = "[KORD] %s: help request cancelled",
    canceldefend = "[KORD] %s: defense request cancelled",
    wait = "Please wait %d seconds (10 announcements per 20 seconds).",
    noBG = "Live announcements require a supported battleground and its map.",
    demo = "SIMULATION - no messages are sent",
}
function K.Point(mapID, pointID)
    local map = K.maps[mapID]
    for _, point in ipairs(map and map.points or {}) do
        if point.id == pointID then return point end
    end
end

K.requestActions = {
    onwayhelp={"help","join"}, onwaydefend={"defend","join"},
    leavehelp={"help","leave"}, leavedefend={"defend","leave"},
    cancelhelp={"help","cancel"}, canceldefend={"defend","cancel"},
}
function K.DisplayMap() return K.demo and (K.demoMap or 1461) or K.CurrentMap() end

function K.BGEnabled(mapID,key)
    local options=K.db and K.db.bgOptions and K.db.bgOptions[mapID]
    return not options or options[key]~=false
end
