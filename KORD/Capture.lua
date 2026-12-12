local _, K = ...
-- Forever POI texture families and ~61s AB duration cross-checked against
-- DBM-PvP/PvPGeneral.lua. No addon code is copied; see docs/MAPS.md.
local families = { [16] = "mine", [21] = "lumbermill", [26] = "blacksmith", [31] = "farm", [36] = "stables" }
K.captureTracks = {}
K.captureRetention = 4
function K.ResetCaptures()
    K.captureTracks = {}
    K.warsongFlags = {}
    K.darkspearFlag = nil
    K.captureMap = nil
    K.capturePollAt = 0
end
function K.CaptureSnapshot(previous, snapshot, now)
    local nextTracks = {}
    for id, observation in pairs(snapshot) do
        local old = previous[id]
        local track = { faction = observation.faction, contested = observation.contested, destroyed = observation.destroyed }
        if observation.contested and not observation.noTimer then
            if observation.seconds and observation.seconds > 0 then
                track.deadline = now + observation.seconds
                track.estimated = observation.estimated == true
                if track.estimated and old and old.contested and old.faction == track.faction and old.deadline then
                    track.deadline = math.min(track.deadline,old.deadline)
                end
                track.duration = math.max(observation.seconds, old and old.faction == observation.faction and old.duration or 0)
            elseif old and old.contested and old.faction == observation.faction then
                track.deadline, track.estimated, track.duration = old.deadline, old.estimated, old.duration
            elseif old then
                track.deadline, track.estimated, track.duration = now + (observation.duration or 61), true, observation.duration or 61
            end
        end
        if not observation.contested and observation.faction then
            if old and old.contested then
                track.completedAt = now
            elseif old and old.faction == observation.faction then
                track.completedAt = old.completedAt
            end
        end
        if old and old.contested == track.contested and old.faction == track.faction then track.alerted = old.alerted end
        nextTracks[id] = track
    end
    for id, track in pairs(previous) do
        if track.destroyed and not nextTracks[id] then nextTracks[id] = track end
    end
    return nextTracks
end
local function formatCountdown(seconds, estimated)
    return (estimated and "~" or "") .. string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end
function K.CaptureLabel(id, bothFactions)
    local track = K.captureTracks[id]
    local faction = K.demo and "Alliance" or ((GetPlayerFactionGroup and GetPlayerFactionGroup("player")) or (UnitFactionGroup and UnitFactionGroup("player")))
    if not track or track.destroyed or (not bothFactions and track.faction ~= faction) then return nil end
    if not track.contested then
        if bothFactions and track.completedAt and GetTime() - track.completedAt < K.captureRetention then return "Secured" end
        return nil
    end
    if not track.deadline then return "Capturing" end
    local seconds = math.ceil(track.deadline - GetTime())
    if seconds <= 0 then return "Confirming" end
    return formatCountdown(seconds, track.estimated)
end
local function remaining(api, id)
    local function read(fn, multiplier)
        if not fn then return end
        local ok, value = pcall(fn,id)
        if not ok or (issecretvalue and issecretvalue(value)) or type(value) ~= "number" then return end
        local seconds = value*multiplier
        if seconds > 0 and seconds <= 360 then return seconds end
    end
    local seconds = read(api.GetAreaPOISecondsLeft,1)
    if seconds then return seconds, false end
    local minutes = read(api.GetAreaPOITimeLeft,60)
    if minutes then return minutes, true end
end
local iconStates = {
    [4]={"Alliance",true},[15]={"Alliance",false},[14]={"Horde",true},[13]={"Horde",false},
    [9]={"Alliance",true},[11]={"Alliance",false},[12]={"Horde",true},[10]={"Horde",false},
    [17]={"Alliance",true},[18]={"Alliance",false},[19]={"Horde",true},[20]={"Horde",false},
}
-- Alterac's mine icons have their own neutral, Horde and Alliance entries.
local mineOwners = { [2] = "Horde", [3] = "Alliance" }
-- Explicit destroyed tower entries in the client's POI icon sheet.
local function destroyedTowerPOI(info)
    local icon = info.textureIndex
    if icon == 51 or icon == 53 or icon == 55 then return true end
    local atlas = info.atlasName
    if type(atlas) ~= "string" then return false end
    atlas = atlas:lower()
    return atlas:find("destroyed",1,true) ~= nil
        and (atlas:find("tower",1,true) ~= nil or atlas:find("bunker",1,true) ~= nil)
