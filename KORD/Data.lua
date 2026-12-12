local _, K = ...
K.version = "1.0.66"
K.prefix = "KORD1"
K.strategyEnabled = false
K.maps = {
    [1461] = { name = "Arathi Basin", instance = 529, points = {
        -- Provisional normalized positions: validate against client 71309.
        { id = "stables", icon = "Horseshoe.tga", name = "Stables", x = 0.385, y = 0.284 },
        { id = "mine", icon = "Mine.tga", name = "Mine", x = 0.59, y = 0.30 },
        { id = "blacksmith", icon = "Anvil.tga", name = "Blacksmith", x = 0.46, y = 0.45 },
        { id = "lumbermill", icon = "Logs.tga", name = "Lumber Mill", x = 0.40, y = 0.57 },
        { id = "farm", icon = "Wheat.tga", name = "Farm", x = 0.60, y = 0.60 },
    } },
    [1460] = { name = "Warsong Gulch", instance = 489, flags = true, points = {
        -- Provisional callout positions; editable locally in Settings.
        {id="allianceflag", name="Alliance Flag Room", short="Alliance Flag", flagFaction="Alliance", x=0.50, y=0.15},
        {id="midfield", name="Midfield", x=0.50, y=0.50},
        {id="hordeflag", name="Horde Flag Room", short="Horde Flag", flagFaction="Horde", x=0.525, y=0.88},
    } },
    [1459] = { name = "Alterac Valley", instance = 30, captureDuration = 301, points = {
        -- Live POIs take priority over reference coordinates from the Forever map.
        {id="stormpike",homeFaction="Alliance",name="Stormpike Graveyard",area=3303,fallbackX=0.492,fallbackY=0.148,graveyard=true},
        {id="stonehearth",homeFaction="Alliance",name="Stonehearth Graveyard",area=3302,fallbackX=0.518,fallbackY=0.361,graveyard=true},
        {id="snowfall",name="Snowfall Graveyard",area=3301,fallbackX=0.447,fallbackY=0.456,graveyard=true},
        {id="iceblood",homeFaction="Horde",name="Iceblood Graveyard",area=3300,fallbackX=0.516,fallbackY=0.572,graveyard=true},
        {id="frostwolf",homeFaction="Horde",name="Frostwolf Graveyard",area=3297,fallbackX=0.493,fallbackY=0.768,graveyard=true},
        {id="icewing",name="Icewing Bunker",area=3304,tower="Alliance",fallbackX=0.507,fallbackY=0.31},
        {id="stonebunker",name="Stonehearth Bunker",area=3305,tower="Alliance",fallbackX=0.528,fallbackY=0.441},
        {id="towerpoint",name="Tower Point",area=2962,tower="Horde",fallbackX=0.502,fallbackY=0.653},
        {id="northbunker",name="Dun Baldar North Bunker",short="North Bunker",tower="Alliance",fallbackX=0.453,fallbackY=0.144},
        {id="southbunker",name="Dun Baldar South Bunker",short="South Bunker",tower="Alliance",fallbackX=0.441,fallbackY=0.187},
        {id="icebloodtower",name="Iceblood Tower",tower="Horde",fallbackX=0.484,fallbackY=0.583},
        {id="eastfrostwolf",name="East Frostwolf Tower",hudLabel="East Tower",tower="Horde",fallbackX=0.493,fallbackY=0.845},
        {id="westfrostwolf",name="West Frostwolf Tower",hudLabel="West Tower",tower="Horde",fallbackX=0.483,fallbackY=0.844},
        {id="aidstation",homeFaction="Alliance",name="Stormpike Aid Station",graveyard=true,fallbackX=0.425,fallbackY=0.157},
        {id="reliefhut",homeFaction="Horde",name="Frostwolf Relief Hut",graveyard=true,fallbackX=0.493,fallbackY=0.885},
        {id="balinda",homeFaction="Alliance",name="Captain Balinda Stonehearth",short="Balinda",boss=true,captain=true,x=0.488,y=0.405},
        {id="galvangar",homeFaction="Horde",name="Captain Galvangar",short="Galvangar",boss=true,captain=true,x=0.460,y=0.577},
        {id="vanndar",homeFaction="Alliance",name="Vanndar Stormpike",short="Vanndar",boss=true,x=0.423,y=0.129},
        {id="drekthar",homeFaction="Horde",name="Drek'Thar",short="Drek'Thar",boss=true,x=0.472,y=0.870},
        {id="irondeep",name="Irondeep Mine",fallbackX=0.498,fallbackY=0.103,area=2957, mine=true, noCaptureTimer=true},
        {id="coldtooth",name="Coldtooth Mine",fallbackX=0.466,fallbackY=0.720,area=2963, mine=true, noCaptureTimer=true},
    } },
    [2524] = { name = "Darkspear Islands", instance = 2997, flags = true, captureDuration = 60, points = {
        {id="camp",icon="Tent.tga",name="Camp",poi=8768,fallbackX=0.38,fallbackY=0.635},
        {id="ruins",icon="Ruins.tga",name="Ruins",poi=8771,fallbackX=0.59,fallbackY=0.637},
        {id="tower",icon="Tower.tga",name="Abandoned Tower",poi=8772,fallbackX=0.59,fallbackY=0.454},
        {id="cove",icon="Anchor.tga",name="Shipwreck Cove",poi=8773,fallbackX=0.38,fallbackY=0.435},
        {id="centerflag",name="Center Flag",short="Flag",flagMarker=true,x=0.514,y=0.525},
    } },
}
-- Field-side callouts from the marked screenshot, mapped to the full 1002 x 668 artwork.
K.warsongLandmarks = {
    at = {508 / 1002, 237 / 668, "Tunnel", "Alliance"},
    ar = {585 / 1002, 222 / 668, "Ramp", "Alliance"},
    ag = {420 / 1002, 187 / 668, "Graveyard", "Alliance"},
    ht = {506 / 1002, 459 / 668, "Tunnel", "Horde"},
    hr = {432 / 1002, 484 / 668, "Ramp", "Horde"},
    hg = {606 / 1002, 499 / 668, "Graveyard", "Horde"},
}
K.openingPlans = {
    [1461] = {
        "Cap our closest base, leave a defender, and fight for Blacksmith plus one side base.",
        "Push Blacksmith together, then send a small group to Lumber Mill. Call incoming early.",
    },
    [1460] = {
        "Send a flag team with a healer and leave defenders at home. Escort our carrier back.",
        "Push their flag room together. Send an escort ahead to clear the return route.",
    },
    [1459] = {
        "Take the nearest enemy towers and defend them until they burn. Keep a group on defense.",
        "Push the enemy captain as a group, then split to assault towers and hold them until they burn.",
    },
    [2524] = {
        "Take two bases and leave defenders. Send a small group to contest the center flag.",
        "Fight for a third base first. Once we hold it, group at mid for the flag.",
    },
}
K.warCries = {
    Alliance = "For the Alliance!",
    Horde = "For the Horde!",
    shared = {"To battle!", "Hold the line!", "Victory or death!"},
}

