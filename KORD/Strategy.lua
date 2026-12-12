local _, K = ...

-- Positions belong to these tactical diagrams. They do not change world-map markers.
local maps = {
    [1460] = {
        nodes = {
            home = {"Our flag room", "CenterFlag", 75, 79},
            tunnel = {"Tunnel", "Ruins", 190, 38},
            mid = {"Midfield", "Tent", 272, 94},
            ramp = {"Ramp", "Ruins", 361, 38},
            enemy = {"Enemy flag room", "CenterFlag", 457, 79},
        },
        plans = {
            {"Flag team", K.openingPlans[1460][1], {"home", "mid", "enemy"}},
            {"Group push", K.openingPlans[1460][2], {"mid", "ramp", "enemy"}},
            {"Escort home", "Our carrier returns through tunnel. Meet them in midfield, keep a healer with them, and guard our flag room.", {"mid", "tunnel", "home"}},
        },
    },
    [1461] = {
        nodes = {
            home = {"Home base", "CenterFlag", 72, 81},
            mill = {"Lumber Mill", "Logs", 278, 33},
            smith = {"Blacksmith", "Anvil", 244, 94},
            mine = {"Mine", "Mine", 456, 95},
        },
        plans = {
            {"Three bases", K.openingPlans[1461][1], {"home", "smith", "mill"}},
            {"Push Blacksmith", K.openingPlans[1461][2], {"smith", "mill"}},
            {"Switch to Mine", "Keep defenders at home and at Lumber Mill. If Blacksmith is too crowded, regroup at Lumber Mill and rotate to Mine together.", {"home", "mill", "mine"}},
        },
    },
    [1459] = {
        nodes = {
            home = {"Home towers", "Tower", 72, 85},
            mid = {"Midfield", "Tent", 188, 39},
            captain = {"Enemy captain", "Ruins", 312, 93},
            towers = {"Enemy towers", "Tower", 451, 44},
        },
        plans = {
            {"Hold towers", K.openingPlans[1459][1], {"home", "mid", "towers"}},
            {"Captain first", K.openingPlans[1459][2], {"mid", "captain", "towers"}},
            {"Recover towers", "Fall back from midfield to our contested towers. Recapture the flags before the towers burn and leave defenders behind.", {"mid", "home"}},
        },
    },
    [2524] = {
        nodes = {
            cove = {"Shipwreck Cove", "Anchor", 85, 32},
            tower = {"Abandoned Tower", "Tower", 445, 32},
            flag = {"Center flag", "CenterFlag", 266, 69},
            ruins = {"Ruins", "Ruins", 85, 104},
            camp = {"Camp", "Tent", 445, 104},
        },
        plans = {
            {"Two bases + flag", "Take Ruins and Camp. Leave a defender at each base, then send the remaining players to contest the center flag.", {"ruins", "camp", "flag"}},
            {"Third base", "With two bases held, regroup at Camp and push Abandoned Tower for our third. Once it is safe, send a group to the center flag.", {"camp", "tower", "flag"}},
            {"West-side hold", "Hold Ruins and Shipwreck Cove. Leave one defender at each, then send the spare players to contest the center flag.", {"ruins", "cove", "flag"}},
        },
    },
}
local mapOrder = {1461, 1460, 1459, 2524}
local media = "Interface\\AddOns\\KORD\\Media\\"
local gold = {0.94, 0.75, 0.40}
local teal = {0.36, 0.87, 0.78}

local function drawRoute(board, layout, path)
    for _, node in ipairs(board.nodes) do node:Hide() end
    for _, line in ipairs(board.lines) do line:Hide() end
    local used = 0
    local function segment(x, y, tx, ty)
        used = used + 1
        local line = board.lines[used]
        if not line then
            line = board:CreateLine(nil, "ARTWORK")
            line:SetThickness(2)
            line:SetColorTexture(unpack(teal))
            board.lines[used] = line
        end
        line:SetStartPoint("TOPLEFT", board, x, -y)
        line:SetEndPoint("TOPLEFT", board, tx, -ty)
        line:Show()
    end
    local stages = {}
    for i, id in ipairs(path) do
        stages[id] = i
        if i > 1 then
            local from, to = layout[path[i - 1]], layout[id]
            local dx, dy = to[3] - from[3], to[4] - from[4]
            local length = math.sqrt(dx * dx + dy * dy)
            dx, dy = dx / length, dy / length
            local x, y = to[3] - dx * 19, to[4] - dy * 19
            segment(from[3] + dx * 18, from[4] + dy * 18, x, y)
            segment(x, y, x - dx * 8 + dy * 4, y - dy * 8 - dx * 4)
            segment(x, y, x - dx * 8 - dy * 4, y - dy * 8 + dx * 4)
        end
    end
    local i = 0
    for id, place in pairs(layout) do
        i = i + 1
        local node = board.nodes[i]
        if not node then
            node = CreateFrame("Frame", nil, board)
            node:SetSize(28, 28)
            node.icon = node:CreateTexture(nil, "ARTWORK")
            node.icon:SetAllPoints()
            node.name = node:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            node.name:SetPoint("TOP", node, "BOTTOM", 0, -1)
            board.nodes[i] = node
        end
        node:ClearAllPoints()
        node:SetPoint("CENTER", board, "TOPLEFT", place[3], -place[4])
        node.icon:SetTexture(media .. place[2] .. ".tga")
        local stage = stages[id]
        node.name:SetText(stage and (stage .. ". " .. place[1]) or place[1])
        node:SetAlpha(stage and 1 or 0.48)
        node:Show()
    end