end

function K.MatchObjectivePOI(mapID, poiID, info)
    if mapID == 1461 and type(info.textureIndex) == "number" then
        for base,id in pairs(families) do
            if info.textureIndex >= base and info.textureIndex <= base+4 then return K.Point(mapID,id), info.textureIndex-base end
        end
    end
    for _, point in ipairs(K.maps[mapID].points) do
        local localized = point.area and GetAreaInfo and GetAreaInfo(point.area)
        if point.poi == poiID or info.name == point.name or (localized and info.name == localized) then return point end
    end
    -- Match localized POIs without an area ID only within their objective family.
    local icon = info.textureIndex
    if mapID ~= 1459 or not info.position or not info.position.GetXY then return end
    local tower = icon == 9 or icon == 10 or icon == 11 or icon == 12 or destroyedTowerPOI(info)
    local graveyard = icon == 4 or icon == 13 or icon == 14 or icon == 15
    local mine = icon == 1 or mineOwners[icon] ~= nil
    if not tower and not graveyard and not mine then return end
    local x, y = info.position:GetXY()
    if type(x) ~= "number" or type(y) ~= "number" then return end
    local closest, distance = nil, 0.025^2
    for _, point in ipairs(K.maps[mapID].points) do
        if (tower and point.tower) or (graveyard and point.graveyard) or (mine and point.mine) then
            local d = (x - point.fallbackX)^2 + (y - point.fallbackY)^2
            if d < distance then closest, distance = point, d end
        end
    end
    return closest
end
local function updatePosition(point, info)
    if not info.position or not info.position.GetXY then return end
    local x, y = info.position:GetXY()
    if type(x) == "number" and type(y) == "number" and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
        point.liveX, point.liveY = x, y
    end
end

function K.RefreshAlteracPreviewPositions()
    local api = C_AreaPoiInfo
    if not api or not api.GetAreaPOIForMap or not api.GetAreaPOIInfo then return end
    local now = GetTime()
    if now < (K.alteracPreviewPollAt or 0) then return end
    K.alteracPreviewPollAt = now + 1
    local ok, ids = pcall(api.GetAreaPOIForMap, 1459)
    if not ok or type(ids) ~= "table" then return end
    for _, poiID in ipairs(ids) do
        local valid, info = pcall(api.GetAreaPOIInfo, 1459, poiID)
        if valid and type(info) == "table" then
            local point = K.MatchObjectivePOI(1459, poiID, info)
            if point then updatePosition(point, info) end
        end
    end
end

local function publicValue(value)
    return not issecretvalue or not issecretvalue(value)
end

local function objectiveText(value)
    if not publicValue(value) or type(value) ~= "string" then return "" end
    return value:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("[%s%p]+", " "):lower()
end

local function darkspearWidget()
    local read = C_UIWidgetManager and C_UIWidgetManager.GetDoubleStateIconRowVisualizationInfo
    if not read then return nil, "widget API unavailable" end
    local ok, widget = pcall(read, 7860)
    if not ok then return nil, "widget error" end
    if not publicValue(widget) then return nil, "widget is protected" end
    if type(widget) ~= "table" then return nil, "widget unavailable" end
    return widget
end

local function flagIconState(icons)
    if not publicValue(icons) or type(icons) ~= "table" then return end
    for _, icon in ipairs(icons) do
        if not publicValue(icon) or type(icon) ~= "table" then return end
        local tooltip, state = icon.state2Tooltip, icon.iconState
        if publicValue(tooltip) and tooltip == "" and publicValue(state) and type(state) == "number" then
            return state
        end
    end
end

