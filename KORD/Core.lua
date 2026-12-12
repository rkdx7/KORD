local addon, K = ...
local M = K.Model
K.live, K.sim = M.New(), M.New()
K.serial = 0
K.sync = {submitted=0, received=0, failures=0}
local roster, activeInstance = {}, nil
local frame = CreateFrame("Frame")
local function realm()
    return (GetNormalizedRealmName and GetNormalizedRealmName()) or GetRealmName()
end
function K.Identity(name) return M.Identity(name, realm()) end
function K.Self()
    local name, server = UnitFullName("player")
    return M.Identity(name, server or realm())
end
function K.Print(message)
    DEFAULT_CHAT_FRAME:AddMessage(K.FormatMessage(message, true))
end
local function logError(message, detail)
    if not K.db or not K.db.verboseLogging then return end
    if not (issecretvalue and issecretvalue(detail)) then
        if type(detail) == "string" or type(detail) == "number" then
            message = message .. " (" .. tostring(detail) .. ")"
        end
    end
    K.Print("[Debug] " .. message)
end
function K.State() return K.demo and K.sim or K.live end
function K.CurrentMap(includeDisabled)
    local _, kind = IsInInstance()
    if kind ~= "pvp" then return nil end
    local instance = select(8, GetInstanceInfo())
    for id, map in pairs(K.maps) do
        if map.instance == instance and (includeDisabled or K.BGEnabled(id, "enabled")) then return id end
    end
end
local function refreshRoster()
    roster = {}
    local count = GetNumGroupMembers()
    for i = 1, count do
        local unit = IsInRaid() and ("raid" .. i) or ("party" .. i)
        local name, server = UnitFullName(unit)
        local identity
        if not issecretvalue or (not issecretvalue(name) and not issecretvalue(server)) then
            identity = name and M.Identity(name, server or realm())
        end
        if identity then roster[identity] = true end
    end
    roster[K.Self()] = true
end
function K.Notify(report, sender)
    local message = M.Announcement(report)
    if K.db.visual then
        UIErrorsFrame:AddMessage(message, 0.3, 0.9, 0.8, 1)
    end
    if K.db.sound and PlaySound then PlaySound(8959, "Master") end
end
function K.SyncRestricted()
    local fn=C_ChatInfo and C_ChatInfo.AreOutgoingAddonChatMessagesRestricted
    if not fn then return false end
    local ok,restricted=pcall(fn)
    return ok and ((issecretvalue and issecretvalue(restricted)) or restricted == true)
end
local function route()
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE or 2) then return "INSTANCE_CHAT" end
    return "BATTLEGROUND"
end
function K.IsBattlegroundTeammate(identity)
    return roster[identity] == true and identity ~= K.Self()
end

function K.SendPeerPacket(message)
    if K.demo or not K.CurrentMap() or not K.registered or K.SyncRestricted()
        or not C_ChatInfo or not C_ChatInfo.SendAddonMessage then return false end
    local ok, result = pcall(C_ChatInfo.SendAddonMessage, K.prefix, message, route())
    return ok and (not issecretvalue or not issecretvalue(result)) and result ~= false and (type(result) ~= "number" or result == 0)
end

local function chatMessagingLockdown()
    local check = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
    if not check then return end
    local ok, restricted = pcall(check)
    if ok and not (issecretvalue and issecretvalue(restricted)) and type(restricted) == "boolean" then
        return restricted
    end
end
local sendingChat, chatBlockEvent
function K.BeginChatMacro()
    sendingChat, chatBlockEvent = true, nil
end
function K.EndChatMacro(channel, message)
    sendingChat = false
    if chatBlockEvent then
        K.lastChat = channel .. " macro blocked by WoW (" .. chatBlockEvent .. ")"
        local macroBlock = K.lastChat
        logError(macroBlock)
        if channel == "INSTANCE_CHAT" and message then
            if K.ChatBlockedInCombat(channel) then return false end
            local submitted = K.SubmitChat(message, channel)
            K.lastChat = macroBlock .. "; API fallback: " .. K.lastChat
            if submitted then K.HideInstanceChatDraft(); return true end
            if not K.ShowInstanceChatDraft(message) then
                K.Print(K.CalloutText("Battleground chat failed through both the macro and the WoW API.", "Instance chat failed."))
            end
        else
            K.Print(K.CalloutText("WoW blocked the " .. channel .. " chat macro.", "WoW blocked " .. channel .. "."))
        end
        return false
    end
    K.lastChat = channel .. " macro invoked"
    if channel == "INSTANCE_CHAT" then K.HideInstanceChatDraft() end
    return true
