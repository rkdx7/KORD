local _, K = ...
local bg = { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 }
local function text(parent, value, x, y, font)
    local t = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlightSmall")
    t:SetPoint("TOPLEFT", x, y); t:SetText(value); t:SetJustifyH("LEFT")
    return t
end
local function control(parent, caption, x, callback)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(28, 26); b:SetPoint("TOPRIGHT", x, -10)
    b:SetBackdrop(bg); b:SetBackdropColor(0.06, 0.10, 0.13, 1); b:SetBackdropBorderColor(0.2, 0.35, 0.38, 1)
    b.caption = text(b, caption, 0, 0, "GameFontNormal")
    b.caption:ClearAllPoints(); b.caption:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(0.3, 0.85, 0.77, 1) end)
    b:SetScript("OnLeave", function(self) self:SetBackdropBorderColor(0.2, 0.35, 0.38, 1) end)
    b:SetScript("OnClick", callback)
    return b
end
local warGold = {0.94, 0.73, 0.39}
local warBlue = {0.43, 0.70, 1}
local warRed = {1, 0.46, 0.41}

local function styleWarButton(button, color, factionTint)
    local idle = factionTint and {color[1] * 0.10, color[2] * 0.10, color[3] * 0.10} or {0.10, 0.08, 0.05}
    button:SetBackdropColor(idle[1], idle[2], idle[3], 0.98)
    button:SetBackdropBorderColor(color[1], color[2], color[3], 0.7)
    button.caption:SetTextColor(color[1], color[2], color[3])
    button:SetScript("OnEnter", function(self)
        self:SetBackdropColor(color[1]*0.26, color[2]*0.26, color[3]*0.26, 1)
        self:SetBackdropBorderColor(color[1], color[2], color[3], 1)
    end)
    button:SetScript("OnLeave", function(self)
        self:SetBackdropColor(idle[1], idle[2], idle[3], 0.98)
        self:SetBackdropBorderColor(color[1], color[2], color[3], 0.7)
    end)
end

local shortCries = {
    ["To battle!"] = "Let's go!",
    ["Hold the line!"] = "Hold here!",
    ["Focus healers!"] = "Focus heals!",
    ["Fall back and regroup!"] = "Back up, regroup!",
    ["Stop the enemy flag carrier!"] = "Stop EFC!",
    ["Escort me!"] = "Need escort!",
    ["Protect our flag carrier!"] = "Cover our FC!",
}
local function sendWarCry(cry)
    if not K.db.warCries or not K.DisplayMap() then return end
    local message = K.FormatMessage(K.CalloutText(cry, shortCries[cry]))
    if K.demo then K.Print("[SIMULATION] " .. message); return true end
    if K.ChatBlockedInCombat("YELL") then return end
    return true, (SLASH_YELL1 or "/yell") .. " " .. message
end

local function showWarCryPage(menu, tactics)
    menu.tacticsPage = tactics
    if tactics then menu.cries:Hide(); menu.tactics:Show()
    else menu.tactics:Hide(); menu.cries:Show() end
    menu:SetHeight(tactics and 215 or 250)
    styleWarButton(menu.criesTab,tactics and warBlue or warGold)
    styleWarButton(menu.tacticsTab,tactics and warGold or warBlue)
end

local function makeYellButton(menu, page, cry, index)
    local button = K.MakeChatButton(page, cry, 12, -100-(index-1)*35, 242, "YELL",
        function(self) return sendWarCry(self.cry) end, function() menu:Hide() end)
    button.cry = cry
    return button
end