end

local function canShare(mapID)
    if not K.BGEnabled(mapID, "enabled") then return false, "KORD disabled" end
    if K.demo then return true, "Preview locally" end
    if K.CurrentMap() ~= mapID then return false, "Preview only" end
    if InCombatLockdown() then return false, "Chat locked" end
    return true, "Share in BG chat"
end

local function refresh(f)
    local map = maps[f.mapID]
    local plan = map.plans[f.index]
    for i, id in ipairs(mapOrder) do
        f.maps[i].caption:SetTextColor(unpack(id == f.mapID and gold or teal))
    end
    for i, choice in ipairs(map.plans) do
        f.plans[i].caption:SetText(choice[1])
        f.plans[i].caption:SetTextColor(unpack(i == f.index and gold or teal))
    end
    drawRoute(f.board, map.nodes, plan[3])
    f.preview:SetText(K.FormatMessage(plan[2]))
    f.feedback:SetText("")
    local allowed, caption = canShare(f.mapID)
    f.share.caption:SetText(caption)
    if allowed then f.share:Enable() else f.share:Disable() end
end

function K.OpenStrategy()
    local f = K.strategy
    if not f then
        f = K.MakeWindow("KORDStrategy", "KORD / Strategy", 560, 385)
        K.strategy = f
        f.maps, f.plans = {}, {}
        for i, id in ipairs(mapOrder) do
            f.maps[i] = K.MakeButton(f, K.maps[id].name, 12 + (i - 1) * 135, -52, 131, function()
                f.mapID, f.index = id, 1
                refresh(f)
            end)
            f.maps[i].caption:SetFontObject(GameFontHighlightSmall)
        end
        for i = 1, 3 do
            f.plans[i] = K.MakeButton(f, "", 12 + (i - 1) * 180, -89, 175, function()
                f.index = i
                refresh(f)
            end)
        end
        local board = CreateFrame("Frame", nil, f, "BackdropTemplate")
        board:SetPoint("TOPLEFT", 12, -126)
        board:SetSize(536, 145)
        board:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8", edgeFile="Interface\\Buttons\\WHITE8X8", edgeSize=1})
        board:SetBackdropColor(0.055, 0.086, 0.098, 1)
        board:SetBackdropBorderColor(0.18, 0.32, 0.35, 1)
        local legend = board:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        legend:SetPoint("TOPLEFT", 9, -6)
        legend:SetText("Tactical diagram")
        legend:SetTextColor(0.65, 0.75, 0.77)
        board.nodes, board.lines = {}, {}
        f.board = board
        f.preview = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        f.preview:SetPoint("TOPLEFT", 18, -284)
        f.preview:SetWidth(520)
        f.preview:SetJustifyH("LEFT")
        f.feedback = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        f.feedback:SetPoint("BOTTOMLEFT", 18, 22)
        f.feedback:SetTextColor(unpack(teal))
        f.share = K.MakeChatButton(f, "", 347, -342, 200, "INSTANCE_CHAT", function()
            if not canShare(f.mapID) then return end
            local message = K.FormatMessage(maps[f.mapID].plans[f.index][2])
            if K.demo then K.Print("[SIMULATION] " .. message); return true end
            return true, K.PrepareInstanceChat(message)
        end, function()
            f.feedback:SetText(K.demo and "Previewed locally" or "Plan submitted to BG chat")
        end)
        -- The window uses its own update script for its opening animation.
        board:RegisterEvent("PLAYER_REGEN_DISABLED")
        board:RegisterEvent("PLAYER_REGEN_ENABLED")
        board:SetScript("OnEvent", function()
            if f:IsShown() then refresh(f) end
        end)
    end
    f.mapID, f.index = K.DisplayMap() or 1461, 1
    refresh(f)
    f:Show()
end