end
function K.ChatBlockedInCombat(channel)
    if not InCombatLockdown() then return false end
    K.lastChat = channel .. " unavailable in combat"
    K.Print(K.CalloutText(channel .. " chat cannot be sent in combat.", channel .. " blocked in combat."))
    return true
end
function K.SubmitChat(message, channel, target)
    local send = C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
    if not send then
        K.lastChat = channel .. " unavailable"
        logError(K.lastChat, "SendChatMessage unavailable")
        return false
    end
    -- A protected chat call can raise an event synchronously and still return nil.
    sendingChat, chatBlockEvent = true, nil
    local ok, accepted = pcall(send, message, channel, nil, target)
    sendingChat = false
    if chatBlockEvent then
        K.lastChat = channel .. " blocked by WoW (" .. chatBlockEvent .. ")"
        logError(K.lastChat)
        return false
    end
    K.lastChat = channel .. (ok and accepted ~= false and " submitted" or " rejected")
    if not ok or accepted == false then logError(K.lastChat, accepted) end
    return ok and accepted ~= false
end
function K.InstanceChatCommand(message)
    return (SLASH_INSTANCE_CHAT1 or "/i") .. " " .. message
end
function K.PrepareInstanceChat(message)
    return K.InstanceChatCommand(message), message
end
function K.Send(mapID, pointID, kind, count, useInstanceMacro)
    if not K.BGEnabled(mapID, "enabled") then return end
    local macroText, macroMessage
    if not K.demo and K.CurrentMap() ~= mapID then K.Print(K.text.noBG); return end
    K.serial = K.serial + 1
    local report = { serial = K.session .. "-" .. K.serial, map = mapID, point = pointID, kind = kind, count = count }
    local action = K.requestActions[kind]
    if action then
        local row = K.State().reports[mapID .. ":" .. pointID]
        report.reference = row and row[action[1]] and row[action[1]].token
    end
    local ok, reason = M.Apply(K.State(), report, K.Self(), GetTime(), nil, K.db.ttl, true)
    if not ok then
        K.Print(reason)
        return
    end
    if K.demo then
        K.Print("[SIMULATION] " .. M.Announcement(report))
    else
        local channel = route()
        local restricted = K.SyncRestricted()
        local sent, result
        if not restricted and K.registered and C_ChatInfo and C_ChatInfo.SendAddonMessage then
            sent, result = pcall(C_ChatInfo.SendAddonMessage, K.prefix, M.Encode(report), channel)
        end
        local shared = sent and result ~= false and (type(result) ~= "number" or result == 0)
        if shared then
            K.sync.submitted = K.sync.submitted + 1
        else
            K.sync.failures = K.sync.failures + 1
            local reason = result
            if restricted then reason = "outgoing addon messages restricted"
            elseif not K.registered then reason = "addon prefix unavailable"
            elseif not sent and not result then reason = "SendAddonMessage unavailable" end
            logError(channel .. " addon sync failed for " .. kind .. " at " .. pointID, reason)
        end
        local chatSubmitted = false
        local combatBlocked = K.db.chat and K.ChatBlockedInCombat("INSTANCE_CHAT")
        if K.db.chat and not combatBlocked then
            local message = M.Announcement(report)
            if useInstanceMacro then
                macroText, macroMessage = K.PrepareInstanceChat(message)
            else
                chatSubmitted = K.SubmitChat(message, "INSTANCE_CHAT")
            end
        end
        if not combatBlocked and not shared and not chatSubmitted and not macroText then
            local reason = restricted and "WoW restricts addon sharing here." or "Addon sharing failed."
            if K.db.chat then reason = reason .. " Battleground chat failed." end
            K.Print(reason .. " Report kept locally.")
        elseif K.db.chat and not combatBlocked and not chatSubmitted and not macroText then
            K.Print("Battleground chat unavailable. Report submitted to KORD.")
        end
    end
    K.RefreshMap()
    K.RefreshHUD()
    K.PlayEffect(report)
    return macroText, macroMessage