local function buildWarCryMenu()
    local menu = K.MakeWindow("KORDWarCries", "War Cries", 266, 250)
    menu:SetBackdropBorderColor(warGold[1], warGold[2], warGold[3], 0.85)
    menu.cries = CreateFrame("Frame",nil,menu)
    menu.cries:SetAllPoints(menu)
    menu.cries:EnableMouse(false)
    menu.tactics = CreateFrame("Frame",nil,menu)
    menu.tactics:SetAllPoints(menu)
    menu.tactics:EnableMouse(false)
    menu.criesTab = K.MakeButton(menu,"Cries",12,-44,116,function() showWarCryPage(menu,false) end)
    menu.tacticsTab = K.MakeButton(menu,"Tactics",136,-44,118,function() showWarCryPage(menu,true) end)
    local tabLevel = math.max(menu.cries:GetFrameLevel(),menu.tactics:GetFrameLevel())+1
    for _,tab in ipairs({menu.criesTab,menu.tacticsTab}) do
        tab:SetFrameLevel(tabLevel)
        tab:EnableMouse(true)
        tab:RegisterForClicks("LeftButtonUp")
    end
    menu.channelLabel = text(menu.cries,"",12,-81)
    menu.channelLabel:SetTextColor(0.74,0.75,0.77)
    menu.buttons = {}
    for i = 1,4 do
        menu.buttons[i] = makeYellButton(menu, menu.cries, "", i)
    end

    menu.tacticsChannelLabel = text(menu.tactics,"",12,-81)
    menu.tacticsChannelLabel:SetTextColor(0.74,0.75,0.77)
    menu.tacticsButtons = {}
    local cries = {"Focus healers!", "Focus fire!", "Fall back and regroup!"}
    for i, cry in ipairs(cries) do
        local button = makeYellButton(menu, menu.tactics, cry, i)
        styleWarButton(button,i == 3 and warRed or warGold)
        menu.tacticsButtons[i] = button
    end
    return menu
end

local function refreshWarCryLock(menu)
    local locked = not K.demo and InCombatLockdown()
    if menu.chatLocked == locked then return end
    menu.chatLocked = locked
    local hint = K.demo and "Simulation only" or (locked and "Chat locked" or "Click a line to yell nearby")
    menu.channelLabel:SetText(hint)
    menu.tacticsChannelLabel:SetText(hint)
    for _, controls in ipairs({menu.buttons, menu.tacticsButtons}) do
        for _, b in ipairs(controls) do K.SetChatButtonAvailable(b, not locked) end
    end
end

local function openWarCries(tactics)
    if not K.db.warCries or not K.DisplayMap() then return end
    if not K.warCryMenu then K.warCryMenu = buildWarCryMenu() end
    if K.warCryMenu:IsShown() and K.warCryMenu.tacticsPage == tactics then
        K.warCryMenu:Hide()
        return
    end
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if not K.warCries[faction] and GetPlayerFactionGroup then
        faction = GetPlayerFactionGroup("player")
    end
    local menu = K.warCryMenu
    menu.chatLocked = nil
    local factionColor = faction == "Alliance" and warBlue or (faction == "Horde" and warRed or warGold)
    for i, button in ipairs(menu.buttons) do
        styleWarButton(button, i == 1 and factionColor or warGold)
        button.cry = i == 1 and (K.warCries[faction] or "For our team!") or K.warCries.shared[i-1]
        button.caption:SetText(button.cry)
    end
    refreshWarCryLock(menu)
    showWarCryPage(menu,tactics)
    menu:ClearAllPoints()
    local hudRight = K.hud:GetRight()
    local width = UIParent:GetWidth()
    local scale = K.hud:GetEffectiveScale()/UIParent:GetEffectiveScale()
    if hudRight and width and hudRight*scale+274 > width then
        menu:SetPoint("TOPRIGHT",K.hud,"TOPLEFT",-8,0)
    else
        menu:SetPoint("TOPLEFT",K.hud,"TOPRIGHT",8,0)
    end
    menu:Show()
end

