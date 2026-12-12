local _, K = ...

local bindings = {
    {action="TOGGLEPINGLISTENER", title="Ping / Wheel", kind="AlertNotThreat", kit="NonThreat", hint="Quick ping or open the wheel."},
    {action="PINGATTACK", title="Attack", kind="Attack", kit="Attack", hint="Focus this target."},
    {action="PINGWARNING", title="Warning", kind="Warning", kit="Warning", hint="Watch out here."},
    {action="PINGONMYWAY", title="On My Way", kind="OnMyWay", kit="OnMyWay", hint="I'm heading here."},
    {action="PINGASSIST", title="Assist", kind="Assist", kit="Assist", hint="I need help here."},
}
local explanation = "WoW pings show your team where to look without typing. Use a ping for the immediate call and KORD for counts, requests and objective status."

local function bindingsAvailable()
    return C_Ping and GetBindingKey and GetBindingAction and SetBinding and SaveBindings and GetCurrentBindingSet
end

local function missingBindings()
    if not bindingsAvailable() then return false end
    for _, ping in ipairs(bindings) do
        if not GetBindingKey(ping.action) then return true end
    end
    return false
end

local function refreshKeys(panel)
    for i, ping in ipairs(bindings) do
        local first, second = GetBindingKey(ping.action)
        local text = first or "Set key"
        if second then text = text .. " / " .. second end
        panel.keys[i].caption:SetText(text)
    end
end

local function cancelCapture(panel)
    panel.capture = nil
    panel:EnableKeyboard(false)
end

local function captureKey(panel, key)
    local ping = panel.capture
    if not ping then return end
    if InCombatLockdown() then cancelCapture(panel); return end
    if key == "ESCAPE" then
        cancelCapture(panel)
        panel.status:SetText("Key selection cancelled.")
        return
    end
    if key:find("SHIFT$") or key:find("CTRL$") or key:find("ALT$") then return end
    if IsShiftKeyDown() then key = "SHIFT-" .. key end
    if IsControlKeyDown() then key = "CTRL-" .. key end
    if IsAltKeyDown() then key = "ALT-" .. key end
    local old = GetBindingAction(key)
    if old and old ~= "" and old ~= ping.action then
        panel.status:SetText(key .. " is already used by " .. (GetBindingName and GetBindingName(old) or old) .. ". Press another key.")
        return
    end
    local _, second = GetBindingKey(ping.action)
    if old ~= ping.action and second then
        cancelCapture(panel)
        panel.status:SetText("Both slots are in use. Change this binding in WoW Keybindings.")
        return
    end
    if old ~= ping.action then
        if not SetBinding(key, ping.action) then
            panel.status:SetText("WoW did not accept that key. Press another key.")
            return
        end
        SaveBindings(GetCurrentBindingSet())
    end
    cancelCapture(panel)
    refreshKeys(panel)
    panel.status:SetText(ping.title .. " bound to " .. key .. ".")
end

function K.OpenPingSetup()
    if not bindingsAvailable() then K.Print("Native ping keybindings are unavailable."); return end
    local panel = K.pingSetup
    if not panel then
        panel = K.MakeWindow("KORDPingSetup", "KORD / Ping keybindings", 650, 276)
        K.pingSetup = panel
        local introduction = K.MakeLabel(panel, explanation, 18, -55, "GameFontHighlight")
        introduction:SetWidth(612)
        introduction:SetJustifyH("LEFT")
        panel.keys = {}
        for i, ping in ipairs(bindings) do
            local x = 17 + (i - 1) * 124
            local icon = panel:CreateTexture(nil, "ARTWORK")
            icon:SetPoint("TOPLEFT", x + 43, -102)
            local kind = Enum and Enum.PingSubjectType and Enum.PingSubjectType[ping.kind]
            local kit = kind and C_Ping.GetTextureKitForType and C_Ping.GetTextureKitForType(kind)
            icon:SetAtlas("Ping_Marker_Icon_" .. (kit or ping.kit), false)
            icon:SetSize(30, 30)
            local name = K.MakeLabel(panel, ping.title, x, -137)
            name:SetWidth(118)
            name:SetJustifyH("CENTER")
            panel.keys[i] = K.MakeButton(panel, "", x, -158, 118, function()
                if InCombatLockdown() then panel.status:SetText("Keybindings cannot be changed in combat."); return end
                panel.capture = ping
                panel:EnableKeyboard(true)
                panel:SetPropagateKeyboardInput(false)
                panel.status:SetText("Press a key for " .. ping.title .. ". Esc cancels.")
            end)
            local hint = K.MakeLabel(panel, ping.hint, x, -193, "GameFontHighlightSmall")
            hint:SetWidth(118)
            hint:SetJustifyH("CENTER")
        end
        panel.status = K.MakeLabel(panel, "", 18, -238, "GameFontHighlightSmall")
        panel.status:SetWidth(611)
        panel.status:SetJustifyH("LEFT")
        panel:SetScript("OnKeyDown", captureKey)
        panel:HookScript("OnHide", cancelCapture)
        local events = CreateFrame("Frame", nil, panel)
        events:RegisterEvent("PLAYER_REGEN_DISABLED")
        events:RegisterEvent("UPDATE_BINDINGS")
        events:SetScript("OnEvent", function(_, event)
            if not panel:IsShown() then return end
            if event == "UPDATE_BINDINGS" then refreshKeys(panel)
            elseif panel.capture then
                cancelCapture(panel)
                panel.status:SetText("Keybindings cannot be changed in combat.")
            end
        end)
    end
    refreshKeys(panel)
    panel.status:SetText("Click a binding, then press a key or key combination.")
    panel:Show()
end

function K.ShowPingWelcome()
    if not bindingsAvailable() or K.db.pingWelcomeShown then return end
    K.db.pingWelcomeShown = true
    if missingBindings() then
        K.Print("Set up WoW pings with /kord pings. Use a ping for the immediate call and KORD for objective details.")
    end
end

local waitingMap, prompted
function K.RefreshPingReminder(mapID)
    if waitingMap ~= mapID then
        waitingMap, prompted = mapID, false
    end
    if not mapID or not missingBindings() then
        if K.pingReminder then K.pingReminder:Hide() end
        return
    end
    if prompted or InCombatLockdown() or (K.pingSetup and K.pingSetup:IsShown()) then return end
    prompted = true
    local panel = K.pingReminder
    if not panel then
        panel = K.MakeWindow("KORDPingReminder", "KORD / Set up WoW pings", 414, 162)
        K.pingReminder = panel
        local text = K.MakeLabel(panel, explanation, 17, -55, "GameFontHighlight")
        text:SetWidth(380)
        text:SetJustifyH("LEFT")
        K.MakeButton(panel, "Set up ping keys", 17, -116, 190, function()
            panel:Hide()
            if waitingMap and K.CurrentMap() == waitingMap and K.IsBattlegroundPreparing(waitingMap) then
                K.OpenPingSetup()
            end
        end)
        K.MakeButton(panel, "Later", 217, -116, 180, function() panel:Hide() end)
    end
    panel:Show()
end