end
function K.SetDemo(enabled, mapID, panelPreview)
    mapID = mapID or 1461
    if enabled and not K.BGEnabled(mapID, "enabled") then
        K.Print("KORD is off for " .. K.maps[mapID].name .. ". Enable it in Settings > Battlegrounds.")
        return false
    end
    K.StopEffects()
    K.HideInstanceChatDraft()
    if K.warCryMenu then K.warCryMenu:Hide() end
    if K.strategy then K.strategy:Hide() end
    K.demo = enabled
    K.appearancePreview = enabled and panelPreview == true
    K.demoMap = mapID
    K.ResetCaptures()
    if enabled then K.DemoCaptures() end
    K.sim = M.New()
    if K.action then K.action:Hide() end
    if K.orders then K.orders:Hide() end
    K.Print(enabled and K.text.demo or "Simulation stopped. Live mode restored.")
    if enabled and not K.appearancePreview then
        if OpenWorldMap then OpenWorldMap(K.demoMap) end
        local map=WorldMapFrame
        if map and map.SetMapID and map:GetMapID()~=K.demoMap then map:SetMapID(K.demoMap) end
    end
    K.RefreshMap()
    K.RefreshHUD()
    K.RefreshNearbySignal()
    return true
end
function K.SetMute(name, enabled)
    local id = K.Identity(name)
    if not id then K.Print("Enter a valid Player-Realm name."); return end
    if id == K.Self() then K.Print("You cannot mute yourself."); return end
    K.db.muted[id] = enabled and true or nil
    if enabled then
        M.Mute(K.live, id); M.Mute(K.sim, id)
        for _, flag in pairs(K.warsongFlags or {}) do
            if flag.exit and flag.exit.sender == id then flag.exit = nil end
            if flag.volunteers then flag.volunteers[id] = nil end
        end
    end
    K.RefreshMap()
    K.RefreshMuted()
    K.RefreshHUD()
end
local function status()
    local version, build, _, interface = GetBuildInfo()
    K.Print("Version " .. K.version .. "; client " .. tostring(version) .. " (" .. tostring(build) .. "), interface " .. tostring(interface))
    K.Print("Mode: " .. (K.demo and "SIMULATION" or "LIVE") .. "; BG map: " .. tostring(K.CurrentMap()) .. "; communication: " .. tostring(K.registered))
    K.Print("Sync: " .. route() .. "; submitted=" .. K.sync.submitted .. "; received=" .. K.sync.received .. "; failed=" .. K.sync.failures .. "; client blocked=" .. tostring(K.SyncRestricted()))
    local chatLocked = chatMessagingLockdown()
    K.Print("Chat lockdown: " .. (chatLocked == nil and "unavailable" or tostring(chatLocked)) .. ".")
    if K.sync.lastSender then K.Print("Last shared report: " .. K.sync.lastSender .. " (" .. math.floor(GetTime()-K.sync.lastReceived) .. "s ago).") end
    if K.lastChat then K.Print("Last chat call: " .. K.lastChat .. ".") end
    if K.buffRequest and K.buffRequest.mapID == K.CurrentMap() then
        K.Print("Respawn buffs: " .. math.max(0, math.ceil(K.buffRequest.expires - GetTime())) .. "s remaining.")
    end
    if K.buffCastStatus then K.Print("Nearby buff button: " .. K.buffCastStatus) end
    K.Print(K.RankStatus())
    K.Print("Map canvas: " .. tostring(WorldMapFrame and WorldMapFrame.GetCanvas ~= nil))
end
local respawnMap, mapMissingSince
local function readPlayerState(read)
    if not read then return end
    local ok, value = pcall(read, "player")
    if ok and (not issecretvalue or not issecretvalue(value)) and type(value) == "boolean" then return value end
end

local function checkRespawn(deathEvent)
    if K.demo then
        respawnMap, mapMissingSince, K.buffRequest = nil, nil, nil
        return
    end
    local now, mapID = GetTime(), K.CurrentMap(true)
    if not mapID then
        mapMissingSince = mapMissingSince or now
        if now - mapMissingSince >= 2 then respawnMap, K.buffRequest = nil, nil end
        return
    end
    mapMissingSince = nil
    if respawnMap ~= mapID then respawnMap = nil end
    if K.buffRequest and (K.buffRequest.mapID ~= mapID or now >= K.buffRequest.expires) then
        K.buffRequest = nil
    end

    local dead = readPlayerState(UnitIsDeadOrGhost)
    if dead == nil then
        local corpse, ghost = readPlayerState(UnitIsDead), readPlayerState(UnitIsGhost)
        if corpse == true or ghost == true then dead = true
        elseif corpse == false and ghost == false then dead = false end
    end
    if deathEvent or dead == true then
        respawnMap, K.buffRequest = mapID, nil
    elseif dead == false and respawnMap == mapID then
        K.buffRequest = { mapID = mapID, expires = now + 20 }
        respawnMap = nil
    end