local function announceTowerTimers(faction)
    if K.DisplayMap() ~= 1459 then return end
    local timers = {}
    for _, point in ipairs(K.maps[1459].points) do
        local track = K.captureTracks[point.id]
        if point.tower == faction and track and track.contested and not track.destroyed then
            local label = K.CaptureLabel(point.id, true)
            if label and label:match("^~?%d+:%d%d$") then
                timers[#timers + 1] = (point.short or point.name) .. " " .. label
            end
        end
    end
    if #timers == 0 then
        K.Print("No active destruction timers for " .. faction .. " objectives.")
        return
    end
    local objectives = faction == "Alliance" and "Alliance bunkers" or "Horde towers"
    local message = K.FormatMessage(objectives .. K.CalloutText(" fall in: ", " ETA: ") .. table.concat(timers, ", "))
    if K.demo then K.Print("[SIMULATION] " .. message); return true end
    if K.ChatBlockedInCombat("INSTANCE_CHAT") then return end
    return true, K.PrepareInstanceChat(message)
end

local function buildTowerAnnouncements(hud)
    local panel = CreateFrame("Frame", nil, hud, "BackdropTemplate")
    panel:SetPoint("TOPLEFT", 10, -47)
    panel:SetPoint("TOPRIGHT", -10, -47)
    panel:SetHeight(56)
    panel:SetBackdrop(bg)
    panel:SetBackdropColor(0.055, 0.075, 0.095, 0.94)
    panel:SetBackdropBorderColor(0.17, 0.30, 0.35, 0.85)
    panel.heading = text(panel, "ANNOUNCE TOWER TIMERS", 8, -6)
    panel.heading:SetTextColor(0.75, 0.83, 0.88)
    for i, faction in ipairs({"Alliance", "Horde"}) do
        local color = faction == "Alliance" and warBlue or warRed
        local button = K.MakeChatButton(panel, faction, 8 + (i - 1) * 141, -21, 133, "INSTANCE_CHAT",
            function() return announceTowerTimers(faction) end)
        styleWarButton(button, color, true)
        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetSize(16, 16)
        icon:SetPoint("LEFT", 9, 0)
        icon:SetTexture("Interface\\AddOns\\KORD\\Media\\Tower.tga")
        icon:SetVertexColor(unpack(color))
        panel[faction] = button
    end
    panel:Hide()
    return panel
end

local function validNumber(n) return type(n) == "number" and n == n and math.abs(n) < 10000 end
function K.BuildHUD()
    if K.hud then return end
    local f = CreateFrame("Frame", "KORDHUD", UIParent, "BackdropTemplate")
    K.hud = f
    f:SetWidth(310); f:SetFrameStrata("MEDIUM"); f:SetClampedToScreen(true)
    f:SetMovable(true); f:EnableMouse(true)
    f:SetBackdrop(bg); f:SetBackdropColor(0.025, 0.04, 0.055, 0.96)
    f:SetBackdropBorderColor(0.17, 0.32, 0.34, 1)
    local x, y = K.db.hudX, K.db.hudY
    if not validNumber(x) or not validNumber(y) then x, y = 300, 100 end
    f:SetPoint("TOPLEFT", UIParent, "CENTER", x, y)
    local header = CreateFrame("Frame", nil, f)
    -- Keep the mouse-enabled drag area clear of the header buttons.
    header:SetPoint("TOPLEFT")
    header:SetPoint("TOPRIGHT",f,"TOPRIGHT",-76,0)
    header:SetHeight(46)
    header:EnableMouse(true); header:RegisterForDrag("LeftButton")
    f.header = header
    header:SetScript("OnDragStart", function() f:StartMoving() end)
    header:SetScript("OnDragStop", function()
        f:StopMovingOrSizing()
        local cx, cy = f:GetLeft(), f:GetTop()
        local px, py = UIParent:GetCenter()
        if cx and cy and px and py then
            local ratio = f:GetEffectiveScale() / UIParent:GetEffectiveScale()
            K.db.hudX, K.db.hudY = cx * ratio - px, cy * ratio - py
            f:ClearAllPoints(); f:SetPoint("TOPLEFT", UIParent, "CENTER", K.db.hudX, K.db.hudY)
        end
    end)
    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetTexture("Interface\\AddOns\\KORD\\Media\\Icon.tga")
    logo:SetSize(34, 34); logo:SetPoint("TOPLEFT", 10, -6)
    text(header, "KORD", 51, -9, "GameFontNormalLarge"):SetTextColor(0.94, 0.77, 0.41)
    f.subtitle = text(header, "BATTLEFIELD OVERVIEW", 51, -29)
    f.subtitle:SetTextColor(0.37, 0.81, 0.76)
    f.minimize = control(f, "-", -10, function()
        K.db.hudCollapsed = not K.db.hudCollapsed
        K.RefreshHUD()
    end)
    control(f, "...", -44, function() K.settings:Show() end)
    f.towerAnnouncements = buildTowerAnnouncements(f)
    f.scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    f.scroll:SetPoint("TOPLEFT", 10, -51); f.scroll:SetWidth(270)
    f.content = CreateFrame("Frame", nil, f.scroll)
    f.content:SetSize(270, 1); f.scroll:SetScrollChild(f.content)
    f.empty = text(f.content, "No active signals.", 8, -14)
    f.empty:SetWidth(254)
    f.footer = text(f, "Drag header to move", 12, 0)
    f.footer:ClearAllPoints(); f.footer:SetPoint("BOTTOMLEFT", 12, 9)
    f.footer:SetTextColor(0.46, 0.55, 0.62)
    f.warCryButton = K.MakeButton(f, "Cries", 0, 0, K.strategyEnabled and 92 or 139, function() openWarCries(false) end)
    f.warCryButton:ClearAllPoints()
    f.warCryButton:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",12,8)
    styleWarButton(f.warCryButton, warGold)
    f.tacticsButton = K.MakeButton(f, "Tactics", 0, 0, K.strategyEnabled and 92 or 139, function() openWarCries(true) end)
    f.tacticsButton:ClearAllPoints()
    if K.strategyEnabled then
        f.tacticsButton:SetPoint("BOTTOM", f, "BOTTOM", 0, 8)
    else
        f.tacticsButton:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 8)
    end
    styleWarButton(f.tacticsButton, warBlue)
    f.strategyButton = K.MakeButton(f, "Strategy", 0, 0, 92, function() K.OpenStrategy() end)
    f.strategyButton:ClearAllPoints()
    f.strategyButton:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -12, 8)
    for _,button in ipairs({f.warCryButton, f.tacticsButton, f.strategyButton}) do
        button:EnableMouse(true)
        button:RegisterForClicks("LeftButtonUp")
        button:Hide()
    end
    f.rows = {}
    f.flagRows = {}
    f.rolesRow = false