local function darkspearFlagScores()
    local read = C_UIWidgetManager and C_UIWidgetManager.GetDoubleStatusBarWidgetVisualizationInfo
    if not read then return end
    local ok, score = pcall(read, 7467)
    if not ok or not publicValue(score) or type(score) ~= "table" then return end
    local left, right = score.leftBarValue, score.rightBarValue
    if publicValue(left) and type(left) == "number" and publicValue(right) and type(right) == "number" then
        return {Alliance=left, Horde=right}
    end
end

-- Widget 7860 exposes the carrier. Score changes distinguish a capture from a drop.
-- The 24s and 12s respawn estimates were measured on Forever by DBM-PvP.
local function updateDarkspearFlag(widget, now)
    local flag = K.darkspearFlag or { captures = {} }
    K.darkspearFlag = flag
    flag.observed = false
    if not widget then return end
    local left, right = flagIconState(widget.leftIcons), flagIconState(widget.rightIcons)
    if left == nil or right == nil or (left == 1 and right == 1) then return end
    local carrier = left == 1 and "Alliance" or right == 1 and "Horde" or nil
    local scores = darkspearFlagScores()
    local comparableScores = scores and flag.scores and now - flag.scoreAt <= 2
    if comparableScores then
        for faction, score in pairs(scores) do
            if score - flag.scores[faction] > 50 then flag.captures[faction] = now end
        end
    end
    flag.scores, flag.scoreAt, flag.observed = scores, now, true
    if carrier then
        flag.lostAt, flag.lastCarrier, flag.readyAt = nil, nil, nil
    elseif flag.carrier then
        flag.lostAt, flag.lastCarrier = now, flag.carrier
        flag.readyAt = now + (comparableScores and 12 or 24)
    end
    if flag.lostAt then
        local capturedAt = flag.captures[flag.lastCarrier]
        if capturedAt and math.abs(capturedAt - flag.lostAt) <= 2 then
            flag.readyAt = flag.lostAt + 24
        end
    end
    flag.carrier = carrier
end

function K.DarkspearFlagStatus()
    local flag = K.darkspearFlag
    if not flag or not flag.observed then return end
    if not K.demo and C_PvP and C_PvP.IsMatchActive then
        local ok, active = pcall(C_PvP.IsMatchActive)
        if ok and publicValue(active) and active == false then return end
    end
    if flag.carrier then return "Taken", flag.carrier end
    local remaining = flag.readyAt and math.ceil(flag.readyAt - GetTime())
    if remaining and remaining > 0 then return "Respawning", nil, formatCountdown(remaining, true) end
    return "Ready"
end

local exitNames = {Tunnel = true, Ramp = true, Graveyard = true}

local function selfCarries(flag)
    if not flag or flag.state ~= "Taken" or not flag.carrier then return false end
    local name = UnitFullName("player")
    if not publicValue(name) or not name then return false end
    return flag.carrier == name or (K.Identity(flag.carrier) ~= nil and K.Identity(flag.carrier) == K.Self())
end

function K.WarsongExitLabel(owner)
    local flag = K.warsongFlags and K.warsongFlags[owner]
    if not flag or not flag.exit then return end
    local age = math.floor(GetTime() - flag.exit.at)
    if age < 20 then return flag.exit.name .. " · " .. age .. "s ago" end
end

function K.ApplyWarsongExit(owner, name, sender)
    local flag = K.warsongFlags and K.warsongFlags[owner]
    if not sender or not flag or flag.state ~= "Taken" or owner ~= K.FlagPlayerFaction()
        or not exitNames[name] or K.db.muted[sender] then return false end
    flag.exit = {name = name, at = GetTime(), sender = sender}
    return true
end

-- Attach volunteers to this pair of flag pickups. A drop, return or new carrier ends the assignment.
function K.WarsongRoles()
    local flags = K.warsongFlags
    local alliance, horde = flags and flags.Alliance, flags and flags.Horde
    if not alliance or alliance.state ~= "Taken" or not horde or horde.state ~= "Taken" then return end
    if alliance.oppositePickup ~= horde then
        alliance.oppositePickup = horde
        alliance.volunteers = {}
    end
    return alliance.volunteers