end

frame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        local source, operation = ...
        if sendingChat and (not issecretvalue or not issecretvalue(source)) and source == addon then
            chatBlockEvent = event
            if not (issecretvalue and issecretvalue(operation)) and type(operation) == "string" and operation ~= "" then
                chatBlockEvent = event .. ": " .. operation
            end
        end
        return
    elseif event == "ADDON_LOADED" then
        if ... ~= addon then return end
        KORDDB = type(KORDDB) == "table" and KORDDB or {}
        K.db = KORDDB
        for key, value in pairs({ chat = true, hideMessagePrefix = false, shortCallouts = false, visual = true, sound = false, animations = true, warCries = true, hideNativeObjectives = true, verboseLogging = false, hudVisible = true, nearbySignals = true, ttl = 30, captureAlerts = true, captureSound = false, markerSize = 32 }) do
            if K.db[key] == nil then K.db[key] = value end
        end
        -- Recover the saved Alterac configuration where native replacements
        -- were enabled but all KORD map markers were disabled.
        if not K.db.alteracMarkersRecovered then
            local alterac = K.db.bgOptions and K.db.bgOptions[1459]
            if K.db.hideNativeObjectives and alterac and alterac.markers == false then
                alterac.markers = true
            end
            K.db.alteracMarkersRecovered = true
        end
        K.db.panelAppearance = type(K.db.panelAppearance) == "table" and K.db.panelAppearance or {}
        K.db.positions = type(K.db.positions) == "table" and K.db.positions or {}
        if K.db.markerSize ~= 24 and K.db.markerSize ~= 32 and K.db.markerSize ~= 40 then K.db.markerSize = 32 end
        K.db.muted = type(K.db.muted) == "table" and K.db.muted or {}
        if K.db.ttl ~= 30 and K.db.ttl ~= 60 and K.db.ttl ~= 120 then K.db.ttl = 30 end
        K.session = tostring(time())
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            local ok, registered = pcall(C_ChatInfo.RegisterAddonMessagePrefix, K.prefix)
            local result = Enum and Enum.RegisterAddonMessagePrefixResult
            K.registered = ok and (registered == true
                or registered == (result and result.Success or 0)
                or registered == (result and result.DuplicatePrefix or 1))
            if not K.registered then logError("Addon message prefix registration failed", registered) end
        end
        K.BuildSettings()
        K.BuildHUD()
        K.RefreshHUD()
        K.BuildMinimapButton()
        SLASH_KORD1 = "/kord"
        SlashCmdList.KORD = function(input)
            local command, argument = input:match("^(%S*)%s*(.-)%s*$")
            command = command:lower()
            if command == "test" then
                local maps = {ab=1461,wsg=1460,av=1459,di=2524}
                K.SetDemo(argument ~= "" or not K.demo, maps[argument] or 1461)
            elseif command == "orders" then K.OpenOrders()
            elseif command == "objectives" then K.OpenObjectives()
            elseif command == "pings" then K.OpenPingSetup()
            elseif command == "strategy" then K.OpenStrategy()
            elseif command == "recap" then K.OpenMatchRecap()
            elseif command == "edit" then K.editPositions = not K.editPositions; K.Print(K.editPositions and "Drag map markers to reposition. /kord edit to lock." or "Map positions locked.")
            elseif command == "hud" then K.db.hudVisible = K.db.hudVisible == false; K.RefreshHUD()
            elseif command == "ranks" then
                argument = argument:lower()
                if argument == "on" or argument == "off" then K.SetRankBadges(argument == "on")
                else K.Print(K.RankStatus()) end
            elseif command == "bases" and K.CurrentMap()==2524 then K.DarkspearStatus()
            elseif command == "status" then status()
            elseif command == "mute" then K.SetMute(argument, true)
            elseif command == "unmute" then K.SetMute(argument, false)
            else K.settings:Show() end
        end
        K.Print("Loaded. /kord for Settings; /kord test for local simulation.")
    elseif not K.db then return
    elseif event == "PLAYER_DEAD" or event == "PLAYER_ALIVE" or event == "PLAYER_UNGHOST" then
        checkRespawn(event == "PLAYER_DEAD")
        K.RefreshNearbySignal()
    elseif event == "PLAYER_ENTERING_WORLD" then
        K.RefreshPingReminder(nil)
        K.ShowPingWelcome()
        if K.strategy then K.strategy:Hide() end
        local initialLogin, reload = ...
        if initialLogin or reload then respawnMap, mapMissingSince, K.buffRequest = nil, nil, nil end
        checkRespawn()
        K.ResetCaptures()
        if K.orders then K.orders:Hide() end
        K.BuildMinimapButton()
        local instance = select(8, GetInstanceInfo())
        if activeInstance ~= instance then
            K.live = M.New()
            K.sync = {submitted=0, received=0, failures=0}
            K.ResetPeers()
            activeInstance = instance
        end
        if K.demo then K.SetDemo(false) else K.RefreshNearbySignal() end
        refreshRoster()
    elseif event == "PVP_MATCH_COMPLETE" then
        local mapID = K.CurrentMap()
        if not K.demo and mapID and not K.live.finished then
            K.live.finished = true
            K.lastMatchRecap = M.MatchRecap(K.live)
            K.lastMatchRecap.mapName = K.maps[mapID].name
            K.OpenMatchRecap()
        end
    elseif event == "GROUP_ROSTER_UPDATE" then refreshRoster()
    elseif event == "CHAT_MSG_BG_SYSTEM_ALLIANCE" or event == "CHAT_MSG_BG_SYSTEM_HORDE"
        or event == "CHAT_MSG_BG_SYSTEM_NEUTRAL" then
        K.ObserveWarsongFlag((...))
    elseif event == "CHAT_MSG_ADDON" then
        local prefix, message, channel, sender = ...
        if prefix ~= K.prefix or (channel ~= "INSTANCE_CHAT" and channel ~= "BATTLEGROUND") then return end
        local mapID = K.CurrentMap()
        if not mapID then return end
        if issecretvalue and issecretvalue(sender) then return end
        local identity = K.Identity(sender)
        if not identity or identity == K.Self() then return end
        if not roster[identity] then refreshRoster() end
        if not roster[identity] then return end
        if type(message) ~= "string" or (issecretvalue and issecretvalue(message)) then return end
        if message:sub(1, 3) == "W1;" then
            if mapID == 1460 and not K.demo then
                local owner, kind, value = message:match("^W1;([A-Za-z]+);([a-z]+);([A-Za-z]+)$")
                if kind == "exit" and K.ApplyWarsongExit(owner, value, identity) then
                    K.RefreshNearbySignal(); K.RefreshHUD()
                elseif kind == "role" and K.ApplyWarsongRole(owner, value, identity) then
                    K.RefreshHUD()
                end
            end
            return
        end
        if message:sub(1, 3) == "E1;" then
            if not K.demo then K.ReceivePeerPacket(message, identity, sender, mapID) end
            return
        end
        local report = M.Decode(message)
        if not report or report.map ~= mapID then return end
        if M.Apply(K.live, report, identity, GetTime(), K.db.muted, K.db.ttl) then
            K.sync.received=K.sync.received+1
            K.sync.lastSender,K.sync.lastReceived=identity,GetTime()
            if not K.demo then
                K.NotePeer(identity, sender, mapID)
                K.Notify(report, identity); K.RefreshMap(); K.RefreshHUD(); K.RefreshOrderPreview(); K.PlayEffect(report)
            end
        end
    end
