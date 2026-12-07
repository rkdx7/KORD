local _, K = ...
local badges, plateUnits = {}, {}
local ranksByName, ranksByGUID = {}, {}
local nextScoreRequest = 0
local rankedPlayers = 0
local scoresRestricted = false

local function enabled()
    return K.db and K.db.showRanks and not K.demo and K.CurrentMap()
end

local function readable(value)
    return not issecretvalue or not issecretvalue(value)
end

local function rank(unit)
    if type(unit) ~= "string" or not readable(unit) then return end
    local guid = UnitGUID and UnitGUID(unit)
    if readable(guid) and guid and ranksByGUID[guid] then return ranksByGUID[guid] end
    local name, realm = UnitFullName(unit)
    if readable(name) and readable(realm) and name then
        local full = realm and realm ~= "" and name .. "-" .. realm or name
        return ranksByName[K.Identity(full)]
    end
end

local function drawBadge(parent, anchor, side, value)
    if not parent or (parent.IsForbidden and parent:IsForbidden()) then return end
    local badge = badges[parent]
    if not value then if badge then badge:Hide() end; return end
    if not badge then
        badge = CreateFrame("Frame", nil, parent)
        badge:SetSize(22, 18)
        badge.caption = badge:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        badge.caption:SetPoint("CENTER")
        badge.caption:SetShadowColor(0, 0, 0, 1)
        badge.caption:SetShadowOffset(1, -1)
        badges[parent] = badge
    end
    badge:SetFrameLevel(parent:GetFrameLevel()+5)
    badge:ClearAllPoints()
    if side then badge:SetPoint("LEFT", anchor, "RIGHT", 3, 0)
    else badge:SetPoint("BOTTOM", anchor, "BOTTOM", 0, 2) end
    badge.caption:SetText("#" .. value)
    badge:Show()
end

local function drawPortrait(frame, container, unit)
    if not frame then return end
    local name = frame:GetName()
    local portrait = frame.portrait or (container and (container.Portrait or container.PlayerPortrait))
        or (name and _G[name .. "Portrait"])
    if portrait then drawBadge(portrait:GetParent(), portrait, false, rank(unit)) end
end

local function draw()
    for _, badge in pairs(badges) do badge:Hide() end
    if not enabled() then return end
    drawPortrait(PlayerFrame, PlayerFrame and PlayerFrame.PlayerFrameContainer, "player")
    drawPortrait(TargetFrame, TargetFrame and TargetFrame.TargetFrameContainer, "target")
    drawPortrait(FocusFrame, FocusFrame and FocusFrame.TargetFrameContainer, "focus")
    for _, plate in ipairs(C_NamePlate and C_NamePlate.GetNamePlates and C_NamePlate.GetNamePlates() or {}) do
        if not (plate.IsForbidden and plate:IsForbidden()) then
            local unit = plateUnits[plate] or plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit)
            drawBadge(plate, plate, true, rank(unit))
        end
    end
end

local function readScore(index)
    if C_PvP and C_PvP.GetScoreInfo then
        local ok, info = pcall(C_PvP.GetScoreInfo, index)
        if ok and not readable(info) then
            scoresRestricted = true
            return
        end
        if ok and info then
            if not readable(info.killingBlows) then
                scoresRestricted = true
                return
            end
            if type(info.killingBlows)=="number" then return info.name, info.killingBlows, info.guid end
        end
    end
    if GetBattlefieldScore then
        local ok, name, blows = pcall(GetBattlefieldScore, index)
        if ok then
            if not readable(blows) then scoresRestricted = true
            else return name, blows end
        end
    end
end

function K.RefreshRanks()
    ranksByName, ranksByGUID = {}, {}
    rankedPlayers = 0
    scoresRestricted = false
    local count = enabled() and GetNumBattlefieldScores and GetNumBattlefieldScores()
    if not readable(count) then scoresRestricted = true end
    if not scoresRestricted and type(count) == "number" then
        local list = {}
        for i = 1, count do
            local name, blows, guid = readScore(i)
            if readable(name) and name and type(blows)=="number" then
                list[#list+1] = {id=K.Identity(name), blows=blows, guid=readable(guid) and guid or nil}
            end
        end
        if scoresRestricted then
            draw()
            return
        end
        rankedPlayers = #list
        table.sort(list, function(a,b) return a.blows>b.blows end)
        local place
        for i, row in ipairs(list) do
            if i==1 or row.blows~=list[i-1].blows then place=i end
            if row.id then ranksByName[row.id]=place end
            if row.guid then ranksByGUID[row.guid]=place end
        end
    end
    draw()
end

function K.RequestRanks()
    if not enabled() or not RequestBattlefieldScoreData or GetTime()<nextScoreRequest then return end
    nextScoreRequest=GetTime()+10
    pcall(RequestBattlefieldScoreData)
end

function K.RankStatus()
    if not K.db.showRanks then return "Rank badges: OFF. Use /kord ranks on." end
    if not enabled() then return "Rank badges: ON. Enter a supported battleground." end
    if scoresRestricted then return "Rank badges: ON. WoW is restricting battleground scores." end
    if rankedPlayers == 0 then return "Rank badges: ON. No readable killing-blow scores yet." end
    return string.format("Rank badges: ON. Ranked by killing blows. Scoreboard players: %d.",rankedPlayers)
end

function K.SetRankBadges(enable)
    K.db.showRanks=enable
    K.RefreshRanks()
    K.RequestRanks()
    if K.RefreshRankSetting then K.RefreshRankSetting() end
    K.Print(K.RankStatus())
end

local f=CreateFrame("Frame")
for _, event in ipairs({"UPDATE_BATTLEFIELD_SCORE","PLAYER_ENTERING_WORLD","NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","PLAYER_TARGET_CHANGED","PLAYER_FOCUS_CHANGED"}) do
    f:RegisterEvent(event)
end
-- Some clients expose the completion event separately from the scoreboard refresh.
pcall(f.RegisterEvent,f,"PVP_MATCH_COMPLETE")
f:SetScript("OnEvent",function(_,event,unit)
    if event=="PLAYER_ENTERING_WORLD" then
        plateUnits={}
        nextScoreRequest=0
        K.RequestRanks()
        K.RefreshRanks()
    elseif event=="PVP_MATCH_COMPLETE" then
        nextScoreRequest=0
        K.RequestRanks()
        K.RefreshRanks()
    elseif event=="UPDATE_BATTLEFIELD_SCORE" then
        K.RefreshRanks()
    else
        if event=="NAME_PLATE_UNIT_ADDED" and enabled() and C_NamePlate and C_NamePlate.GetNamePlateForUnit then
            local ok, plate=pcall(C_NamePlate.GetNamePlateForUnit,unit)
            if ok and plate then plateUnits[plate]=unit end
        elseif event=="NAME_PLATE_UNIT_REMOVED" then
            for plate, token in pairs(plateUnits) do if token==unit then plateUnits[plate]=nil end end
        end
        draw()
    end
end)