end
local function refreshFlagRoles(hud, mapID, offset)
    local roles = mapID == 1460 and K.WarsongRoles()
    if not roles or not K.FlagPlayerFaction() then
        if hud.rolesRow then hud.rolesRow:Hide() end
        return offset
    end
    if not hud.rolesRow then
        local row = CreateFrame("Frame", nil, hud.content)
        hud.rolesRow = row
        row:SetSize(270, 26)
        for index, role in ipairs({"Escort", "Return"}) do
            local b = control(row, role, 0, function()
                local current = K.DisplayMap() == 1460 and K.WarsongRoles()
                if not current then return end
                local sender, faction = K.Self(), K.FlagPlayerFaction()
                local choice = current[sender] == role and "withdraw" or role
                if not K.ApplyWarsongRole(faction, choice, sender) then return end
                if not K.demo and not K.SendPeerPacket("W1;" .. faction .. ";role;" .. choice) then
                    K.Print("Your role was recorded locally. Team sharing is unavailable.")
                end
                K.RefreshHUD()
            end)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", (index - 1) * 137, 0)
            b:SetSize(133, 26)
            row[role] = b
        end
    end
    local row = hud.rolesRow
    local myself = K.Self()
    local counts = {Escort = 0, Return = 0}
    for sender, role in pairs(roles) do
        if sender == myself or K.IsBattlegroundTeammate(sender) then counts[role] = counts[role] + 1
        else roles[sender] = nil end
    end
    for role, count in pairs(counts) do
        local chosen = roles[myself] == role
        row[role].caption:SetText(role .. " · " .. count .. (chosen and " (you)" or ""))
        row[role].caption:SetTextColor(unpack(chosen and warGold or warBlue))
    end
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", 0, -offset)
    row:Show()
    return offset + 32