end)
for _, event in ipairs({ "ADDON_LOADED", "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "PLAYER_ENTERING_WORLD", "PLAYER_DEAD", "PLAYER_ALIVE", "PLAYER_UNGHOST", "PVP_MATCH_COMPLETE", "GROUP_ROSTER_UPDATE", "CHAT_MSG_ADDON", "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_HORDE", "CHAT_MSG_BG_SYSTEM_NEUTRAL" }) do frame:RegisterEvent(event) end
local elapsed = 0
frame:SetScript("OnUpdate", function(_, delta)
    if not K.db then return end
    elapsed = elapsed + delta
    if elapsed < 0.25 then return end
    elapsed = 0
    checkRespawn()
    M.Prune(K.live, GetTime()); M.Prune(K.sim, GetTime())
    local captureOK, captureError = pcall(K.PollCaptures)
    if not captureOK then
        K.captureTracks = {}
        if not K.captureErrorShown then
            K.captureErrorShown = true
            logError("Capture data unavailable", captureError)
            K.Print("Capture data unavailable on this client. Manual coordination remains available.")
        end
    end
    K.CheckCaptureAlerts()
    K.RequestRanks()
    K.InstallPlayerMapMenu()
    K.RefreshOrderPreview()
    K.RefreshHUD()
    K.RefreshNearbySignal()
    K.RefreshMap()
end)
