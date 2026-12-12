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
local baseGoal = timer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
baseGoal:SetPoint("BOTTOM", timer, "TOP", 0, 0)
baseGoal:SetTextColor(0.55, 0.88, 0.81)
baseGoal:Hide()

function K.ArathiBasesToWin(ours, ourMax, theirs, theirMax)
    if ours < 0 or theirs < 0 or ours >= ourMax or theirs >= theirMax then return end
    for bases, rate in ipairs(rates) do
        local enemyRate = rates[5 - bases]
        local theirsETA = enemyRate and (theirMax - theirs) / enemyRate or math.huge
        if (ourMax - ours) / rate < theirsETA then return bases end
    end
end

local function refreshBaseGoal(info)
    local faction = K.FlagPlayerFaction()
    if not faction then return end
    local owned = 0
    for _, point in ipairs(K.maps[1461].points) do
        local track = K.captureTracks[point.id]
        if not track then return end
        if track.faction == faction and not track.contested then owned = owned + 1 end
    end
    local goal
    if faction == "Alliance" then
        goal = K.ArathiBasesToWin(info.leftBarValue, info.leftBarMax, info.rightBarValue, info.rightBarMax)
    else
        goal = K.ArathiBasesToWin(info.rightBarValue, info.rightBarMax, info.leftBarValue, info.leftBarMax)
    end
    if not goal then return end
    baseGoal:SetText(string.format("Projected win: %s %d %s", owned >= goal and "hold" or "hold at least",
        goal, goal == 1 and "base" or "bases"))
    baseGoal:Show()
    return true
end
local function update()
    timer:Hide()
    baseGoal:Hide()
    local api=C_UIWidgetManager
    if not K.db or not K.BGEnabled(1461,"eta") or K.demo or K.CurrentMap()~=1461 or not api or not UIWidgetTopCenterContainerFrame then return end
    local container=UIWidgetTopCenterContainerFrame
    local set=api.GetTopCenterWidgetSetID and api.GetTopCenterWidgetSetID()
    if not set then return end
    for _,entry in ipairs(api.GetAllWidgetsBySetID(set) or {}) do
        if entry.widgetType==Enum.UIWidgetVisualizationType.DoubleStatusBar then
            local info=api.GetDoubleStatusBarWidgetVisualizationInfo(entry.widgetID)
            if info and info.shownState == 1 then
                local goalVisible = refreshBaseGoal(info)
                local left = info.leftBarValue > info.rightBarValue
                local faction = left and "Alliance" or "Horde"
                local bases = 0
                for _, point in ipairs(K.maps[1461].points) do
                    local track = K.captureTracks[point.id]
                    if track and track.faction == faction and not track.contested then bases = bases + 1 end
                end
                local rate = rates[bases]
                local remaining = left and (info.leftBarMax - info.leftBarValue) or (info.rightBarMax - info.rightBarValue)
                if remaining <= 0 then return end
                local ahead = info.leftBarValue ~= info.rightBarValue
                local seconds = rate and math.ceil(remaining / rate)
                text:SetText(seconds and string.format("~%d:%02d", math.floor(seconds / 60), seconds % 60) or "--")
                text:SetShown(ahead); label:SetShown(ahead)
                timer:ClearAllPoints(); timer:SetPoint("BOTTOM", container, "TOP", 0, 3)
                timer:SetShown(ahead or goalVisible == true)
                return
            end
        end
    end
end
local towerHeading = CreateFrame("Frame", "KORDTowerTimerHeading", UIParent)
towerHeading:SetSize(250, 16)
towerHeading:SetPoint("TOP", UIParent, "TOP", 0, -22)
local towerHeadingText = towerHeading:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
towerHeadingText:SetAllPoints(towerHeading)
towerHeadingText:SetText("Time until all towers fall")
towerHeading:Hide()

-- Both sides read from the center of the map toward their starting base.
local towerRow = CreateFrame("Frame", "KORDAlteracTowerRow", UIParent)
towerRow:SetSize(422, 70)
towerRow:SetPoint("TOP", UIParent, "TOP", 0, -3)
towerRow:Hide()
towerRow.icons = {}
local towerTimers = {}
for _, side in ipairs({
    { faction = "Alliance", direction = -1, color = {0.45, 0.72, 1},
        ids = {"stonebunker", "icewing", "southbunker", "northbunker"} },
    { faction = "Horde", direction = 1, color = {1, 0.45, 0.43},
        ids = {"icebloodtower", "towerpoint", "westfrostwolf", "eastfrostwolf"} },
}) do
    local red, green, blue = unpack(side.color)
    local group = CreateFrame("Frame", nil, towerRow)
    group:SetSize(128, 70)
    group:SetPoint("TOP", towerRow, "TOP", side.direction * 146.5, 0)
    local artwork = group:CreateTexture(nil, "BACKGROUND")
    artwork:SetPoint("TOPLEFT", group, "TOPLEFT")
    artwork:SetPoint("TOPRIGHT", group, "TOPRIGHT")
    artwork:SetHeight(21)
    artwork:SetTexCoord(0, 1, 0, 0.30)
    artwork:SetTexture("Interface\\AddOns\\KORD\\Media\\Alterac" .. side.faction .. "Frame.tga")

    local frame = CreateFrame("Frame", "KORD" .. side.faction .. "TowerTimer", group)
    frame:SetSize(90, 17)
    frame:SetPoint("TOP", group, "TOP", 0, -41)
    local countdown = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    countdown:SetPoint("CENTER", frame, "CENTER", 0, -1)
    countdown:SetTextColor(red, green, blue)
    countdown:SetShadowColor(0, 0, 0, 1)
    countdown:SetShadowOffset(1, -1)
    frame:Hide()
    towerTimers[side.faction] = { frame = frame, countdown = countdown }

    for index, id in ipairs(side.ids) do
        local point = K.Point(1459, id)
        local icon = K.CreateEmblem(group, 19)
        icon:SetPoint("TOP", group, "TOP", side.direction * (index - 2.5) * 23, -21)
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
        K.ApplyPanelAppearance(towerRow, "towers")
        K.ApplyPanelAppearance(towerHeading, "towers")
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
        if K.appearancePreview and K.DisplayMap() == 1459 then remaining = faction == "Alliance" and "~2:15" or "~3:20" end
        if remaining then
            anyVisible = true
            display.countdown:SetText(remaining)
            display.frame:Show()
        else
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