K.tacticalSignals = {
    {"focushealers", "Focus healers", "FH", "ffffcc66"},
    {"focushere", "Focus here", "FO", "ffffcc66"},
    {"retreat", "Fall back & regroup", "FB", "ffff8888"},
}

K.text = {
    focushealers = "%s: focus enemy healers.",
    focushere = "%s: focus this objective.",
    retreat = "%s: fall back and regroup.",
    tank = "%s: need a tank.",
    heal = "%s: need a healer.",
    rally = "%s: regroup before attack.",
    avoid = "%s: do not attack.",
    enemies = "%s: %d enemies",
    help = "%s: need %d players",
    clean = "%s: clear",
    target = "Target: %s - move here!",
    defend = "%s: need %d players to defend",
    incoming = "%s: incoming enemies",
    attack = "%s: under attack",
    flag = "%s: flag carrier spotted",
    onwayhelp = "%s: on my way to help",
    onwaydefend = "%s: on my way to defend",
    arrivedhelp = "%s: on site to help",
    arriveddefend = "%s: on site to defend",
    leavehelp = "%s: no longer on my way to help",
    leavedefend = "%s: no longer on my way to defend",
    cancelhelp = "%s: help request cancelled",
    canceldefend = "%s: defense request cancelled",
    noBG = "Live announcements require a supported battleground and its map.",
    demo = "SIMULATION - no messages are sent",
}
K.shortSignals = {
    focushealers = "Focus heals at %s",
    focushere = "Focus %s",
    retreat = "%s: fall back, regroup",
    tank = "%s: need tank",
    heal = "%s: need heals",
    rally = "Regroup at %s",
    avoid = "Skip %s",
    enemies = "%s: %d spotted",
    help = "%s: need %d more",
    clean = "%s clear",
    target = "Push %s!",
    defend = "%s: need %d def",
    incoming = "Inc %s",
    attack = "%s under attack",
    flag = "FC spotted at %s",
    onwayhelp = "OMW %s to help",
    onwaydefend = "OMW %s to def",
    arrivedhelp = "On site at %s",
    arriveddefend = "On site at %s",
    leavehelp = "%s: can't help",
    leavedefend = "%s: can't def",
    cancelhelp = "%s: backup call off",
    canceldefend = "%s: def call off",
}
K.panelOptions = {scale = {0.8, 0.9, 1, 1.1, 1.2}, alpha = {0.6, 0.8, 1}}
function K.PanelValue(key, property)
    local options = K.db.panelAppearance
    local entry = options and options[key]
    local saved = type(entry) == "table" and entry[property]
    for _, value in ipairs(K.panelOptions[property]) do
        if saved == value then return value end
    end
    return 1
end
function K.ApplyPanelAppearance(frame, key)
    local scale, alpha = K.PanelValue(key, "scale"), K.PanelValue(key, "alpha")
    if frame.kordScale ~= scale then frame:SetScale(scale); frame.kordScale = scale end
    if frame.kordAlpha ~= alpha then frame:SetAlpha(alpha); frame.kordAlpha = alpha end
end
function K.CalloutText(standard, short)
    return (K.db and K.db.shortCallouts and short) or standard
end
function K.FormatMessage(message, colored)
    if K.db and K.db.hideMessagePrefix then return message end
    local prefix = colored and "|cff52d9cb[KORD]|r " or "[KORD] "
    return prefix .. message
end
function K.Point(mapID, pointID)
    local map = K.maps[mapID]
    for _, point in ipairs(map and map.points or {}) do
        if point.id == pointID then return point end
    end
end

K.requestActions = {
    onwayhelp={"help","join"}, onwaydefend={"defend","join"},
    arrivedhelp={"help","arrive"}, arriveddefend={"defend","arrive"},
    leavehelp={"help","leave"}, leavedefend={"defend","leave"},
    cancelhelp={"help","cancel"}, canceldefend={"defend","cancel"},
}
function K.DisplayMap() return K.demo and (K.demoMap or 1461) or K.CurrentMap() end

function K.BGEnabled(mapID,key)
    local options=K.db and K.db.bgOptions and K.db.bgOptions[mapID]
    return not options or (options.enabled~=false and options[key]~=false)
end
