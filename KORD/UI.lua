local _, K = ...
local colors = {
    teal = { 0.20, 0.85, 0.77 }, red = { 1, 0.29, 0.32 },
    green = { 0.35, 0.94, 0.57 }, gold = { 0.92, 0.73, 0.37 },
    muted = { 0.45, 0.53, 0.60 },
}
local backdrop = { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 }
local function label(parent, text, x, y, template)
    local font = parent:CreateFontString(nil, "OVERLAY", template or "GameFontNormal")
    font:SetPoint("TOPLEFT", x, y)
    font:SetTextColor(0.88, 0.92, 0.94)
    font:SetText(text)
    return font
end
local function surface(frame, color)
    frame:SetBackdrop(backdrop)
    frame:SetBackdropColor(0.035, 0.052, 0.07, 0.97)
    frame:SetBackdropBorderColor(color[1], color[2], color[3], 0.65)
end
local function button(parent, text, x, y, width, callback, color, template)
    color = color or colors.teal
    local b = CreateFrame("Button", nil, parent, template or "BackdropTemplate")
    b:SetSize(width or 110, 28); b:SetPoint("TOPLEFT", x, y)
    surface(b, color)
    b.caption = label(b, text, 0, 0)
    b.caption:ClearAllPoints(); b.caption:SetPoint("CENTER")
    b:SetScript("OnEnter", function(self)
        self:SetBackdropColor(color[1] * 0.20, color[2] * 0.20, color[3] * 0.20, 1)
        self:SetBackdropBorderColor(color[1], color[2], color[3], 1)
    end)
    b:SetScript("OnLeave", function(self) surface(self, color) end)
    b:SetScript("OnMouseDown", function(self) self.caption:SetPoint("CENTER", 0, -1) end)
    b:SetScript("OnMouseUp", function(self) self.caption:SetPoint("CENTER", 0, 0) end)
    if callback then b:SetScript("OnClick", callback) end
    return b
end
function K.MakeChatButton(parent, caption, x, y, width, channel, prepare, onAccepted)
    local control = button(parent, caption, x, y, width, nil, nil, "BackdropTemplate,InsecureActionButtonTemplate")
    control:SetAttribute("type1", "macro")
    control:SetAttribute("useOnKeyDown", false)
    control:RegisterForClicks("LeftButtonUp")
    control:SetScript("PreClick", function(self)
        self:SetAttribute("macrotext1", nil)
        local accepted, macro, message = prepare(self)
        self.chatAccepted, self.chatMacro = accepted == true, macro ~= nil
        self.chatMessage = message
        if macro then
            self:SetAttribute("macrotext1", macro)
            K.BeginChatMacro()
        end
    end)
    control:SetScript("PostClick", function(self)
        local accepted = self.chatAccepted
        if self.chatMacro then
            accepted = K.EndChatMacro(channel, self.chatMessage)
        end
        self.chatMessage = nil
        self:SetAttribute("macrotext1", nil)
        if accepted and onAccepted then onAccepted() end
    end)
    return control
end
function K.AddObjectiveHistory(mapID, pointID)
    local now = GetTime()
    local history = K.Model.History(K.State(), mapID, pointID, now)
    if #history == 0 then return end
    GameTooltip:AddLine("Recent signals", unpack(colors.teal))
    for _, entry in ipairs(history) do
        local message = string.format(K.text[entry.kind], K.Point(mapID, pointID).name, entry.count)
        GameTooltip:AddLine(string.format("%ds ago: %s (%s)", math.floor(now - entry.at), message, entry.sender),
            0.85, 0.88, 0.9, true)
    end
