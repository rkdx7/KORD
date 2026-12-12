local _,K=...
-- Classic Arathi Basin resource ticks by number of controlled bases.
local rates={10/12,1,10/8,10/6,30}
local timer=CreateFrame("Frame",nil,UIParent)
local text=timer:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
text:SetAllPoints(timer); text:SetJustifyH("CENTER"); timer:SetSize(125,18)
local label=timer:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
label:SetPoint("RIGHT",timer,"CENTER",-26,0)
label:SetText("ETA")
timer:SetClampedToScreen(true)
timer:Hide()
local function update()
    timer:Hide()
    local api=C_UIWidgetManager
    if not K.db or not K.BGEnabled(1461,"eta") or K.demo or K.CurrentMap()~=1461 or not api or not UIWidgetTopCenterContainerFrame then return end
    local container=UIWidgetTopCenterContainerFrame
    local set=api.GetTopCenterWidgetSetID and api.GetTopCenterWidgetSetID()
    if not set then return end
    for _,entry in ipairs(api.GetAllWidgetsBySetID(set) or {}) do
        if entry.widgetType==Enum.UIWidgetVisualizationType.DoubleStatusBar then
            local info=api.GetDoubleStatusBarWidgetVisualizationInfo(entry.widgetID)
            if info and info.shownState==1 and info.leftBarValue~=info.rightBarValue then
                local left=info.leftBarValue>info.rightBarValue
                local faction=left and "Alliance" or "Horde"
                local bases=0
                for _,track in pairs(K.captureTracks) do
                    if track.faction==faction and not track.contested then bases=bases+1 end
                end
                local rate=rates[bases]
                local remaining=left and (info.leftBarMax-info.leftBarValue) or (info.rightBarMax-info.rightBarValue)
                if remaining<=0 then return end
                local seconds=rate and math.ceil(remaining/rate)
                text:SetText(seconds and string.format("~%d:%02d",math.floor(seconds/60),seconds%60) or "--")
                timer:ClearAllPoints(); timer:SetPoint("BOTTOM",container,"TOP",0,3)
                timer:Show(); return
            end
        end
    end
end
local towerHeading = CreateFrame("Frame", "KORDTowerTimerHeading", UIParent)
towerHeading:SetSize(250, 16)
towerHeading:SetPoint("TOP", UIParent, "TOP", 0, -5)
local towerHeadingText = towerHeading:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
towerHeadingText:SetAllPoints(towerHeading)
towerHeadingText:SetText("Time until all towers fall")
towerHeading:Hide()

-- Both sides read from the center of the map toward their starting base.
local towerRow = CreateFrame("Frame", "KORDAlteracTowerRow", UIParent)
towerRow:SetSize(384, 22)
towerRow:SetPoint("TOP", UIParent, "TOP", 0, -3)
towerRow:Hide()
towerRow.icons = {}
local towerTimers = {}
local white = "Interface\\Buttons\\WHITE8X8"
for _, side in ipairs({
    { faction = "Alliance", direction = -1, color = {0.45, 0.72, 1},
        ids = {"stonebunker", "icewing", "southbunker", "northbunker"} },
    { faction = "Horde", direction = 1, color = {1, 0.45, 0.43},
        ids = {"icebloodtower", "towerpoint", "westfrostwolf", "eastfrostwolf"} },
}) do
    local red, green, blue = unpack(side.color)
    local group = CreateFrame("Frame", nil, towerRow, "BackdropTemplate")
    group:SetSize(98, 26)
    group:SetPoint("TOP", towerRow, "TOP", side.direction * 146.5, 0)
    group:SetBackdrop({bgFile = white, edgeFile = white, edgeSize = 1})
    group:SetBackdropColor(red * 0.11, green * 0.11, blue * 0.11, 0.88)
    group:SetBackdropBorderColor(red, green, blue, 0.85)

    local frame = CreateFrame("Frame", "KORD" .. side.faction .. "TowerTimer", group)
    frame:SetSize(90, 17)
    frame:SetPoint("TOP", group, "TOP", 0, -26)
    local divider = frame:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, 0)
    divider:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -5, 0)
    divider:SetHeight(1)
    divider:SetColorTexture(red, green, blue, 0.30)
    local countdown = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    countdown:SetPoint("CENTER", frame, "CENTER", 0, -1)
    countdown:SetTextColor(red, green, blue)
    frame:Hide()
    towerTimers[side.faction] = { frame = frame, countdown = countdown, group = group }

    for index, id in ipairs(side.ids) do
        local point = K.Point(1459, id)
        local icon = K.CreateEmblem(group, 19)
        icon:SetPoint("TOP", group, "TOP", side.direction * (index - 2.5) * 23, -3)
        icon:EnableMouse(true)
        icon:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(point.name)
            GameTooltip:Show()
        end)
        icon:SetScript("OnLeave", function() GameTooltip:Hide() end)
        icon:SetScript("OnHide", function(self)
            if GameTooltip:IsOwned(self) then GameTooltip:Hide() end
        end)
        icon.destroyed = K.CreateDestroyedMark(icon, icon)
        icon.destroyed:SetSize(17, 17)
        towerRow.icons[#towerRow.icons + 1] = {point = point, icon = icon}
    end
end

local function refreshTowerRow()
    local visible = K.db and K.DisplayMap() == 1459 and K.BGEnabled(1459, "enabled")
    if visible then
        for _, entry in ipairs(towerRow.icons) do
            local track = K.captureTracks[entry.point.id]
            K.PaintEmblem(entry.icon, track, 19, entry.point)
            entry.icon.destroyed:SetShown(track and track.destroyed == true or false)
        end
    end
    towerRow:SetShown(visible == true)
end

local function lastTowerUnderAttack(faction)
    local lastTower, lastDeadline
    for _, entry in ipairs(towerRow.icons) do
        local point = entry.point
        if point.tower == faction then
            local track = K.captureTracks[point.id]
            if not track then return end
            if not track.destroyed then
                if not track.contested or not track.deadline then return end
                if not lastDeadline or track.deadline > lastDeadline then
                    lastTower, lastDeadline = entry, track.deadline
                end
            end
        end
    end
    return lastTower
end

local function refreshTowerTimers()
    local inAlterac = K.db and not K.demo and K.CurrentMap() == 1459
    local anyVisible = false
    for faction, display in pairs(towerTimers) do
        local lastTower = inAlterac and lastTowerUnderAttack(faction)
        local remaining = lastTower and K.CaptureLabel(lastTower.point.id, true)
        if remaining then
            anyVisible = true
            display.countdown:SetText(remaining)
            display.group:SetHeight(46)
            display.frame:Show()
        else
            display.group:SetHeight(26)
            display.frame:Hide()
        end
    end
    towerHeading:SetShown(anyVisible)
end

function K.RefreshETA()
    if not pcall(update) then timer:Hide() end
    refreshTowerTimers()
    refreshTowerRow()
end
local poll=CreateFrame("Frame")
local elapsed=0
poll:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if elapsed>=1 then elapsed=0; K.RefreshETA() end
end)