end
local function refreshFlagCarriers(hud, mapID, offset)
    for _, row in pairs(hud.flagRows) do row:Hide() end
    if mapID ~= 1460 then return offset end
    local faction = K.FlagPlayerFaction()
    for _, owner in ipairs({"Alliance","Horde"}) do
        local state, carrier = K.WarsongFlagStatus(owner)
        if state and state ~= "At base" then
            local row = hud.flagRows[owner]
            if not row then
                row = CreateFrame("Frame",nil,hud.content,"BackdropTemplate")
                row:SetWidth(270)
                row:SetBackdrop(bg)
                row:SetBackdropColor(0.055,0.075,0.095,0.95)
                local color = owner == "Alliance" and warBlue or warRed
                row:SetBackdropBorderColor(color[1]*0.55,color[2]*0.55,color[3]*0.55,1)
                row.title = text(row,owner .. " Flag",10,-7,"GameFontNormal")
                row.title:SetTextColor(color[1],color[2],color[3])
                row.detail = text(row,"",10,-25)
                row.detail:SetWidth(242)
                row.action = K.MakeChatButton(row,"",9,-45,252,"YELL",function() return sendWarCry(row.cry) end)
                hud.flagRows[owner] = row
            end
            row.detail:SetText(state == "Taken" and (carrier and "Carrier: " .. carrier or "Being carried") or state)
            local exit = K.WarsongExitLabel(owner)
            if exit then row.detail:SetText(exit) end
            local showAction = state=="Taken" and K.db.warCries and (faction=="Alliance" or faction=="Horde")
            if showAction then
                local ownFlag = owner==faction
                local isCarrier = carrier and K.Identity(carrier)==K.Self()
                row.cry = ownFlag and "Stop the enemy flag carrier!" or (isCarrier and "Escort me!" or "Protect our flag carrier!")
                row.action.caption:SetText(row.cry)
                row.action:Show()
            else
                row.action:Hide()
            end
            local height = showAction and 80 or 46
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT",0,-offset)
            row:SetHeight(height)
            row:Show()
            offset=offset+height+8
        end
    end
    return offset
end

local function secondsLeft(report, now)
    return math.max(0, math.ceil(report.expires - now)) .. "s"