end
local function window(name, title, width, height)
    local f = CreateFrame("Frame", name, UIParent, "BackdropTemplate")
    f:SetSize(width, height); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
    surface(f, colors.muted)
    local accent = f:CreateTexture(nil, "ARTWORK")
    accent:SetColorTexture(0.20, 0.85, 0.77, 1)
    accent:SetPoint("TOPLEFT", 1, -1); accent:SetPoint("TOPRIGHT", -1, -1); accent:SetHeight(2)
    local icon = f:CreateTexture(nil, "ARTWORK")
    icon:SetSize(30, 30); icon:SetPoint("TOPLEFT", 12, -10)
    icon:SetTexture("Interface\\AddOns\\KORD\\Media\\Icon.tga")
    label(f, title, 50, -19, "GameFontNormalLarge")
    button(f, "x", width - 36, -12, 24, function() f:Hide() end, colors.muted)
    f:SetScript("OnShow", function(self)
        if not K.db.animations then self:SetAlpha(1); return end
        self:SetAlpha(0)
        local elapsed = 0
        self:SetScript("OnUpdate", function(panel, delta)
            elapsed = elapsed + delta
            panel:SetAlpha(math.min(1, elapsed / 0.14))
            if elapsed >= 0.14 or not K.db.animations then
                panel:SetAlpha(1); panel:SetScript("OnUpdate", nil)
            end
        end)
    end)
    f:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil); self:SetAlpha(1) end)
    UISpecialFrames[#UISpecialFrames + 1] = name
    f:Hide()
    return f
end
function K.OpenMatchRecap()
    local recap = K.lastMatchRecap
    if not recap then K.Print("No finished battleground to recap."); return end
    local f = K.matchRecap
    if not f then
        f = window("KORDMatchRecap", "KORD / Match recap", 350, 205)
        K.matchRecap = f
        f.map = label(f, "", 18, -57, "GameFontNormalLarge")
        f.counts = {}
        local rows = {
            {"objectives", "Objectives with KORD reports"},
            {"answered", "Requests you answered"},
            {"arrivals", "Arrivals confirmed by the team"},
        }
        for index, row in ipairs(rows) do
            local y = -88 - (index - 1) * 28
            label(f, row[2], 18, y, "GameFontHighlight")
            local value = label(f, "", 0, 0, "GameFontNormal")
            value:ClearAllPoints()
            value:SetPoint("TOPRIGHT", -18, y)
            value:SetTextColor(unpack(colors.teal))
            f.counts[row[1]] = value
        end
    end
    f.map:SetText(recap.mapName)
    for key, value in pairs(f.counts) do value:SetText(tostring(recap[key])) end
    f:Show()
end
function K.HideInstanceChatDraft()
    if K.instanceChatDraft then K.instanceChatDraft:Hide() end
end
function K.ShowInstanceChatDraft(message)
    local mapID = K.CurrentMap()
    if not mapID or K.demo or InCombatLockdown() then return false end
    local f = K.instanceChatDraft
    if not f then
        f = window("KORDInstanceChatDraft", "KORD / Instance chat", 402, 148)
        K.instanceChatDraft = f
        f.hint = label(f, "", 16, -55, "GameFontHighlightSmall")
        local input = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
        f.input = input
        input:SetSize(364, 26)
        input:SetPoint("TOPLEFT", 20, -76)
        input:SetAutoFocus(false)
        input:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        input:SetScript("OnEscapePressed", K.HideInstanceChatDraft)
        input:SetScript("OnTextChanged", function(self, edited)
            if edited then self:SetText(f.command); self:HighlightText() end
        end)
        f.openChat = button(f, "Open chat", 16, -110, 178, function()
            if K.demo or InCombatLockdown() or f.mapID ~= K.CurrentMap() then f:Hide(); return end
            local activeChat = ChatFrameUtil and ChatFrameUtil.GetActiveWindow or ChatEdit_GetActiveWindow
            local openChat = ChatFrameUtil and ChatFrameUtil.OpenChat or ChatFrame_OpenChat
            local ok, active
            if activeChat then ok, active = pcall(activeChat) end
            if ok and not active and openChat and pcall(openChat, f.command, DEFAULT_CHAT_FRAME) then
                f:Hide()
                K.Print("Press Enter to send the instance chat message.")
            else
                f.hint:SetText("Copy the message and paste it into instance chat.")
            end
        end)
        f.selectText = button(f, "Select text", 202, -110, 184, function()
            input:SetFocus()
            input:HighlightText()
            f.hint:SetText("Copy the selected text and paste it into instance chat.")
        end)
        f:HookScript("OnHide", function() input:ClearFocus() end)
        f:RegisterEvent("PLAYER_ENTERING_WORLD")
        f:RegisterEvent("PLAYER_REGEN_DISABLED")
        f:SetScript("OnEvent", function(self, event)
            if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_DISABLED" then self:Hide() end
        end)
    end
    f.mapID, f.command = mapID, K.InstanceChatCommand(message)
    f.input:SetText(f.command)
    f.hint:SetText("Auto-send blocked. Open chat and press Enter to send.")
    f:Show()
    f:Raise()
    return true
end
K.pins = {}
function K.StopEffects()
    for _, pin in ipairs(K.pins) do
        pin:SetScript("OnUpdate", nil)
        pin.ring:Hide(); pin.ring2:Hide(); pin.sweep:Hide(); pin.check:Hide()
    end
    for _, panel in ipairs({ K.settings, K.action }) do
        panel:SetScript("OnUpdate", nil); panel:SetAlpha(1)
    end
end
function K.PlayEffect(report)
    if not K.db.animations or K.editPositions then return end
    for _, pin in ipairs(K.pins) do
        if pin:IsShown() and pin.mapID == report.map and pin.point.id == report.point then
            pin.ring:Hide(); pin.ring2:Hide(); pin.sweep:Hide(); pin.check:Hide()
            local color = report.kind == "target" and colors.gold or (report.kind == "clean" and colors.green or ((report.kind == "help" or report.kind == "defend") and colors.teal or colors.red))
            pin.ring:SetVertexColor(color[1], color[2], color[3])
            pin.ring2:SetVertexColor(color[1], color[2], color[3])
            local elapsed = 0
            pin:SetScript("OnUpdate", function(self, delta)
                elapsed = elapsed + delta
                local duration=report.kind == "target" and 1.4 or 0.8
                if elapsed >= duration or not K.db.animations then
                    self:SetScript("OnUpdate", nil)
                    self.ring:Hide(); self.ring2:Hide(); self.sweep:Hide(); self.check:Hide()
                    return
                end
                local progress = elapsed / duration
                if report.kind == "clean" then
                    self.sweep:SetWidth(32 * progress); self.sweep:SetAlpha(1 - progress)
                    self.sweep:Show(); self.check:SetAlpha(1 - progress * progress); self.check:Show()
                else
                    self.ring:SetSize(34 + progress * 35, 34 + progress * 35)
                    self.ring:SetAlpha(1 - progress); self.ring:Show()
                    if (report.kind == "help" or report.kind == "defend" or report.kind == "target") and progress > 0.3 then
                        local p = (progress - 0.3) / 0.7
                        self.ring2:SetSize(34 + p * 24, 34 + p * 24)
                        self.ring2:SetAlpha(1 - p); self.ring2:Show()
                    end
                end
            end)
        end
    end
end
function K.RefreshMuted()
    if not K.mutedContent then return end
    local names = {}
    for name in pairs(K.db.muted) do names[#names + 1] = name end
    table.sort(names)
    for _, row in ipairs(K.mutedRows) do row:Hide() end
    K.mutedEmpty:SetText(#names == 0 and "No muted players. Your team has a voice." or "")
    for i, name in ipairs(names) do
        local row = K.mutedRows[i]
        if not row then
            row = CreateFrame("Frame", nil, K.mutedContent)
            row:SetSize(370, 34)
            row.nameLabel = label(row, "", 4, -8, "GameFontHighlightSmall")
            row.nameLabel:SetWidth(265); row.nameLabel:SetJustifyH("LEFT")
            button(row, "Unmute", 280, -1, 84, function() K.SetMute(row.playerName, false) end)
            K.mutedRows[i] = row
        end
        row.playerName = name; row.nameLabel:SetText(name)
        row:SetPoint("TOPLEFT", 0, -(i - 1) * 36); row:Show()
    end
    K.mutedContent:SetHeight(math.max(100, #names * 36))
end
local guideSections = {
    { "Getting started",
        "Open Settings with the KORD minimap icon or /kord. Drag the icon around the minimap to reposition it.",
        "In a battleground, click an objective on the world map or in the Battlefield panel to open its signals. Drag the panel by its header. Use the minus or plus control to collapse or expand it. The dots in the header open Settings.",
        "To practice, open Battlegrounds and preview any of the four maps. Simulation keeps every signal, whisper and cry local. Type /kord test to exit simulation." },
    { "Send a private order to a teammate",
        "|cff52d9cb1. Pick a player.|r Left-click a teammate's marker on the battleground map. If markers overlap, choose the player from the list.",
        "|cff52d9cb2. Pick an objective and an action.|r Choose Move to, Attack or Defend. Include current intel to add an active enemy report, attack warning or capture timer when available.",
        "|cff52d9cb3. Send the order.|r Read the preview and click Send whisper. For example, Please defend Farm.",
        "If you cannot select a map marker, open Private player orders in Settings > Players or type /kord orders." },
    { "Share signals with your team",
        "|cff52d9cbEnemies and Clean.|r Report a count you see yourself. Clean clears the enemy count and announces that the area is clear. Enemy reports expire after 30, 60 or 120 seconds, depending on your settings.",
        "The Nearby signal panel appears as you approach an objective. Click an enemy count or Clean to report at that location. Drag the header to move the panel. Turn it off in Settings > General.",
        "Before a battleground starts, click Hello team! in the Nearby signal panel. Hover over Hello team!, Balanced plan or Fast push to preview the text. Click a plan to share a suggested opening in team chat.",
        "|cff52d9cbRequest help and Defend this base.|r Choose how many players you need. Requests expire after 60 seconds. Use Join help or Join defend to volunteer, I'm here to confirm arrival, and Withdraw to cancel your response. The sender can cancel the request early.",
        "|cff52d9cbSet priority target, Do not attack and Regroup before attack.|r Call out the next objective, mark a base to avoid or choose where the team should gather. One priority target is active at a time and lasts up to 120 seconds.",
        "|cff52d9cbIncoming and Under attack.|r Warn that enemies are approaching or already fighting at an objective. In flag maps, use Flag carrier spotted when available. At Alterac bosses and captains, use Need tank or Need healer.",
        "Current signals update for teammates using KORD. With Battleground chat enabled, clicking a signal also sends an announcement directly to team chat." },
    { "Read the map and Battlefield panel",
        "Alliance objectives are blue, Horde objectives are red and neutral objectives are gray. A partly colored icon shows a capture in progress. Enable Animations for the capture sweep and signal effects.",
        "Capture countdowns appear above the objective icons in the Battlefield panel. A timer with ~ is an estimate. The icon switches to its final state when the game confirms the outcome.",
        "Below the icons, the Battlefield panel groups active signals by objective and shows how long they have left. H3 asks for three helpers and D2 asks for two defenders. Hover over a map marker or an objective in the panel for up to four recent signals sent in the last two minutes." },
    { "Strategy",
        not K.strategyEnabled and "The Strategy menu is temporarily disabled." or "Open Strategy at the bottom of the Battlefield panel or type /kord strategy. Choose a battleground and a plan. The game map shows the suggested routes in teal and gold. Use the faction button to switch sides and read the assignments and fallback on the right.",
        K.strategyEnabled and "Read the English message under the diagram. Share in BG chat sends it with one click in the matching battleground outside combat. In simulation, Preview locally shows it only to you." or nil },
    { "Cries and Tactics",
        "|cff52d9cbCries|r lets you shout a faction rallying cry or a quick line such as Hold the line! The faction cry follows your character's faction.",
        "|cff52d9cbTactics|r lets you shout Focus healers!, Focus fire! or Fall back and regroup! Focus fire asks nearby players to concentrate on one enemy. Open either menu from the bottom of the Battlefield panel and click a line to yell. Outside combat, the button uses a localized yell macro. KORD displays a local error for yells in combat. The War Cries button setting controls both menus." },
    { "Battleground-specific features",
        "|cff52d9cbArathi Basin.|r The ETA above the scores estimates when the match will end at the current scoring pace. The base goal estimates how many bases your team needs to hold to reach the score cap first. Both update as scores and base control change.",
        "|cff52d9cbWarsong Gulch.|r Flag icons light up when taken and show the dropped or scored state when available. Report the enemy carrier’s exit with Tunnel, Ramp or Graveyard. Exit reports last 20 seconds. Both sides’ exits are marked on the world map. While carrying their flag, click Escort me or Need a healer. When your flag returns, the carrier sees You can score! While both flags are taken, use Escort or Return in the Battlefield panel to volunteer. Click your role again to withdraw. The Battlefield panel shows the carrier when identified.",
        "|cff52d9cbAlterac Valley.|r Towers, bunkers, graveyards, mines, bosses and captains have distinct markers. Capture timers appear above objectives in the panel, and 10-second warnings can be enabled for this map. Use Alliance or Horde under Announce tower timers to share the known destruction timers for that faction. Destroyed towers and bunkers get a red cross.",
        "|cff52d9cbDarkspear Islands.|r The Nearby signal panel offers Get the Flag when the center flag is expected at mid. When a team carries it, the panel offers calls to protect or intercept the carrier. /kord bases shows available base information during the match." },
    { "Customize KORD",
        "|cff52d9cbGeneral.|r Choose how KORD sends and displays messages. Short PvP callouts uses terms like inc (incoming), def (defenders) and EFC (enemy flag carrier). Enable Hide [KORD] prefix to remove the tag. Introduce KORD to team invites teammates to search for KORD on CurseForge.",
        "|cff52d9cbBattlegrounds.|r Each map has a KORD switch, a preview, and map-specific options. Turn KORD off for a map to pause its markers, panels, and messages. Common has the Battlefield panel toggle, the objective list, and Map & capture options.",
        "|cff52d9cbPlayers.|r Mute a player's KORD alerts locally using Player-Realm. Unmute restores their alerts. The optional killing-blow rank shows on portraits and nameplates when WoW provides readable scores. Tied players share a rank.",
        "|cff52d9cbKORD Players.|r See teammates detected in the current battleground. Two-way confirmed means the addons exchanged messages in both directions. Use Refresh to check again.",
        "|cff52d9cbDisplay.|r Adjust scale and opacity for the Battlefield panel, Nearby panel and Alterac tower display. Preview the panels outside battlegrounds.",
        "|cff52d9cbDebug.|r Hide Blizzard base icons removes matching native objective art where a visible KORD marker can replace it. Turn it off to show the original icons." },
    { "Command reference",
        "|cff52d9cb/kord|r opens Settings. |cff52d9cb/kord hud|r toggles the Battlefield panel. |cff52d9cb/kord objectives|r opens the objective list. |cff52d9cb/kord orders|r opens private orders.",
        "|cff52d9cb/kord test ab, wsg, av or di|r previews the named battleground. Enter one code, such as /kord test av. Use /kord test on its own to leave the preview.",
        "|cff52d9cb/kord edit|r unlocks map markers so you can drag them. Run it again to lock them. |cff52d9cb/kord mute Player-Realm|r and |cff52d9cb/kord unmute Player-Realm|r manage muted players.",
        "KORD shows a private recap of coordination activity at the end of the match. Use |cff52d9cb/kord recap|r to reopen your latest recap this session.",
        "|cff52d9cb/kord status|r shows sharing diagnostics. |cff52d9cb/kord ranks|r checks rank availability. Add on or off to toggle rank badges." },
}
local function buildGuide(page)
    local width, height = 388, 320
    local hint = label(page, "Scroll to read", 0, 0, "GameFontHighlightSmall")
    hint:ClearAllPoints()
    hint:SetPoint("TOPRIGHT", -23, -18)
    hint:SetTextColor(0.65, 0.74, 0.79)

    local scroll = CreateFrame("ScrollFrame", nil, page)
    scroll:SetPoint("TOPLEFT", 20, -48)
    scroll:SetSize(width, height)
    scroll:EnableMouseWheel(true)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(width, height)
    scroll:SetScrollChild(content)

    local track = page:CreateTexture(nil, "ARTWORK")
    track:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 6, 0)
    track:SetSize(3, height)
    track:SetColorTexture(0.21, 0.30, 0.34, 0.7)
    local thumb = page:CreateTexture(nil, "OVERLAY")
    thumb:SetWidth(3)
    thumb:SetColorTexture(unpack(colors.teal))

    local cards = {}
    for i, section in ipairs(guideSections) do
        local card = CreateFrame("Frame", nil, content, "BackdropTemplate")
        card:SetWidth(width)
        card:SetBackdrop(backdrop)
        card:SetBackdropColor(0.065, 0.085, 0.10, 1)
        card:SetBackdropBorderColor(0.22, 0.30, 0.34, 0.8)
        label(card, section[1], 12, -11, "GameFontNormalLarge"):SetTextColor(unpack(colors.gold))
        local body = label(card, table.concat(section, "\n\n", 2), 12, -34, "GameFontHighlight")
        body:SetWidth(width - 24)
        body:SetJustifyH("LEFT")
        body:SetJustifyV("TOP")
        cards[i] = { frame = card, body = body }
    end

    local offset, maxOffset, thumbHeight = 0, 0, height
    local function moveTo(value)
        offset = math.max(0, math.min(value, maxOffset))
        scroll:SetVerticalScroll(offset)
        local progress = maxOffset > 0 and offset / maxOffset or 0
        thumb:ClearAllPoints()
        thumb:SetPoint("TOPLEFT", track, "TOPLEFT", 0, -(height - thumbHeight) * progress)
    end
    scroll:SetScript("OnShow", function()
        local y = 0
        for _, card in ipairs(cards) do
            local cardHeight = math.ceil(card.body:GetStringHeight()) + 47
            card.frame:SetPoint("TOPLEFT", 0, -y)
            card.frame:SetHeight(cardHeight)
            y = y + cardHeight + 10
        end
        local contentHeight = math.max(height, y - 10)
        content:SetHeight(contentHeight)
        scroll:UpdateScrollChildRect()
        maxOffset = contentHeight - height
        thumbHeight = math.max(18, height * height / contentHeight)
        thumb:SetHeight(thumbHeight)
        moveTo(offset)
    end)
    scroll:SetScript("OnMouseWheel", function(_, delta) moveTo(offset - delta * 56) end)
end
local battlegroundSwitches = {}
local function updateBattlegroundSwitch(control, mapID)
    local enabled = K.BGEnabled(mapID, "enabled")
    control.caption:SetText(enabled and "KORD: ON" or "KORD: OFF")
    control.caption:SetTextColor(unpack(enabled and colors.teal or colors.gold))
end
local function refreshBattlegroundToggle(mapID)
    if K.strategy then K.strategy:Hide() end
    local current = K.CurrentMap(true) == mapID
    if not K.BGEnabled(mapID, "enabled") then
        for _, panel in pairs({K.action, K.orders, K.objectives}) do
            if panel.mapID == mapID then panel:Hide() end
        end
        if K.demo and K.demoMap == mapID then
            K.SetDemo(false)
        elseif current and not K.demo then
            K.HideInstanceChatDraft()
            K.ResetCaptures()
            K.StopEffects()
        end
    end
    if current then
        K.RefreshRanks()
        K.RefreshETA()
    end
    K.RefreshMap()
    K.RefreshHUD()
    K.RefreshNearbySignal()
end
local function toggleBattleground(mapID)
    local options = K.db.bgOptions[mapID]
    options.enabled = options.enabled == false
    updateBattlegroundSwitch(battlegroundSwitches[mapID], mapID)
    refreshBattlegroundToggle(mapID)
end

local function buildPeerPage(page)
    local summary = label(page, "", 20, -45, "GameFontHighlightSmall")
    summary:SetWidth(395)
    local scroll = CreateFrame("ScrollFrame", nil, page, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -75)
    scroll:SetPoint("BOTTOMRIGHT", -36, 55)
    local content = CreateFrame("Frame", nil, scroll)
    scroll:SetScrollChild(content)
    local rows = {}
    local function refresh()
        local peers, message = K.PeerList()
        summary:SetText(message)
        for index, peer in ipairs(peers) do
            local row = rows[index]
            if not row then
                row = label(content, "", 0, -(index - 1) * 22, "GameFontHighlightSmall")
                rows[index] = row
            end
            local version = peer.version and ("  v" .. peer.version) or ""
            row:SetText(peer.name .. version .. (peer.confirmed and "  |  Two-way confirmed" or "  |  Detected"))
            row:SetTextColor(unpack(peer.confirmed and colors.teal or colors.gold))
            row:Show()
        end
        for index = #peers + 1, #rows do rows[index]:Hide() end
        content:SetSize(370, math.max(1, #peers * 22))
    end
    button(page, "Refresh", 20, -327, 100, function() K.ScanPeers(); refresh() end)
    page:HookScript("OnShow", function() K.ScanPeers(); refresh() end)
    local elapsed = 0
    page:SetScript("OnUpdate", function(_, delta)
        elapsed = elapsed + delta
        if elapsed >= 0.5 then elapsed = 0; refresh() end
    end)
end

local function buildDisplayPage(page)
    local function refresh()
        K.RefreshHUD()
        K.RefreshNearbySignal()
        K.RefreshETA()
    end
    local function cycleControl(key, property, title, x, y)
        local function caption(control)
            control.caption:SetText(string.format("%s: %d%%", title, math.floor(K.PanelValue(key, property) * 100 + 0.5)))
        end
        local control = button(page, "", x, y, 191, function(self)
            local choices = K.panelOptions[property]
            local current = K.PanelValue(key, property)
            local index = 1
            while choices[index] ~= current do index = index + 1 end
            local options = K.db.panelAppearance
            if type(options[key]) ~= "table" then options[key] = {} end
            options[key][property] = choices[index % #choices + 1]
            caption(self)
            refresh()
        end)
        caption(control)
    end
    for index, panel in ipairs({{"hud", "Battlefield panel"}, {"nearby", "Nearby panel"}, {"towers", "Alterac tower display"}}) do
        local y = -49 - (index - 1) * 70
        label(page, panel[2], 20, y, "GameFontHighlight"):SetTextColor(unpack(colors.teal))
        cycleControl(panel[1], "scale", "Scale", 20, y - 20)
        cycleControl(panel[1], "alpha", "Opacity", 219, y - 20)
    end
    local preview = button(page, "Preview panels", 20, -270, 191, function(self)
        if K.appearancePreview then
            K.SetDemo(false)
        elseif select(2, IsInInstance()) == "pvp" then
            K.Print("Panel preview is available outside battlegrounds.")
        elseif K.SetDemo(true, 1459, true) then
            K.RefreshETA()
            K.settings:Hide()
        end
        self.caption:SetText(K.appearancePreview and "Stop preview" or "Preview panels")
    end)
    page:HookScript("OnShow", function()
        preview.caption:SetText(K.appearancePreview and "Stop preview" or "Preview panels")
    end)
    local tip = label(page, "Preview outside battlegrounds. It follows your panel visibility settings.", 20, -308, "GameFontHighlightSmall")
    tip:SetWidth(390)
end

function K.BuildSettings()
    local f = window("KORDSettings", "KORD / Settings", 580, 420)
    K.settings = f
    local shell=f
    local pages, tabs = {}, {}
    local rail=shell:CreateTexture(nil,"BACKGROUND",nil,1)
    rail:SetColorTexture(0.055,0.095,0.11,1)
    rail:SetPoint("TOPLEFT",shell,"TOPLEFT",1,-42)
    rail:SetPoint("BOTTOMLEFT",shell,"BOTTOMLEFT",1,1)
    rail:SetWidth(135)
    local version = label(shell, "Version " .. K.version, 0, 0, "GameFontHighlightSmall")
    version:ClearAllPoints()
    version:SetPoint("BOTTOMLEFT", shell, "BOTTOMLEFT", 12, 12)
    version:SetTextColor(0.65, 0.74, 0.79)
    local function selectPage(index)
        for i,panel in ipairs(pages) do
            if i==index then panel:Show() else panel:Hide() end
            tabs[i].caption:SetTextColor(unpack(i==index and colors.gold or colors.teal))
            tabs[i].indicator:SetShown(i==index)
        end
    end
    local function page(name,index)
        local panel=CreateFrame("Frame",nil,shell)
        panel:SetPoint("TOPLEFT",shell,"TOPLEFT",138,-42)
        panel:SetPoint("BOTTOMRIGHT",shell,"BOTTOMRIGHT",-1,1)
        pages[index]=panel
        local tab=button(shell,name,9,-56-(index-1)*38,120,function() selectPage(index) end)
        tabs[index]=tab
        tab.indicator=tab:CreateTexture(nil,"OVERLAY")
        tab.indicator:SetColorTexture(0.94,0.76,0.37,1)
        tab.indicator:SetPoint("TOPLEFT",2,-2); tab.indicator:SetPoint("BOTTOMLEFT",2,2)
        tab.indicator:SetWidth(3)
        label(panel,name,20,-14,"GameFontNormalLarge")
        return panel
    end
    f=page("General",1)
    local bg=page("Battlegrounds",2)
    local players=page("Players",3)
    local guide=page("Guide",4)
    local debugPanel=page("Debug",5)
    buildPeerPage(page("KORD Players",6))
    buildDisplayPage(page("Display",7))
    local pings = page("Pings",8)
    button(pings, "Set up ping keys", 20, -45, 205, function() K.OpenPingSetup() end)
    label(pings, "Native WoW pings for targets and locations.", 20, -88, "GameFontHighlightSmall")
    selectPage(1)
    local sections, sectionTabs={},{}
    local function section(title,index)
        local panel=CreateFrame("Frame",nil,bg)
        panel:SetAllPoints(bg)
        sections[index]=panel
        local x=20+((index-1)%2)*202
        local y=-46-math.floor((index-1)/2)*33
        sectionTabs[index]=button(bg,title,x,y,198,function()
            for i,other in ipairs(sections) do
                sectionTabs[i].caption:SetTextColor(unpack(i==index and colors.gold or colors.teal))
                if i==index then other:Show() else other:Hide() end
            end
        end)
        sectionTabs[index].caption:SetTextColor(unpack(index==1 and colors.gold or colors.teal))
        label(panel,title,20,-160,"GameFontNormalLarge")
        if index~=1 then panel:Hide() end
        return panel
    end
    local common=section("Common",1)
    K.db.bgOptions=K.db.bgOptions or {}
    for index,mapID in ipairs({1461,1460,1459,2524}) do
        local panel=section(K.maps[mapID].name,index+1)
        local options=K.db.bgOptions[mapID] or {}
        K.db.bgOptions[mapID]=options
        local nextY=-198
        local function nextRow()
            local y=nextY
            nextY=nextY-38
            return y
        end
        local function option(title,key)
            local function caption() return title .. (options[key]==false and ": OFF" or ": ON") end
            button(panel,caption(),20,nextRow(),400,function(self)
                options[key]=options[key]==false
                self.caption:SetText(caption())
                K.RefreshMap()
            end)
        end
        local enabledSwitch = button(panel, "", 20, nextRow(), 400, function() toggleBattleground(mapID) end)
        battlegroundSwitches[mapID] = enabledSwitch
        updateBattlegroundSwitch(enabledSwitch, mapID)
        option("World map objective markers","markers")
        if mapID==1461 then option("Estimated finish time","eta")
        elseif mapID==2524 then option("Overlay native objective icons","overlay")
        elseif mapID==1460 then option("Flag carrier report button","flag")
        else option("10-second capture warnings","warnings") end
        button(panel,"Preview this battleground",20,nextRow(),400,function()
            if K.SetDemo(true,mapID) then shell:Hide() end
        end)
    end
    buildGuide(guide)
    local function toggle(text, key, y, x, width)
        width = width or 400
        local b = button(f, "", x or 20, y, width)
        label(b, text, 10, -8, "GameFontHighlightSmall")
        local value = label(b, "", width - 50, -8, "GameFontHighlightSmall")
        local function update() value:SetText(K.db[key] and "ON" or "OFF"); value:SetTextColor(unpack(K.db[key] and colors.teal or colors.muted)) end
        b:SetScript("OnClick", function()
            K.db[key] = not K.db[key]
            if key == "animations" and not K.db[key] then K.StopEffects() end
            if key == "warCries" then K.RefreshHUD() end
            if key == "hideNativeObjectives" then K.RefreshMap() end
            if key == "nearbySignals" then K.RefreshNearbySignal() end
            if key == "hideMessagePrefix" or key == "shortCallouts" then K.RefreshOrderPreview() end
            if key=="showRanks" then
                K.SetRankBadges(K.db[key])
            end
            update()
        end)
        if key == "showRanks" then K.RefreshRankSetting = update end
        update()
    end
    local combatNotice = CreateFrame("Frame", nil, f, "BackdropTemplate")
    combatNotice:SetSize(400, 42)
    combatNotice:SetPoint("TOPLEFT", 20, -40)
    surface(combatNotice, colors.gold)
    combatNotice:SetBackdropColor(0.12, 0.095, 0.06, 0.97)
    local noticeText = label(combatNotice,
        "The WoW API blocks KORD from sending chat messages while you are in combat.", 0, 0, "GameFontHighlight")
    noticeText:ClearAllPoints()
    noticeText:SetPoint("TOPLEFT", 12, -4)
    noticeText:SetPoint("BOTTOMRIGHT", -12, 4)
    noticeText:SetJustifyH("LEFT")
    noticeText:SetJustifyV("MIDDLE")
    noticeText:SetTextColor(0.95, 0.83, 0.62)

    toggle("Battleground chat", "chat", -93, 20, 196)
    toggle("Hide [KORD] prefix", "hideMessagePrefix", -93, 224, 196)
    toggle("Short PvP callouts", "shortCallouts", -125)
    toggle("Visual alerts", "visual", -157, 20, 196)
    toggle("Sound alerts", "sound", -157, 224, 196)
    toggle("Animations", "animations", -189)
    toggle("War Cries button", "warCries", -221)
    toggle("Nearby signal panel", "nearbySignals", -253)
    K.MakeChatButton(f,"Introduce KORD to team",20,-341,400,"INSTANCE_CHAT",function()
        if K.demo or not K.CurrentMap() then K.Print("Join a battleground to introduce KORD."); return end
        if K.ChatBlockedInCombat("INSTANCE_CHAT") then return end
        local message = K.FormatMessage(K.CalloutText(
            "Coordinate attacks and defense for a better chance to win. Search for KORD on CurseForge.",
            "Quick BG calls with KORD. Find it on CurseForge!"))
        return true, K.PrepareInstanceChat(message)
    end)
    local ttlLabel = label(f, "Enemy report lifetime: " .. K.db.ttl .. "s", 20, -297)
    button(f, "Change", 320, -288, 100, function()
        K.db.ttl = K.db.ttl == 30 and 60 or (K.db.ttl == 60 and 120 or 30)
        ttlLabel:SetText("Enemy report lifetime: " .. K.db.ttl .. "s")
    end)
    label(f, "Help / defense: 60s   |   Target: 120s", 20, -322, "GameFontHighlightSmall")
    f=players
    toggle("BG rank by killing blows", "showRanks", -48)
    label(players,"Portrait and nameplate badges. Tied players share a rank.",20,-89,"GameFontHighlightSmall")
    label(f, "Muted Players", 20, -126, "GameFontNormalLarge")
    label(f, "Mute KORD alerts locally. Use Player-Realm.", 20, -151, "GameFontHighlightSmall")
    local input = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    input:SetSize(278, 26); input:SetPoint("TOPLEFT", 26, -176)
    input:SetAutoFocus(false); input:SetMaxLetters(100)
    input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    button(f, "Mute", 320, -174, 100, function() K.SetMute(input:GetText(), true); input:ClearFocus() end, colors.red)
    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 20, -213); scroll:SetSize(380, 100)
    K.mutedContent = CreateFrame("Frame", nil, scroll)
    K.mutedContent:SetSize(370, 100); scroll:SetScrollChild(K.mutedContent)
    K.mutedRows = {}
    K.mutedEmpty = label(K.mutedContent, "", 4, -8, "GameFontHighlightSmall")
    f=debugPanel
    toggle("Hide Blizzard base icons", "hideNativeObjectives", -52)
    local nativeHint = label(f,"Applies to all battlegrounds when matching KORD markers are visible.",20,-91,"GameFontHighlightSmall")
    nativeHint:SetWidth(400); nativeHint:SetJustifyH("LEFT")
    toggle("Verbose logging", "verboseLogging", -128)
    local logHint = label(f,"Show KORD errors and WoW restrictions in your local chat.",20,-167,"GameFontHighlightSmall")
    logHint:SetWidth(400); logHint:SetJustifyH("LEFT")
    f=common
    button(f, "Try simulation", 20, -236, 160, function()
        local displayed=WorldMapFrame and WorldMapFrame:GetMapID()
        if K.SetDemo(true,K.maps[displayed] and displayed or K.CurrentMap(true) or 1461) then shell:Hide() end
    end)
    K.hudToggle = button(f, "", 190, -236, 230, function()
        K.db.hudVisible = K.db.hudVisible == false
        K.RefreshHUD()
    end)
    K.RefreshHUDSetting = function()
        local enabled = K.db.hudVisible ~= false
        K.hudToggle.caption:SetText("Battlefield panel: " .. (enabled and "ON" or "OFF"))
        K.hudToggle.caption:SetTextColor(unpack(enabled and colors.teal or colors.muted))
    end
    button(f, "Map & capture options", 20, -278, 195, function() K.OpenMapOptions() end)
    button(f, "Objectives", 225, -278, 195, function() K.OpenObjectives() end)
    button(players, "Private player orders", 20, -329, 400, function() K.OpenOrders() end)
    K.RefreshHUDSetting()
    K.RefreshMuted()
end
local function signalButton(panel, caption, x, y, width, kind, count, color)
    local b = button(panel, caption, x, y, width, nil, color, "BackdropTemplate,InsecureActionButtonTemplate")
    b:SetAttribute("type1", "macro")
    b:SetAttribute("useOnKeyDown", false)
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("PreClick", function(self)
        self:SetAttribute("macrotext1", nil)
        self.instanceMessage = nil
        if panel.refreshPoint then
            local point = panel.point
            panel.refreshPoint()
            if panel.point ~= point then return end
        end
        if not panel.point or (panel == K.nearbySignal and not K.demo and K.db.chat and InCombatLockdown()) then return end
        local action = type(kind) == "function" and kind() or kind
        local macro, message = K.Send(panel.mapID, panel.point.id, action, count, true)
        if macro then
            self.instanceMessage = message
            self:SetAttribute("macrotext1", macro)
            K.BeginChatMacro()
        end
    end)
    b:SetScript("PostClick", function(self)
        if self.instanceMessage then K.EndChatMacro("INSTANCE_CHAT", self.instanceMessage) end
        self.instanceMessage = nil
        self:SetAttribute("macrotext1", nil)
    end)
    return b
end
local function flagCallMessage(action, faction)
    if K.DisplayMap() == 2524 then
        local state, carrier = K.DarkspearFlagStatus()
        if state == "Ready" and action == "Get" then return K.CalloutText("Let's get the flag at mid!", "Grab flag mid!") end
        if state ~= "Taken" or not faction then return end
        if carrier == faction then
            if action == "Protect" then return K.CalloutText("Protect our flag carrier!", "Cover our FC!") end
        elseif action == "Catch" then return K.CalloutText("Catch the enemy flag carrier!", "Stop EFC!")
        elseif action == "Recover" then return K.CalloutText("Let's get the flag back!", "Get flag back!") end
        return
    end

end
local function quickInstanceCall(message)
    if K.demo then K.Print("[SIMULATION] " .. message); return true end
    if K.ChatBlockedInCombat("INSTANCE_CHAT") then return end
    return true, K.PrepareInstanceChat(message)
end
function K.IsBattlegroundPreparing(mapID)
    if not mapID or K.demo then return false end
    local states = Enum and Enum.PvPMatchState
    local read = C_PvP and C_PvP.GetActiveMatchState
    if not states or not read then return false end
    local ok, state = pcall(read)
    return ok and not (issecretvalue and issecretvalue(state)) and type(state) == "number"
        and (state == states.Waiting or state == states.StartUp)
end
local function flagCall(action)
    local mapID = K.DisplayMap()
    if not K.db.nearbySignals or mapID ~= 2524 then return end
    if K.IsBattlegroundPreparing(mapID) then return end
    local call = flagCallMessage(action, K.FlagPlayerFaction())
    if call then return quickInstanceCall(K.FormatMessage(call)) end
end
local warsongActions = {
    exit = {{"Tunnel"}, {"Ramp"}, {"Graveyard"}},
    carrier = {{"Escort me", "Escort me! I have their flag.", "Escort me!"}, {"Need a healer", "Our flag carrier needs a healer!", "Heal our FC!"}},
    escort = {{"Protect carrier", "Protect our flag carrier!", "Cover our FC!"}},
}

local function buildWarsongButtons(parent)
    local buttons = {}
    for mode, actions in pairs(warsongActions) do
        local group = {}
        buttons[mode] = group
        local width = (214 - (#actions - 1) * 2) / #actions
        for index, action in ipairs(actions) do
            local function prepare()
                if K.DisplayMap() ~= 1460 or not K.db.nearbySignals or K.IsBattlegroundPreparing(1460)
                    or K.WarsongQuickMode() ~= mode or (not K.demo and InCombatLockdown()) then return end
                if mode == "exit" then
                    local faction = K.FlagPlayerFaction()
                    if not K.ApplyWarsongExit(faction, action[1], K.Self()) then return end
                    if not K.demo then K.SendPeerPacket("W1;" .. faction .. ";exit;" .. action[1]) end
                    K.RefreshNearbySignal()
                    K.RefreshHUD()
                    if not K.db.chat and not K.demo then return true end
                    return quickInstanceCall(K.FormatMessage(K.CalloutText("Enemy flag carrier leaving our base through "
                        .. action[1]:lower() .. "!", "EFC out " .. action[1]:lower() .. "!")))
                end
                return quickInstanceCall(K.FormatMessage(K.CalloutText(action[2], action[3])))
            end
            local b = K.MakeChatButton(parent, action[1], 7 + (index - 1) * (width + 2), 0, width, "INSTANCE_CHAT", prepare)
            b:SetHeight(23)
            b.caption:SetFontObject(GameFontHighlightSmall)
            b:Hide()
            group[index] = b
        end
    end
    return buttons
end

local greetings = {"Hello team!", "Hey everyone!", "Hey team!", "Hi all!", "Hey folks!", "Good to see you all!"}
local preMatchMap, greetingIndex
local function pickCall(count, previous)
    if not previous then return math.random(count) end
    local index = math.random(count - 1)
    return index >= previous and index + 1 or index
end
local function makeGreetingButton(panel)
    local b = K.MakeChatButton(panel, "Hello team!", 7, -22, 214, "INSTANCE_CHAT", function()
        local mapID = K.CurrentMap()
        if K.db.nearbySignals and mapID == preMatchMap and K.IsBattlegroundPreparing(mapID) then
            return quickInstanceCall(greetings[greetingIndex])
        end
    end)
    b:SetHeight(23)
    b.caption:SetTextColor(unpack(colors.teal))
    b:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(greetings[greetingIndex], 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
    b:Hide()
    return b
end
local function makeOpeningPlanButton(panel, index, title)
    local function plan(mapID)
        local choices = K.openingPlans[mapID]
        return choices and choices[index]
    end
    local b = K.MakeChatButton(panel, title, 7 + (index - 1) * 109, -47, 105, "INSTANCE_CHAT", function()
        local mapID = K.CurrentMap()
        local message = plan(mapID)
        if K.db.nearbySignals and mapID == preMatchMap and K.IsBattlegroundPreparing(mapID) and message then
            return quickInstanceCall(K.FormatMessage(message))
        end
    end)
    b:SetHeight(23)
    b:HookScript("OnEnter", function(self)
        local message = plan(preMatchMap)
        if not message then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(message, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:HookScript("OnLeave", function() GameTooltip:Hide() end)
    b:Hide()
    return b
end
-- Anchor secure controls to UIParent so the Nearby panel stays movable in combat.
local function placeNearbySecureButton(control, panel, offset)
    local center = panel:GetCenter()
    local bottom = panel:GetBottom()
    if not center or not bottom then control:Hide(); return end
    K.ApplyPanelAppearance(control, "nearby")
    local scale = panel:GetEffectiveScale() / control:GetEffectiveScale()
    local x, y = center * scale, (bottom - offset) * scale
    if control.x ~= x or control.y ~= y then
        control:ClearAllPoints()
        control:SetPoint("TOP", UIParent, "BOTTOMLEFT", x, y)
        control.x, control.y = x, y
    end
    control:Show()
end

local nearbyBossTarget
local function refreshNearbyBossTarget(panel, boss)
    if InCombatLockdown() or (panel and panel.dragging) then return end
    if not boss then
        if nearbyBossTarget then nearbyBossTarget:Hide() end
        return
    end
    if not nearbyBossTarget then
        nearbyBossTarget = button(UIParent, "Target boss", 0, 0, 214, nil, colors.gold,
            "BackdropTemplate,SecureActionButtonTemplate")
        nearbyBossTarget:SetHeight(23)
        nearbyBossTarget:SetFrameStrata("HIGH")
        nearbyBossTarget:SetClampedToScreen(true)
        nearbyBossTarget:RegisterForClicks("LeftButtonUp")
        nearbyBossTarget:SetAttribute("useOnKeyDown", false)
        nearbyBossTarget:SetAttribute("type1", "macro")
    end
    local control = nearbyBossTarget
    if control.boss ~= boss then
        local name = boss.name
        if boss.id == "vanndar" and GetLocale and GetLocale() == "frFR" then name = "Vanndar Foudrepique" end
        control:SetAttribute("macrotext1", (SLASH_TARGETEXACT1 or "/targetexact") .. " " .. name)
        control.caption:SetText("Target " .. boss.short)
        control.boss = boss
    end
    placeNearbySecureButton(control, panel, 2)
end

local function isFinalAlteracBoss(point)
    return point and point.boss and not point.captain
end

local function canRequestBuffs(mapID)
    local request = K.buffRequest
    return K.db.nearbySignals and not K.demo and mapID ~= nil
        and request ~= nil
        and request.mapID == mapID and GetTime() < request.expires
end

local function prepareBuffSay(message)
    if K.ChatBlockedInCombat("SAY") then return end
    return true, (SLASH_SAY1 or "/say") .. " " .. K.FormatMessage(message)
end

local groupBuffRow
local function makeGroupBuffButton(row, index)
    local control = button(row, "", 3 + (index - 1) * 28, -2, 26, nil, colors.teal,
        "BackdropTemplate,SecureActionButtonTemplate")
    control:SetHeight(26)
    local icon = control:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", control, "TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", control, "BOTTOMRIGHT", -2, 2)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    control.spellIcon = icon
    control:RegisterForClicks("LeftButtonUp")
    control:SetAttribute("useOnKeyDown", false)
    control:SetAttribute("type1", "macro")
    control:SetScript("PreClick", function(self)
        if InCombatLockdown() then return end
        self:SetAttribute("macrotext1", nil)
        if not self.spell or not canRequestBuffs(K.CurrentMap()) then return end
        local target = "[nocombat,@player]"
        if self.spell.classTarget or self.spell.friendlyTarget then target = "[nocombat,@target,help,nodead]" .. target end
        self:SetAttribute("macrotext1", (SLASH_CAST1 or "/cast") .. " " .. target .. " " .. self.spell.name)
    end)
    control:SetScript("PostClick", function(self)
        if not InCombatLockdown() then self:SetAttribute("macrotext1", nil) end
    end)
    control:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(self.spell.label)
        if self.spell.classTarget then GameTooltip:AddLine("Applies to your friendly target’s class.", 1, 1, 1) end
        if self.spell.detail then GameTooltip:AddLine(self.spell.detail, 1, 1, 1) end
        GameTooltip:Show()
    end)
    control:HookScript("OnLeave", function() GameTooltip:Hide() end)
    return control
end

local function refreshGroupBuffRow(panel, spells, boss)
    if InCombatLockdown() or (panel and panel.dragging) then return end
    if not spells or #spells == 0 then
        if groupBuffRow then groupBuffRow:Hide() end
        return
    end
    if not groupBuffRow then
        local row = CreateFrame("Frame", nil, UIParent, "BackdropTemplate,SecureHandlerStateTemplate")
        surface(row, colors.teal)
        row:SetFrameStrata("HIGH")
        row:SetClampedToScreen(true)
        row:SetAttribute("_onstate-kordcombat", [[
            if newstate == "combat" then self:Hide() end
        ]])
        if RegisterStateDriver then RegisterStateDriver(row, "kordcombat", "[combat] combat; ready") end
        row.buttons = {}
        groupBuffRow = row
    end
    local row = groupBuffRow
    for index, spell in ipairs(spells) do
        local control = row.buttons[index]
        if not control then
            control = makeGroupBuffButton(row, index)
            row.buttons[index] = control
        end
        control.spell = spell
        control.spellIcon:SetTexture(spell.icon)
        control:Show()
    end
    for index = #spells + 1, #row.buttons do row.buttons[index]:Hide() end
    row:SetSize(#spells * 28 + 4, 30)
    placeNearbySecureButton(row, panel, boss and 27 or 2)
end

local function buildNearbyBuffButton(panel, class)
    local control = K.MakeChatButton(panel, "", 7, -22, 105, "SAY", function(self)
        if not self.recipient or not canRequestBuffs(K.CurrentMap()) then return end
        local recipient = K.NearbyBuffRecipients()[class]
        if not recipient or recipient.identity ~= self.recipient.identity or recipient.buff.name ~= self.recipient.buff.name then
            K.Print("That buff request is no longer available.")
            return
        end
        local buff = recipient.buff
        local message = K.CalloutText("could I get " .. buff.name .. ", please?", buff.label .. " please!")
        return prepareBuffSay(recipient.name .. ", " .. message)
    end)
    control:SetHeight(23)
    control.caption:SetFontObject(GameFontHighlightSmall)
    control:HookScript("OnEnter", function(self)
        if not self.recipient then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Ask " .. self.recipient.name .. " for " .. self.recipient.buff.name .. " in local chat.")
        GameTooltip:Show()
    end)
    control:HookScript("OnLeave", function() GameTooltip:Hide() end)
    control:Hide()
    return control
end

local function buildNearbySignal()
    local panel = CreateFrame("Frame", "KORDNearbySignal", UIParent, "BackdropTemplate")
    panel:SetSize(228, 51)
    local x = type(K.db.nearbyX) == "number" and K.db.nearbyX or 0
    local y = type(K.db.nearbyY) == "number" and K.db.nearbyY or -135
    panel:SetPoint("TOP", UIParent, "CENTER", x, y)
    panel:SetFrameStrata("MEDIUM")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    surface(panel, colors.muted)
    panel:SetBackdropBorderColor(0.28, 0.42, 0.46, 0.9)
    panel.refreshPoint = K.RefreshNearbySignal
    panel.dragging = false

    local header = CreateFrame("Frame", nil, panel)
    header:SetPoint("TOPLEFT", 5, -2)
    header:SetPoint("TOPRIGHT", -5, -2)
    header:SetHeight(18)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    panel.title = label(header, "", 3, -3, "GameFontHighlightSmall")
    panel.title:SetWidth(128)
    panel.title:SetJustifyH("LEFT")
    panel.title:SetWordWrap(false)
    panel.title:SetTextColor(unpack(colors.gold))
    panel.flagIcon = header:CreateTexture(nil, "ARTWORK")
    panel.flagIcon:SetTexture("Interface\\AddOns\\KORD\\Media\\CenterFlag.tga")
    panel.flagIcon:SetSize(14, 14)
    panel.flagIcon:SetPoint("TOPLEFT", 1, -1)
    panel.flagIcon:Hide()
    panel.scoreGlow = header:CreateTexture(nil, "BACKGROUND")
    panel.scoreGlow:SetTexture("Interface\\AddOns\\KORD\\Media\\FlagGlow.tga")
    panel.scoreGlow:SetBlendMode("ADD")
    panel.scoreGlow:SetSize(24, 24)
    panel.scoreGlow:SetPoint("CENTER", panel.flagIcon)
    panel.scoreGlow:Hide()
    panel.hint = label(header, "", 0, 0, "GameFontHighlightSmall")
    panel.hint:ClearAllPoints()
    panel.hint:SetPoint("TOPRIGHT", -3, -3)
    header:SetScript("OnEnter", function(self)
        local title = panel.point and panel.point.name or panel.flagHeading
        if not title then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText(title)
        if panel.point and panel.flagHeading then GameTooltip:AddLine(panel.flagHeading) end
        GameTooltip:Show()
    end)
    header:SetScript("OnLeave", function() GameTooltip:Hide() end)
    header:SetScript("OnDragStart", function()
        panel:StartMoving()
        panel.dragging = true
    end)
    local function stopDrag()
        if not panel.dragging then return end
        panel:StopMovingOrSizing()
        panel.dragging = false
        local center, top = panel:GetCenter(), panel:GetTop()
        local anchorX, anchorY = UIParent:GetCenter()
        if center and top and anchorX and anchorY then
            local scale = panel:GetEffectiveScale() / UIParent:GetEffectiveScale()
            K.db.nearbyX, K.db.nearbyY = center * scale - anchorX, top * scale - anchorY
            panel:ClearAllPoints()
            panel:SetPoint("TOP", UIParent, "CENTER", K.db.nearbyX, K.db.nearbyY)
        end
    end
    header:SetScript("OnDragStop", function()
        stopDrag()
        K.RefreshNearbySignal()
    end)
    panel:SetScript("OnHide", stopDrag)

    panel.enemyButtons = {}
    for i, count in ipairs({1, 2, 3, 4, 5, 10}) do
        local b = signalButton(panel, tostring(count), 7 + (i - 1) * 27, -22, 23, "enemies", count, colors.red)
        b:SetHeight(23)
        panel.enemyButtons[i] = b
    end
    local clean = signalButton(panel, "Clean", 173, -22, 48, "clean", 0, colors.green)
    clean:SetHeight(23)
    panel.enemyButtons[#panel.enemyButtons + 1] = clean

    local calls = CreateFrame("Frame", nil, panel)
    calls:SetSize(228, 24)
    panel.flagCalls = calls
    panel.warsongButtons = buildWarsongButtons(calls)
    local actions = {
        {"Catch", "Intercept the enemy carrying your flag.", colors.red},
        {"Protect", "Escort the teammate carrying the enemy flag.", colors.teal},
        {"Recover", "Get your team's flag back.", colors.gold},
    }
    for i, action in ipairs(actions) do
        local title, message, color = unpack(action)
        local b = K.MakeChatButton(calls, title, 7 + (i - 1) * 72, 0, 70, "INSTANCE_CHAT",
            function() return flagCall(title) end)
        b:SetHeight(23)
        b.caption:SetTextColor(unpack(color))
        b:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(flagCallMessage(title, K.FlagPlayerFaction()) or message)
            GameTooltip:Show()
        end)
        b:HookScript("OnLeave", function() GameTooltip:Hide() end)
        calls[title] = b
    end
    calls.Get = K.MakeChatButton(calls, "Get the Flag", 7, 0, 214, "INSTANCE_CHAT",
        function() return flagCall("Get") end)
    calls.Get:SetHeight(23)
    calls.Get.caption:SetTextColor(unpack(colors.gold))
    calls:Hide()

    panel.greeting = makeGreetingButton(panel)
    panel.plans = {makeOpeningPlanButton(panel, 1, "Balanced plan"), makeOpeningPlanButton(panel, 2, "Fast push")}
    panel.buffs = K.MakeChatButton(panel, "Request buffs", 7, -22, 214, "SAY", function()
        if canRequestBuffs(K.CurrentMap()) then
            return prepareBuffSay(K.CalloutText("Could I get some buffs, please?", "Buffs please!"))
        end
    end)
    panel.buffs:SetHeight(23)
    panel.buffs:Hide()
    panel.nearbyBuffs = {}
    for _, class in ipairs(K.buffClasses) do
        panel.nearbyBuffs[class] = buildNearbyBuffButton(panel, class)
    end
    return panel
end
local function usableNumber(value)
    return not (issecretvalue and issecretvalue(value)) and type(value) == "number"
        and value == value and math.abs(value) < math.huge
end
local function playerMapCoordinates(mapID)
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if (issecretvalue and issecretvalue(position)) or not position then return end
    return position:GetXY()
end
local function nearbyObjectiveByPosition(mapID, previous, finalBossOnly)
    if not C_Map or not C_Map.GetPlayerMapPosition then return end
    local ok, x, y = pcall(playerMapCoordinates, mapID)
    if not ok or not usableNumber(x) or not usableNumber(y) or x < 0 or y < 0 or x > 1 or y > 1 then return end
    -- Fall back to a small fraction of the map if its size in yards is unavailable.
    local width, height = 1600, 1600
    if C_Map.GetMapWorldSize then
        local measured, w, h = pcall(C_Map.GetMapWorldSize, mapID)
        if measured and usableNumber(w) and usableNumber(h) and w > 0 and h > 0 then width, height = w, h end
    end
    local nearest, nearestDistance
    for _, point in ipairs(K.maps[mapID].points) do
        local px, py = K.MarkerPosition(mapID, point)
        if (not finalBossOnly or isFinalAlteracBoss(point)) and usableNumber(px) and usableNumber(py) then
            local dx, dy = (px - x) * width, (py - y) * height
            local distance = dx * dx + dy * dy
            local radius = point == previous and 90 or 75
            if distance <= radius * radius and (not nearestDistance or distance < nearestDistance) then
                nearest, nearestDistance = point, distance
            end
        end
    end
    return nearest
end
local function readLocationName(read, ...)
    if not read then return end
    local ok, name = pcall(read, ...)
    if ok and not (issecretvalue and issecretvalue(name)) and type(name) == "string" and name ~= "" then
        return name
    end
end
local function objectiveByLocationName(mapID, name)
    if not name then return end
    local match
    for _, point in ipairs(K.maps[mapID].points) do
        local areaName = point.area and readLocationName(GetAreaInfo or (C_Map and C_Map.GetAreaInfo), point.area)
        if name == point.name or name == point.liveName or name == areaName then
            if match then return end
            match = point
        end
    end
    return match
end
function K.SetChatButtonAvailable(control, available)
    if available then control:Enable() else control:Disable() end
    control.caption:SetAlpha(available and 1 or 0.45)
end

function K.RefreshNearbySignal()
    local panel = K.nearbySignal
    local displayMap = K.DisplayMap()
    local waitingMap = K.IsBattlegroundPreparing(displayMap) and displayMap or nil
    if waitingMap and waitingMap ~= preMatchMap then
        greetingIndex = pickCall(#greetings, greetingIndex)
    end
    preMatchMap = waitingMap
    K.RefreshPingReminder(waitingMap)
    local mapID = K.db.nearbySignals and displayMap
    local preparing = mapID and waitingMap ~= nil
    local warsongMode, flagHeading
    if not preparing and mapID == 1460 then warsongMode, flagHeading = K.WarsongQuickMode() end
    local flagReady
    if not preparing and mapID == 2524 then
        local state, carrier = K.DarkspearFlagStatus()
        flagReady = state == "Ready"
        if flagReady then flagHeading = "Center flag available"
        elseif state == "Taken" then flagHeading = carrier .. " has the flag" end
    end
    local faction = flagHeading and K.FlagPlayerFaction()
    local showEnemies = mapID and not preparing and not K.demo and mapID ~= 1460
    local point = showEnemies and nearbyObjectiveByPosition(mapID, panel and panel.mapID == mapID and panel.point) or nil
    if mapID and K.appearancePreview then point = K.Point(1459, "stonebunker") end
    if showEnemies and not point then
        local subzone = readLocationName(GetSubZoneText)
        point = objectiveByLocationName(mapID, subzone)
        if not point then
            local minimapZone = readLocationName(GetMinimapZoneText)
            if minimapZone ~= subzone then point = objectiveByLocationName(mapID, minimapZone) end
        end
    end
    local boss
    if mapID == 1459 and showEnemies then
        boss = isFinalAlteracBoss(point) and point or nearbyObjectiveByPosition(mapID, nil, true)
        point = point or boss
    end
    local respawnWindow = canRequestBuffs(mapID)
    local showBuffs = respawnWindow
    local nearby = {}
    if showBuffs then
        local hasMissing
        nearby, hasMissing = K.NearbyBuffRecipients()
        showBuffs = hasMissing ~= false
    end
    local inCombat = InCombatLockdown()
    local spells = respawnWindow and not inCombat and K.RespawnBuffSpells() or {}
    local showCast = #spells > 0
    if not respawnWindow then K.buffCastStatus = "Waiting for a battleground respawn."
    elseif inCombat then K.buffCastStatus = "Buff spells unavailable in combat."
    elseif showCast then K.buffCastStatus = "Buff spells ready."
    else K.buffCastStatus = "No supported buff spell learned." end
    if not point and not flagHeading and not preparing and not showBuffs and not showCast then
        refreshNearbyBossTarget(nil)
        refreshGroupBuffRow(nil)
        if panel then
            panel.mapID, panel.point = nil, nil
            panel.greeting:Hide()
            for _, control in ipairs(panel.plans) do control:Hide() end
            panel.buffs:Hide()
            for _, control in pairs(panel.nearbyBuffs) do control:Hide() end
            panel.flagCalls:Hide()
            panel.flagCalls.Get:Hide()
            panel:Hide()
        end
        return
    end
    if not panel then
        panel = buildNearbySignal()
        K.nearbySignal = panel
    end
    K.ApplyPanelAppearance(panel, "nearby")
    local liveCombat = not K.demo and inCombat
    local enemyLocked = liveCombat and K.db.chat
    local chatLocked = liveCombat and (warsongMode or flagHeading or preparing or showBuffs or (point and enemyLocked))
    local status = warsongMode == "exit" and (K.WarsongExitLabel(faction) or "Report exit") or nil
    if chatLocked then status = "Chat locked" end
    if panel:IsShown() and panel.mapID == mapID and panel.point == point
        and panel.warsongStatus == status and panel.warsongMode == warsongMode
        and panel.liveCombat == liveCombat and panel.enemyLocked == enemyLocked
        and panel.flagHeading == flagHeading and panel.faction == faction and panel.preparing == preparing
        and panel.showCast == showCast and panel.showBuffs == showBuffs and not showBuffs then
        refreshNearbyBossTarget(panel, boss)
        refreshGroupBuffRow(panel, spells, boss)
        return
    end
    panel.warsongStatus, panel.warsongMode = status, warsongMode
    panel.liveCombat, panel.enemyLocked = liveCombat, enemyLocked
    panel.title:ClearAllPoints()
    panel.title:SetPoint("TOPLEFT", warsongMode and 18 or 3, -3)
    panel.flagIcon:SetShown(warsongMode ~= nil)
    if warsongMode then
        local ownFlag = warsongMode == "exit"
        local blue = (faction == "Alliance") == ownFlag
        panel.flagIcon:SetVertexColor(unpack(blue and {0.45, 0.72, 1} or colors.red))
    end
    panel.scoreGlow:SetShown(warsongMode == "carrier" and flagHeading == "You can score!" and K.db.animations)
    panel.title:SetText(warsongMode and flagHeading or point and (point.short or point.name) or (flagHeading and "KORD / Flag Calls" or "KORD"))
    panel.hint:SetText(status or flagHeading and (faction or "Unknown side") or (point and "Signal Enemies" or ((showBuffs or showCast) and "Respawned" or "Waiting for start")))
    local hintColor = (faction == "Alliance" and {0.43, 0.70, 1}) or (not flagHeading and not point and colors.teal) or colors.red
    panel.hint:SetTextColor(unpack(chatLocked and colors.gold or hintColor))
    panel:SetFrameStrata((flagHeading or preparing) and "HIGH" or "MEDIUM")
    panel.mapID, panel.point, panel.flagHeading, panel.faction = mapID, point, flagHeading, faction
    panel.preparing, panel.showBuffs, panel.showCast = preparing, showBuffs, showCast
    for _, b in ipairs(panel.enemyButtons) do
        if point then b:Show() else b:Hide() end
        K.SetChatButtonAvailable(b, not enemyLocked)
    end
    local offset = point and 47 or 22
    for mode, controls in pairs(panel.warsongButtons) do
        for _, control in ipairs(controls) do
            control:SetShown(mode == warsongMode)
            K.SetChatButtonAvailable(control, not liveCombat)
        end
    end
    if flagHeading then
        for _, name in ipairs({"Catch", "Protect", "Recover"}) do
            local b = panel.flagCalls[name]
            if flagReady or warsongMode then b:Hide() else b:Show() end
            local enabled = flagCallMessage(name, faction) ~= nil
            K.SetChatButtonAvailable(b, enabled and not liveCombat)
        end
        if flagReady then panel.flagCalls.Get:Show() else panel.flagCalls.Get:Hide() end
        K.SetChatButtonAvailable(panel.flagCalls.Get, not liveCombat)
        panel.flagCalls:ClearAllPoints()
        panel.flagCalls:SetPoint("TOPLEFT", 0, -offset)
        panel.flagCalls:Show()
        offset = offset + 25
    else
        panel.flagCalls:Hide()
        panel.flagCalls.Get:Hide()
    end
    if preparing then offset = offset + 50 end
    panel.greeting:SetShown(preparing == true)
    K.SetChatButtonAvailable(panel.greeting, not liveCombat)
    for _, control in ipairs(panel.plans) do
        control:SetShown(preparing == true)
        K.SetChatButtonAvailable(control, not liveCombat)
    end
    local nearbyCount = 0
    for _, class in ipairs(K.buffClasses) do
        local control = panel.nearbyBuffs[class]
        control.recipient = nearby[class] or false
        control:SetShown(control.recipient ~= false)
        K.SetChatButtonAvailable(control, not liveCombat)
        if control.recipient then
            control.caption:SetText(control.recipient.buff.label)
            control:ClearAllPoints()
            control:SetPoint("TOPLEFT", 7 + nearbyCount % 2 * 109, -offset - math.floor(nearbyCount / 2) * 25)
            nearbyCount = nearbyCount + 1
        end
    end
    local showGeneralRequest = showBuffs and nearbyCount == 0
    panel.buffs:SetShown(showGeneralRequest)
    K.SetChatButtonAvailable(panel.buffs, not liveCombat)
    if showGeneralRequest then
        panel.buffs:ClearAllPoints()
        panel.buffs:SetPoint("TOPLEFT", 7, -offset)
        offset = offset + 25
    else
        offset = offset + math.ceil(nearbyCount / 2) * 25
    end
    panel:SetHeight(offset + 4)
    panel:Show()
    refreshNearbyBossTarget(panel, boss)
    refreshGroupBuffRow(panel, spells, boss)
end
local function actionPanel(pin)
    if not K.BGEnabled(pin.mapID, "enabled") then return end
    if not K.action then
        local f = window("KORDAction", "KORD / Signal", 300, 540)
        K.action = f
        f.location = label(f, "", 16, -55, "GameFontNormalLarge")
        f.mode = label(f, "", 16, -79, "GameFontHighlightSmall")
        label(f, "ENEMIES", 16, -109, "GameFontHighlightSmall"):SetTextColor(unpack(colors.red))
        label(f, "REQUEST HELP", 16, -173, "GameFontHighlightSmall"):SetTextColor(unpack(colors.teal))
        label(f, "DEFEND THIS BASE", 16, -237, "GameFontHighlightSmall"):SetTextColor(unpack(colors.teal))
        for i, count in ipairs({ 1, 2, 3, 4, 5, 10 }) do
            signalButton(f, tostring(count), 16 + (i - 1) * 45, -128, 40, "enemies", count, colors.red)
            signalButton(f, tostring(count), 16 + (i - 1) * 45, -192, 40, "help", count)
            signalButton(f, tostring(count), 16 + (i - 1) * 45, -256, 40, "defend", count)
        end
        signalButton(f, "Set priority target", 16, -298, 266, "target", 0, colors.gold)
        f.avoidButton=signalButton(f,"Do not attack",16,0,128, "avoid", 0,colors.red)
        f.rallyButton=signalButton(f,"Regroup before attack",16,0,128, "rally", 0,colors.teal)
        f.responseButtons = {}
        for i, category in ipairs({"help","defend"}) do
            local y = -338 - (i-1)*34
            local join = signalButton(f, "On my way", 16, y, 128, function()
                local _,joined=K.Model.Responders(K.State(),f.mapID,f.point.id,category,GetTime(),K.Self())
                return (joined and "leave" or "onway") .. category
            end, 0)
            local cancel = signalButton(f,"Cancel request",174,y,108, "cancel" .. category, 0,colors.muted)
            local arrive = signalButton(f, "I'm here", 154, y, 128, "arrived" .. category, 0, colors.green)
            f.responseButtons[category]={join=join,cancel=cancel,arrive=arrive}
        end
        f.tank=signalButton(f,"Need tank",16,0,128, "tank", 0)
        f.heal=signalButton(f,"Need healer",154,0,128, "heal", 0)
        f.incomingButton=signalButton(f,"Incoming",16,-410,128, "incoming", 0,colors.red)
        f.attackButton=signalButton(f,"Under attack",154,-410,128, "attack", 0,colors.red)
        f.flagButton=signalButton(f,"Flag carrier spotted",16,-444,266, "flag", 0,colors.gold)
        f.cleanButton=signalButton(f, "Clean", 16, -492, 128, "clean", 0, colors.green)
        f.settingsButton=button(f, "Settings", 154, -492, 128, function() K.settings:Show() end, colors.muted)
    end
    local f = K.action
    f.mapID, f.point = pin.mapID, pin.point
    f.mapAnchored = pin.isMapPin == true
    f.location:SetText(pin.point.name)
    f.mode:SetText(K.demo and "SIMULATION / local only" or "LIVE / battleground signal")
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", pin, "TOPRIGHT", 12, 24)
    f:Show()
    K.RefreshAction()
end
K.OpenAction = actionPanel
function K.RefreshAction()
    local f=K.action
    if not f or not f:IsShown() then return end
    local row=K.State().reports[f.mapID .. ":" .. f.point.id]
    local y = -336
    local function place(control,x)
        control:ClearAllPoints()
        control:SetPoint("TOPLEFT",x,y)
    end
    if f.point.boss then
        place(f.tank,16); place(f.heal,154); f.tank:Show(); f.heal:Show(); y=y-34
    else f.tank:Hide(); f.heal:Hide() end
    for _,category in ipairs({"help","defend"}) do
        local buttons=f.responseButtons[category]
        local request=row and row[category]
        if request and request.expires>GetTime() then
            local _, joined, _, arrived = K.Model.Responders(K.State(), f.mapID, f.point.id, category, GetTime(), K.Self())
            buttons.join.caption:SetText(joined and "Withdraw" or ("Join " .. category))
            place(buttons.join,16); place(buttons.arrive,154); y=y-34
            buttons.join:Show()
            buttons.arrive:SetShown(not arrived)
            if request.sender==K.Self() then
                place(buttons.cancel,16); buttons.cancel:Show(); y=y-34
            else buttons.cancel:Hide() end
        else buttons.join:Hide(); buttons.arrive:Hide(); buttons.cancel:Hide() end
    end
    place(f.avoidButton,16); place(f.rallyButton,154); y=y-34
    place(f.incomingButton,16); place(f.attackButton,154)
    y=y-34
    if K.maps[f.mapID].flags and K.BGEnabled(f.mapID,"flag") then
        place(f.flagButton,16); f.flagButton:Show(); y=y-34
    else f.flagButton:Hide() end
    y=y-4
    place(f.cleanButton,16); place(f.settingsButton,154)
    f:SetHeight(-y+44)
end
local hiddenObjectiveArt = {}
local function updateNativeObjectiveArt(wanted)
    for texture, alpha in pairs(hiddenObjectiveArt) do
        if not wanted or not wanted[texture] then
            texture:SetAlpha(alpha)
            hiddenObjectiveArt[texture]=nil
        end
    end
    for texture in pairs(wanted or {}) do
        if hiddenObjectiveArt[texture]==nil then hiddenObjectiveArt[texture]=texture:GetAlpha() end
        texture:SetAlpha(0)
    end
end

local warsongMapLabels = {}
local function hidePins()
    for _, marker in pairs(warsongMapLabels) do marker:Hide() end
    updateNativeObjectiveArt()
    for _, pin in ipairs(K.pins) do pin:Hide() end
    if K.action and K.action.mapAnchored then K.action:Hide() end
end
local strataOrder = {
    BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4,
    DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8,
}

local function markerLayer(canvas)
    local strata = canvas:GetFrameStrata()
    local level = canvas:GetFrameLevel() + 30
    for _, child in ipairs({canvas:GetChildren()}) do
        if child.isMapPin ~= true and child:IsShown() then
            local childStrata = child:GetFrameStrata()
            if (strataOrder[childStrata] or 0) > (strataOrder[strata] or 0) then
                strata, level = childStrata, child:GetFrameLevel() + 1
            elseif childStrata == strata then
                level = math.max(level, child:GetFrameLevel() + 1)
            end
        end
    end
    return strata, level
end

local mapBattlegroundSwitch
local function refreshMapBattlegroundSwitch(map, mapID)
    if not K.maps[mapID] then
        if mapBattlegroundSwitch then mapBattlegroundSwitch:Hide() end
        return
    end
    if not mapBattlegroundSwitch then
        local control = button(map, "", 0, 0, 100, function()
            local displayed = map:GetMapID()
            if K.maps[displayed] then toggleBattleground(displayed) end
        end)
        control:ClearAllPoints()
        control:SetPoint("TOPRIGHT", map, "TOPRIGHT", -16, -64)
        control:SetFrameStrata(map:GetFrameStrata() or "HIGH")
        control:SetFrameLevel(map:GetFrameLevel() + 10)
        mapBattlegroundSwitch = control
    end
    updateBattlegroundSwitch(mapBattlegroundSwitch, mapID)
    mapBattlegroundSwitch:Show()
end

local function refreshWarsongMapLabels(mapID, canvas, width, height, strata, level)
    for id, location in pairs(K.warsongLandmarks) do
        local marker = warsongMapLabels[id]
        if mapID ~= 1460 then
            if marker then marker:Hide() end
        else
            local x, y, title, faction = unpack(location)
            if not marker then
                marker = CreateFrame("Frame", nil, canvas)
                marker:SetSize(1, 1)
                marker.caption = marker:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                marker.caption:SetPoint("BOTTOM", marker, "TOP", 0, 2)
                marker.caption:SetText(title)
                local dot = marker:CreateTexture(nil, "ARTWORK")
                dot:SetPoint("CENTER")
                dot:SetSize(4, 4)
                local color = faction == "Alliance" and {0.55, 0.77, 1} or {1, 0.46, 0.42}
                marker.caption:SetTextColor(unpack(color))
                dot:SetColorTexture(unpack(color))
                warsongMapLabels[id] = marker
            end
            marker:SetParent(canvas)
            marker:SetFrameStrata(strata)
            marker:SetFrameLevel(level)
            marker:ClearAllPoints()
            marker:SetPoint("CENTER", canvas, "TOPLEFT", x * width, -y * height)
            marker:Show()
        end
    end
end

function K.RefreshMap()
    K.RefreshAction()
    local map = WorldMapFrame
    if not K.db or not map or not map:IsShown() or not map.GetCanvas or not map.GetMapID then
        if mapBattlegroundSwitch then mapBattlegroundSwitch:Hide() end
        hidePins()
        return
    end
    local mapID = map:GetMapID()
    refreshMapBattlegroundSwitch(map, mapID)
    local data = K.maps[mapID]
    if not data or not K.BGEnabled(mapID,"enabled") or #data.points == 0
        or (not (K.demo and K.demoMap==mapID) and not K.BGEnabled(mapID,"markers")) then hidePins(); return end
    if K.action and K.action.mapAnchored and K.action.mapID ~= mapID then K.action:Hide() end
    local canvas = map:GetCanvas()
    if not canvas then hidePins(); return end
    local width, height = canvas:GetWidth(), canvas:GetHeight()
    if width <= 0 or height <= 0 then hidePins(); return end
    if mapID==1459 and (K.demo or K.CurrentMap()~=mapID) then K.RefreshAlteracPreviewPositions() end
    local strata,pinLevel=markerLayer(canvas)
    local levels=map.GetPinFrameLevelsManager and map:GetPinFrameLevelsManager()
    if levels and levels.GetValidFrameLevel then
        local key="PIN_FRAME_LEVEL_AREA_POI"
        if C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("OpenMap") then
            key="PIN_FRAME_LEVEL_OPENMAP_ICONS"
        end
        local ok,level=pcall(levels.GetValidFrameLevel,levels,key)
        if ok and type(level)=="number" then pinLevel=math.max(pinLevel,level+2) end
    end
    local playerLevel, playerStrata
    if map.EnumeratePinsByTemplate then
        for players in map:EnumeratePinsByTemplate("GroupMembersPinTemplate") do
            if players:IsShown() then
                playerLevel, playerStrata = players:GetFrameLevel(), players:GetFrameStrata()
                break
            end
        end
    end
    if playerStrata and strataOrder[playerStrata] and strataOrder[playerStrata] <= (strataOrder[strata] or 0) then
        strata = playerStrata
    end
    refreshWarsongMapLabels(mapID, canvas, width, height, strata, math.min(pinLevel, playerLevel and math.max(0, playerLevel - 1) or pinLevel))
    local objectives, nativeByPoint, hideArt = {}, {}, {}
    local hideNative = K.db.hideNativeObjectives and not K.editPositions and K.BGEnabled(mapID,"markers")
    if (mapID==2524 or hideNative) and map.EnumeratePinsByTemplate then
        for native in map:EnumeratePinsByTemplate("AreaPOIPinTemplate") do
            if native:IsShown() then
                local info = native.poiInfo
                local id = (info and info.areaPoiID) or native.areaPoiID
                    or (native.GetAreaPOIID and native:GetAreaPOIID())
                if id then
                    objectives[id]=native
                    if hideNative then
                        if not info and C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIInfo then
                            local ok, result = pcall(C_AreaPoiInfo.GetAreaPOIInfo,mapID,id)
                            if ok then info=result end
                        end
                        if info then
                            local point = K.MatchObjectivePOI(mapID,id,info)
                            if point and not point.boss and not point.flagMarker then
                                nativeByPoint[point.id]=native
                            end
                        end
                    end
                end
            end
        end
    end
    for i, point in ipairs(data.points) do
        local pin = K.pins[i]
        if not pin then
            pin = CreateFrame("Button", nil, canvas, "BackdropTemplate")
            pin.avoid=pin:CreateTexture(nil,"OVERLAY",nil,7)
            pin.avoid:SetTexture("Interface\\RaidFrame\\ReadyCheck-NotReady")
            pin.avoid:SetSize(20,20); pin.avoid:SetPoint("TOPRIGHT",5,5)
            pin.destroyed=K.CreateDestroyedMark(pin,pin)
            pin.isMapPin=true
            pin.targetEffect=K.CreateTargetEffect(pin)
            pin:SetSize(32, 32); surface(pin, colors.muted)
            pin.emblem = K.CreateEmblem(pin,26)
            pin.emblem:SetPoint("CENTER")
            pin.ownershipBadge=K.CreateEmblem(pin,16)
            pin.ownershipBadge:SetPoint("BOTTOMLEFT",pin,"TOPRIGHT",-5,-8)
            pin.idleIcon = pin:CreateTexture(nil, "ARTWORK")
            pin.idleIcon:SetTexture("Interface\\AddOns\\KORD\\Media\\Icon.tga")
            pin.idleIcon:SetSize(26, 26); pin.idleIcon:SetPoint("CENTER")
            pin.count = label(pin, "", 0, 0, "GameFontNormalLarge")
            pin.count:ClearAllPoints(); pin.count:SetPoint("CENTER")
            pin.title = label(pin, "", 0, 0, "GameFontHighlightSmall")
            pin.title:ClearAllPoints(); pin.title:SetPoint("TOP", pin, "BOTTOM", 0, -4)
            pin.help = label(pin, "", 0, 0, "GameFontHighlightSmall")
            pin.help:ClearAllPoints(); pin.help:SetPoint("BOTTOM", pin, "TOP", 0, 4)
            pin.help:SetTextColor(unpack(colors.teal))
            for _, key in ipairs({ "ring", "ring2" }) do
                pin[key] = pin:CreateTexture(nil, "OVERLAY")
                pin[key]:SetTexture("Interface\\Minimap\\UI-Minimap-Ping")
                pin[key]:SetPoint("CENTER"); pin[key]:Hide()
            end
            pin.sweep = pin:CreateTexture(nil, "OVERLAY")
            pin.sweep:SetColorTexture(0.35, 0.94, 0.57, 0.65)
            pin.sweep:SetPoint("TOPLEFT"); pin.sweep:SetHeight(32); pin.sweep:Hide()
            pin.check = pin:CreateTexture(nil, "OVERLAY")
            pin.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
            pin.check:SetSize(26, 26); pin.check:SetPoint("CENTER"); pin.check:Hide()
            pin:SetScript("OnHide", function(self)
                self:SetScript("OnUpdate", nil)
                self.ring:Hide(); self.ring2:Hide(); self.sweep:Hide(); self.check:Hide()
            end)
            pin.dragged=false
            pin:RegisterForDrag("LeftButton")
            pin:SetScript("OnMouseDown",function(self) self.dragged=false end)
            pin:SetScript("OnDragStart",function(self)
                if not K.editPositions then return end
                self.dragged=true
                self:SetScript("OnUpdate",function(marker)
                    local c=WorldMapFrame:GetCanvas()
                    local x,y=GetCursorPosition()
                    local scale=c:GetEffectiveScale()
                    local nx=math.max(0,math.min(1,(x/scale-c:GetLeft())/c:GetWidth()))
                    local ny=math.max(0,math.min(1,(c:GetTop()-y/scale)/c:GetHeight()))
                    K.db.positions[marker.mapID]=K.db.positions[marker.mapID] or {}
                    K.db.positions[marker.mapID][marker.point.id]={x=nx,y=ny}
                    marker:ClearAllPoints(); marker:SetPoint("CENTER",c,"TOPLEFT",nx*c:GetWidth(),-ny*c:GetHeight())
                end)
            end)
            pin:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
            pin:SetScript("OnClick",function(self) if not self.dragged then actionPanel(self) end end)
            pin:SetScript("OnEnter", function(self)
                if self.hasEnemyReport then self:SetBackdropColor(0.08, 0.16, 0.18, 1) end
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine("KORD / " .. self.point.name)
                GameTooltip:AddLine(K.BaseStatus(self.mapID,self.point.id),1,1,1)
                if self.mapID == 1459 and self.mapID == K.DisplayMap() then
                    local capture = K.CaptureLabel(self.point.id, true)
                    if capture then GameTooltip:AddLine("Capture: " .. capture, unpack(colors.teal)) end
                end
                GameTooltip:AddLine("Click to send a signal. The KORD icon means no recent enemy report.", 1, 1, 1)
                K.AddObjectiveHistory(self.mapID, self.point.id)
                GameTooltip:Show()
            end)
            pin:SetScript("OnLeave", function(self)
                if self.hasEnemyReport then self:SetBackdropColor(0.035, 0.052, 0.07, 0.97) end
                GameTooltip:Hide()
            end)
            K.pins[i] = pin
        end
        pin.mapID, pin.point = mapID, point
        K.RefreshTargetEffect(pin.targetEffect,mapID,point.id,K.db.markerSize)
        local native=objectives[point.poi]
        pin:SetParent(canvas)
        if strata and pin:GetFrameStrata()~=strata then pin:SetFrameStrata(strata) end
        local wanted=math.max(pinLevel,native and native:GetFrameLevel()+2 or 0)
        -- Leave room for the destroyed-objective overlay at pin level + 5.
        if playerLevel and strata == playerStrata then
            wanted = math.min(wanted, math.max(0, playerLevel - 6))
        end
        if pin:GetFrameLevel()~=wanted then pin:SetFrameLevel(wanted) end
        -- A preview outside the instance can still query individual map POIs.
        if mapID==2524 and point.poi and not native and not point.liveX and C_AreaPoiInfo and C_AreaPoiInfo.GetAreaPOIInfo then
            local ok,info=pcall(C_AreaPoiInfo.GetAreaPOIInfo,mapID,point.poi)
            if ok and info and info.position then
                local px,py=info.position:GetXY()
                if px and py and px>=0 and px<=1 and py>=0 and py<=1 then
                    point.liveX,point.liveY=px,py
                end
            end
        end
        local x,y = K.MarkerPosition(mapID,point)
        pin:SetSize(K.db.markerSize,K.db.markerSize)
        pin:ClearAllPoints()
        local edited=K.db.positions[mapID] and K.db.positions[mapID][point.id]
        local overlay=K.BGEnabled(mapID,"overlay")
        local follow=native and overlay and not edited and not K.editPositions
        local east = point.id == "eastfrostwolf"
        local west = point.id == "westfrostwolf"
        local offsetX = 0
        if mapID == 1459 and (east or west) and x and not edited and not K.editPositions then
            local other = K.Point(mapID, east and "westfrostwolf" or "eastfrostwolf")
            local otherX = K.MarkerPosition(mapID,other)
            if otherX then
                local overlap = math.max(0,K.db.markerSize+4-math.abs(x-otherX)*width)
                offsetX = (east and 1 or -1)*overlap/2
            end
        end
        pin.title:ClearAllPoints()
        if point.id == "northbunker" then pin.title:SetPoint("BOTTOM",pin,"TOP",-8,4)
        elseif east then pin.title:SetPoint("LEFT",pin,"RIGHT",4,0)
        elseif west or point.id == "galvangar" then pin.title:SetPoint("RIGHT",pin,"LEFT",-4,0)
        else pin.title:SetPoint("TOP",pin,"BOTTOM",0,-4) end
        if follow then pin:SetPoint("CENTER",native,"CENTER")
        elseif x and y then
            local offsetY = mapID==2524 and point.poi and not overlay and not edited and K.db.markerSize or 0
            pin:SetPoint("CENTER",canvas,"TOPLEFT",x*width+offsetX,-y*height+offsetY)
        end
        pin.help:ClearAllPoints()
        if point.id == "northbunker" then pin.help:SetPoint("BOTTOM",pin.title,"TOP",0,3)
        else pin.help:SetPoint("BOTTOM",pin,"TOP",0,4) end
        local row = K.State().reports[mapID .. ":" .. point.id]
        local enemies, help = row and row.enemies, row and row.help
        local color = enemies and (enemies.count == 0 and colors.green or colors.red) or colors.muted
        local border = row and row.target and colors.gold or color
        if row and row.avoid then pin.avoid:Show() else pin.avoid:Hide() end
        pin.hasEnemyReport = enemies ~= nil
        if pin.hasEnemyReport then
            surface(pin, border)
            pin:SetBackdropBorderColor(border[1], border[2], border[3], 0.9)
        else
            pin:SetBackdrop(nil)
        end
        pin.count:SetText(enemies and tostring(enemies.count) or "")
        pin.idleIcon:Hide()
        local track=mapID==K.DisplayMap() and K.captureTracks[point.id] or nil
        if mapID == 1459 and point.tower and track and track.destroyed then
            pin.destroyed:SetSize(K.db.markerSize-6,K.db.markerSize-6)
            pin.destroyed:Show()
        else pin.destroyed:Hide() end
        K.PaintEmblem(pin.emblem,track,K.db.markerSize-6,point)
        if enemies then pin.emblem:Hide() else pin.emblem:Show() end
        if enemies and track and track.faction then
            K.PaintEmblem(pin.ownershipBadge,track,16,(point.icon or point.tower or point.mine) and point or nil); pin.ownershipBadge:Show()
        else pin.ownershipBadge:Hide() end
        pin.count:SetTextColor(unpack(color))
        local mapLabel = point.short or point.name
        if mapID == 1459 and not point.tower then mapLabel = point.captain and point.short or "" end
        pin.title:SetText(mapLabel)
        local requests = {}
        local function signal(kind, label)
            local report = row and row[kind]
            if report and report.expires > GetTime() then requests[#requests + 1] = label end
        end
        for _, spec in ipairs(K.tacticalSignals) do
            signal(spec[1], "|c" .. spec[4] .. spec[2] .. "|r")
        end
        signal("target", "|cffffcc66TARGET|r")
        signal("avoid", "|cffff4444DO NOT ATTACK|r")
        signal("rally", "|cff55ddccREGROUP|r")
        signal("incoming", "Incoming")
        signal("attack", "Under attack")
        signal("flag", "Flag carrier spotted")
        signal("tank", "Need tank")
        signal("heal", "Need healer")
        if help then signal("help", "Help: " .. K.Model.RequestProgress(K.State(),mapID,point.id,"help",GetTime(),help.count)) end
        if row and row.defend then signal("defend", "Defend: " .. K.Model.RequestProgress(K.State(),mapID,point.id,"defend",GetTime(),row.defend.count)) end
        if mapID == K.DisplayMap() then
            local capture = K.CaptureLabel(point.id, true)
            if capture then
                if mapID == 1459 then capture = capture:match("^~?%d+:%d%d$")
                else capture = "Capture: " .. capture end
                if capture then requests[#requests + 1] = capture end
            end
            if mapID == 2524 and point.flagMarker then
                local _, _, countdown = K.DarkspearFlagStatus()
                if countdown then requests[#requests + 1] = "|cffffcc66" .. countdown .. "|r" end
            end
        end
        pin.help:SetText(table.concat(requests, "\n"))
        if follow or (x and y) then
            pin:Show()
            local base = nativeByPoint[point.id]
            if base and base.Texture then hideArt[base.Texture]=true end
        else
            pin:Hide()
        end
    end
    for i = #data.points + 1, #K.pins do K.pins[i]:Hide() end
    updateNativeObjectiveArt(hideArt)
end

function K.PositionMinimapButton()
    local angle = math.rad(K.db.minimapAngle)
    local x, y = math.cos(angle), math.sin(angle)
    if GetMinimapShape and GetMinimapShape() == "SQUARE" then
        local edge = math.max(math.abs(x), math.abs(y))
        x, y = x / edge, y / edge
    end
    local b = K.minimapButton
    b:ClearAllPoints()
    b:SetPoint("CENTER", Minimap, "CENTER",
        x * (Minimap:GetWidth() / 2 + 8), y * (Minimap:GetHeight() / 2 + 8))
end

function K.BuildMinimapButton()
    if K.minimapButton or not Minimap then return end
    local b = CreateFrame("Button", "KORDMinimapButton", Minimap)
    K.minimapButton = b
    b:SetSize(32, 32)
    local angle = K.db.minimapAngle
    if type(angle) ~= "number" or angle ~= angle or angle == math.huge or angle == -math.huge then angle = 135 end
    K.db.minimapAngle = angle % 360
    K.PositionMinimapButton()
    Minimap:HookScript("OnSizeChanged", K.PositionMinimapButton)
    b:RegisterForDrag("LeftButton")
    b.dragged = false
    b:SetScript("OnMouseDown", function(self) self.dragged = false end)
    local function drag(self)
        local cx, cy = Minimap:GetCenter()
        if not cx or not cy then return end
        local x, y = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        x, y = x / scale - cx, y / scale - cy
        if x == 0 and y == 0 then return end
        K.db.minimapAngle = math.deg(math.atan2(y, x)) % 360
        K.PositionMinimapButton()
    end
    b:SetScript("OnDragStart", function(self)
        self.dragged = true
        GameTooltip:Hide()
        self:SetScript("OnUpdate", drag)
        drag(self)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetFrameLevel(Minimap:GetFrameLevel() + 10)
    b:RegisterForClicks("LeftButtonUp")
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\AddOns\\KORD\\Media\\Icon.tga")
    icon:SetAllPoints(b)
    local highlight = b:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    highlight:SetAllPoints(b)
    highlight:SetBlendMode("ADD")
    b:SetScript("OnClick", function(self)
        if self.dragged then return end
        if K.settings:IsShown() then K.settings:Hide() else K.settings:Show() end
    end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("KORD")
        GameTooltip:AddLine("Click to open Settings.", 1, 1, 1)
        GameTooltip:AddLine("Drag to move around the minimap.", 0.3, 0.85, 0.77)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:Show()
end




function K.OpenMapOptions()
    if not K.mapOptions then
        local f=window("KORDMapOptions","KORD / Map & alerts",360,270)
        K.mapOptions=f
        local edit=button(f,"",16,-60,328,function()
            K.editPositions=not K.editPositions
            K.StopEffects()
        end)
        local size=button(f,"",16,-98,328,function()
            K.db.markerSize=K.db.markerSize==24 and 32 or (K.db.markerSize==32 and 40 or 24)
        end)
        local alert=button(f,"",16,-136,328,function() K.db.captureAlerts=not K.db.captureAlerts end)
        local sound=button(f,"",16,-174,328,function() K.db.captureSound=not K.db.captureSound end)
        label(f,"Drag markers on the world map while editing.",16,-218,"GameFontHighlightSmall")
        f:SetScript("OnUpdate",function()
            edit.caption:SetText(K.editPositions and "Edit positions: ON - click to lock" or "Edit positions: OFF")
            size.caption:SetText("Marker size: " .. K.db.markerSize)
            alert.caption:SetText("10-second capture alert: " .. (K.db.captureAlerts and "ON" or "OFF"))
            sound.caption:SetText("Capture alert sound: " .. (K.db.captureSound and "ON" or "OFF"))
        end)
        -- The window fade uses OnUpdate too; these simple settings need no fade.
        f:SetScript("OnShow",nil); f:SetScript("OnHide",nil)
    end
    K.mapOptions:Show()
end
function K.OpenObjectives()
    local mapID=K.DisplayMap() or (WorldMapFrame and WorldMapFrame.GetMapID and WorldMapFrame:GetMapID())
    local data=K.maps[mapID]
    if not data then K.Print("Enter a BG or use /kord test ab|wsg|av|di."); return end
    if not K.BGEnabled(mapID, "enabled") then
        K.Print("KORD is off for " .. data.name .. ". Enable it in Settings > Battlegrounds.")
        return
    end
    if not K.objectives then
        K.objectives=window("KORDObjectives","KORD / Objectives",310,450)
        K.objectives.buttons={}
    end
    local f=K.objectives
    f.mapID = mapID
    for _,b in ipairs(f.buttons) do b:Hide() end
    for i,point in ipairs(data.points) do
        local b=f.buttons[i]
        if not b then
            b=button(f,"",16,-55-(i-1)*34,278,function(self) K.OpenAction(self) end)
            f.buttons[i]=b
        end
        b.mapID,b.point=mapID,point; b.caption:SetText(point.name); b:Show()
    end
    f:SetHeight(70+#data.points*34); f:Show()
end

K.MakeWindow = window
K.MakeButton = button
K.MakeLabel = label