end

function K.ApplyWarsongRole(owner, role, sender)
    local roles = K.WarsongRoles()
    if not roles or not sender or K.db.muted[sender] or owner ~= K.FlagPlayerFaction() then return false end
    if role == "withdraw" then roles[sender] = nil
    elseif role == "Escort" or role == "Return" then roles[sender] = role
    else return false end
    return true
end

function K.WarsongQuickMode()
    local faction = K.FlagPlayerFaction()
    if not faction or not K.warsongFlags then return end
    local own = K.warsongFlags[faction]
    local enemy = K.warsongFlags[faction == "Alliance" and "Horde" or "Alliance"]
    if selfCarries(enemy) then
        local ready = own and own.scoreUntil and GetTime() < own.scoreUntil
        return "carrier", ready and "You can score!" or "You have their flag"
    end
    if own and own.state == "Dropped" then return "returnFlag", "Our flag dropped" end
    if own and own.state == "Taken" then return "exit", "Our flag taken" end
    if enemy and enemy.state == "Taken" then return "escort", "Team has their flag" end
end

-- Warsong uses battleground announcements for flag pickups, drops and scores.
function K.ObserveWarsongFlag(message)
    if K.demo or K.CurrentMap() ~= 1460 then return end
    if K.captureMap ~= 1460 then K.ResetCaptures(); K.captureMap = 1460 end
    local text = objectiveText(message):gsub("’", " ")
    local flag = text:find("flag",1,true) or text:find("drapeau",1,true)
    if not flag then return end
    local state
    if text:find("picked up",1,true) or text:find("ramass",1,true) or text:find("a pris",1,true) then
        state = "Taken"
    elseif text:find("dropped",1,true) or text:find("lâch",1,true) or text:find("laiss",1,true) then
        state = "Dropped"
    elseif text:find("captur",1,true) then
        state = "Scored"
    elseif text:find("returned",1,true) or text:find("respawn",1,true) or text:find("retourn",1,true)
        or text:find("replac",1,true) or text:find("réappar",1,true) or text:find("de retour",1,true) or text:find("placed at their bases",1,true) then
        state = "At base"
    end
    if not state then return end
    K.warsongFlags = K.warsongFlags or {}
    local carrier
    if state=="Taken" then
        local plain = message:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
        plain = plain:gsub("[%s!%.]+$", "")
        carrier = plain:match("picked up by (.+)$") or plain:match("ramassé par (.+)$")
            or plain:match("^(.-) a pris ") or plain:match("^(.-) picked up ")
        if carrier and (#carrier > 100 or carrier:find("[|;%c]")) then carrier = nil end
    end
    -- Match the named flag, independent of the faction that sent the announcement.
    for _, faction in ipairs({"Alliance","Horde"}) do
        local name = faction:lower()
        if text:find(name .. " flag",1,true) or text:find(name .. " s flag",1,true)
            or text:find("drapeau de l " .. name,1,true) or text:find("drapeau de la " .. name,1,true) then
            local old = K.warsongFlags[faction]
            if not old or old.state ~= state or (carrier and carrier ~= old.carrier) then
                local updated = {state=state, at=GetTime(), carrier=carrier}
                local other = K.warsongFlags[faction == "Alliance" and "Horde" or "Alliance"]
                if state == "At base" and old and (old.state == "Taken" or old.state == "Dropped")
                    and faction == K.FlagPlayerFaction() and selfCarries(other) then
                    updated.scoreUntil = GetTime() + 4
                end
                K.warsongFlags[faction] = updated
            end
        elseif state == "At base" and (text:find("flags",1,true) or text:find("drapeaux",1,true)) then
            K.warsongFlags[faction] = {state=state,at=GetTime()}
        end
    end
    K.RefreshNearbySignal()
    K.RefreshMap()
    K.RefreshHUD()
end

function K.WarsongFlagStatus(faction)
    local flag = K.warsongFlags and K.warsongFlags[faction]
    if not flag then return end
    if flag.state == "Scored" and GetTime()-flag.at >= 5 then return end
    return flag.state, flag.carrier
end

function K.FlagPlayerFaction()
    local function readFaction(read)
        if not read then return end
        local ok, faction = pcall(read, "player")
        if ok and publicValue(faction) and (faction == "Alliance" or faction == "Horde") then
            return faction
        end
    end
    return readFaction(GetPlayerFactionGroup) or readFaction(UnitFactionGroup) or (K.demo and "Alliance" or nil)
end

function K.DarkspearStatus()
    local widget, reason = darkspearWidget()
    if not widget then K.Print("Darkspear bases: " .. reason); return end
    for _, key in ipairs({"leftIcons", "rightIcons"}) do
        local icons = widget[key]
        if publicValue(icons) and type(icons) == "table" then
            local entries = {}
            for i, icon in ipairs(icons) do
                local state = publicValue(icon.iconState) and tostring(icon.iconState) or "protected"
                local tooltip = objectiveText(icon.state2Tooltip)
                if tooltip == "" then tooltip = objectiveText(icon.state1Tooltip) end
                entries[#entries+1] = i .. "=" .. state .. " [" .. (tooltip ~= "" and tooltip or "-") .. "]"
            end
            K.Print(key .. ": " .. table.concat(entries, " / "))
        else
            K.Print(key .. ": " .. (publicValue(icons) and "unavailable" or "protected"))
        end
    end
    local entries = {}
    for _, point in ipairs(K.maps[2524].points) do
        if point.poi then
            local track = K.captureTracks[point.id]
            entries[#entries+1] = point.name .. "=" .. (track and track.faction or "?")
        end
    end
    K.Print(table.concat(entries, " / "))
end

function K.PollCaptures()
    if K.demo then
        -- Simulate the server confirmation one second after the demo timer.
        -- Live ownership must still come from the client observations below.
        local now=GetTime()
        for _,track in pairs(K.captureTracks) do
            if track.contested and track.deadline and now>=track.deadline+1 then
                track.contested=false
                track.completedAt=track.deadline+1
                track.deadline=nil
            end
        end
        return
    end
    local mapID = K.CurrentMap()
    if not mapID then K.ResetCaptures(); return end
    if K.captureMap ~= mapID then K.ResetCaptures(); K.captureMap = mapID end
    local now = GetTime()
    if now < (K.capturePollAt or 0) then return end
    K.capturePollAt = now + 1
    local api = C_AreaPoiInfo
    local ids = {}
    if mapID == 2524 then
        -- The widget can report ownership even when the map POI list is empty.
        for _, point in ipairs(K.maps[mapID].points) do
            if point.poi then ids[#ids+1] = point.poi end
        end
    elseif api and api.GetAreaPOIForMap then
        local ok, listed = pcall(api.GetAreaPOIForMap,mapID)
        if ok and type(listed) == "table" then ids = listed end
    end
    local snapshot, names = {}, {}
    if mapID == 2524 then
        for _, point in ipairs(K.maps[mapID].points) do
            if point.poi then names[point.id] = point.name end
        end
    end
    for _,poiID in ipairs(ids) do
        local valid,info
        if api and api.GetAreaPOIInfo then valid,info = pcall(api.GetAreaPOIInfo,mapID,poiID) end
        if valid and type(info) == "table" then
            local point,status = K.MatchObjectivePOI(mapID,poiID,info)
            if point then
                names[point.id] = info.name or names[point.id]
                if publicValue(info.name) and type(info.name) == "string" and info.name ~= "" then
                    point.liveName = info.name
                end
                updatePosition(point, info)
                local faction,contested
                if status then
                    faction = (status==1 or status==2) and "Alliance" or ((status==3 or status==4) and "Horde" or nil)
                    contested = status==1 or status==3
                elseif mapID == 1459 then
                    if point.mine then
                        faction = mineOwners[info.textureIndex]
                    elseif iconStates[info.textureIndex] then
                        faction,contested = unpack(iconStates[info.textureIndex])
                    end
                end
                if mapID ~= 2524 and mapID ~= 1460 then
                    local seconds, estimated = remaining(api,poiID)
                    snapshot[point.id] = {faction=faction, contested=contested or false,
                        seconds=seconds, estimated=estimated, duration=K.maps[mapID].captureDuration or 61}
                    if mapID == 1459 and point.tower and destroyedTowerPOI(info) then
                        snapshot[point.id] = {destroyed=true, contested=false}
                    elseif point.noCaptureTimer then
                        snapshot[point.id].noTimer = true
                    end
                end
            end
        end
    end
    if mapID == 2524 then
        local widget = darkspearWidget()
        updateDarkspearFlag(widget, now)
        if widget then
            for id in pairs(names) do snapshot[id] = {contested=false} end
            for _,side in ipairs({{"leftIcons","Alliance"},{"rightIcons","Horde"}}) do
                local icons = widget[side[1]]
                if publicValue(icons) and type(icons) == "table" then
                    for _,icon in ipairs(icons) do
                        local state = icon.iconState
                        if publicValue(state) and (state == 1 or state == 2) then
                            local tooltip = objectiveText(icon.state2Tooltip) .. " " .. objectiveText(icon.state1Tooltip)
                            for id,name in pairs(names) do
                                local localized = objectiveText(name)
                                local english = objectiveText(K.Point(mapID,id).name)
                                local matched = (localized ~= "" and tooltip:find(localized,1,true)) or tooltip:find(english,1,true)
                                if matched and (not snapshot[id].contested or state==1) then
                                    snapshot[id]={faction=side[2],contested=state==1,duration=60}
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if next(snapshot) then K.captureTracks = K.CaptureSnapshot(K.captureTracks,snapshot,now) end
end
function K.DemoCaptures()
    K.captureMap = K.demoMap or 1461
    local points = K.maps[K.captureMap].points
    K.captureTracks = {}
    if K.captureMap == 1460 then
        K.warsongFlags = {Alliance={state="Taken",at=GetTime()},Horde={state="At base",at=GetTime()}}
        return
    end
    for i,point in ipairs(points) do
        local faction = i%2==0 and "Horde" or "Alliance"
        if K.captureMap==1459 then faction=point.homeFaction or point.tower end
        K.captureTracks[point.id] = {faction=faction,contested=i<=2,
            deadline=i<=2 and (GetTime()+ (i==1 and 61 or 45)) or nil, estimated=true,duration=61}
    end
    K.captureTracks.centerflag=nil
    if K.captureMap == 2524 then K.darkspearFlag = {observed=true} end
    if K.captureMap==1459 then
        K.captureTracks.towerpoint={destroyed=true,contested=false}
        K.captureTracks.icewing={faction="Horde",contested=true,deadline=GetTime()+301,duration=301,estimated=true}
        for _,point in ipairs(points) do
            if point.boss then K.captureTracks[point.id]=nil end
        end
    end
    -- Preserve the familiar Farm capture in the AB preview.
    if K.captureMap==1461 then
        K.captureTracks.farm={faction="Alliance",contested=true,deadline=GetTime()+61,estimated=true,duration=61}
    end
end
function K.CheckCaptureAlerts()
    for id,track in pairs(K.captureTracks) do
        if track.contested and track.deadline then
            local remaining = track.deadline-GetTime()
            if remaining>0 and remaining<=10 and not track.alerted then
                track.alerted=true
                local point=K.Point(K.DisplayMap(),id)
                if K.db.captureAlerts and point and K.BGEnabled(K.DisplayMap(),"warnings") then
                    local r,g,b = 0.2,0.5,1
                    if track.faction=="Horde" then r,g,b=1,0.2,0.2 end
                    local action = K.CalloutText(" capture in ", " caps in ")
                    local message = point.name .. ": " .. (track.faction or "Unknown") .. action .. (track.estimated and "~" or "") .. math.ceil(remaining) .. "s"
                    UIErrorsFrame:AddMessage(K.FormatMessage(message),r,g,b,1)
                    if K.db.captureSound and PlaySound then PlaySound(8959,"Master") end
                end
            end
        end
    end
end