end
function K.RefreshHUD()
    if not K.db then return end
    K.BuildHUD()
    K.RefreshMinimapBases()
    if K.RefreshHUDSetting then K.RefreshHUDSetting() end
    local f = K.hud
    K.ApplyPanelAppearance(f, "hud")
    local _, instanceType = IsInInstance()
    local liveHidden = not K.demo and (instanceType ~= "pvp" or not K.BGEnabled(K.CurrentMap(true), "enabled"))
    if liveHidden or K.db.hudVisible == false then
        if K.warCryMenu then K.warCryMenu:Hide() end
        f.towerAnnouncements:Hide()
        f:Hide(); return
    end
    local mapID = K.DisplayMap()
    local map = K.maps[mapID]
    f.strategyButton:SetShown(K.strategyEnabled and map ~= nil)
    if map and K.db.warCries then
        f.warCryButton:Show(); f.tacticsButton:Show()
        if K.warCryMenu and K.warCryMenu:IsShown() then refreshWarCryLock(K.warCryMenu) end
    else
        f.warCryButton:Hide(); f.tacticsButton:Hide()
        if K.warCryMenu then K.warCryMenu:Hide() end
    end
    local now, entries = GetTime(), {}
    for _, point in ipairs(map and map.points or {}) do
        local report = K.State().reports[mapID .. ":" .. point.id]
        local details = {}
        for _, spec in ipairs(K.tacticalSignals) do
            local report = report and report[spec[1]]
            if report and report.expires > now then
                details[#details+1] = "|c" .. spec[4] .. spec[2] .. "|r  " .. secondsLeft(report, now)
            end
        end
        for _, spec in ipairs({{"tank","Need tank","ff52d9cb"},{"heal","Need healer","ff52d9cb"},{"rally","REGROUP","ff55ddcc"},{"avoid","DO NOT ATTACK","ffff4444"},{"target", "TARGET", "ffffcc66"}, {"help", "Help", "ff52d9cb"}, {"defend", "Defend", "ff52d9cb"}, {"enemies", "Enemies", "ffff7b7b"}, {"incoming", "Incoming", "ffff7b7b"}, {"attack", "Under attack", "ffff7b7b"}, {"flag", "Flag carrier spotted", "ffffcc66"}}) do
            local value = report and report[spec[1]]
            if value and value.expires > now then
                local content = (spec[1]=="tank" or spec[1]=="heal" or spec[1] == "rally" or spec[1] == "avoid" or spec[1] == "target" or spec[1] == "incoming" or spec[1] == "attack" or spec[1] == "flag") and spec[2] or (spec[2] .. ": " .. value.count)
                if spec[1]=="help" or spec[1]=="defend" then
                    content = spec[2] .. ": " .. K.Model.RequestProgress(K.State(),mapID,point.id,spec[1],now,value.count)
                end
                details[#details + 1] = "|c" .. spec[3] .. content .. "|r  |cff8799a6" .. secondsLeft(value, now) .. "|r"
            end
        end
        if #details > 0 then
            entries[#entries + 1] = {point=point, details=details}
        end
    end
    f.subtitle:SetText((K.demo and "SIMULATION / " or (map and "LIVE / " or "READY / ")) .. #entries .. " ACTIVE BASES")
    f.minimize.caption:SetText(K.db.hudCollapsed and "+" or "-")
    local shortcutsVisible = f.warCryButton:IsShown() or f.strategyButton:IsShown()
    if K.db.hudCollapsed then
        f.towerAnnouncements:Hide()
        f.scroll:Hide(); f.footer:Hide(); f:SetHeight(shortcutsVisible and 84 or 46); f:Show(); return
    end
    local showTowerAnnouncements = mapID == 1459
    if showTowerAnnouncements then
        local panel = f.towerAnnouncements
        local locked = not K.demo and InCombatLockdown()
        if panel.chatLocked ~= locked then
            panel.chatLocked = locked
            panel.heading:SetText(locked and "Chat locked" or "ANNOUNCE TOWER TIMERS")
            K.SetChatButtonAvailable(panel.Alliance, not locked)
            K.SetChatButtonAvailable(panel.Horde, not locked)
        end
        panel:Show()
    else f.towerAnnouncements:Hide() end
    if showTowerAnnouncements ~= f.towerLayout then
        f.towerLayout = showTowerAnnouncements
        f.scroll:ClearAllPoints()
        f.scroll:SetPoint("TOPLEFT", 10, showTowerAnnouncements and -110 or -51)
    end
    f.scroll:Show()
    if shortcutsVisible then f.footer:Hide() else f.footer:Show() end
    for _, row in ipairs(f.rows) do row:Hide() end
    local gridEnd = map and (K.baseTray.layoutHeight + 8) or 0
    local offset = refreshFlagRoles(f, mapID, gridEnd)
    offset = refreshFlagCarriers(f, mapID, offset)
    for i, entry in ipairs(entries) do
        local row = f.rows[i]
        if not row then
            row = CreateFrame("Frame", nil, f.content, "BackdropTemplate")
            row:SetWidth(270); row:SetBackdrop(bg)
            row:SetBackdropColor(0.055, 0.075, 0.095, 0.95)
            row:SetBackdropBorderColor(0.12, 0.19, 0.23, 1)
            row.nameLabel = text(row, "", 10, -10, "GameFontNormal")
            row.emblem=K.CreateEmblem(row,22); row.emblem:SetPoint("TOPRIGHT",-8,-5)
            row.targetEffect=K.CreateTargetEffect(row.emblem)
            row.details = text(row, "", 10, -31); row.details:SetWidth(250)
            f.rows[i] = row
        end
        row:SetPoint("TOPLEFT", 0, -offset)
        row.nameLabel:SetText(entry.point.name)
        K.PaintEmblem(row.emblem,K.captureTracks[entry.point.id],22,entry.point)
        K.RefreshTargetEffect(row.targetEffect,mapID,entry.point.id,22)
        row.details:SetText(table.concat(entry.details, "\n"))
        local height = 37 + #entry.details * 15
        row:SetHeight(height); row:Show(); offset = offset + height + 8
    end
    if #entries == 0 and offset == gridEnd then
        f.empty:SetText(map and "No active signals." or "Join a battleground, or try /kord test.")
        f.empty:ClearAllPoints(); f.empty:SetPoint("TOPLEFT",8,-offset-14)
        f.empty:Show(); offset = offset + 60
    else f.empty:Hide() end
    f.content:SetHeight(math.max(1, offset))
    local viewport = math.min(360, offset)
    local towerSpace = showTowerAnnouncements and 59 or 0
    f.scroll:SetHeight(viewport); f:SetHeight(viewport + (shortcutsVisible and 96 or 80) + towerSpace); f:Show()
end
